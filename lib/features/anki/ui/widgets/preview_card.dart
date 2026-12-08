import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../data/models/anki_note.dart';

/// Từ đích trên thẻ mẫu: Noto Sans JP 24/500, lh 1.3 (cỡ của `situation`).
final _targetStyle = AppTextStyles.situation.copyWith(
  fontFamily: AppFonts.japanese,
  fontFamilyFallback: const [],
  fontWeight: FontWeight.w500,
  fontVariations: const [FontVariation('wght', 500)],
  letterSpacing: 0,
  height: 1.3,
);

/// Thẻ mẫu (design `AnkiMapping`): một thẻ thật theo cách ghép đang chọn, đã bỏ HTML (R-VAO-5).
class PreviewCard extends StatelessWidget {
  const PreviewCard({super.key, required this.note});

  final AnkiNote note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.ankiPreviewLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.ankiPreviewLabel, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s10,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(note.target, style: _targetStyle),
                if (note.reading.isNotEmpty)
                  Text(
                    note.reading,
                    style: AppTextStyles.body.copyWith(
                      fontFamily: AppFonts.japanese,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(note.meaningVi, style: AppTextStyles.bodyStrong),
            if (note.situationsVi.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              for (final (i, s) in note.situationsVi.indexed)
                Text(
                  '${i + 1}. $s',
                  style: AppTextStyles.caption.copyWith(height: 1.5),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
