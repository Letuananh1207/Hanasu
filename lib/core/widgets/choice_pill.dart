import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Nút chọn một (design `components.md` · Nút chọn phút, Nút chọn cách đọc): cao 44, bo `pill`; đang chọn nền
/// `textPrimary` chữ `onPrimary`, chưa chọn nền `background` viền 1 `border`. Đổi chọn mờ chéo `fast` (Motion #11).
/// [fitContent]: co theo chữ, padding ngang 18 (nút chọn cách đọc); không thì giãn theo ô cha (lưới phút).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.style = AppTextStyles.button,
    this.fitContent = false,
    this.locale,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final TextStyle style;
  final bool fitContent;

  /// `ja` cho chữ tiếng Nhật.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            height: AppSizes.touchMin,
            alignment: fitContent ? null : Alignment.center,
            padding: fitContent
                ? const EdgeInsets.symmetric(horizontal: AppSpacing.s18)
                : null,
            decoration: BoxDecoration(
              color: selected ? AppColors.textPrimary : AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: selected ? AppColors.textPrimary : AppColors.border,
              ),
            ),
            child: Center(
              widthFactor: fitContent ? 1 : null,
              child: Text(
                label,
                locale: locale,
                style: style.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
