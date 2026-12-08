/// Lý do trượt (R-CHAM-7) — quyết định dòng chữ lúc vừa trượt.
enum FailReason { timeUp, hintsUsedUp }

/// Pha của bước sau khi trượt: phát âm mẫu → chờ nhắc lại → nghe → xong (R-TANG-4, R-NHAC).
enum RepeatPhase {
  /// Vừa trượt, hiện lý do (FailTimeout / FailHints), sắp phát âm mẫu.
  failed,

  /// Đang phát âm mẫu (FailModel).
  playingModel,

  /// Chờ người học giữ mic nhắc lại — chờ mãi (R-NHAC-1).
  awaitRepeat,

  /// Đang nghe lần nhắc lại.
  listening,

  /// Nhắc lại chưa khớp lần 1, đang phát mẫu lại (R-NHAC-3).
  mismatchReplaying,

  /// Nhắc xong (khớp, hoặc chưa khớp lần 2 → chấp nhận) → chuyển thẻ.
  done,

  /// Đã bấm "Tôi đã nói đúng" (R-NHAC-4) → chuyển thẻ.
  claimed,
}

/// Máy trạng thái bước nhắc lại. Không chạm thẻ / lịch ôn (R-NHAC-5) — kết quả đã ghi lúc trượt.
/// Không có hẹn giờ nào: chỉ đổi pha khi có sự kiện (R-NHAC-1).
final class RepeatStep {
  const RepeatStep._(this.reason, this.phase, this.mismatches);

  const RepeatStep.start(FailReason reason)
    : this._(reason, RepeatPhase.failed, 0);

  /// Số lần nhắc lại chưa khớp tối đa trước khi chấp nhận (R-NHAC-3).
  static const maxMismatches = 2;

  final FailReason reason;
  final RepeatPhase phase;
  final int mismatches;

  RepeatStep _to(RepeatPhase p, [int? m]) =>
      RepeatStep._(reason, p, m ?? mismatches);

  bool get isFinished =>
      phase == RepeatPhase.done || phase == RepeatPhase.claimed;

  /// "Tôi đã nói đúng" bấm được ở pha này (design: không khi đang nghe / đã xong).
  bool get canClaim => switch (phase) {
    RepeatPhase.failed ||
    RepeatPhase.playingModel ||
    RepeatPhase.awaitRepeat ||
    RepeatPhase.mismatchReplaying => true,
    _ => false,
  };

  /// Bắt đầu phát âm mẫu.
  RepeatStep modelStarted() =>
      phase == RepeatPhase.failed ? _to(RepeatPhase.playingModel) : this;

  /// Bấm loa lúc chờ nhắc lại → phát lại âm mẫu.
  RepeatStep replayStarted() =>
      phase == RepeatPhase.awaitRepeat ? _to(RepeatPhase.playingModel) : this;

  /// Âm mẫu phát xong → chờ nhắc lại.
  RepeatStep modelFinished() =>
      phase == RepeatPhase.playingModel ||
          phase == RepeatPhase.mismatchReplaying
      ? _to(RepeatPhase.awaitRepeat)
      : this;

  /// Giữ mic.
  RepeatStep holdStarted() =>
      phase == RepeatPhase.awaitRepeat ? _to(RepeatPhase.listening) : this;

  /// Thả mic mà không nghe được gì → chờ nhắc lại tiếp, không tính lần không khớp (R-CHAM-11).
  RepeatStep heardNothing() =>
      phase == RepeatPhase.listening ? _to(RepeatPhase.awaitRepeat) : this;

  /// Thả mic, có kết quả so khớp (R-NHAC-2).
  RepeatStep heard({required bool matched}) {
    if (phase != RepeatPhase.listening) return this;
    if (matched) return _to(RepeatPhase.done);
    final m = mismatches + 1;
    return m >= maxMismatches
        ? _to(RepeatPhase.done, m)
        : _to(RepeatPhase.mismatchReplaying, m);
  }

  /// Bấm "Tôi đã nói đúng" (R-NHAC-4).
  RepeatStep claim() => canClaim ? _to(RepeatPhase.claimed) : this;
}
