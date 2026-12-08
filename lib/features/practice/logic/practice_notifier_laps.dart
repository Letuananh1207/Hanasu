part of 'practice_notifier.dart';

/// Ghi thời gian mỗi lượt thẻ — từ lúc hiện đề đến lúc có kết quả — cho ngân sách thời gian (SPEC §6a, R-NGAN-4–6).
extension _PracticeLaps on PracticeNotifier {
  void _lapStarted() => _shownAt = _ref.read(clockProvider).now();

  void _lapDone(Card card, {required bool first, required bool failed}) {
    final shown = _shownAt;
    if (shown == null) return;
    _shownAt = null;
    final lap = LapRecord(
      day: _today,
      cardId: card.ankiNoteId,
      took: _ref.read(clockProvider).now().difference(shown),
      first: first,
      failed: failed,
      review: card.addedOn != _today,
    );
    // Ghi nền: người học không phải chờ đĩa (R-TN-6); lỗi ghi không làm hỏng lần luyện.
    _lapId = _ref
        .read(budgetRepositoryProvider)
        .addLap(lap)
        .then<int?>((id) => id, onError: (Object _) => null);
  }

  /// "Tôi đã nói đúng" thay hẳn kết quả trượt (R-CHAM-9) → lượt này không tính là trượt (R-NGAN-6).
  void _lapClaimed() {
    final id = _lapId;
    if (id == null) return;
    final budget = _ref.read(budgetRepositoryProvider);
    unawaited(
      id
          .then((v) => v == null ? null : budget.markLapPassed(v))
          .catchError((Object _) {}),
    );
  }
}
