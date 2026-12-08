import 'dart:async';
import 'dart:io';

import '../../core/speech/speech.dart';

/// Bản Hanasu Demo build thêm `--dart-define=HANASU_FAKE_STT=true`: **không dùng micro, không phát loa** — câu "nói"
/// lấy từ file do `tool/device_speak.py` đẩy vào qua adb. Thử trọn luồng chấm điểm mà không cần người nói, không gây
/// tiếng ồn. Không thử được dịch vụ nhận giọng thật của máy.
const fakeSpeech = bool.fromEnvironment('HANASU_FAKE_STT');

/// Nhận giọng giả: mỗi lần thả mic lấy **dòng đầu** của [file] (rồi xoá dòng đó) làm câu nghe được.
///
/// Dòng rỗng / hết dòng / không có file = không nghe được gì. Dòng `!micDenied`, `!micBlocked` (lúc giữ mic) và
/// `!sttMissing` (lúc thả) = lỗi cố định tương ứng, để thử khay lỗi.
final class ScriptedSpeechRecognizer implements SpeechRecognizer {
  ScriptedSpeechRecognizer({File? file, this.onMicLive})
    : file = file ?? File(defaultPath) {
    // Thư mục phải do app tạo: thư mục adb tạo thuộc `shell`, app không đọc được.
    unawaited(
      this.file.parent
          .create(recursive: true)
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  /// Thư mục riêng của app demo trên bộ nhớ ngoài — app đọc không cần quyền, adb ghi được.
  static const defaultPath =
      '/storage/emulated/0/Android/data/com.hanasu.app.demo/files/say.txt';

  final File file;

  /// Mốc đo R-TN-5 (xem `SttSpeechRecognizer.onMicLive`).
  final void Function()? onMicLive;

  final _levels = StreamController<double>.broadcast();
  Timer? _pulse;
  var _tick = 0;

  @override
  Stream<double> get soundLevel => _levels.stream;

  @override
  Future<SpeechFault?> check() async => null;

  @override
  Future<void> start() async {
    final head = await _peek();
    if (head == '!micDenied' || head == '!micBlocked') {
      await _take();
      throw SpeechFaultException(
        head == '!micDenied' ? SpeechFault.micDenied : SpeechFault.micBlocked,
      );
    }
    onMicLive?.call();
    // Sóng quanh mic chạy như đang nghe thật (design Motion #4).
    _pulse = Timer.periodic(const Duration(milliseconds: 120), (_) {
      _levels.add(const [0.2, 0.6, 0.4, 0.8][_tick++ % 4]);
    });
  }

  @override
  Future<String> stop() async {
    _quiet();
    final line = await _take();
    if (line == '!sttMissing') {
      throw const SpeechFaultException(SpeechFault.sttMissing);
    }
    return line.startsWith('!') ? '' : line;
  }

  @override
  Future<void> cancel() async => _quiet();

  void _quiet() {
    _pulse?.cancel();
    _pulse = null;
    _levels.add(0);
  }

  Future<List<String>> _lines() async {
    if (!await file.exists()) return const [];
    return (await file.readAsString()).replaceAll('\r', '').split('\n');
  }

  Future<String> _peek() async {
    final lines = await _lines();
    return lines.isEmpty ? '' : lines.first.trim();
  }

  Future<String> _take() async {
    final lines = await _lines();
    if (lines.isEmpty) return '';
    await file.writeAsString(lines.skip(1).join('\n'));
    return lines.first.trim();
  }
}

/// Âm mẫu giả: có giọng đọc, nhưng "phát" im lặng trong [length] (không ra loa).
final class SilentModelVoice implements ModelVoice {
  const SilentModelVoice({this.length = const Duration(milliseconds: 1200)});

  final Duration length;

  @override
  Future<bool> available() async => true;

  @override
  Future<void> play({required String target, required String reading}) =>
      Future<void>.delayed(length);
}
