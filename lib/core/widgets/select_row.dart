import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Ô tích tròn 22 của dòng chọn.
enum CheckState {
  off,
  on,

  /// Gồm theo deck cha: tích xám, không bỏ riêng được.
  inherited,
}

/// Dấu tích trong ô tích tròn (nét 2.5, 14).
const _tickSize = 14.0;

/// Dòng chọn (checkbox tròn): cao ≥ [minHeight], gap 12, viền dưới `border`; [indent] cho deck con.
class SelectRow extends StatelessWidget {
  const SelectRow({
    super.key,
    required this.title,
    required this.state,
    required this.onTap,
    this.subtitle,
    this.indent = 0,
    this.minHeight = AppSizes.listRow,
    this.subtitleEllipsis = false,
  });

  final String title;
  final String? subtitle;
  final CheckState state;
  final VoidCallback? onTap;
  final double indent;
  final double minHeight;

  /// Dòng phụ một dòng, cắt "…" (giá trị mẫu trong khay chọn trường).
  final bool subtitleEllipsis;

  @override
  Widget build(BuildContext context) {
    final inherited = state == CheckState.inherited;
    return Semantics(
      checked: state != CheckState.off,
      enabled: !inherited,
      child: InkWell(
        onTap: inherited ? null : onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: EdgeInsets.only(left: indent),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              CheckDot(state: state),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.body.copyWith(
                        color: inherited
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        subtitle!,
                        style: AppTextStyles.caption,
                        maxLines: subtitleEllipsis ? 1 : null,
                        overflow: subtitleEllipsis
                            ? TextOverflow.ellipsis
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô tích tròn 22: chưa chọn (viền 1.5 `border`) · đã chọn (nền `textPrimary`, tích trắng) · gồm theo cha (nền `track`,
/// tích `textSecondary`).
class CheckDot extends StatelessWidget {
  const CheckDot({super.key, required this.state});

  final CheckState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.badge,
      height: AppSizes.badge,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          CheckState.off => null,
          CheckState.on => AppColors.textPrimary,
          CheckState.inherited => AppColors.track,
        },
        border: state == CheckState.off
            ? Border.all(color: AppColors.border, width: 1.5)
            : null,
      ),
      child: state == CheckState.off
          ? null
          : Center(
              child: AppIcon(
                AppIcons.check,
                size: _tickSize,
                color: state == CheckState.on
                    ? AppColors.onPrimary
                    : AppColors.textSecondary,
              ),
            ),
    );
  }
}
