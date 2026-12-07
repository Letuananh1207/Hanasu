import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../logic/anki_setup_notifier.dart';
import 'anki_sheet.dart';

/// Icon ô vuông dòng Cài đặt (design: 40 × 40, icon 22, chevron 20 — không có token riêng).
const _rowIconBox = 40.0;
const _chevron = 20.0;

/// Khay Cài đặt (design `Settings`, 2026-12-08.1): khay thấp trên Trang chủ, một dòng duy nhất "Kết nối Anki".
Future<void> showSettingsSheet(BuildContext context) => showAppSheet<void>(
      context,
      height: AppSheetHeight.low,
      builder: (_) => const SettingsSheet(),
    );

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connected = ref.watch(ankiConnectedProvider).value ?? false;
    return AppSheetFrame(
      title: l10n.settingsTitle,
      closeLabel: l10n.a11yClose,
      expand: false,
      body: Semantics(
        button: true,
        child: InkWell(
          onTap: () {
            final navigator = Navigator.of(context);
            final home = navigator.context;
            navigator.pop();
            showAnkiSheet(home);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchMin + AppSpacing.s20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s16, 0),
              child: Row(
                children: [
                  Container(
                    width: _rowIconBox,
                    height: _rowIconBox,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.field),
                    ),
                    child: const Center(
                      child: AppIcon(
                        AppIconKind.cards,
                        size: AppSizes.iconHeader,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.ankiTitle, style: AppTextStyles.button),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          connected ? l10n.ankiStatusConnected : l10n.ankiStatusNotConnected,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const AppIcon(
                    AppIconKind.chevronRight,
                    size: _chevron,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
