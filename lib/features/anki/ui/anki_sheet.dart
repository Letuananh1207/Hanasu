import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/message_block.dart';
import '../../../core/widgets/sheet_buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../logic/anki_setup_notifier.dart';
import '../logic/anki_setup_state.dart';
import 'widgets/anki_connected_view.dart';
import 'widgets/anki_decks_view.dart';
import 'widgets/anki_mapping_view.dart';

/// Mở khay Kết nối Anki (design `Anki*`, 2026-12-08.1): khay cao trên Trang chủ. Đóng giữa chừng → không lưu.
Future<void> showAnkiSheet(BuildContext context) => showAppSheet<void>(
      context,
      height: AppSheetHeight.tall,
      builder: (_) => const AnkiSheet(),
    );

class AnkiSheet extends ConsumerWidget {
  const AnkiSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(ankiSetupProvider);
    final n = ref.read(ankiSetupProvider.notifier);

    AppSheetFrame frame(Widget body, {SetupStep? step, List<Widget>? footer}) =>
        AppSheetFrame(
          title: l10n.ankiTitle,
          subtitle: switch (step) {
            SetupStep.decks => l10n.ankiStepDecks,
            SetupStep.fields => l10n.ankiStepFields,
            null => null,
          },
          closeLabel: l10n.a11yClose,
          body: body,
          footer: footer,
        );

    Widget message(AppIconKind icon, String title, String body) => Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s8,
            AppSpacing.s20,
            AppSpacing.s24,
          ),
          child: Center(
            child: SingleChildScrollView(
              child: MessageBlock(icon: icon, title: title, body: body),
            ),
          ),
        );

    return switch (state) {
      SetupUnsupported() => frame(
          message(AppIconKind.phone, l10n.ankiIosTitle, l10n.ankiIosBody),
          footer: [
            PrimaryButton(
              label: l10n.ankiGotIt,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      SetupNotInstalled() => frame(
          message(AppIconKind.cards, l10n.ankiNotInstalledTitle, l10n.ankiNotInstalledBody),
          footer: [
            PrimaryButton(label: l10n.ankiOpenPlayStore, onPressed: n.openStore),
            TextLinkButton(label: l10n.ankiCheckAgain, onPressed: n.start),
          ],
        ),
      SetupNeedsPermission() => frame(
          message(AppIconKind.lock, l10n.ankiPermissionTitle, l10n.ankiPermissionBody),
          footer: [PrimaryButton(label: l10n.ankiAllow, onPressed: n.allow)],
        ),
      SetupPermissionDenied() => frame(
          message(AppIconKind.lock, l10n.ankiDeniedTitle, l10n.ankiDeniedBody),
          footer: [
            PrimaryButton(label: l10n.ankiOpenAppSettings, onPressed: n.openAppSettings),
            TextLinkButton(label: l10n.ankiRetry, onPressed: n.start),
          ],
        ),
      SetupLoading(:final step) => frame(
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const LoadingSpinner(),
                  const SizedBox(height: AppSpacing.s16),
                  Text(l10n.ankiLoading, style: AppTextStyles.caption),
                ],
              ),
            ),
          ),
          step: step ?? SetupStep.decks,
        ),
      SetupError(:final step) => frame(
          message(AppIconKind.warning, l10n.ankiErrorTitle, l10n.ankiErrorBody),
          step: step,
          footer: [PrimaryButton(label: l10n.ankiRetry, onPressed: n.retry)],
        ),
      final SetupDecks s => frame(
          AnkiDecksView(state: s, onToggle: n.toggleDeck),
          step: SetupStep.decks,
          footer: [
            PrimaryButton(
              label: l10n.ankiContinue,
              onPressed: s.canContinue ? n.continueToFields : null,
            ),
          ],
        ),
      final SetupMapping s => frame(
          AnkiMappingView(state: s, notifier: n),
          step: SetupStep.fields,
          footer: [PrimaryButton(label: l10n.ankiSave, onPressed: n.save)],
        ),
      final SetupConnected s => frame(
          AnkiConnectedView(
            state: s,
            onChangeDecks: n.changeDecks,
            onChangeMapping: n.changeMapping,
          ),
        ),
    };
  }
}
