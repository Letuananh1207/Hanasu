/// Nội dung một note Anki sau khi ghép trường (R-VAO-5). Chỉ giữ thứ Hanasu cần.
final class AnkiNote {
  const AnkiNote({
    required this.noteId,
    required this.target,
    required this.reading,
    required this.meaningVi,
    required this.situationsVi,
  });

  final int noteId;
  final String target;
  final String reading;
  final String meaningVi;
  final List<String> situationsVi;
}
