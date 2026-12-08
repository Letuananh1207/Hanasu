import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/speech/stt_speech_recognizer.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

import '../../fakes/speech_fake.dart';

/// Nền nhận giọng giả: ghi lại lệnh, cho test đẩy kết quả / lỗi như máy thật.
final class _FakePlatform extends SpeechToTextPlatform with MockPlatformInterfaceMixin {
  bool available = true;
  String? localeId;
  int stops = 0;
  int cancels = 0;

  /// Kết quả trả khi bị dừng (null = không trả gì, như máy không nhận ra câu nào).
  String? finalOnStop;

  /// Ngôn ngữ máy nhận được (`id:tên`).
  List<String> localeList = ['ja_JP:日本語'];

  void error(String msg) => onError!(jsonEncode({'errorMsg': msg, 'permanent': true}));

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
  Future<List<dynamic>> locales() async => localeList;
}

void main() {
  late _FakePlatform platform;
  late SttSpeechRecognizer recognizer;
  late FakeSpeechSystem system;

  setUp(() {
    platform = _FakePlatform();
    system = FakeSpeechSystem();
    SpeechToTextPlatform.instance = platform;
    // ignore: invalid_use_of_visible_for_testing_member
    recognizer = SttSpeechRecognizer(
      system: system,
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

  Matcher fault(SpeechFault f) =>
      throwsA(isA<SpeechFaultException>().having((e) => e.fault, 'fault', f));

  test('khởi tạo lỗi: từ chối quyền → MicDenied; từ chối hẳn → MicBlocked; có quyền → SttMissing', () async {
    platform.available = false;
    system.permission = MicPermission.denied;
    await expectLater(recognizer.start(), fault(SpeechFault.micDenied));
    system.permission = MicPermission.blocked;
    await expectLater(recognizer.start(), fault(SpeechFault.micBlocked));
    system.permission = MicPermission.granted;
    await expectLater(recognizer.start(), fault(SpeechFault.sttMissing));
    expect(await recognizer.stop(), '');
  });

  test('dịch vụ báo thiếu gói tiếng Nhật khi nghe → thả mic báo SttMissing', () async {
    await recognizer.start();
    platform.error('error_language_unavailable');
    await expectLater(recognizer.stop(), fault(SpeechFault.sttMissing));
  });

  test('lỗi khác khi nghe (không nghe thấy) → văn bản rỗng, không phải lỗi cố định', () async {
    await recognizer.start();
    platform.error('error_no_match');
    expect(await recognizer.stop(), '');
  });

  test('kiểm trước: có tiếng Nhật → được; không có → SttMissing; chưa có quyền → chưa kết luận', () async {
    expect(await recognizer.check(), isNull);
    platform.localeList = ['en_US:English'];
    expect(await recognizer.check(), SpeechFault.sttMissing);
    system.permission = MicPermission.denied;
    expect(await recognizer.check(), isNull);
  });

  test('huỷ giữa chừng (hết giờ) → không còn kết quả', () async {
    await recognizer.start();
    await recognizer.cancel();
    expect(platform.cancels, 1);
    expect(await recognizer.stop(), '');
  });
}
