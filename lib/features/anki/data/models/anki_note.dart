/// Một thẻ Anki đã đọc được (cách đọc từ Anki: đợt 2). Chỉ giữ thứ Hanasu cần.
final class AnkiNote {
  const AnkiNote({
    required this.noteId,
    required this.intervalDays,
    required this.target,
    required this.reading,
    required this.meaningVi,
    required this.situationsVi,
  });

  final int noteId;

  /// Interval hiện tại của thẻ trong Anki (ngày).
  final int intervalDays;
  final String target;
  final String reading;
  final String meaningVi;
  final List<String> situationsVi;
}
