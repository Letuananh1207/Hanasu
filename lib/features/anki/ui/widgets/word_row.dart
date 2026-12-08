import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/select_row.dart';
import '../../../../core/widgets/sheet_buttons.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/word_queue.dart';

/// Dòng từ cao tối thiểu 60 (thiết kế `Words*` — không có token riêng).
const _rowMinHeight = 60.0;

/// Dòng từ (thiết kế 2026-12-08.8, `components.md` · Dòng từ): ô tích tròn · từ + nghĩa · (tuỳ) nút "Chọn cách đọc".
/// Bấm cả dòng = đổi chọn. [onToggle] null → biến thể không ô tích (Thiếu tình huống, chỉ để biết).
class WordRow extends StatelessWidget {
  const WordRow({
    super.key,
    required this.word,
    this.onToggle,
    this.onPickReading,
  });

  final QueueWord word;
  final VoidCallback? onToggle;

  /// Bấm "Chọn cách đọc" (chỉ khi từ còn nhiều cách đọc chưa chọn).
  final VoidCallback? onPickReading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final checkable = onToggle != null;
    final off = checkable && !word.selected;
    final row = Container(
      constraints: const BoxConstraints(minHeight: _rowMinHeight),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (checkable) ...[
            CheckDot(state: word.selected ? CheckState.on : CheckState.off),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  word.target,
                  locale: const Locale('ja'),
                  style: AppTextStyles.wordJa.copyWith(
                    color: off
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(word.meaningVi, style: AppTextStyles.caption),
              ],
            ),
          ),
          if (word.needsReading && onPickReading != null) ...[
            const SizedBox(width: AppSpacing.s12),
            TextLinkButton(
              label: l10n.wordsPickReading,
              onPressed: onPickReading,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
    if (!checkable) return row;
    return Semantics(
      checked: word.selected,
      child: InkWell(onTap: onToggle, child: row),
    );
  }
}
