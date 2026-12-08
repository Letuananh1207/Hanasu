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
    this.checkWait = defaultCheckWait,
    this.onMicLive,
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

  /// Kiểm ngôn ngữ chờ dịch vụ tối đa ngần này (L-1: gói `speech_to_text` trên Android ≥ 13 có lúc không trả lời).
  static const defaultCheckWait = Duration(seconds: 2);

  final Duration checkWait;

  /// Gọi một lần mỗi lần nghe, khi micro gửi về mức âm thanh đầu tiên (đã thật sự thu âm) — mốc đo R-TN-5.
  final void Function()? onMicLive;

  /// Giữ mic lâu nhất (máy tự dừng nếu im lặng lâu hơn).
  static const maxListen = Duration(minutes: 1);

  final SpeechToText _stt;

  final _levels = StreamController<double>.broadcast();

  @override
  Stream<double> get soundLevel => _levels.stream;

  /// Dải âm lượng Android báo (`onRmsChanged`, dB): ≈ -2 lúc im lặng tới ≈ 10 khi nói to.
  static const _quietDb = -2.0;
  static const _loudDb = 10.0;

  /// Đổi dB của dịch vụ sang 0…1.
  static double normalizeLevel(double db) =>
      ((db - _quietDb) / (_loudDb - _quietDb)).clamp(0.0, 1.0);

  void _level(double value) {
    if (!_levels.isClosed) _levels.add(value);
  }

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
    // L-2: dịch vụ trả lời chậm hoặc không trả lời → đã thấy nhận được tiếng Nhật, hoặc dịch vụ không liệt kê ngôn ngữ,
    // thì nhớ cho cả lần chạy app (thiếu gói lúc đó lộ ra khi nghe, R-CHAM-13); lần kiểm đang chạy (kiểm sẵn lúc mở
    // app) thì dùng chung. Thiếu tiếng Nhật không nhớ: tải gói xong kiểm lại phải thấy ngay.
    // L-3: máy chưa chọn dịch vụ nhận giọng → dịch vụ vẫn "khởi tạo được" nhưng nghe lần nào cũng lỗi; kiểm mỗi lần.
    if (!await _recognizerReady()) return SpeechFault.sttMissing;
    if (_noMoreCheck) return null;
    final running = _checking;
    if (running != null) return running;
    final checking = _checking = _checkService();
    try {
      return await checking;
    } finally {
      if (identical(_checking, checking)) _checking = null;
    }
  }

  bool _noMoreCheck = false;

  /// Đã thấy máy chọn dịch vụ nhận giọng → lúc giữ mic không hỏi lại (R-TN-5).
  bool _recognizerSeen = false;

  Future<bool> _recognizerReady() async {
    try {
      return _recognizerSeen = await _system.recognizerSelected();
    } on Object {
      return true;
    }
  }
  Future<SpeechFault?>? _checking;

  Future<SpeechFault?> _checkService() async {
    // Không hỏi quyền lúc kiểm: chưa có quyền thì để lúc giữ mic mới biết.
    if (await _system.micPermission() != MicPermission.granted) return null;
    // Đang nghe / chờ kết quả: micro bận, dịch vụ có thể không trả lời (L-1) → chưa kết luận.
    if (_take != null || _stopping != null) return null;
    if (!await _init()) return SpeechFault.sttMissing;
    // Gói `speech_to_text` trên Android ≥ 13 không trả gì khi dịch vụ báo lỗi (L-1) → chờ có hạn, quá thì chưa kết luận.
    final locales = await _stt.locales().timeout(
      checkWait,
      onTimeout: () => const [],
    );
    // Một số máy không liệt kê ngôn ngữ ngoại tuyến → danh sách rỗng thì chưa kết luận.
    if (locales.isEmpty) {
      _noMoreCheck = true;
      return null;
    }
    final hasJa = locales.any((l) => l.localeId.toLowerCase().startsWith('ja'));
    if (hasJa) _noMoreCheck = true;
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
    if (!_recognizerSeen && !await _recognizerReady()) {
      _take = null;
      throw const SpeechFaultException(SpeechFault.sttMissing);
    }
    // Thả tay trong lúc chờ (vd. hộp xin quyền micro lần đầu) → không nghe nữa.
    if (!identical(_take, take)) return;
    take.listening = true;
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) =>
          take.heard(r.recognizedWords, last: r.finalResult),
      onSoundLevelChange: (db) {
        if (!identical(_take, take)) return;
        if (!take.live) {
          take.live = true;
          onMicLive?.call();
        }
        _level(normalizeLevel(db));
      },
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
    _level(0);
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
    if (take != null && take.listening) {
      _level(0);
      await _stt.cancel();
    }
  }
}

/// Một lần giữ mic.
final class _Take {
  bool listening = false;

  /// Micro đã gửi mức âm thanh đầu tiên.
  bool live = false;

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
