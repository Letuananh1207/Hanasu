/// Dữ liệu ngân sách thời gian mỗi ngày (SPEC §6a, R-NGAN). Công thức ở `features/anki/logic/daily_budget.dart`.
library;

/// Các mức phút được chọn (R-NGAN-1).
const dailyMinuteChoices = [10, 15, 20, 30, 45, 60];

/// Mặc định khi chưa chọn (R-NGAN-1).
const defaultDailyMinutes = 20;

/// Thời gian trung bình một lượt thẻ khi chưa có số đo (R-NGAN-2) [TK].
const defaultSecPerCard = 12.0;

/// Số lượt gặp trung bình một từ khi chưa có số đo (R-NGAN-2) [TK].
const defaultCardsPerWord = 6.5;

DateTime _nextDay(DateTime day) => DateTime(day.year, day.month, day.day + 1);

DateTime? _date(Object? v) => v is String ? DateTime.parse(v) : null;

String? _iso(DateTime? d) => d?.toIso8601String();

/// Số phút mỗi ngày; giá trị mới có hiệu lực từ ngày học hôm sau (R-NGAN-1).
final class DailyMinutes {
  const DailyMinutes({
    this.current = defaultDailyMinutes,
    this.next,
    this.nextFrom,
  });

  factory DailyMinutes.fromJson(Map<String, Object?> j) => DailyMinutes(
    current: (j['current'] as num?)?.toInt() ?? defaultDailyMinutes,
    next: (j['next'] as num?)?.toInt(),
    nextFrom: _date(j['nextFrom']),
  );

  /// Đang áp dụng.
  final int current;

  /// Đã chọn, chờ áp dụng từ [nextFrom].
  final int? next;
  final DateTime? nextFrom;

  /// Số phút áp cho ngày học [day].
  int valueOn(DateTime day) {
    final from = nextFrom;
    final pending = next;
    if (pending != null && from != null && !day.isBefore(from)) return pending;
    return current;
  }

  /// Số phút người học đã chọn gần nhất (hiện trong cài đặt).
  int get chosen => next ?? current;

  /// Người học chọn [minutes] ở ngày [today] → áp từ ngày học hôm sau.
  DailyMinutes choose(int minutes, {required DateTime today}) {
    if (!dailyMinuteChoices.contains(minutes)) {
      throw ArgumentError.value(
        minutes,
        'minutes',
        'not in $dailyMinuteChoices',
      );
    }
    return DailyMinutes(
      current: valueOn(today),
      next: minutes,
      nextFrom: _nextDay(today),
    );
  }

  Map<String, Object?> toJson() => {
    'current': current,
    'next': next,
    'nextFrom': _iso(nextFrom),
  };
}

/// Thông số tự hiệu chỉnh, chốt chất lượng và kế hoạch của ngày (không hiện cho người dùng).
final class BudgetState {
  const BudgetState({
    this.secPerCard = defaultSecPerCard,
    this.cardsPerWord = defaultCardsPerWord,
    this.calibratedOn,
    this.gateOn = false,
    this.planDay,
    this.planNew = 0,
  });

  factory BudgetState.fromJson(Map<String, Object?> j) => BudgetState(
    secPerCard: (j['secPerCard'] as num?)?.toDouble() ?? defaultSecPerCard,
    cardsPerWord:
        (j['cardsPerWord'] as num?)?.toDouble() ?? defaultCardsPerWord,
    calibratedOn: _date(j['calibratedOn']),
    gateOn: j['gateOn'] == true,
    planDay: _date(j['planDay']),
    planNew: (j['planNew'] as num?)?.toInt() ?? 0,
  );

  final double secPerCard;
  final double cardsPerWord;

  /// Ngày hiệu chỉnh gần nhất; null = chưa lần nào.
  final DateTime? calibratedOn;

  /// Đang giảm nửa số từ mới (R-NGAN-6).
  final bool gateOn;

  /// Ngày học đã tính số từ mới, và số đó (R-NGAN-2: tính một lần mỗi ngày).
  final DateTime? planDay;
  final int planNew;

  Map<String, Object?> toJson() => {
    'secPerCard': secPerCard,
    'cardsPerWord': cardsPerWord,
    'calibratedOn': _iso(calibratedOn),
    'gateOn': gateOn,
    'planDay': _iso(planDay),
    'planNew': planNew,
  };
}

/// Một lượt thẻ trong phiên Luyện (R-NGAN-4–6).
final class LapRecord {
  const LapRecord({
    required this.day,
    required this.cardId,
    required this.took,
    required this.first,
    required this.failed,
    required this.review,
  });

  /// Ngày học.
  final DateTime day;

  /// `ankiNoteId` của thẻ.
  final int cardId;

  /// Từ lúc hiện đề đến lúc có kết quả.
  final Duration took;

  /// Lần thử đầu của thẻ trong phiên.
  final bool first;
  final bool failed;

  /// Thẻ ôn (vào app trước ngày [day]).
  final bool review;
}
