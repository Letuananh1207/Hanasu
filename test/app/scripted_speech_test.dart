import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/app/demo/scripted_speech.dart';
import 'package:hanasu/core/speech/speech.dart';

void main() {
  late Directory dir;
  late File file;
  late ScriptedSpeechRecognizer r;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('say');
    file = File('${dir.path}/say.txt');
    r = ScriptedSpeechRecognizer(file: file);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<String> say() async {
    await r.start();
    return r.stop();
  }

  test(
    'mỗi lần thả mic lấy dòng đầu rồi xoá dòng đó; hết dòng / không có file → không nghe được gì',
    () async {
      expect(await say(), '');
      file.writeAsStringSync('諦める\r\n\nはい');
      expect(await say(), '諦める');
      expect(await say(), '');
      expect(await say(), 'はい');
      expect(await say(), '');
    },
  );

  test(
    'dòng !micDenied lúc giữ mic, !sttMissing lúc thả → lỗi cố định để thử khay',
    () async {
      file.writeAsStringSync('!micDenied\n!sttMissing\n諦める');
      await expectLater(
        r.start(),
        throwsA(
          isA<SpeechFaultException>().having(
            (e) => e.fault,
            'fault',
            SpeechFault.micDenied,
          ),
        ),
      );
      await r.start();
      await expectLater(
        r.stop(),
        throwsA(
          isA<SpeechFaultException>().having(
            (e) => e.fault,
            'fault',
            SpeechFault.sttMissing,
          ),
        ),
      );
      expect(await say(), '諦める');
    },
  );

  test('âm mẫu giả: có giọng, phát im lặng', () async {
    const voice = SilentModelVoice(length: Duration(milliseconds: 1));
    expect(await voice.available(), isTrue);
    await voice.play(target: '諦める', reading: 'あきらめる');
  });
}
