import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Dấu trong thẻ kết quả trượt.
enum FailMark {
  /// "Chưa đạt": vòng đen, gạch ngang trắng.
  failed,

  /// "Đã ghi nhận" (sau "Tôi đã nói đúng"): vòng đen, dấu tích trắng — không xanh, chỉ đạt thật mới dùng `success`.
  claimed,
}

/// Thẻ kết quả trượt (design: Fail*): từ đích + cách đọc + nút loa; dấu Chưa đạt / Đã ghi nhận,
/// (tuỳ) nút chữ "Tôi đã nói đúng" (R-CHAM-9); (tuỳ) dòng cuối.
class FailResultCard extends StatelessWidget {
  const FailResultCard({
    super.key,
    required this.target,
    required this.reading,
    this.mark = FailMark.failed,
    this.speakerPlaying = false,
    this.onReplay,
    this.showClaimCorrect = false,
    this.onClaimCorrect,
    this.footnote,
  });

  /// Từ đích tiếng Nhật.
  final String target;

  /// Cách đọc (kana).
  final String reading;
  final FailMark mark;

  /// Đang phát âm mẫu → nút loa nền đen.
  final bool speakerPlaying;
  final VoidCallback? onReplay;

  /// Hiện nút "Tôi đã nói đúng" — chỉ ở các trạng thái trượt cho phép (design screen_specs "Kết quả trượt").
  final bool showClaimCorrect;
  final VoidCallback? onClaimCorrect;

  /// Dòng cuối thẻ ("gặp lại trong phiên" / "gặp lại vào ngày mai"); null = không có.
  final String? footnote;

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
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target,
                        style: AppTextStyles.targetJa,
                        locale: const Locale('ja'),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        reading,
                        style: AppTextStyles.body.copyWith(
                          fontFamily: AppFonts.japanese,
                        ),
                        locale: const Locale('ja'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                _SpeakerButton(
                  playing: speakerPlaying,
                  semanticLabel: l10n.a11yReplayModel,
                  onPressed: onReplay,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FailBadge(
                        mark: mark,
                        label: mark == FailMark.failed
                            ? l10n.practiceFailed
                            : l10n.practiceClaimed,
                      ),
                    ),
                  ),
                  if (showClaimCorrect) ...[
                    const SizedBox(width: AppSpacing.s12),
                    _ClaimCorrectButton(
                      label: l10n.practiceClaimCorrect,
                      onPressed: onClaimCorrect,
                    ),
                  ],
                ],
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: AppSpacing.s12),
              Text(footnote!, style: AppTextStyles.caption),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dấu "Chưa đạt" / "Đã ghi nhận": vòng 22 `textPrimary`, icon trắng 14, chữ `bodyStrong`. Không dùng màu `success*`.
class FailBadge extends StatelessWidget {
  const FailBadge({super.key, required this.mark, required this.label});

  final FailMark mark;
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
            color: AppColors.textPrimary,
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            mark == FailMark.failed ? AppIconKind.dash : AppIconKind.check,
            size: 14,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(child: Text(label, style: AppTextStyles.bodyStrong)),
      ],
    );
  }
}

/// Nút loa 44 tròn: đang phát → nền `textPrimary`, icon `onPrimary`; nghỉ → nền `background`, viền `border`.
class _SpeakerButton extends StatelessWidget {
  const _SpeakerButton({
    required this.playing,
    required this.semanticLabel,
    this.onPressed,
  });

  final bool playing;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: playing ? AppColors.textPrimary : AppColors.background,
        shape: CircleBorder(
          side: playing
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppSizes.touchMin,
            child: Center(
              child: AppIcon(
                AppIconKind.speaker,
                size: AppSizes.iconHeader,
                color: playing ? AppColors.onPrimary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút chữ nhỏ "Tôi đã nói đúng": `caption`, gạch chân cách 3, không nền/viền, cao 44.
class _ClaimCorrectButton extends StatelessWidget {
  const _ClaimCorrectButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.touchMin,
          child: Center(
            // Gạch chân cách chữ 3: đẩy chữ lên bằng bóng chữ, gạch chân dưới phần trong suốt.
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.transparent,
                shadows: const [
                  Shadow(
                    color: AppColors.textSecondary,
                    offset: Offset(0, -3),
                  ),
                ],
                decoration: TextDecoration.underline,
                decorationColor: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
