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
import 'daily_minutes_section.dart';
import 'words_sheet.dart';

/// Icon ô vuông dòng Cài đặt (design: 40 × 40, icon 22, chevron 20 — không có token riêng).
const _rowIconBox = 40.0;
const _chevron = 20.0;

/// Khay Cài đặt (design `Settings`, 2026-12-08.1; phút luyện mỗi ngày 2026-12-08.7): khay thấp trên Trang chủ —
/// dòng "Kết nối Anki", dòng "Từ chờ vào app" (2026-12-08.8), đường kẻ, phần chọn phút.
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
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SettingsRow(
            icon: AppIcons.cards,
            title: l10n.ankiTitle,
            status: connected
                ? l10n.ankiStatusConnected
                : l10n.ankiStatusNotConnected,
            open: showAnkiSheet,
          ),
          // Thiết kế 2026-12-08.8 (`SettingsWords`): chỉ một dòng chữ, không trạng thái, không số đếm.
          _SettingsRow(
            icon: AppIcons.list,
            title: l10n.wordsTitle,
            open: showWordsSheet,
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s8,
              AppSpacing.s20,
              0,
            ),
            color: AppColors.border,
          ),
          DailyMinutesSection(connected: connected),
        ],
      ),
    );
  }
}

/// Dòng trong khay Cài đặt: ô icon 40 · tiêu đề (+ trạng thái) · chevron. Bấm → đóng Cài đặt, mở [open] trên Trang chủ.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.open,
    this.status,
  });

  final AppIcons icon;
  final String title;
  final String? status;
  final Future<void> Function(BuildContext home) open;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () {
          final navigator = Navigator.of(context);
          final home = navigator.context;
          navigator.pop();
          open(home);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.touchMin + AppSpacing.s20,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              0,
              AppSpacing.s16,
              0,
            ),
            child: Row(
              children: [
                Container(
                  width: _rowIconBox,
                  height: _rowIconBox,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                  child: Center(
                    child: AppIcon(
                      icon,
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
                      Text(title, style: AppTextStyles.button),
                      if (status case final status?) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(status, style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                ),
                const AppIcon(
                  AppIcons.chevronRight,
                  size: _chevron,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
