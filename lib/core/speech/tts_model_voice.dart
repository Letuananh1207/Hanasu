import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

import 'speech.dart';

/// Phát âm mẫu bằng giọng đọc tiếng Nhật của máy (`flutter_tts`, ja-JP), đọc theo cách đọc (R-TANG-4).
/// Máy không có giọng tiếng Nhật / lỗi → coi như phát xong để bước nhắc lại không bị kẹt.
final class TtsModelVoice implements ModelVoice {
  TtsModelVoice({FlutterTts? tts, this.maxWait = defaultMaxWait})
    : _tts = tts ?? FlutterTts();

  static const language = 'ja-JP';

  /// Đọc một từ không lâu hơn ngần này; quá thì coi như xong.
  static const defaultMaxWait = Duration(seconds: 10);

  final FlutterTts _tts;
  final Duration maxWait;
  bool _ready = false;

  @override
  Future<void> play({required String target, required String reading}) async {
    final text = reading.trim().isNotEmpty ? reading.trim() : target.trim();
    if (text.isEmpty) return;
    try {
      if (!_ready) {
        await _tts.setLanguage(language);
        await _tts.awaitSpeakCompletion(true);
        _ready = true;
      }
      await _tts.speak(text).timeout(maxWait);
    } on Object {
      // Không phát được: bỏ qua (chưa có thiết kế báo lỗi giọng đọc — docs/phieu_thiet_ke/2026-12-08-loi-micro.md).
    }
  }
}
