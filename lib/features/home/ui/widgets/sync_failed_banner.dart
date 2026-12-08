import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// Dải báo lỗi đồng bộ dưới đáy Trang chủ (design `HomeSyncFailed`): cao ≥ 44, bo `field`, nền `surface`, icon cảnh
/// báo · chữ 14 · chevron. Là trạng thái, không phải thống kê; mất khi lần đồng bộ sau thành công.
class SyncFailedBanner extends StatelessWidget {
  const SyncFailedBanner({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        0,
        AppSpacing.s20,
        AppSpacing.s34,
      ),
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.field),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.field),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s14,
                  AppSpacing.s10,
                  AppSpacing.s12,
                  AppSpacing.s10,
                ),
                child: Row(
                  children: [
                    const AppIcon(
                      AppIcons.alert,
                      size: AppSizes.iconHint,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: Text(
                        text,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    const AppIcon(
                      AppIcons.chevronRight,
                      size: AppSizes.iconHint,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
