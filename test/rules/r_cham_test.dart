import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/grading.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/logic/prompt.dart';

import '../fakes/cards.dart';

Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

void main() {
  test('R-CHAM-1: tầng 1–2 đề là nghĩa tiếng Việt; tầng 3 là tình huống', () {
    expect(promptKindFor(CardTier.tier1), PromptKind.meaning);
    expect(promptFor(card(tier: CardTier.tier2)), 'từ bỏ, bỏ cuộc');
    expect(promptKindFor(CardTier.tier3), PromptKind.situation);
    expect(promptFor(card(tier: CardTier.tier3)), situationA);
    expect(promptKindFor(CardTier.graduated), PromptKind.situation);
  });

  test('R-CHAM-2: tầng 3 mỗi ngày đạt dùng một tình huống khác', () {
    var c = card(tier: CardTier.tier3, intervalStep: 2);
    final used = <String>[];
    for (final d in [4, 11, 25]) {
      used.add(promptFor(c));
      c = applyResult(c, AttemptResult.passed, day(d));
    }
    expect(used, [situationA, situationB, situationC]);
  });

  test('R-CHAM-5: giới hạn thời gian tầng 1 không có · tầng 2: 3 giây · tầng 3: 8 giây', () {
    expect(timeLimitFor(CardTier.tier1), isNull);
    expect(timeLimitFor(CardTier.tier2), s(3));
    expect(timeLimitFor(CardTier.tier3), s(8));
    expect(
      gradeUtterance(matched: true, elapsed: s(3.5), timeLimit: s(3), hintsOpened: 0),
      AttemptResult.failed,
    );
    expect(
      gradeUtterance(matched: true, elapsed: s(30), timeLimit: null, hintsOpened: 0),
      AttemptResult.passed,
    );
  });

  test('R-CHAM-7: trượt khi hết giờ, hoặc đã mở hết 3 gợi ý mà chưa nói được', () {
    expect(
      gradeUtterance(matched: false, elapsed: s(8.1), timeLimit: s(8), hintsOpened: 0),
      AttemptResult.failed,
    );
    expect(
      gradeUtterance(matched: false, elapsed: s(20), timeLimit: null, hintsOpened: 3),
      AttemptResult.failed,
    );
    // Chưa hết giờ, chưa mở hết gợi ý → nói tiếp.
    expect(
      gradeUtterance(matched: false, elapsed: s(20), timeLimit: null, hintsOpened: 2),
      isNull,
    );
    expect(
      gradeUtterance(matched: true, elapsed: s(20), timeLimit: null, hintsOpened: 3),
      AttemptResult.passedWithHint,
    );
  });

  test('R-CHAM-9: "Tôi đã nói đúng" thay kết quả trượt bằng đạt nhờ gợi ý, không bao giờ lên tầng', () {
    final before = card(tier: CardTier.tier3, intervalStep: 2, tier3PassDays: 1);
    final c = applyClaimCorrect(before, day(11));
    expect(c.tier, CardTier.tier3);
    expect(c.intervalStep, 2);
    expect(c.tier3PassDays, 1);
    expect(c.dueDate, day(12));
    expect(applyClaimCorrect(card(), day(0)).tier, CardTier.tier1);
  });
}
