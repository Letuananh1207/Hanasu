import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';
import 'package:hanasu/features/anki/logic/deck_tree.dart';

List<AnkiDeck> decks(List<String> names) => [
      for (final (i, n) in names.indexed) AnkiDeck(id: i, name: n),
    ];

void main() {
  test('cây deck: cha trước con, thụt theo cấp, đếm deck con mọi cấp', () {
    final t = deckTree(decks(['N2::Động từ', 'core', 'N2', 'N2::Động từ::Nhóm 1', 'Default']));
    expect(t.map((d) => d.name), ['core', 'Default', 'N2', 'N2::Động từ', 'N2::Động từ::Nhóm 1']);
    final n2 = t.firstWhere((d) => d.name == 'N2');
    expect(n2.childCount, 2);
    expect(t.last.label, 'Nhóm 1');
    expect(t.last.depth, 2);
  });

  test('chọn deck cha → bỏ deck con đã chọn riêng; deck con hiện gồm theo cha, không bỏ riêng được', () {
    var s = toggleDeck({}, 'N2::Động từ');
    s = toggleDeck(s, 'N3');
    s = toggleDeck(s, 'N2');
    expect(s, {'N2', 'N3'});
    expect(includedByParent('N2::Động từ', s), isTrue);
    expect(toggleDeck(s, 'N2::Động từ'), s);
    expect(toggleDeck(s, 'N2'), {'N3'});
    expect(includedByParent('N20', {'N2'}), isFalse);
  });
}
