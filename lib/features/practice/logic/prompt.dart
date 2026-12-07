import '../../cards/data/models/card.dart';
import 'practice_view_state.dart';

/// Loại đề theo tầng (R-CHAM-1): tầng 1–2 nghĩa tiếng Việt; tầng 3 (và kiểm tra lại sau tốt nghiệp) tình huống.
PromptKind promptKindFor(CardTier tier) => switch (tier) {
      CardTier.tier1 || CardTier.tier2 => PromptKind.meaning,
      CardTier.tier3 || CardTier.graduated => PromptKind.situation,
    };

/// Đề bài của thẻ. Tầng 3: mỗi ngày đạt một tình huống khác (R-CHAM-2) — chọn theo số ngày đã đạt; kiểm tra lại sau
/// tốt nghiệp xoay tiếp theo số lần kiểm tra.
String promptFor(Card card) {
  if (promptKindFor(card.tier) == PromptKind.meaning) return card.meaningVi;
  final s = card.situationsVi;
  if (s.isEmpty) return card.meaningVi;
  final i = card.tier == CardTier.graduated
      ? card.tier3PassDays + card.intervalStep
      : card.tier3PassDays;
  return s[i % s.length];
}

/// Giới hạn thời gian (R-CHAM-5) [TK]: tầng 1 không có, tầng 2: 3 giây, tầng 3: 8 giây.
Duration? timeLimitFor(CardTier tier) => switch (tier) {
      CardTier.tier1 => null,
      CardTier.tier2 => const Duration(seconds: 3),
      CardTier.tier3 || CardTier.graduated => const Duration(seconds: 8),
    };
