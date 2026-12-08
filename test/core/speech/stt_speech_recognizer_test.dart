import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/stt_speech_recognizer.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

/// Nền nhận giọng giả: ghi lại lệnh, cho test đẩy kết quả / lỗi như máy thật.
final class _FakePlatform extends SpeechToTextPlatform with MockPlatformInterfaceMixin {
  bool available = true;
  String? localeId;
  int stops = 0;
  int cancels = 0;

  /// Kết quả trả khi bị dừng (null = không trả gì, như máy không nhận ra câu nào).
  String? finalOnStop;

  void result(String words, {bool last = false}) => onTextRecognition!(jsonEncode({
        'alternates': [
          {'recognizedWords': words, 'confidence': 0.9},
        ],
        'resultType': last ? 2 : 0,
      }));

  @override
  Future<bool> hasPermission() async => available;

  @override
  Future<bool> initialize({debugLogging = false, List<SpeechConfigOption>? options}) async => available;

  @override
  Future<bool> listen({
    String? localeId,
    @Deprecated('') partialResults = true,
    @Deprecated('') onDevice = false,
    @Deprecated('') int listenMode = 0,
    @Deprecated('') sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    this.localeId = localeId;
    onStatus?.call('listening');
    return true;
  }

  @override
  Future<void> stop() async {
    stops++;
    final words = finalOnStop;
    if (words != null) result(words, last: true);
  }

  @override
  Future<void> cancel() async => cancels++;

  @override
  Future<List<dynamic>> locales() async => ['ja_JP:日本語'];
}

void main() {
  late _FakePlatform platform;
  late SttSpeechRecognizer recognizer;

  setUp(() {
    platform = _FakePlatform();
    SpeechToTextPlatform.instance = platform;
    // ignore: invalid_use_of_visible_for_testing_member
    recognizer = SttSpeechRecognizer(
      stt: SpeechToText.withMethodChannel(),
      finalWait: const Duration(milliseconds: 20),
    );
  });

  test('nghe tiếng Nhật, thả mic → văn bản cuối', () async {
    await recognizer.start();
    expect(platform.localeId, 'ja_JP');
    platform
      ..result('途中で')
      ..finalOnStop = '途中で諦めました';
    expect(await recognizer.stop(), '途中で諦めました');
    expect(platform.stops, 1);
  });

  test('máy không trả kết quả cuối → lấy kết quả tạm gần nhất sau thời gian chờ', () async {
    await recognizer.start();
    platform.result('あきらめ');
    expect(await recognizer.stop(), 'あきらめ');
  });

  test('máy không có dịch vụ / bị từ chối quyền → SpeechUnavailable', () async {
    platform.available = false;
    await expectLater(recognizer.start(), throwsA(isA<SpeechUnavailable>()));
    expect(await recognizer.stop(), '');
  });

  test('huỷ giữa chừng (hết giờ) → không còn kết quả', () async {
    await recognizer.start();
    await recognizer.cancel();
    expect(platform.cancels, 1);
    expect(await recognizer.stop(), '');
  });
}
