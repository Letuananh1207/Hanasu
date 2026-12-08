import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/select_row.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/anki_setup_state.dart';

/// Bước 1 · Chọn deck (design `AnkiDecksEmpty`, `AnkiDecks`). Không hiện số thẻ (SPEC §7).
class AnkiDecksView extends StatelessWidget {
  const AnkiDecksView({super.key, required this.state, required this.onToggle});

  final SetupDecks state;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      children: [
        Text(
          l10n.ankiDecksIntro,
          style: AppTextStyles.body.copyWith(height: 1.5),
        ),
        Semantics(
          label: l10n.ankiDecksHeading,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final d in state.decks)
                SelectRow(
                  title: d.label,
                  indent: AppSpacing.s34 * d.depth,
                  state: state.selected.contains(d.name)
                      ? CheckState.on
                      : state.isIncluded(d.name)
                      ? CheckState.inherited
                      : CheckState.off,
                  subtitle: state.selected.contains(d.name) && d.childCount > 0
                      ? l10n.ankiDeckChildren(d.childCount)
                      : null,
                  onTap: () => onToggle(d.name),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
