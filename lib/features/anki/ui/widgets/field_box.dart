import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// Chevron xuống 18, cao ô tối thiểu 48, chip 28 (design `components.md` · Ô chọn trường — không có token riêng).
const _boxMinHeight = 48.0;
const _chipHeight = 28.0;
const _errorIcon = 16.0;

/// Ô chọn trường: nhãn `label` + nút bo `field` nền `surface` + chevron. [chips] → chọn nhiều, giá trị là chip.
/// [error] → viền 1.5 `textPrimary` + dòng "Cần chọn trường cho mục này".
class FieldBox extends StatelessWidget {
  const FieldBox({
    super.key,
    required this.label,
    required this.values,
    required this.onTap,
    this.optional = false,
    this.chips = false,
    this.error = false,
  });

  final String label;
  final List<String> values;
  final VoidCallback onTap;
  final bool optional;
  final bool chips;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget value;
    if (values.isEmpty) {
      value = Text(l10n.ankiChooseField, style: AppTextStyles.body);
    } else if (chips) {
      value = Wrap(
        spacing: AppSpacing.s6,
        runSpacing: AppSpacing.s6,
        children: [for (final v in values) _Chip(v)],
      );
    } else {
      value = Text(
        values.first,
        style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            style: AppTextStyles.label,
            children: [
              TextSpan(text: label),
              if (optional)
                TextSpan(
                  text: ' ${l10n.ankiOptional}',
                  style: AppTextStyles.caption,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s6),
        Semantics(
          button: true,
          label: label,
          child: Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.field),
              side: BorderSide(
                color: error ? AppColors.textPrimary : AppColors.surface,
                width: error ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.field),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _boxMinHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s14,
                    AppSpacing.s8,
                    AppSpacing.s12,
                    AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: value),
                      const SizedBox(width: AppSpacing.s8),
                      const AppIcon(
                        AppIcons.chevronDown,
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
        if (error) ...[
          const SizedBox(height: AppSpacing.s6),
          Row(
            children: [
              const AppIcon(
                AppIcons.alert,
                size: _errorIcon,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(l10n.ankiFieldRequired, style: AppTextStyles.label),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
      decoration: ShapeDecoration(
        color: AppColors.background,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          text,
          style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
