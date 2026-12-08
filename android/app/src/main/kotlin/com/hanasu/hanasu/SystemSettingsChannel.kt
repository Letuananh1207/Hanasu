package com.hanasu.hanasu

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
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
        private const val VOICE_RECOGNITION_SERVICE = "voice_recognition_service"
    }

    private val channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openRecognizerSettings" -> result.success(open(Settings.ACTION_VOICE_INPUT_SETTINGS))
            "openVoiceSettings" -> result.success(open(TTS_SETTINGS))
            "recognizerSelected" -> result.success(recognizerSelected())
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

    /**
     * Máy đã chọn dịch vụ nhận giọng nói còn cài trên máy (L-3). `SpeechRecognizer` mặc định dùng dịch vụ trong
     * `Settings.Secure` `voice_recognition_service`; rỗng → lần nghe nào cũng lỗi "no selected voice recognition service".
     */
    private fun recognizerSelected(): Boolean {
        val flat = Settings.Secure.getString(activity.contentResolver, VOICE_RECOGNITION_SERVICE)
        if (flat.isNullOrBlank()) return false
        val component = ComponentName.unflattenFromString(flat) ?: return false
        return try {
            activity.packageManager.getServiceInfo(component, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
