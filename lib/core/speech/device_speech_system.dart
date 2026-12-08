import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'speech.dart';

/// Quyền micro qua `permission_handler` (phân biệt từ chối / từ chối hẳn); mở cài đặt nhận giọng, giọng đọc qua kênh
/// `hanasu/system` (`android/.../SystemSettingsChannel.kt`). `decisions/0004-quyen-micro.md`.
final class DeviceSpeechSystem implements SpeechSystem {
  const DeviceSpeechSystem([this._channel = const MethodChannel('hanasu/system')]);

  final MethodChannel _channel;

  static MicPermission _map(ph.PermissionStatus s) => switch (s) {
    ph.PermissionStatus.granted || ph.PermissionStatus.limited => MicPermission.granted,
    ph.PermissionStatus.permanentlyDenied ||
    ph.PermissionStatus.restricted => MicPermission.blocked,
    _ => MicPermission.denied,
  };

  @override
  Future<MicPermission> micPermission() async =>
      _map(await ph.Permission.microphone.status);

  @override
  Future<MicPermission> requestMic() async =>
      _map(await ph.Permission.microphone.request());

  @override
  Future<void> openAppSettings() => ph.openAppSettings();

  @override
  Future<void> openRecognizerSettings() =>
      _open('openRecognizerSettings');

  @override
  Future<void> openVoiceSettings() => _open('openVoiceSettings');

  @override
  Future<bool> recognizerSelected() async {
    try {
      return await _channel.invokeMethod<bool>('recognizerSelected') ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  /// Máy không có trang cài đặt đó → mở cài đặt ứng dụng thay.
  Future<void> _open(String method) async {
    try {
      final ok = await _channel.invokeMethod<bool>(method) ?? false;
      if (!ok) await ph.openAppSettings();
    } on MissingPluginException {
      await ph.openAppSettings();
    } on PlatformException {
      await ph.openAppSettings();
    }
  }
}
