import '../../cards/data/models/card.dart';
import '../data/kanji_radicals.dart';

/// Giá trị gợi ý khi không có (từ không có kanji, thẻ không có cách đọc).
const hintNoKanji = '—';

/// Nội dung 3 mức gợi ý của một thẻ (R-CHAM-6). Màn Luyện hiện đủ 3 hàng, mức chưa mở là vạch xám.
final class HintContent {
  const HintContent({
    required this.firstSound,
    required this.radical,
    required this.moraCount,
  });

  /// Mức 1: mora đầu của cách đọc + "…", vd. `あ…`, `きょ…`.
  final String firstSound;

  /// Mức 2: bộ thủ của chữ kanji đầu tiên trong từ đích, vd. `言`; không có kanji → [hintNoKanji].
  final String radical;

  /// Mức 3: số mora của cách đọc.
  final int moraCount;
}

HintContent hintsFor(Card card, KanjiRadicals radicals) {
  final kanji = firstKanji(card.target);
  final mora = firstMora(card.reading);
  return HintContent(
    firstSound: mora.isEmpty ? hintNoKanji : '$mora…',
    radical: kanji == null
        ? hintNoKanji
        : radicals.radicalOf(kanji) ?? hintNoKanji,
    moraCount: moraCount(card.reading),
  );
}

/// Kana nhỏ ghép với kana trước thành một mora (`きょ`, `ファ`). `っ`/`ッ` không thuộc nhóm này — tự là một mora.
const _smallKana = 'ゃゅょぁぃぅぇぉゎャュョァィゥェォヮ';

bool _isSmall(String ch) => _smallKana.contains(ch);

/// Mora đầu của [reading]: ký tự đầu kèm các kana nhỏ ngay sau.
String firstMora(String reading) {
  final chars = reading.trim().runes.map(String.fromCharCode).toList();
  if (chars.isEmpty) return '';
  final b = StringBuffer(chars.first);
  for (final ch in chars.skip(1)) {
    if (!_isSmall(ch)) break;
    b.write(ch);
  }
  return b.toString();
}

/// Số mora của [reading]: mỗi kana một mora, trừ kana nhỏ ghép; `っ`, `ん`, `ー` tính một. Bỏ khoảng trắng và dấu.
int moraCount(String reading) => reading.runes
    .map(String.fromCharCode)
    .where((ch) => _isKana(ch) && !_isSmall(ch))
    .length;

bool _isKana(String ch) {
  final c = ch.runes.first;
  return (c >= 0x3041 && c <= 0x3096) || // hiragana
      (c >= 0x30A1 && c <= 0x30FA) || // katakana
      c == 0x30FC; // ー
}

/// Chữ kanji đầu tiên trong [target] (CJK Unified Ideographs, gồm khối mở rộng A và các mặt phẳng phụ); `々` không
/// tính.
String? firstKanji(String target) {
  for (final c in target.runes) {
    if ((c >= 0x4E00 && c <= 0x9FFF) ||
        (c >= 0x3400 && c <= 0x4DBF) ||
        (c >= 0x20000 && c <= 0x323AF) ||
        (c >= 0xF900 && c <= 0xFAFF)) {
      return String.fromCharCode(c);
    }
  }
  return null;
}
