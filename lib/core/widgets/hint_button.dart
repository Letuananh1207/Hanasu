import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Nút gợi ý (design: Luyện, Hint*): cao 44, padding ngang 20, bo tròn, icon bóng đèn 18 + chữ, nền trong suốt.
/// Chữ theo số mức đã mở: 0 → "Gợi ý", 1–2 → "Gợi ý tiếp", 3 → "Hết gợi ý". [onPressed] null = tắt (`textSecondary`).
class HintButton extends StatelessWidget {
  const HintButton({super.key, this.onPressed, this.opened = 0});

  final VoidCallback? onPressed;

  /// Số mức gợi ý đã mở, 0–3.
  final int opened;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = onPressed == null
        ? AppColors.textSecondary
        : AppColors.textPrimary;
    final label = switch (opened) {
      0 => l10n.practiceHint,
      < 3 => l10n.practiceHintNext,
      _ => l10n.practiceHintNone,
    };
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: AppSizes.touchMin,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(AppIconKind.hint, size: AppSizes.iconHint, color: color),
              const SizedBox(width: AppSpacing.s8),
              Text(
                label,
                style: AppTextStyles.bodyStrong.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
