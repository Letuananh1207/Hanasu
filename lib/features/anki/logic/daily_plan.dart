import '../../budget/data/budget_repository.dart';
import '../../budget/data/models/budget.dart';
import '../../cards/data/card_repository.dart';
import 'daily_budget.dart';

/// Số ngày nhìn lại khi tính tỉ lệ trượt lần đầu (R-NGAN-6).
const gateWindowDays = 7;

/// R-NGAN-2: số từ mới của ngày học [today] — tính **một lần** ở lần gọi đầu trong ngày (đầu ngày học, 4:00), lưu lại,
/// các lần gọi sau trong ngày trả đúng số đó. Lúc tính: hiệu chỉnh thông số (R-NGAN-4, 5), chốt chất lượng (R-NGAN-6).
Future<int> planNewWords({
  required BudgetRepository budget,
  required CardRepository cards,
  required DateTime today,
}) async {
  final state = await budget.state();
  if (state.planDay == today) return state.planNew;

  final laps = [
    for (final l in await budget.laps())
      if (l.day.isBefore(today)) l,
  ];
  final all = await cards.all();
  final lapsPerCard = <int, int>{};
  for (final l in laps) {
    lapsPerCard[l.cardId] = (lapsPerCard[l.cardId] ?? 0) + 1;
  }
  final firstDay = laps.isEmpty
      ? null
      : laps.map((l) => l.day).reduce((a, b) => a.isBefore(b) ? a : b);
  final calibration =
      Calibration(
        secPerCard: state.secPerCard,
        cardsPerWord: state.cardsPerWord,
        on: state.calibratedOn,
      ).recalibrate(
        today: today,
        laps: [for (final l in laps) Lap(l.day, l.took)],
        words: [
          for (final c in all)
            WordLaps(addedOn: c.addedOn, laps: lapsPerCard[c.ankiNoteId] ?? 0),
        ],
        firstDataDay: firstDay,
      );

  final since = DateTime(today.year, today.month, today.day - gateWindowDays);
  final judged = [
    for (final l in laps)
      if (l.first && l.review && !l.day.isBefore(since)) l,
  ];
  final gateOn = qualityGate(
    wasOn: state.gateOn,
    failRate: firstTryFailRate(
      failed: judged.where((l) => l.failed).length,
      total: judged.length,
    ),
  );

  final dueCount = (await cards.dueCards(
    today,
  )).where((c) => c.addedOn != today).length;
  final n = newWordsToday(
    dailyMinutes: (await budget.minutes()).valueOn(today),
    dueCount: dueCount,
    secPerCard: calibration.secPerCard,
    cardsPerWord: calibration.cardsPerWord,
    halved: gateOn,
  );
  await budget.saveState(
    BudgetState(
      secPerCard: calibration.secPerCard,
      cardsPerWord: calibration.cardsPerWord,
      calibratedOn: calibration.on,
      gateOn: gateOn,
      planDay: today,
      planNew: n,
    ),
  );
  return n;
}
