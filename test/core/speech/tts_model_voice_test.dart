import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/tts_model_voice.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_tts');
  late List<MethodCall> calls;

  void handle(Future<Object?> Function(MethodCall) handler) => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) {
    calls.add(call);
    return handler(call);
  });

  setUp(() => calls = []);
  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  test('đọc cách đọc bằng giọng ja-JP, chờ đọc xong', () async {
    handle((_) async => 1);
    final voice = TtsModelVoice();
    await voice.play(target: '諦める', reading: 'あきらめる');
    await voice.play(target: '諦める', reading: 'あきらめる');
    expect(calls.where((c) => c.method == 'setLanguage').single.arguments, 'ja-JP');
    expect(calls.where((c) => c.method == 'awaitSpeakCompletion').single.arguments, true);
    expect(calls.where((c) => c.method == 'speak').map((c) => c.arguments), ['あきらめる', 'あきらめる']);
  });

  test('không có cách đọc → đọc từ đích', () async {
    handle((_) async => 1);
    await TtsModelVoice().play(target: '学校', reading: ' ');
    expect(calls.where((c) => c.method == 'speak').single.arguments, '学校');
  });

  test('máy không có giọng tiếng Nhật / lỗi → coi như phát xong', () async {
    handle((_) async => throw PlatformException(code: 'tts'));
    await TtsModelVoice().play(target: '諦める', reading: 'あきらめる');
  });

  test('đọc treo → hết thời gian chờ thì coi như xong', () async {
    handle((call) => call.method == 'speak' ? Future<Object?>.delayed(const Duration(days: 1)) : Future.value(1));
    await TtsModelVoice(maxWait: const Duration(milliseconds: 20)).play(target: '諦める', reading: 'あきらめる');
  });
}
