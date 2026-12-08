import 'morph_tokenizer.dart';
import 'speech.dart';

/// So từ đích trong câu nghe được (R-CHAM-3, R-CHAM-4, R-NHAC-2).
///
/// 1. Tách câu và từ đích thành từ. Khớp khi có dãy từ liền nhau trong câu mà các từ trước giống từ đích (mặt chữ
///    hoặc cách đọc) và từ cuối có **dạng gốc** giống từ cuối của từ đích (mặt chữ hoặc cách đọc).
/// 2. Không khớp (hoặc không tách được) → dự phòng: câu chứa từ đích / cách đọc, hoặc phần gốc của chúng (bỏ đuôi chia).
///    So hiragana = katakana.
final class MorphTargetMatcher implements TargetMatcher {
  MorphTargetMatcher(this._tokenizer);

  final MorphTokenizer? _tokenizer;

  /// Từ đích đã tách — mỗi thẻ chỉ tách một lần.
  final _targets = <String, List<MorphToken>>{};

  @override
  Future<MatchSpan?> find(
    String transcript, {
    required String target,
    required String reading,
  }) async {
    if (transcript.trim().isEmpty) return null;
    final tokenizer = _tokenizer;
    if (tokenizer != null) {
      try {
        final targetTokens = _targets[target] ??= await tokenizer.tokenize(
          target,
        );
        final span = matchTokens(
          await tokenizer.tokenize(transcript),
          targetTokens,
        );
        if (span != null) return span;
      } on Object {
        // Kênh native lỗi → dự phòng bên dưới.
      }
    }
    return matchSurface(transcript, target: target, reading: reading);
  }

  @override
  Future<bool> hasOtherContentWord(String transcript, MatchSpan span) async {
    final tokenizer = _tokenizer;
    if (tokenizer != null) {
      try {
        final tokens = await tokenizer.tokenize(transcript);
        if (tokens.every((t) => t.pos.isEmpty)) {
          return hasOtherTextOutside(transcript, span);
        }
        return tokens.any(
          (t) =>
              (t.end <= span.start || t.start >= span.end) &&
              isContentPos(t.pos),
        );
      } on Object {
        // Kênh native lỗi → dự phòng.
      }
    }
    return hasOtherTextOutside(transcript, span);
  }
}

/// Bước 1: so theo từ đã tách.
MatchSpan? matchTokens(List<MorphToken> sentence, List<MorphToken> target) {
  if (target.isEmpty) return null;
  final n = target.length;
  for (var i = 0; i + n <= sentence.length; i++) {
    var ok = true;
    for (var j = 0; j < n && ok; j++) {
      final s = sentence[i + j];
      final t = target[j];
      ok = j < n - 1 ? _sameWord(s, t) : _sameBase(s, t);
    }
    if (ok) return (start: sentence[i].start, end: sentence[i + n - 1].end);
  }
  return null;
}

/// Từ giữa: cùng mặt chữ hoặc cùng cách đọc.
bool _sameWord(MorphToken s, MorphToken t) =>
    s.surface == t.surface ||
    (_known(s.reading) && _readingOf(s) == _readingOf(t));

/// Từ cuối: dạng gốc của từ trong câu bằng dạng gốc của từ đích, theo mặt chữ hoặc cách đọc
/// (câu toàn kana: `あきらめ` → gốc `あきらめる` = cách đọc `アキラメル` của `諦める`).
bool _sameBase(MorphToken s, MorphToken t) {
  final base = _baseOf(s);
  final targetBase = _baseOf(t);
  if (base == targetBase) return true;
  // Cách đọc của dạng gốc từ đích: từ đích viết ở dạng từ điển nên mặt chữ = dạng gốc, đọc = cách đọc của nó.
  final targetBaseReading = t.surface == targetBase ? _readingOf(t) : null;
  return targetBaseReading != null && toKatakana(base) == targetBaseReading;
}

