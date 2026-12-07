/// Một deck trong Anki.
final class AnkiDeck {
  const AnkiDeck({required this.id, required this.name});

  final int id;

  /// Tên đầy đủ, deck con dạng `Cha::Con`.
  final String name;
}

/// Một note type trong Anki và tên các trường, theo thứ tự.
final class AnkiNoteType {
  const AnkiNoteType({
    required this.id,
    required this.name,
    required this.fieldNames,
  });

  final int id;
  final String name;
  final List<String> fieldNames;
}

/// Note Anki chưa ghép: giá trị các trường theo thứ tự của note type (còn HTML).
final class RawAnkiNote {
  const RawAnkiNote({
    required this.noteId,
    required this.noteTypeId,
    required this.fields,
  });

  final int noteId;
  final int noteTypeId;
  final List<String> fields;
}
