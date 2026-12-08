import 'dart:async';
import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';

import 'speech.dart';

/// Phát âm mẫu bằng giọng đọc tiếng Nhật của máy (`flutter_tts`, ja-JP), đọc theo cách đọc (R-TANG-4).
/// Không có giọng tiếng Nhật → [available] = false (FailNoVoice, R-CHAM-12); lỗi khi phát → coi như phát xong để bước
/// nhắc lại không bị kẹt.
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
  Future<bool> available() async {
    try {
      final ok = await _tts.isLanguageAvailable(language);
      if (ok != true) return false;
      // Android: ngôn ngữ "có" nhưng dữ liệu giọng chưa tải → chưa đọc được.
      if (Platform.isAndroid) {
        return await _tts.isLanguageInstalled(language) == true;
      }
      return true;
    } on Object {
      return false;
    }
  }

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
      // Không phát được: coi như xong (thiếu giọng đọc đã báo qua [available]).
    }
  }
}
