import 'dart:math' as math;

import '../../../core/utils/clock.dart';
import '../../cards/data/models/card.dart';

/// Kết quả lần thử đầu của một thẻ trong phiên (R-TANG-5: chỉ lần đầu được tính).
enum AttemptResult {
  /// Đạt, không dùng gợi ý.
  passed,

  /// Đạt nhờ gợi ý — cũng là kết quả của "Tôi đã nói đúng" (R-CHAM-9).
  passedWithHint,

  /// Trượt: hết giờ hoặc đã mở hết 3 gợi ý (R-CHAM-7).
  failed,
}

/// Dãy khoảng ôn sau mỗi lần đạt không gợi ý (R-LICH-1) [TK].
const reviewIntervals = [1, 3, 7, 14];

/// Khoảng kiểm tra lại đầu tiên sau tốt nghiệp, nhân đôi mỗi lần đạt (R-TANG-7) [TK].
const graduatedFirstInterval = 30;

/// Số ngày đạt tầng 3 để tốt nghiệp (R-TANG-6).
const tier3DaysToGraduate = 3;

/// Số tình huống tối thiểu để lên tầng 3 (R-TANG-8) — mỗi ngày đạt tầng 3 một tình huống khác (R-TANG-6).
const minSituations = tier3DaysToGraduate;

/// Thẻ sau khi chấm [result] ở ngày học [today]: chuyển tầng (R-TANG) + lịch ôn (R-LICH).
Card applyResult(Card card, AttemptResult result, DateTime today) {
  final nextDay = addDays(today, 1);
  if (card.tier == CardTier.graduated) {
    return switch (result) {
      // R-TANG-7: đạt (kể cả nhờ gợi ý) → vẫn tốt nghiệp, khoảng nhân đôi.
      AttemptResult.passed || AttemptResult.passedWithHint => card.copyWith(
        intervalStep: card.intervalStep + 1,
        dueDate: addDays(
          today,
          graduatedFirstInterval * math.pow(2, card.intervalStep + 1).toInt(),
        ),
      ),
      // R-TANG-7: trượt → tầng 2, reset (R-LICH-2).
      AttemptResult.failed => card.copyWith(
        tier: CardTier.tier2,
        tier3PassDays: 0,
        intervalStep: 0,
        dueDate: nextDay,
      ),
    };
  }
  switch (result) {
    case AttemptResult.passed:
      final interval =
          reviewIntervals[math.min(
            card.intervalStep,
            reviewIntervals.length - 1,
          )];
      final step = math.min(card.intervalStep + 1, reviewIntervals.length);
      switch (card.tier) {
        case CardTier.tier1:
          return card.copyWith(
            tier: CardTier.tier2,
            intervalStep: step,
            dueDate: addDays(today, interval),
          );
        case CardTier.tier2:
          return card.copyWith(
            // R-TANG-8: thiếu tình huống → giữ tầng 2, lịch ôn vẫn giãn.
            tier: card.situationsVi.length < minSituations
                ? CardTier.tier2
                : CardTier.tier3,
            intervalStep: step,
            dueDate: addDays(today, interval),
          );
        case CardTier.tier3:
          final days = card.tier3PassDays + 1;
          if (days >= tier3DaysToGraduate) {
            // R-TANG-6 → kiểm tra lại sau 30 ngày (R-TANG-7).
            return card.copyWith(
              tier: CardTier.graduated,
              tier3PassDays: days,
              intervalStep: 0,
              dueDate: addDays(today, graduatedFirstInterval),
            );
          }
          return card.copyWith(
            tier3PassDays: days,
            intervalStep: step,
            dueDate: addDays(today, interval),
          );
        case CardTier.graduated:
          throw StateError('unreachable');
      }
    case AttemptResult.passedWithHint:
      // R-TANG-3, R-LICH-4: giữ nguyên tầng, intervalStep, tier3PassDays; gặp lại mai.
      return card.copyWith(dueDate: nextDay);
    case AttemptResult.failed:
      // R-TANG-4, R-LICH-2: lùi một tầng (tầng 1 giữ nguyên), reset.
      return card.copyWith(
        tier: card.tier == CardTier.tier3 ? CardTier.tier2 : CardTier.tier1,
        tier3PassDays: 0,
        intervalStep: 0,
        dueDate: nextDay,
      );
  }
}

/// "Tôi đã nói đúng" ở lần thử đầu (R-CHAM-9): thay hẳn kết quả trượt bằng đạt nhờ gợi ý, tính từ thẻ trước lần thử.
Card applyClaimCorrect(Card before, DateTime today) =>
    applyResult(before, AttemptResult.passedWithHint, today);

/// Số mức gợi ý (R-CHAM-6).
const hintLevels = 3;

/// Chấm một lần nói (R-CHAM-3, 5, 7). null = chưa có kết quả, người học nói tiếp (chỉ khi chưa hết giờ và chưa mở hết
/// gợi ý).
///
/// [matched]: speech-to-text có từ đích. [elapsed]: thời điểm có câu nói, tính từ lúc hiện đề.
AttemptResult? gradeUtterance({
  required bool matched,
  required Duration elapsed,
  required Duration? timeLimit,
  required int hintsOpened,
}) {
  final inTime = timeLimit == null || elapsed <= timeLimit;
  if (matched && inTime) {
    return hintsOpened > 0
        ? AttemptResult.passedWithHint
        : AttemptResult.passed;
  }
  if (!inTime || hintsOpened >= hintLevels) return AttemptResult.failed;
  return null;
}
