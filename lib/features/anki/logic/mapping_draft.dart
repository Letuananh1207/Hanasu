import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import '../data/models/anki_note.dart';
import 'field_mapper.dart';

/// Cách ghép đang sửa trên khay — ô bắt buộc có thể còn trống (note type "chưa ghép").
final class MappingDraft {
  const MappingDraft({
    this.target,
    this.meaningVi,
    this.reading,
    this.situations = const [],
  });

  factory MappingDraft.of(FieldMapping m) => MappingDraft(
        target: m.target,
        meaningVi: m.meaningVi,
        reading: m.reading,
        situations: m.situations,
      );

  final String? target;
  final String? meaningVi;
  final String? reading;
  final List<String> situations;

  /// Đủ Từ đích và Nghĩa tiếng Việt → thẻ của note type này vào app (R-VAO-5).
  bool get isComplete => target != null && meaningVi != null;

  FieldMapping? toMapping() => isComplete
      ? FieldMapping(
          target: target!,
          meaningVi: meaningVi!,
          reading: reading,
          situations: situations,
        )
      : null;

  MappingDraft withTarget(String? v) => MappingDraft(
      target: v, meaningVi: meaningVi, reading: reading, situations: situations);
  MappingDraft withMeaning(String? v) => MappingDraft(
      target: target, meaningVi: v, reading: reading, situations: situations);
  MappingDraft withReading(String? v) => MappingDraft(
      target: target, meaningVi: meaningVi, reading: v, situations: situations);
  MappingDraft withSituations(List<String> v) => MappingDraft(
      target: target, meaningVi: meaningVi, reading: reading, situations: v);

  @override
  bool operator ==(Object other) =>
      other is MappingDraft &&
      other.target == target &&
      other.meaningVi == meaningVi &&
      other.reading == reading &&
      other.situations.join('\u001f') == situations.join('\u001f');

  @override
  int get hashCode =>
      Object.hash(target, meaningVi, reading, Object.hashAll(situations));

  @override
  String toString() =>
      'MappingDraft(target: $target, meaningVi: $meaningVi, reading: $reading, situations: $situations)';
}

/// Thẻ mẫu theo cách ghép đang sửa (ô trống → chuỗi rỗng).
AnkiNote previewNote(RawAnkiNote raw, AnkiNoteType type, MappingDraft draft) {
  String field(String? name) => name == null ? '' : fieldValue(raw, type, name);
  return AnkiNote(
    noteId: raw.noteId,
    target: targetText(field(draft.target)),
    reading: targetText(field(draft.reading)),
    meaningVi: plainText(field(draft.meaningVi)),
    situationsVi: [for (final n in draft.situations) ...splitLines(field(n))],
  );
}

/// Giá trị mẫu một dòng của trường [name] (khay chọn trường); trống → `''`.
String sampleValue(RawAnkiNote raw, AnkiNoteType type, String name) =>
    plainText(fieldValue(raw, type, name)).replaceAll('\n', ' · ');
