/// Ngân sách thời gian mỗi ngày (SPEC §6a, R-NGAN): số từ mới hôm nay tính từ số phút người học chọn, tự hiệu chỉnh
/// theo thời gian thật, giảm nửa khi trượt nhiều. Logic thuần — không đọc kho, không đọc đồng hồ.
library;

import '../../budget/data/models/budget.dart';

export '../../budget/data/models/budget.dart'
    show
        DailyMinutes,
        dailyMinuteChoices,
        defaultCardsPerWord,
        defaultDailyMinutes,
        defaultSecPerCard;

/// Lượt dài hơn ngần này bị bỏ khi hiệu chỉnh (người học bỏ máy giữa chừng, R-NGAN-4).
const maxLap = Duration(seconds: 60);

/// Cần ngần này ngày học có dữ liệu mới hiệu chỉnh `secPerCard` (R-NGAN-4).
const secPerCardDataDays = 7;

/// Cần app có dữ liệu ngần này ngày mới hiệu chỉnh `cardsPerWord` (R-NGAN-5).
const cardsPerWordDataDays = 30;

/// Tính lại hiệu chỉnh mỗi ngần này ngày (R-NGAN-4, 5).
const recalibrateEvery = 7;

/// Ngưỡng chốt chất lượng (R-NGAN-6) [TK].
const gateOnAbove = 0.30;
const gateOffAtOrBelow = 0.20;

DateTime _addDays(DateTime day, int n) =>
    DateTime(day.year, day.month, day.day + n);

int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Số từ mới hôm nay (R-NGAN-2, 3, 6). [dueCount]: thẻ đến hạn lúc bắt đầu ngày.
int newWordsToday({
  required int dailyMinutes,
  required int dueCount,
  double secPerCard = defaultSecPerCard,
  double cardsPerWord = defaultCardsPerWord,
  bool halved = false,
}) {
  final budget = dailyMinutes * 60;
  final perWord = secPerCard * cardsPerWord;
  final remaining = budget - dueCount * secPerCard;
  final ceiling = (budget / perWord).floor();
  var n = remaining <= 0 ? 0 : (remaining / perWord).floor();
  if (n > ceiling) n = ceiling;
  return halved ? n ~/ 2 : n;
}

/// Một lượt thẻ: ngày học và thời gian từ lúc hiện đề đến lúc có kết quả.
final class Lap {
  const Lap(this.day, this.took);
  final DateTime day;
  final Duration took;
}

/// Số lượt đã gặp của một từ và ngày nó vào app.
final class WordLaps {
  const WordLaps({required this.addedOn, required this.laps});
  final DateTime addedOn;
  final int laps;
}

/// R-NGAN-4: trung vị thời gian (giây) các lượt ≤ 60 giây; null khi chưa đủ 7 ngày học có dữ liệu.
double? calibrateSecPerCard(Iterable<Lap> laps) {
  final days = {for (final l in laps) _addDays(l.day, 0)};
  if (days.length < secPerCardDataDays) return null;
  final secs = [
    for (final l in laps)
      if (l.took <= maxLap) l.took.inMilliseconds / 1000,
  ]..sort();
  if (secs.isEmpty) return null;
  final mid = secs.length ~/ 2;
  return secs.length.isOdd ? secs[mid] : (secs[mid - 1] + secs[mid]) / 2;
}

/// R-NGAN-5: trung bình số lượt của từ đã vào app ≥ 30 ngày; null khi app chưa có dữ liệu đủ 30 ngày.
double? calibrateCardsPerWord(
  Iterable<WordLaps> words, {
  required DateTime? firstDataDay,
  required DateTime today,
}) {
  if (firstDataDay == null ||
      _daysBetween(firstDataDay, today) < cardsPerWordDataDays) {
    return null;
  }
  final old = [
    for (final w in words)
      if (_daysBetween(w.addedOn, today) >= cardsPerWordDataDays) w.laps,
  ];
  if (old.isEmpty) return null;
  return old.reduce((a, b) => a + b) / old.length;
}

/// Thông số đã hiệu chỉnh (không hiện cho người dùng).
final class Calibration {
  const Calibration({
    this.secPerCard = defaultSecPerCard,
    this.cardsPerWord = defaultCardsPerWord,
    this.on,
  });

  final double secPerCard;
  final double cardsPerWord;

  /// Ngày tính gần nhất; null = chưa tính lần nào.
  final DateTime? on;

  /// Tính lại nếu đã ≥ 7 ngày từ lần trước (R-NGAN-4, 5). Thiếu dữ liệu → giữ giá trị cũ; chưa tính được gì → không
  /// đánh dấu ngày, để ngày sau thử lại.
  Calibration recalibrate({
    required DateTime today,
    required Iterable<Lap> laps,
    required Iterable<WordLaps> words,
    required DateTime? firstDataDay,
  }) {
    final last = on;
    if (last != null && _daysBetween(last, today) < recalibrateEvery) {
      return this;
    }
    final sec = calibrateSecPerCard(laps);
    final cpw = calibrateCardsPerWord(
      words,
      firstDataDay: firstDataDay,
      today: today,
    );
    if (sec == null && cpw == null) return this;
    return Calibration(
      secPerCard: sec ?? secPerCard,
      cardsPerWord: cpw ?? cardsPerWord,
      on: today,
    );
  }
}

/// R-NGAN-6: tỉ lệ trượt lần thử đầu; null khi chưa có lượt nào.
double? firstTryFailRate({required int failed, required int total}) =>
    total == 0 ? null : failed / total;

/// R-NGAN-6: bật giảm nửa khi > 30 %; đang bật thì giữ tới khi ≤ 20 %. Chưa có dữ liệu → giữ nguyên.
bool qualityGate({required bool wasOn, required double? failRate}) {
  if (failRate == null) return wasOn;
  return wasOn ? failRate > gateOffAtOrBelow : failRate > gateOnAbove;
}
