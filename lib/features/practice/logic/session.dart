/// Hàng đợi một phiên luyện (R-PHIEN-1, 2, 5, 6; R-TANG-5). Bất biến; khoá thẻ là `ankiNoteId`.
final class Session {
  const Session._(this._queue, this._fails, this.total);

  /// Phiên mới với các thẻ đến hạn theo thứ tự [cardIds].
  factory Session.start(List<int> cardIds) =>
      Session._(List.unmodifiable(cardIds), const {}, cardIds.length);

  /// Chèn lại sau ngần này thẻ khác (R-PHIEN-1) [TK].
  static const reinsertGap = 5;

  /// Một thẻ được chèn lại tối đa ngần này lần mỗi phiên (R-PHIEN-5) [TK].
  static const maxReinserts = 2;

  final List<int> _queue;

  /// Số lần trượt trong phiên của từng thẻ.
  final Map<int, int> _fails;

  /// Số thẻ lúc bắt đầu phiên.
  final int total;

  /// Phiên kết thúc khi hết thẻ (R-PHIEN-2).
  bool get isDone => _queue.isEmpty;

  int? get current => _queue.isEmpty ? null : _queue.first;

  /// Thẻ hiện tại đang ở lần thử đầu trong phiên — chỉ lần này được chấm (R-TANG-5).
  bool get isFirstAttempt => current != null && !_fails.containsKey(current);

  /// Số thẻ chưa thử lần nào — "số từ hôm nay" giảm dần trong phiên (R-PHIEN-6); thẻ chèn lại không tính.
  int get remainingNew =>
      _queue.toSet().where((id) => !_fails.containsKey(id)).length;

  /// Tiến độ 0–1: phần thẻ đã thử ít nhất một lần.
  double get progress => total == 0 ? 1 : (total - remainingNew) / total;

  /// Thẻ hiện tại rời phiên (đạt, hoặc "Tôi đã nói đúng").
  Session removeCurrent() =>
      Session._(List.unmodifiable(_queue.skip(1)), _fails, total);

  /// Thẻ hiện tại trượt: chèn lại sau 5 thẻ (ít hơn thì cuối phiên); trượt lần 3 → rời phiên (R-PHIEN-1, 5).
  Session failCurrent() {
    final id = current!;
    final fails = {..._fails, id: (_fails[id] ?? 0) + 1};
    final rest = _queue.skip(1).toList();
    if (fails[id]! <= maxReinserts) {
      rest.insert(rest.length < reinsertGap ? rest.length : reinsertGap, id);
    }
    return Session._(List.unmodifiable(rest), Map.unmodifiable(fails), total);
  }

  /// Lần trượt hiện tại là lần cuối được chèn lại chưa — trượt lần thứ 3 thì thẻ rời phiên (FailDoneLast).
  bool get currentLeavesOnFail =>
      current != null && (_fails[current] ?? 0) + 1 > maxReinserts;
}
