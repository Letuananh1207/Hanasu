import '../../cards/data/models/card.dart';
import 'practice_view_state.dart';

/// Loại đề (R-CHAM-1): tầng 1–2 nghĩa tiếng Việt; tầng 3 (và kiểm tra lại sau tốt nghiệp) tình huống; thẻ không có
/// tình huống → nghĩa + yêu cầu nói một câu (đường lùi, R-CHAM-14).
PromptKind promptKindFor(Card card) => switch (card.tier) {
  CardTier.tier1 || CardTier.tier2 => PromptKind.meaning,
  CardTier.tier3 || CardTier.graduated =>
    card.missingSituation ? PromptKind.sentence : PromptKind.situation,
};

/// Đề bài của thẻ. Tầng 3 (R-CHAM-2): mỗi ngày đạt một tình huống khác, bắt đầu từ tình huống thứ 2, tình huống thứ
/// nhất (đã hiện trong Anki) dùng sau cùng, ít hơn 3 thì xoay vòng; kiểm tra lại sau tốt nghiệp xoay tiếp.
String promptFor(Card card) {
  if (promptKindFor(card) != PromptKind.situation) return card.meaningVi;
  final s = card.situationsVi;
  final used = card.tier == CardTier.graduated
      ? card.tier3PassDays + card.intervalStep
      : card.tier3PassDays;
  return s[(used + 1) % s.length];
}

/// Giới hạn thời gian (R-CHAM-5) [TK]: tầng 1 không có, tầng 2: 3 giây, tầng 3: 8 giây.
Duration? timeLimitFor(CardTier tier) => switch (tier) {
  CardTier.tier1 => null,
  CardTier.tier2 => const Duration(seconds: 3),
  CardTier.tier3 || CardTier.graduated => const Duration(seconds: 8),
};
