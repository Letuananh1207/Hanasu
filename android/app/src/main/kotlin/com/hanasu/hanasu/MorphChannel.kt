package com.hanasu.hanasu

import android.os.Handler
import android.os.Looper
import com.atilika.kuromoji.ipadic.Tokenizer
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Kênh `hanasu/morph`: tách câu tiếng Nhật bằng Kuromoji IPADIC (R-CHAM-3). Luật so khớp nằm ở Dart
 * (`lib/core/speech/morph_target_matcher.dart`); ở đây chỉ trả từng từ: mặt chữ, dạng gốc, cách đọc, vị trí.
 *
 * - `warmUp`: nạp từ điển trước (lần đầu mất 1–3 giây).
 * - `tokenize` {text}: danh sách {surface, baseForm, reading, start}.
 */
class MorphChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "hanasu/morph")
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** Nạp một lần, trên luồng [worker]. */
    private val tokenizer: Tokenizer by lazy { Tokenizer() }

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "warmUp" -> run(result) { tokenizer; null }
            "tokenize" -> {
                val text = call.argument<String>("text") ?: ""
                run(result) {
                    tokenizer.tokenize(text).map {
                        mapOf(
                            "surface" to it.surface,
                            "baseForm" to it.baseForm,
                            "reading" to it.reading,
                            "start" to it.position,
                        )
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: Throwable) {
                main.post { result.error("morph", e.message, null) }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }
}
