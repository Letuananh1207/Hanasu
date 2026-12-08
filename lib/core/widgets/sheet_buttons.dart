import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Nút chính: cao 52, bo `pill`; trong khay rộng hết khay, ở Trang chủ [fitContent] = vừa chữ, padding ngang 28.
/// [onPressed] null → tắt (nền `track`).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.fitContent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool fitContent;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled ? AppColors.textPrimary : AppColors.track,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: Container(
            height: AppSizes.buttonHeight,
            padding: fitContent
                ? const EdgeInsets.symmetric(horizontal: AppSpacing.s28)
                : null,
            child: Center(
              widthFactor: fitContent ? 1 : null,
              child: Text(
                label,
                style: AppTextStyles.button.copyWith(
                  color: enabled
                      ? AppColors.onPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút chữ: gạch chân cách 3, không nền, cao 44. [strong]: 15/500 `textPrimary` ("Đổi deck"); thường: `caption`.
class TextLinkButton extends StatelessWidget {
  const TextLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.strong = false,
    this.style,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool strong;

  /// Kiểu chữ riêng (vd. "Chọn cách đọc": `caption` 500 `textPrimary`), padding ngang 2.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base =
        style ?? (strong ? AppTextStyles.bodyStrong : AppTextStyles.caption);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.touchMin,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: style != null
                  ? AppSpacing.s2
                  : (strong ? AppSpacing.s4 : 0),
            ),
            child: Center(
              widthFactor: 1,
              // Gạch chân cách chữ 3: đổ bóng chữ lên 3 và tô trong suốt (TextDecoration không có offset).
              child: Text(
                label,
                style: base.copyWith(
                  color: Colors.transparent,
                  shadows: [
                    Shadow(color: base.color!, offset: const Offset(0, -3)),
                  ],
                  decoration: TextDecoration.underline,
                  decorationColor: base.color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
