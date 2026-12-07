import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Nút "Gợi ý" (design: Luyện): cao 44, padding ngang 20, bo tròn, icon bóng đèn 18 + chữ, nền trong suốt.
class HintButton extends StatelessWidget {
  const HintButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: AppSizes.touchMin,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon(
                AppIconKind.hint,
                size: AppSizes.iconHint,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                AppLocalizations.of(context).practiceHint,
                style: AppTextStyles.bodyStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
