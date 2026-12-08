/// Nội dung một note Anki sau khi ghép trường (R-VAO-5). Chỉ giữ thứ Hanasu cần.
final class AnkiNote {
  const AnkiNote({
    required this.noteId,
    required this.target,
    required this.reading,
    required this.meaningVi,
    required this.situationsVi,
  });

  factory AnkiNote.fromJson(Map<String, Object?> j) => AnkiNote(
    noteId: j['noteId']! as int,
    target: j['target']! as String,
    reading: j['reading']! as String,
    meaningVi: j['meaningVi']! as String,
    situationsVi: (j['situationsVi']! as List).cast<String>(),
  );

  final int noteId;
  final String target;

  /// Rỗng = Anki không có cách đọc → app tự lấy khi thẻ vào app (R-VAO-7).
  final String reading;
  final String meaningVi;
  final List<String> situationsVi;

  Map<String, Object?> toJson() => {
    'noteId': noteId,
    'target': target,
    'reading': reading,
    'meaningVi': meaningVi,
    'situationsVi': situationsVi,
  };
}
