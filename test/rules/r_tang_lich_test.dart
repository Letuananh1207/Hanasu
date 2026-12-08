import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/grading.dart';

import '../fakes/cards.dart';

const pass = AttemptResult.passed;
const hint = AttemptResult.passedWithHint;
const fail = AttemptResult.failed;

void main() {
  group('Chuyển tầng (R-TANG)', () {
    test('R-TANG-1: đạt không gợi ý → lên một tầng', () {
      expect(applyResult(card(), pass, day(0)).tier, CardTier.tier2);
      expect(
        applyResult(card(tier: CardTier.tier2), pass, day(0)).tier,
        CardTier.tier3,
      );
    });

    test('R-TANG-2: tầng 3 đạt không gợi ý → tier3PassDays + 1', () {
      final c = applyResult(
        card(tier: CardTier.tier3, tier3PassDays: 1),
        pass,
        day(11),
      );
      expect(c.tier, CardTier.tier3);
      expect(c.tier3PassDays, 2);
    });

    test('R-TANG-8: thẻ thiếu tình huống vẫn lên tầng 3 như thẻ khác', () {
      for (final s in const [
        <String>[],
        [situationA],
        [situationA, situationB],
      ]) {
        final c = applyResult(
          card(tier: CardTier.tier2, intervalStep: 1, situations: s),
          pass,
          day(1),
        );
        expect(c.tier, CardTier.tier3);
        expect(c.intervalStep, 2);
        expect(c.dueDate, day(4));
      }
    });

    test('R-TANG-3: đạt nhờ gợi ý → giữ tầng, gặp lại hôm sau', () {
      final c = applyResult(
        card(tier: CardTier.tier2, intervalStep: 1),
        hint,
        day(5),
      );
      expect(c.tier, CardTier.tier2);
      expect(c.dueDate, day(6));
    });

    test(
      'R-TANG-4: trượt → lùi một tầng; tầng 3 về tầng 2 và tier3PassDays = 0; tầng 1 giữ nguyên',
      () {
        final t3 = applyResult(
          card(tier: CardTier.tier3, tier3PassDays: 2),
          fail,
          day(11),
        );
        expect(t3.tier, CardTier.tier2);
        expect(t3.tier3PassDays, 0);
        expect(
          applyResult(card(tier: CardTier.tier2), fail, day(1)).tier,
          CardTier.tier1,
        );
        expect(applyResult(card(), fail, day(0)).tier, CardTier.tier1);
      },
    );

    test('R-TANG-6: đạt tầng 3 ở 3 ngày khác nhau → tốt nghiệp', () {
      var c = card(tier: CardTier.tier3, intervalStep: 2, due: day(4));
      c = applyResult(c, pass, day(4));
      c = applyResult(c, pass, day(11));
      expect(c.tier, CardTier.tier3);
      c = applyResult(c, pass, day(25));
      expect(c.tier, CardTier.graduated);
    });

    test(
      'R-TANG-7: sau tốt nghiệp kiểm tra lại 30 → 60 → 120 ngày; đạt nhờ gợi ý vẫn tính đạt; trượt → tầng 2',
      () {
        var c = applyResult(
          card(tier: CardTier.tier3, tier3PassDays: 2, intervalStep: 4),
          pass,
          day(25),
        );
        expect(c.tier, CardTier.graduated);
        expect(c.dueDate, day(55));
        c = applyResult(c, pass, day(55));
        expect((c.tier, c.dueDate), (CardTier.graduated, day(115)));
        c = applyResult(c, hint, day(115));
        expect((c.tier, c.dueDate), (CardTier.graduated, day(235)));
        final failed = applyResult(c, fail, day(235));
        expect(failed.tier, CardTier.tier2);
        expect(failed.intervalStep, 0);
        expect(failed.dueDate, day(236));
      },
    );
  });

  group('Lịch ôn (R-LICH)', () {
    test('R-LICH-1: đạt không gợi ý → khoảng 1 → 3 → 7 → 14 ngày', () {
      var c = card();
      c = applyResult(c, pass, day(0));
      expect(c.dueDate, day(1));
      c = applyResult(c, pass, day(1));
      expect(c.dueDate, day(4));
      c = applyResult(c, pass, day(4));
      expect(c.dueDate, day(11));
      c = applyResult(c, pass, day(11));
      expect(c.dueDate, day(25));
    });

    test('R-LICH-2: trượt → gặp lại sau 1 ngày, intervalStep = 0', () {
      final c = applyResult(
        card(tier: CardTier.tier2, intervalStep: 2),
        fail,
        day(7),
      );
      expect(c.dueDate, day(8));
      expect(c.intervalStep, 0);
      expect(applyResult(c, pass, day(8)).dueDate, day(9));
    });

    test(
      'R-LICH-3: đường suôn sẻ tầng 1 → tốt nghiệp sau 5 lần gặp, ngày 25',
      () {
        var c = card();
        final meetings = <int>[];
        for (
          var d = 0;
          c.tier != CardTier.graduated;
          d = c.dueDate.difference(day(0)).inDays
        ) {
          meetings.add(d);
          c = applyResult(c, pass, day(d));
        }
        expect(meetings, [0, 1, 4, 11, 25]);
      },
    );

    test(
      'R-LICH-4: đạt nhờ gợi ý → sau 1 ngày, giữ intervalStep và tier3PassDays',
      () {
        final c = applyResult(
          card(tier: CardTier.tier3, intervalStep: 2, tier3PassDays: 1),
          hint,
          day(11),
        );
        expect(c.dueDate, day(12));
        expect(c.intervalStep, 2);
        expect(c.tier3PassDays, 1);
      },
    );

    test('R-LICH-5: ngày mới bắt đầu lúc 4:00 sáng', () {
      expect(studyDay(DateTime(2026, 12, 8, 0, 30)), DateTime(2026, 12, 7));
      expect(studyDay(DateTime(2026, 12, 8, 3, 59)), DateTime(2026, 12, 7));
      expect(studyDay(DateTime(2026, 12, 8, 4)), DateTime(2026, 12, 8));
      expect(studyDay(DateTime(2026, 12, 8, 23, 59)), DateTime(2026, 12, 8));
    });
  });
}
