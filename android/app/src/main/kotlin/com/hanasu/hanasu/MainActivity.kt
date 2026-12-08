package com.hanasu.hanasu

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var anki: AnkiDroidChannel? = null
    private var morph: MorphChannel? = null
    private var system: SystemSettingsChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        anki = AnkiDroidChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        morph = MorphChannel(flutterEngine.dartExecutor.binaryMessenger)
        system = SystemSettingsChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        // Bản Hanasu Demo: tạo thư mục riêng trên bộ nhớ ngoài để tool/device_speak.py đẩy câu "nói" giả vào
        // (lib/app/demo/scripted_speech.dart). Thư mục này chỉ hệ thống tạo được, app thật không cần.
        if (packageName.endsWith(".demo")) getExternalFilesDir(null)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        anki?.dispose()
        anki = null
        morph?.dispose()
        morph = null
        system?.dispose()
        system = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (anki?.onPermissionResult(requestCode, grantResults) != true) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }
}
