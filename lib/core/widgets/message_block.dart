import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Icon trong vòng khối thông báo; vòng xoay tải (design: 28, 32 — không có token riêng).
const _messageGlyph = 28.0;
const _spinnerSize = 32.0;

/// Khối thông báo căn giữa (trạng thái chặn): vòng icon 64 · tiêu đề `situation` · mô tả `body`.
class MessageBlock extends StatelessWidget {
  const MessageBlock({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.s8,
      0,
      AppSpacing.s8,
      AppSpacing.s40,
    ),
  });

  final AppIconKind icon;
  final String title;
  final String body;

  /// Trong khay: 0 8 40. Trên Trang chủ: không lề (bố cục `main` của Trang chủ lo).
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: AppSizes.messageIcon,
            height: AppSizes.messageIcon,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppIcon(icon, size: _messageGlyph, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.situation, textAlign: TextAlign.center),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            body,
            style: AppTextStyles.body.copyWith(height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Vòng xoay tải 32: nền `track` nét 3, cung 1/4 `textPrimary`.
class LoadingSpinner extends StatelessWidget {
  const LoadingSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: _spinnerSize,
      height: _spinnerSize,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        color: AppColors.textPrimary,
        backgroundColor: AppColors.track,
      ),
    );
  }
}
