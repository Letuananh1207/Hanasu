import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';

void main() {
  test('câu tìm kiếm: nhiều deck nối OR, thoát ký tự đặc biệt', () {
    expect(
      ankiSearchQuery(deckNames: ['N2::Động từ', 'A_"*b'], minIntervalDays: 21),
      r'(deck:"N2::Động từ" OR deck:"A\_\"\*b") prop:ivl>=21',
    );
    expect(ankiSearchQuery(deckNames: ['N2']), '(deck:"N2")');
  });
}
