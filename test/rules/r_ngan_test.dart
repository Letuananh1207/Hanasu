import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/anki/logic/daily_budget.dart';
import 'package:hanasu/features/anki/logic/daily_plan.dart';
import 'package:hanasu/features/budget/data/budget_repository.dart';
import 'package:hanasu/features/budget/data/models/budget.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../fakes/cards.dart';
import '../helpers/practice_harness.dart';

void main() {
  test('R-NGAN-1: mặc định 20 phút; đổi có hiệu lực từ ngày học hôm sau', () {
    const start = DailyMinutes();
    expect(start.valueOn(day(5)), 20);
    expect(dailyMinuteChoices, [10, 15, 20, 30, 45, 60]);
    final changed = start.choose(45, today: day(5));
    expect(changed.valueOn(day(5)), 20);
    expect(changed.valueOn(day(6)), 45);
    // Đổi tiếp ngày 6 → 10: ngày 6 vẫn 45, ngày 7 thành 10.
    final again = changed.choose(10, today: day(6));
    expect(again.valueOn(day(6)), 45);
    expect(again.valueOn(day(7)), 10);
    expect(() => start.choose(25, today: day(5)), throwsArgumentError);
  });

  test(
    'R-NGAN-2: newToday = ⌊(budget − đến hạn × secPerCard) / (secPerCard × cardsPerWord)⌋, có trần',
    () {
      expect(newWordsToday(dailyMinutes: 20, dueCount: 30), 10);
      expect(newWordsToday(dailyMinutes: 20, dueCount: 0), 15);
      expect(newWordsToday(dailyMinutes: 20, dueCount: 100), 0);
      // Bảng tham khảo SPEC §6a (ổn định, 0 thẻ đến hạn).
      expect(
        [
          for (final m in dailyMinuteChoices)
            newWordsToday(dailyMinutes: m, dueCount: 0),
        ],
        [7, 11, 15, 23, 34, 46],
      );
      expect(
        newWordsToday(
          dailyMinutes: 20,
          dueCount: 0,
          secPerCard: 10,
          cardsPerWord: 5,
        ),
        24,
      );
    },
  );

  test('R-NGAN-3: thẻ đến hạn vượt ngân sách → 0 từ mới, không âm', () {
    expect(newWordsToday(dailyMinutes: 20, dueCount: 150), 0);
    expect(newWordsToday(dailyMinutes: 10, dueCount: 50), 0);
  });

  test(
    'R-NGAN-4: secPerCard = trung vị khi có ≥ 7 ngày dữ liệu, bỏ lượt > 60 giây',
    () {
      List<Lap> laps(int days) => [
        for (var d = 0; d < days; d++) Lap(day(d), const Duration(seconds: 10)),
      ];
      expect(calibrateSecPerCard(laps(6)), isNull);
      final seven = [
        ...laps(7).take(3),
        Lap(day(3), const Duration(seconds: 8)),
        Lap(day(4), const Duration(seconds: 11)),
        Lap(day(5), const Duration(seconds: 14)),
        Lap(day(6), const Duration(seconds: 90)),
      ];
      // 10, 10, 10, 8, 11, 14 (bỏ 90) → trung vị 10.
      expect(calibrateSecPerCard(seven), 10);
      final even = [
        for (var d = 0; d < 7; d++) Lap(day(d), const Duration(seconds: 60)),
        Lap(day(0), const Duration(seconds: 8)),
        Lap(day(1), const Duration(seconds: 61)),
      ];
      expect(calibrateSecPerCard(even), 60);
    },
  );

  test('R-NGAN-4: ví dụ sổ — 8, 10, 11, 14, 90 giây trong 7 ngày → 10,5', () {
    final laps = [
      Lap(day(0), const Duration(seconds: 8)),
      Lap(day(1), const Duration(seconds: 10)),
      Lap(day(2), const Duration(seconds: 11)),
      Lap(day(3), const Duration(seconds: 14)),
      Lap(day(4), const Duration(seconds: 90)),
      Lap(day(5), const Duration(seconds: 90)),
      Lap(day(6), const Duration(seconds: 90)),
    ];
    expect(calibrateSecPerCard(laps), 10.5);
  });

  test(
    'R-NGAN-5: cardsPerWord = trung bình số lượt của từ đã vào app ≥ 30 ngày, khi app có dữ liệu ≥ 30 ngày',
    () {
      final words = [
        WordLaps(addedOn: day(0), laps: 5),
        WordLaps(addedOn: day(0), laps: 7),
        WordLaps(addedOn: day(1), laps: 9),
        WordLaps(addedOn: day(20), laps: 2), // vào app chưa đủ 30 ngày → bỏ
      ];
      expect(
        calibrateCardsPerWord(words, firstDataDay: day(0), today: day(29)),
        isNull,
      );
      expect(
        calibrateCardsPerWord(words, firstDataDay: day(0), today: day(31)),
        7,
      );
    },
  );

  test(
    'R-NGAN-4, R-NGAN-5: tính lại mỗi 7 ngày; chưa đủ dữ liệu thì giữ mặc định',
    () {
      const fresh = Calibration();
      expect(fresh.secPerCard, 12);
      expect(fresh.cardsPerWord, 6.5);
      final laps = [
        for (var d = 0; d < 7; d++) Lap(day(d), const Duration(seconds: 9)),
      ];
      final c1 = fresh.recalibrate(
        today: day(7),
        laps: laps,
        words: const [],
        firstDataDay: day(0),
      );
      expect(c1.secPerCard, 9);
      expect(c1.cardsPerWord, 6.5);
      expect(c1.on, day(7));
      final more = [
        ...laps,
        for (var d = 7; d < 12; d++) Lap(day(d), const Duration(seconds: 15)),
      ];
      // Chưa đủ 7 ngày từ lần trước → giữ nguyên.
      expect(
        c1
            .recalibrate(
              today: day(12),
              laps: more,
              words: const [],
              firstDataDay: day(0),
            )
            .secPerCard,
        9,
      );
      expect(
        c1
            .recalibrate(
              today: day(14),
              laps: more,
              words: const [],
              firstDataDay: day(0),
            )
            .secPerCard,
        9,
      );
      final c2 = c1.recalibrate(
        today: day(14),
        laps: [
          ...more,
          for (var d = 12; d < 14; d++)
            Lap(day(d), const Duration(seconds: 15)),
        ],
        words: const [],
        firstDataDay: day(0),
      );
      // 7 lượt 9 giây + 7 lượt 15 giây → trung vị 12.
      expect(c2.secPerCard, 12);
      // Chưa có ngày nào đủ dữ liệu → không đánh dấu đã tính, ngày mai thử lại.
      expect(
        fresh
            .recalibrate(
              today: day(3),
              laps: const [],
              words: const [],
              firstDataDay: day(0),
            )
            .on,
        isNull,
      );
    },
  );

  test('R-NGAN-6: trượt lần đầu > 30 % → giảm nửa, giữ tới khi ≤ 20 %', () {
    expect(qualityGate(wasOn: false, failRate: 0.35), isTrue);
    expect(qualityGate(wasOn: true, failRate: 0.25), isTrue);
    expect(qualityGate(wasOn: true, failRate: 0.18), isFalse);
    expect(qualityGate(wasOn: false, failRate: 0.25), isFalse);
    expect(qualityGate(wasOn: false, failRate: 0.30), isFalse);
    expect(qualityGate(wasOn: true, failRate: null), isTrue);
    expect(qualityGate(wasOn: false, failRate: null), isFalse);
    expect(newWordsToday(dailyMinutes: 20, dueCount: 30, halved: true), 5);
    expect(newWordsToday(dailyMinutes: 20, dueCount: 0, halved: true), 7);
    expect(firstTryFailRate(failed: 7, total: 20), 0.35);
    expect(firstTryFailRate(failed: 0, total: 0), isNull);
  });

  group('Kế hoạch mỗi ngày (planNewWords)', () {
    Card due(int id, {int addedDay = 0}) =>
        card(id: id, due: day(10), addedOn: day(addedDay));

    test(
      'R-NGAN-2: tính một lần đầu ngày, trong ngày không đổi dù thẻ đến hạn đổi',
      () async {
        final budget = InMemoryBudgetRepository();
        final cards = InMemoryCardRepository([
          for (var i = 1; i <= 30; i++) due(i),
        ]);
        expect(
          await planNewWords(budget: budget, cards: cards, today: day(10)),
          10,
        );
        await cards.save(due(31));
        expect(
          await planNewWords(budget: budget, cards: cards, today: day(10)),
          10,
        );
      },
    );

    test('R-NGAN-2: từ mới đã vào hôm nay không tính là thẻ đến hạn', () async {
      final cards = InMemoryCardRepository([
        for (var i = 1; i <= 30; i++) due(i, addedDay: 10),
      ]);
      expect(
        await planNewWords(
          budget: InMemoryBudgetRepository(),
          cards: cards,
          today: day(10),
        ),
        15,
      );
    });

    test(
      'R-NGAN-1: đổi số phút hôm nay → hôm nay vẫn số cũ, hôm sau số mới',
      () async {
        final budget = InMemoryBudgetRepository();
        await budget.saveMinutes(
          const DailyMinutes().choose(60, today: day(10)),
        );
        final cards = InMemoryCardRepository();
        expect(
          await planNewWords(budget: budget, cards: cards, today: day(10)),
          15,
        );
        expect(
          await planNewWords(budget: budget, cards: cards, today: day(11)),
          46,
        );
      },
    );

    test(
      'R-NGAN-3: 150 thẻ đến hạn → 0 từ mới, kho vẫn trả đủ 150 thẻ cho phiên',
      () async {
        final cards = InMemoryCardRepository([
          for (var i = 1; i <= 150; i++) due(i),
        ]);
        expect(
          await planNewWords(
            budget: InMemoryBudgetRepository(),
            cards: cards,
            today: day(10),
          ),
          0,
        );
        expect(await cards.dueCards(day(10)), hasLength(150));
      },
    );

    test(
      'R-NGAN-6: tỉ lệ trượt lần đầu của thẻ ôn 7 ngày qua > 30 % → giảm nửa',
      () async {
        final budget = InMemoryBudgetRepository();
        for (var i = 0; i < 10; i++) {
          await budget.addLap(
            LapRecord(
              day: day(9),
              cardId: i,
              took: const Duration(seconds: 10),
              first: true,
              failed: i < 4,
              review: true,
            ),
          );
        }
        // Lượt không phải lần đầu / từ mới hôm đó không tính.
        await budget.addLap(
          LapRecord(
            day: day(9),
            cardId: 99,
            took: const Duration(seconds: 10),
            first: false,
            failed: false,
            review: true,
          ),
        );
        final cards = InMemoryCardRepository([
          for (var i = 1; i <= 30; i++) due(i),
        ]);
        expect(
          await planNewWords(budget: budget, cards: cards, today: day(10)),
          5,
        );
        expect((await budget.state()).gateOn, isTrue);
      },
    );

    test(
      'R-NGAN-4: lượt thật của 7 ngày trước được dùng để hiệu chỉnh secPerCard',
      () async {
        final budget = InMemoryBudgetRepository();
        for (var d = 3; d < 10; d++) {
          await budget.addLap(
            LapRecord(
              day: day(d),
              cardId: d,
              took: const Duration(seconds: 6),
              first: true,
              failed: false,
              review: false,
            ),
          );
        }
        // 20 phút, 0 thẻ đến hạn, secPerCard 6 → ⌊1200 / 39⌋ = 30.
        expect(
          await planNewWords(
            budget: budget,
            cards: InMemoryCardRepository(),
            today: day(10),
          ),
          30,
        );
        expect((await budget.state()).secPerCard, 6);
      },
    );
  });

  group('Luyện ghi lượt thẻ', () {
    testWidgets(
      'R-NGAN-4: mỗi lượt ghi thời gian từ lúc hiện đề đến lúc có kết quả, lần đầu hay làm lại, thẻ ôn hay từ mới',
      (tester) async {
        final h = Harness(tester, [
          card(addedOn: day(-3)),
          card(id: 2, target: '気を配る', addedOn: day(0)),
        ]);
        await h.start();
        h.clock.time = h.clock.time.add(const Duration(seconds: 9));
        await h.say('諦める');
        await tester.pump();
        final laps = await h.budget.laps();
        expect(laps, hasLength(1));
        expect(laps.single.took, const Duration(seconds: 9));
        expect(laps.single.first, isTrue);
        expect(laps.single.failed, isFalse);
        expect(laps.single.review, isTrue);
        expect(laps.single.cardId, 1);
        await h.advance();
        expect(h.view!.target, '気を配る');
      },
    );

    testWidgets(
      'R-NGAN-6: trượt rồi bấm "Tôi đã nói đúng" → lượt không còn tính là trượt',
      (tester) async {
        final h = Harness(tester, [card(addedOn: day(-3))]);
        await h.start();
        h.n
          ..openHint()
          ..openHint()
          ..openHint();
        await h.say('はい');
        await tester.pump();
        expect((await h.budget.laps()).single.failed, isTrue);
        expect(h.view!.phase, isNot(PracticePhase.passed));
        await h.n.claimCorrect();
        await tester.pump();
        expect((await h.budget.laps()).single.failed, isFalse);
        await h.advance();
      },
    );
  });
}
