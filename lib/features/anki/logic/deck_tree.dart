import '../data/models/anki_catalog.dart';

/// Phân cấp deck trong Anki.
const deckSeparator = '::';

/// Một dòng trong danh sách chọn deck: deck con thụt theo [depth], chỉ hiện [label].
final class DeckNode {
  const DeckNode({
    required this.name,
    required this.label,
    required this.depth,
    required this.childCount,
  });

  /// Tên đầy đủ `Cha::Con` — giá trị lưu trong cấu hình.
  final String name;
  final String label;
  final int depth;

  /// Số deck con (mọi cấp) — "Gồm 3 deck con", đếm deck, không phải số thẻ.
  final int childCount;
}

/// Danh sách deck dạng cây, theo thứ tự như AnkiDroid (tên từng cấp, không phân biệt hoa thường); cha đứng trước con.
List<DeckNode> deckTree(Iterable<AnkiDeck> decks) {
  final names = decks.map((d) => d.name).toSet().toList()
    ..sort((a, b) {
      final x = a.toLowerCase().split(deckSeparator);
      final y = b.toLowerCase().split(deckSeparator);
      for (var i = 0; i < x.length && i < y.length; i++) {
        final c = x[i].compareTo(y[i]);
        if (c != 0) return c;
      }
      return x.length.compareTo(y.length);
    });
  return [
    for (final n in names)
      DeckNode(
        name: n,
        label: n.split(deckSeparator).last,
        depth: n.split(deckSeparator).length - 1,
        childCount: names.where((o) => isDescendant(o, of: n)).length,
      ),
  ];
}

/// [deck] là deck con (mọi cấp) của [of].
bool isDescendant(String deck, {required String of}) =>
    deck.startsWith('$of$deckSeparator');

/// Deck [deck] được gồm theo một deck cha đã chọn — tích xám, không bỏ chọn riêng được.
bool includedByParent(String deck, Set<String> selected) =>
    selected.any((s) => isDescendant(deck, of: s));

/// Bật/tắt chọn [deck]. Chọn deck cha thì bỏ các deck con đã chọn riêng (đã gồm theo cha). Deck đang gồm theo cha →
/// không đổi.
Set<String> toggleDeck(Set<String> selected, String deck) {
  if (includedByParent(deck, selected)) return selected;
  if (selected.contains(deck)) return {...selected}..remove(deck);
  return {
    for (final s in selected)
      if (!isDescendant(s, of: deck)) s,
    deck,
  };
}
