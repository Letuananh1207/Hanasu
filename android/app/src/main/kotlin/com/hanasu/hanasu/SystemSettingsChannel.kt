package com.hanasu.hanasu

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Kênh `hanasu/system`: mở trang cài đặt của máy cho các khay lỗi giọng nói (design 2026-12-08.4).
 * Trả `false` khi máy không có trang đó (Dart mở cài đặt ứng dụng thay).
 */
class SystemSettingsChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "hanasu/system"
        private const val TTS_SETTINGS = "com.android.settings.TTS_SETTINGS"
    }

    private val channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openRecognizerSettings" -> result.success(open(Settings.ACTION_VOICE_INPUT_SETTINGS))
            "openVoiceSettings" -> result.success(open(TTS_SETTINGS))
            else -> result.notImplemented()
        }
    }

    private fun open(action: String): Boolean = try {
        activity.startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (e: ActivityNotFoundException) {
        false
    } catch (e: SecurityException) {
        false
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
