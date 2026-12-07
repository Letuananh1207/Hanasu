import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'app_icon.dart';

/// Nút icon ở header: 44 × 44, bo 12, icon 22 (design: Đóng ở Luyện, ba chấm ở Trang chủ).
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.color,
    this.onPressed,
  });

  final AppIconKind icon;
  final String semanticLabel;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.iconButton),
        child: SizedBox(
          width: AppSizes.touchMin,
          height: AppSizes.touchMin,
          child: Center(
            child: AppIcon(icon, size: AppSizes.iconHeader, color: color),
          ),
        ),
      ),
    );
  }
}
