import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/sheet_buttons.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/anki_setup_state.dart';

/// Dấu tích trong vòng "đã kết nối" (design: 14).
const _tickSize = 14.0;

/// Đã kết nối (design `AnkiConnected`): deck, cách ghép, 2 dòng thông tin. Không nút Đồng bộ (R-VAO-3), không số
/// thẻ (SPEC §7).
class AnkiConnectedView extends StatelessWidget {
  const AnkiConnectedView({
    super.key,
    required this.state,
    required this.onChangeDecks,
    required this.onChangeMapping,
  });

  final SetupConnected state;
  final VoidCallback onChangeDecks;
  final VoidCallback onChangeMapping;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line = AppTextStyles.body.copyWith(
      color: AppColors.textPrimary,
      height: 1.5,
    );
    final dim = AppTextStyles.body.copyWith(height: 1.5);
    return AppSheetBody(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.s4,
            bottom: AppSpacing.s8,
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.badge,
                height: AppSizes.badge,
                decoration: const BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: AppIcon(
                    AppIcons.check,
                    size: _tickSize,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.ankiConnected, style: AppTextStyles.bodyStrong),
            ],
          ),
        ),
        _Block(
          heading: l10n.ankiDecksHeading,
          action: l10n.ankiChangeDecks,
          onAction: onChangeDecks,
          lines: [
            for (final d in state.config.deckNames)
              Text.rich(
                TextSpan(
                  style: line,
                  children: [
                    TextSpan(text: d),
                    if (state.parentDecks.contains(d))
                      TextSpan(
                        text: ' ${l10n.ankiIncludesChildren}',
                        style: dim,
                      ),
                  ],
                ),
              ),
          ],
        ),
        _Block(
          heading: l10n.ankiMappingHeading,
          action: l10n.ankiChangeMapping,
          onAction: onChangeMapping,
          lines: [
            for (final t in state.noteTypes)
              Text.rich(
                TextSpan(
                  style: line,
                  children: [
                    TextSpan(text: t.name),
                    TextSpan(
                      text: switch (state.config.mappings[t.id]) {
                        final m? =>
                          ' · ${[m.target, m.meaningVi, ?m.reading, ...m.situations].join(', ')}',
                        null => ' · ${l10n.ankiNoteTypeUnmapped}',
                      },
                      style: dim,
                    ),
                  ],
                ),
              ),
          ],
        ),
        _Info(icon: AppIcons.sync, text: l10n.ankiAutoSync),
        _Info(icon: AppIcons.cards, text: l10n.ankiMatureOnly),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.heading,
    required this.action,
    required this.onAction,
    required this.lines,
  });

  final String heading;
  final String action;
  final VoidCallback onAction;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    heading,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              TextLinkButton(label: action, onPressed: onAction, strong: true),
            ],
          ),
          for (final l in lines) ...[const SizedBox(height: AppSpacing.s8), l],
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: AppIcon(
            icon,
            size: AppSizes.iconHint,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(
          child: Text(text, style: AppTextStyles.caption.copyWith(height: 1.5)),
        ),
      ],
    );
  }
}
