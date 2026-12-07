import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../../../../fakes/cards.dart';

void main() {
  test('Card đi về json giữ nguyên', () {
    final c = card(tier: CardTier.tier3, tier3PassDays: 2, intervalStep: 3, due: day(11));
    final back = Card.fromJson(c.toJson());
    expect(back, c);
    expect(back.situationsVi, c.situationsVi);
    expect(back.addedOn, c.addedOn);
  });
}
