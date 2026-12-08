import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech.dart';

/// Nhận giọng tiếng Nhật bằng dịch vụ của hệ điều hành (gói `speech_to_text`, ja-JP). Giữ để nói: [start] khi đặt
/// ngón tay, [stop] khi thả — chờ kết quả cuối. Chỉ trả văn bản, không lưu âm thanh (R-CHAM-10).
/// Lỗi xếp loại: từ chối quyền → `micDenied` / `micBlocked` (theo [SpeechSystem]); dịch vụ không khởi tạo được hoặc báo
/// thiếu ngôn ngữ → `sttMissing`. Lỗi khác (mạng, máy bận, không nghe thấy) → văn bản rỗng (R-CHAM-11).
final class SttSpeechRecognizer implements SpeechRecognizer {
  SttSpeechRecognizer({
    required SpeechSystem system,
    SpeechToText? stt,
    this.finalWait = defaultFinalWait,
  }) : _system = system,
       _stt = stt ?? SpeechToText();

  static const localeId = 'ja_JP';

  /// Mã lỗi của dịch vụ khi thiếu gói ngôn ngữ (Android `SpeechRecognizer.ERROR_LANGUAGE_*`).
  static const _languageErrors = {
    'error_language_not_supported',
    'error_language_unavailable',
  };

  final SpeechSystem _system;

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

  void _onError(SpeechRecognitionError e) {
    final take = _take ?? _stopping;
    if (_languageErrors.contains(e.errorMsg)) take?.languageMissing = true;
    take?.finish();
  }

  Future<bool> _init() => _stt.initialize(
    onError: _onError,
    onStatus: (status) {
      if (status == SpeechToText.doneStatus) _finishCurrent();
    },
  );

  @override
  Future<SpeechFault?> check() async {
    // Không hỏi quyền lúc kiểm: chưa có quyền thì để lúc giữ mic mới biết.
    if (await _system.micPermission() != MicPermission.granted) return null;
    if (!await _init()) return SpeechFault.sttMissing;
    final locales = await _stt.locales();
    // Một số máy không liệt kê ngôn ngữ ngoại tuyến → danh sách rỗng thì chưa kết luận.
    if (locales.isEmpty) return null;
    final hasJa = locales.any((l) => l.localeId.toLowerCase().startsWith('ja'));
    return hasJa ? null : SpeechFault.sttMissing;
  }

  @override
  Future<void> start() async {
    final take = _take = _Take();
    final ok = await _init();
    if (!ok) {
      _take = null;
      throw SpeechFaultException(await _classifyInitFailure());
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
      if (take.languageMissing) {
        throw const SpeechFaultException(SpeechFault.sttMissing);
      }
      return text.trim();
    } finally {
      if (identical(_stopping, take)) _stopping = null;
    }
  }

  /// Khởi tạo thất bại: do quyền micro hay do máy thiếu dịch vụ nhận giọng.
  Future<SpeechFault> _classifyInitFailure() async {
    try {
      return switch (await _system.micPermission()) {
        MicPermission.denied => SpeechFault.micDenied,
        MicPermission.blocked => SpeechFault.micBlocked,
        MicPermission.granted => SpeechFault.sttMissing,
      };
    } on Object {
      return SpeechFault.sttMissing;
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

  /// Dịch vụ báo thiếu gói tiếng Nhật trong lần nghe này.
  bool languageMissing = false;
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
