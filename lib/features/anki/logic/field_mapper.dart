import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import '../data/models/anki_note.dart';
import 'mapping_draft.dart';

/// Nội dung thẻ từ note thô theo cách ghép của người dùng (R-VAO-5). Thiếu từ đích hoặc nghĩa → `null` (bỏ qua note).
AnkiNote? mapNote(RawAnkiNote raw, AnkiNoteType type, FieldMapping mapping) {
  String field(String? name) => name == null ? '' : fieldValue(raw, type, name);

  final targetField = field(mapping.target);
  final target = targetText(targetField);
  // Nghĩa nhiều dòng → chỉ dòng đầu làm đề (SPEC §2a).
  final meaning = plainText(field(mapping.meaningVi)).split('\n').first;
  if (target.isEmpty || meaning.isEmpty) return null;
  final reading = targetText(field(mapping.reading));
  return AnkiNote(
    noteId: raw.noteId,
    target: target,
    // Trường Cách đọc trống → cách đọc ghép từ furigana của trường Từ (nếu có); vẫn trống → app tự lấy (R-VAO-7).
    reading: reading.isNotEmpty ? reading : furiganaReading(targetField),
    meaningVi: meaning,
    situationsVi: [
      for (final name in mapping.situations) ...splitLines(field(name)),
    ],
  );
}

/// Nội dung thô (còn HTML) của trường [name]; trường không còn trong note type → `''`.
String fieldValue(RawAnkiNote raw, AnkiNoteType type, String name) {
  final i = type.fieldNames.indexOf(name);
  return i < 0 || i >= raw.fields.length ? '' : raw.fields[i];
}

/// Chữ thuần từ nội dung trường Anki: `<br>`, `<div>`, `<p>` thành xuống dòng; bỏ thẻ HTML, `[sound:…]`; giải mã
/// thực thể thường gặp; gọn khoảng trắng mỗi dòng.
String plainText(String html) {
  final text = html
      .replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), '\n')
      .replaceAll(
        RegExp(r'<\s*/?\s*(div|p|li)\b[^>]*>', caseSensitive: false),
        '\n',
      )
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll(RegExp(r'\[sound:[^\]]*\]'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  return text
      .split('\n')
      .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((l) => l.isNotEmpty)
      .join('\n');
}

/// Từ đích / cách đọc: chữ thuần, bỏ furigana kiểu Anki (`諦[あきら]める` → `諦める`) và khoảng trắng.
String targetText(String html) => plainText(
  html,
).replaceAll(RegExp(r'\[[^\]]*\]'), '').replaceAll(RegExp(r'\s+'), '');

/// Cách đọc từ furigana kiểu Anki: `諦[あきら]める` → `あきらめる`, `日本[にほん] 語[ご]` → `にほんご`. Không có
/// furigana → `''`.
String furiganaReading(String html) {
  final text = plainText(html);
  if (!text.contains('[')) return '';
  return text
      .replaceAllMapped(RegExp(r'[㐀-鿿豈-﫿々〆ヶ]+\[([^\]]*)\]'), (m) => m[1]!)
      .replaceAll(RegExp(r'\s+'), '');
}

/// Mỗi dòng (sau khi bỏ HTML) là một tình huống.
List<String> splitLines(String html) {
  final text = plainText(html);
  return text.isEmpty ? const [] : text.split('\n');
}

/// Cách ghép đoán sẵn theo tên trường — người dùng sửa lại được. Mỗi trường dùng tối đa một lần.
/// Không đoán được từ đích / nghĩa → lấy trường còn trống đầu tiên; hết trường → để trống ("chưa ghép").
MappingDraft guessMapping(AnkiNoteType type) {
  final used = <String>{};

  String? pick(List<String> keys) {
    for (final key in keys) {
      for (final name in type.fieldNames) {
        if (!used.contains(name) && name.toLowerCase().contains(key)) {
          used.add(name);
          return name;
        }
      }
    }
    return null;
  }

  final situations = [
    for (final name in type.fieldNames)
      if (_situationKeys.any((k) => name.toLowerCase().contains(k))) name,
  ];
  used.addAll(situations);
  final reading = pick(_readingKeys);
  final target = pick(_targetKeys);
  final meaning = pick(_meaningKeys);

  String? fallback(String? guessed) {
    if (guessed != null) return guessed;
    final name = type.fieldNames.where((n) => !used.contains(n)).firstOrNull;
    if (name != null) used.add(name);
    return name;
  }

  final t = fallback(target);
  return MappingDraft(
    target: t,
    meaningVi: fallback(meaning),
    reading: reading,
    situations: situations,
  );
}

const _situationKeys = [
  'situation',
  'tình huống',
  'tinh huong',
  'scenario',
  '場面',
];
const _readingKeys = [
  'reading',
  'kana',
  'furigana',
  'cách đọc',
  'cach doc',
  '読み',
];
const _targetKeys = [
  'expression',
  'vocab',
  'word',
  'term',
  'từ',
  'tu vung',
  '単語',
  '表現',
  'kanji',
  'front',
];
const _meaningKeys = [
  'nghĩa',
  'nghia',
  'vietnamese',
  'tiếng việt',
  'meaning',
  'definition',
  '意味',
  'back',
];
