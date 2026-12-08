part of 'practice_notifier.dart';

/// Lỗi giọng nói trên màn Luyện (design 2026-12-08.4–.5): khay lỗi cố định, báo nhẹ "Chưa nghe rõ" (R-CHAM-11, 13).
extension PracticeSpeechFaults on PracticeNotifier {
  Future<SpeechFault?> _check() async {
    try {
      // Dịch vụ không trả lời thì vẫn vào thẻ đầu (L-1).
      return await _ref
          .read(speechRecognizerProvider)
          .check()
          .timeout(speechCheckWait, onTimeout: () => null);
    } on Object {
      return null;
    }
  }

  /// Rời màn lúc đang nghe → tắt micro (L-1).
  void _releaseMic(SpeechRecognizer recognizer) {
    if (_answer == _Answer.listening ||
        _repeat?.phase == RepeatPhase.listening) {
      unawaited(recognizer.cancel().catchError((Object _) {}));
    }
  }

  Future<void> _checkOnEntry() async {
    final fault = await _check();
    if (fault == null || !_ref.mounted || _fault != null) return;
    // Đã bắt đầu nói: lần nghe này tự báo thiếu gói nếu có (R-CHAM-13), không chen khay giữa chừng.
    if (_answer != _Answer.waiting || _repeat != null) return;
    _setFault(fault);
  }

  void _faultWhileSpeaking(SpeechFault fault) {
    _setFault(fault);
    _heardNothing();
  }

  void _setFault(SpeechFault fault) {
    _fault = fault;
    _probe.event('fault', fault.name);
    _ticker?.cancel();
    _clearNotHeard();
    _emit();
  }

  /// Đóng khay lỗi cố định (Đóng, "Để sau", sửa xong): quay lại chờ nói, đồng hồ tầng 2–3 chạy tiếp từ chỗ dừng
  /// (R-CHAM-11, 13). Không bỏ qua thẻ.
  void dismissSpeechFault() {
    if (!_speechFault) return;
    _fault = null;
    if (_repeat == null && _answer == _Answer.waiting) _startTicker();
    _emit();
  }

  /// "Cho phép micro" (MicDenied): gọi lại hộp thoại quyền. Cho phép → khay đóng; từ chối hẳn → khay MicBlocked.
  Future<void> allowMic() async {
    if (_fault != SpeechFault.micDenied) return;
    final permission = await _ref.read(speechSystemProvider).requestMic();
    if (!_ref.mounted) return;
    switch (permission) {
      case MicPermission.granted:
        dismissSpeechFault();
      case MicPermission.blocked:
        _setFault(SpeechFault.micBlocked);
      case MicPermission.denied:
        break;
    }
  }

  /// Kiểm lại lỗi (quay lại app từ cài đặt, "Thử lại"): đã sửa xong → khay tự đóng (R-CHAM-13).
  Future<void> recheckFault() async {
    final fault = _fault;
    if (fault == null) return;
    final fixed = switch (fault) {
      SpeechFault.micDenied || SpeechFault.micBlocked =>
        await _ref.read(speechSystemProvider).micPermission() ==
            MicPermission.granted,
      SpeechFault.sttMissing => await _check() == null,
    };
    if (_ref.mounted && fixed && _fault == fault) dismissSpeechFault();
  }

  /// R-CHAM-11: không nghe được gì → quay lại chờ nói (đồng hồ tầng 2–3 chạy tiếp, trừ khi khay lỗi đang mở).
  void _heardNothing() {
    final repeat = _repeat;
    if (repeat != null) {
      _repeat = repeat.heardNothing();
    } else if (_answer == _Answer.listening || _answer == _Answer.recognizing) {
      _answer = _Answer.waiting;
      if (_ticker?.isActive != true && !_speechFault) _startTicker();
    }
    // Lỗi thoáng qua → báo nhẹ 3 giây (hoặc tới lần giữ mic kế); lỗi cố định đã có khay.
    if (!_speechFault) {
      _notHeard = true;
      _notHeardTimer?.cancel();
      _notHeardTimer = Timer(notHeardDuration, () {
        _notHeard = false;
        _emit();
      });
    }
    _emit();
  }

  void _clearNotHeard() {
    _notHeardTimer?.cancel();
    _notHeard = false;
    _needSentence = false;
  }

  /// Tầng 3 không tình huống, mới nói mỗi từ đích, còn giờ (TimedNoSituationShort, R-CHAM-14): báo nhẹ 3 giây, đồng
  /// hồ chạy tiếp, nói tiếp được.
  void _shortSentence() {
    _clearNotHeard();
    _needSentence = true;
    _notHeardTimer = Timer(notHeardDuration, () {
      _needSentence = false;
      _emit();
    });
  }
}