bool _known(String v) => v.isNotEmpty && v != '*';

String _baseOf(MorphToken t) => _known(t.baseForm) ? t.baseForm : t.surface;

String _readingOf(MorphToken t) =>
    toKatakana(_known(t.reading) ? t.reading : t.surface);

/// Bước 2 (dự phòng): tìm từ đích / cách đọc hoặc phần gốc của chúng trong câu, so hiragana = katakana.
MatchSpan? matchSurface(
  String transcript, {
  required String target,
  required String reading,
}) {
  final text = toKatakana(transcript);
  for (final candidate in _candidates(target, reading)) {
    final i = text.indexOf(candidate);
    if (i >= 0) return (start: i, end: i + candidate.length);
  }
  return null;
}

/// Các chuỗi để dò, dài trước: nguyên dạng rồi phần gốc (bỏ `する`, bỏ đuôi う-hàng / る / い).
/// Gốc toàn kana dưới 2 ký tự không dùng (`か` của `かく` khớp bừa).
List<String> _candidates(String target, String reading) {
  final out = <String>{};
  for (final word in [target.trim(), reading.trim()]) {
    if (word.isEmpty) continue;
    final w = toKatakana(word);
    out.add(w);
    final stem = _stem(w);
    if (stem != null && (stem.length >= 2 || _hasKanji(stem))) out.add(stem);
  }
  return out.toList()..sort((a, b) => b.length - a.length);
}

/// Đuôi chia của động từ (う-hàng, る) và tính từ い, viết bằng katakana.
const _inflectingEndings = 'ウクグスツヌブムルイ';

String? _stem(String w) {
  if (w.endsWith('スル') && w.length > 2) return w.substring(0, w.length - 2);
  if (w.length > 1 && _inflectingEndings.contains(w[w.length - 1])) {
    return w.substring(0, w.length - 1);
  }
  return null;
}

bool _hasKanji(String s) => s.runes.any((c) => c >= 0x4E00 && c <= 0x9FFF);

/// Hiragana → katakana (giữ nguyên độ dài chuỗi, ký tự khác giữ nguyên).
String toKatakana(String s) => String.fromCharCodes(
  s.codeUnits.map((c) => c >= 0x3041 && c <= 0x3096 ? c + 0x60 : c),
);

/// Katakana → hiragana (giữ nguyên độ dài chuỗi, ký tự khác giữ nguyên).
String toHiragana(String s) => String.fromCharCodes(
  s.codeUnits.map((c) => c >= 0x30A1 && c <= 0x30F6 ? c - 0x60 : c),
);

/// Toàn kana (hiragana, katakana, dấu kéo dài) — từ không cần tra cách đọc.
bool isAllKana(String s) =>
    s.isNotEmpty &&
    s.runes.every(
      (c) => (c >= 0x3041 && c <= 0x309F) || (c >= 0x30A0 && c <= 0x30FF),
    );

/// Từ loại IPADIC tính là **từ nội dung** (R-CHAM-14): danh từ, động từ, tính từ, phó từ, liên thể từ — trừ loại
/// phụ thuộc (`非自立`), hậu tố (`接尾`), đại từ số (`数` vẫn tính).
bool isContentPos(String pos) {
  final parts = pos.split(',');
  const content = {'名詞', '動詞', '形容詞', '副詞', '連体詞'};
  if (!content.contains(parts.first)) return false;
  final sub = parts.length > 1 ? parts[1] : '';
  return sub != '非自立' && sub != '接尾';
}

/// Dự phòng khi không tách được từ: ngoài đoạn từ đích còn ít nhất 2 ký tự chữ (không tính dấu câu, khoảng trắng).
bool hasOtherTextOutside(String transcript, MatchSpan span) {
  final rest =
      transcript.substring(0, span.start) + transcript.substring(span.end);
  return rest.replaceAll(RegExp(r'[\s、。！？!?,.・ー〜…「」]'), '').length >= 2;
}
