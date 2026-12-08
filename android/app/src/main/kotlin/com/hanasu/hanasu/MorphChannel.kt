package com.hanasu.hanasu

import android.os.Handler
import android.os.Looper
import com.atilika.kuromoji.dict.TokenInfoDictionary
import com.atilika.kuromoji.ipadic.Tokenizer
import com.atilika.kuromoji.trie.DoubleArrayTrie
import com.atilika.kuromoji.util.SimpleResourceResolver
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
 * - `tokenize` {text}: danh sách {surface, baseForm, reading, start, pos} (`pos` = 2 mức từ loại, vd. `名詞,一般`).
 * - `readings` {word}: các cách đọc (katakana) của **nguyên từ** trong từ điển, chi phí thấp trước; bỏ tên riêng,
 *   hậu tố và mục có dạng gốc khác từ (R-VAO-7). Từ không có trong từ điển → rỗng.
 */
class MorphChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "hanasu/morph")
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** Nạp một lần, trên luồng [worker]. */
    private val tokenizer: Tokenizer by lazy { Tokenizer() }

    /** Tra nguyên từ trong từ điển IPADIC — chỉ nạp khi cần (lúc đồng bộ có thẻ thiếu cách đọc). */
    private val lexicon: Pair<DoubleArrayTrie, TokenInfoDictionary> by lazy {
        val resolver = SimpleResourceResolver(Tokenizer::class.java)
        DoubleArrayTrie.newInstance(resolver) to TokenInfoDictionary.newInstance(resolver)
    }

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
                            "pos" to "${it.partOfSpeechLevel1},${it.partOfSpeechLevel2}",
                        )
                    }
                }
            }
            "readings" -> {
                val word = call.argument<String>("word") ?: ""
                run(result) { readings(word) }
            }
            else -> result.notImplemented()
        }
    }

    private fun readings(word: String): List<String> {
        if (word.isEmpty()) return emptyList()
        val (trie, dict) = lexicon
        val id = trie.lookup(word)
        if (id <= 0) return emptyList()
        return dict.lookupWordIds(id)
            .map { dict.getAllFeaturesArray(it) to dict.getWordCost(it) }
            .filter { (f, _) -> f.size > 7 && f[1] != "固有名詞" && f[1] != "接尾" && f[6] == word && f[7] != "*" }
            .sortedBy { it.second }
            .map { it.first[7] }
            .distinct()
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
