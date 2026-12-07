import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Thẻ kết quả (design: Sentence): nền `surface`, bo 20, padding 18; câu tiếng Nhật đã nói với từ đích tô sáng,
/// rồi dấu "Đạt". Thẻ trượt: `FailResultCard` (fail_result_card.dart).
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.sentence,
    required this.highlightStart,
    required this.highlightEnd,
  });

  /// Câu speech-to-text nghe được.
  final String sentence;

  /// Vị trí từ đích trong [sentence] (chỉ số ký tự, [highlightEnd] không tính). Bằng nhau = không tô.
  final int highlightStart;
  final int highlightEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.a11yResult,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Sentence(sentence, highlightStart, highlightEnd),
            const SizedBox(height: AppSpacing.s12),
            PassedBadge(label: l10n.practicePassed),
          ],
        ),
      ),
    );
  }
}

class _Sentence extends StatelessWidget {
  const _Sentence(this.text, this.start, this.end);

  final String text;
  final int start;
  final int end;

  @override
  Widget build(BuildContext context) {
    final s = start.clamp(0, text.length);
    final e = end.clamp(s, text.length);
    return Text.rich(
      TextSpan(
        style: AppTextStyles.sentenceJa,
        children: [
          TextSpan(text: text.substring(0, s)),
          if (e > s)
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: AppColors.successTint,
                  borderRadius: BorderRadius.circular(AppRadius.mark),
                ),
                child: Text(
                  text.substring(s, e),
                  style: AppTextStyles.sentenceJa.copyWith(
                    color: AppColors.successText,
                  ),
                ),
              ),
            ),
          TextSpan(text: text.substring(e)),
        ],
      ),
      locale: const Locale('ja'),
    );
  }
}

/// Dấu "Đạt": vòng 22 màu `success`, dấu tích trắng 14, chữ `bodyStrong`.
class PassedBadge extends StatelessWidget {
  const PassedBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.badge,
          height: AppSizes.badge,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
          child: const AppIcon(
            AppIconKind.check,
            size: 14,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(label, style: AppTextStyles.bodyStrong),
      ],
    );
  }
}
