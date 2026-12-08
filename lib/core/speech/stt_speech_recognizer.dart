import 'dart:async';

import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech.dart';

/// Dịch vụ nhận giọng của máy không dùng được (bị từ chối quyền micro, không có dịch vụ / gói tiếng Nhật).
final class SpeechUnavailable implements Exception {
  const SpeechUnavailable();
}

/// Nhận giọng tiếng Nhật bằng dịch vụ của hệ điều hành (gói `speech_to_text`, ja-JP). Giữ để nói: [start] khi đặt
/// ngón tay, [stop] khi thả — chờ kết quả cuối. Chỉ trả văn bản, không lưu âm thanh (R-CHAM-10).
final class SttSpeechRecognizer implements SpeechRecognizer {
  SttSpeechRecognizer({SpeechToText? stt, this.finalWait = defaultFinalWait})
    : _stt = stt ?? SpeechToText();

  static const localeId = 'ja_JP';

  /// Sau khi thả: chờ kết quả cuối tối đa ngần này, quá thì lấy kết quả tạm gần nhất.
  static const defaultFinalWait = Duration(seconds: 3);

  final Duration finalWait;

  /// Giữ mic lâu nhất (máy tự dừng nếu im lặng lâu hơn).
  static const maxListen = Duration(minutes: 1);

  final SpeechToText _stt;

  /// Lần nghe hiện tại; null = không nghe.
  _Take? _take;

  /// Lần vừa thả, đang chờ kết quả cuối — lỗi / "done" của dịch vụ đến sau khi thả vẫn kết thúc được nó.
  _Take? _stopping;

  void _finishCurrent() => (_take ?? _stopping)?.finish();

  @override
  Future<void> start() async {
    final take = _take = _Take();
    final ok = await _stt.initialize(
      onError: (_) => _finishCurrent(),
      onStatus: (status) {
        if (status == SpeechToText.doneStatus) _finishCurrent();
      },
    );
    if (!ok) {
      _take = null;
      throw const SpeechUnavailable();
    }
    // Thả tay trong lúc chờ (vd. hộp xin quyền micro lần đầu) → không nghe nữa.
    if (!identical(_take, take)) return;
    take.listening = true;
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) =>
          take.heard(r.recognizedWords, last: r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
        listenFor: maxListen,
      ),
    );
  }

  @override
  Future<String> stop() async {
    final take = _take;
    _take = null;
    if (take == null || !take.listening) return '';
    _stopping = take;
    try {
      if (!take.done.isCompleted) await _stt.stop();
      final text = await take.done.future.timeout(
        finalWait,
        onTimeout: () => take.words,
      );
      return text.trim();
    } finally {
      if (identical(_stopping, take)) _stopping = null;
    }
  }

  @override
  Future<void> cancel() async {
    final take = _take;
    _take = null;
    if (take != null && take.listening) await _stt.cancel();
  }
}

/// Một lần giữ mic.
final class _Take {
  bool listening = false;
  String words = '';
  final done = Completer<String>();

  void heard(String text, {required bool last}) {
    words = text;
    if (last) finish();
  }

  void finish() {
    if (!done.isCompleted) done.complete(words);
  }
}
