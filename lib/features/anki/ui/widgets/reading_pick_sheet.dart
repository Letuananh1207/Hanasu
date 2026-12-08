import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/select_row.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/word_queue.dart';

/// Dòng cách đọc cao tối thiểu 56 (thiết kế `WordsReadingPick` — không có token riêng).
const _readingRowMinHeight = 56.0;

/// Khay con **Chọn cách đọc** (thiết kế `WordsReadingPick`, R-VAO-7): từ + nghĩa, lời giải thích, danh sách chọn một.
/// Bấm một dòng → trả về cách đọc đã chọn và đóng; đóng bằng X / lớp phủ → null.
Future<String?> showReadingPickSheet(BuildContext context, QueueWord word) =>
    showAppSheet<String>(
      context,
      height: AppSheetHeight.child,
      builder: (_) => ReadingPickSheet(word: word),
    );

class ReadingPickSheet extends StatelessWidget {
  const ReadingPickSheet({super.key, required this.word});

  final QueueWord word;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetFrame(
      title: l10n.readingPickTitle,
      closeLabel: l10n.a11yClose,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        children: [
          Text(
            word.target,
            locale: const Locale('ja'),
            style: AppTextStyles.targetJa,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(word.meaningVi, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.s16),
          Text(
            l10n.readingPickBody,
            style: AppTextStyles.caption.copyWith(height: 1.5),
          ),
          const SizedBox(height: AppSpacing.s4),
          for (final r in word.readingChoices)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: false,
              button: true,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(r),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: _readingRowMinHeight,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      const CheckDot(state: CheckState.off),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Text(
                          r,
                          locale: const Locale('ja'),
                          style: AppTextStyles.hintJa,
                        ),
                      ),
                      if (r == word.reading)
                        Text(
                          l10n.readingPickCurrent,
                          style: AppTextStyles.caption,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
