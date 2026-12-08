import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/perf_probe.dart';
import '../../../core/widgets/action_footer.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/header_icon_button.dart';
import '../../../core/widgets/message_block.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sheet_buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../logic/home_providers.dart';
import 'widgets/sync_failed_banner.dart';

/// Khung vòng xoay khi đồng bộ lần đầu cao 64 (design `HomeSyncing`) — bằng vòng icon khối thông báo.
const _syncingBox = AppSizes.messageIcon;

/// Ghi chú dưới số 0 rộng tối đa 300 (design `HomeEmpty`).
const _emptyNoteWidth = 300.0;

/// Trang chủ (design `Main`, `HomeEmpty`, `HomeSyncing`, `HomeNotConnected`, `HomeSyncFailed`, `HomeReadError`):
/// số từ cần nói hôm nay + nút mic "Bắt đầu". Không thống kê, không chuỗi ngày, không thanh tab, không nút Đồng bộ
/// (SPEC §1, §7, R-VAO-3).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    this.onStart,
    this.onSettings,
    this.onConnect,
    this.onRetrySync,
  });

  /// Bấm "Bắt đầu". Router truyền vào để mở màn Luyện.
  final VoidCallback? onStart;

  /// Bấm ba chấm → khay Cài đặt (design `Settings`). Router truyền vào — khay thuộc tính năng `anki`.
  final void Function(BuildContext context)? onSettings;

  /// "Kết nối Anki" (`HomeNotConnected`) và dải lỗi đồng bộ (`HomeSyncFailed`) → khay Kết nối Anki.
  final void Function(BuildContext context)? onConnect;

  /// "Thử lại" (`HomeReadError`) → đồng bộ lại.
  final VoidCallback? onRetrySync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(homeViewProvider);
    final count = ref.watch(dueTodayCountProvider);
    final syncFailed = ref.watch(homeSyncFailedProvider);

    final startEnabled = count != null && count > 0 && onStart != null;
    // Phần giữa (căn giữa giữa header và footer) · nút chính ở footer, tâm y 676 (design `Layout`, 2026-12-08.10).
    final (List<Widget> main, Widget primary, double anchor) = switch (view) {
      HomeView.notConnected => (
        [
          MessageBlock(
            icon: AppIcons.cards,
            title: l10n.homeConnectTitle,
            body: l10n.homeConnectBody,
            padding: EdgeInsets.zero,
          ),
        ],
        PrimaryButton(
          label: l10n.ankiTitle,
          fitContent: true,
          onPressed: onConnect == null ? null : () => onConnect!(context),
        ),
        AppSizes.buttonHeight / 2,
      ),
      HomeView.readError => (
        [
          MessageBlock(
            icon: AppIcons.alert,
            title: l10n.ankiErrorTitle,
            body: l10n.homeReadErrorBody,
            padding: EdgeInsets.zero,
          ),
        ],
        PrimaryButton(
          label: l10n.ankiRetry,
          fitContent: true,
          onPressed: onRetrySync,
        ),
        AppSizes.buttonHeight / 2,
      ),
      HomeView.syncing => (
        [
          Semantics(
            liveRegion: true,
            child: Column(
              children: [
                const SizedBox(
                  height: _syncingBox,
                  child: Center(child: LoadingSpinner()),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(l10n.homeSyncing, style: AppTextStyles.bodyLarge),
              ],
            ),
          ),
        ],
        _StartButton(label: l10n.homeStart, onTap: null),
        AppSizes.micHome / 2,
      ),
      HomeView.words => (
        [
          Column(
            children: [
              // Đang đọc số: giữ chỗ, không hiện số (R-TN-3).
              Text(count == null ? '' : '$count', style: AppTextStyles.count),
              const SizedBox(height: AppSpacing.s8),
              Text(l10n.homeCountLabel, style: AppTextStyles.bodyLarge),
            ],
          ),
          if (count == 0)
            Transform.translate(
              // design: margin-top -16 so với gap 40.
              offset: const Offset(0, -AppSpacing.s16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _emptyNoteWidth),
                child: Text(
                  l10n.homeEmptyNote,
                  style: AppTextStyles.caption.copyWith(height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
        _StartButton(
          label: l10n.homeStart,
          onTap: !startEnabled
              ? null
              : () {
                  ref.read(perfProbeProvider).start('open');
                  onStart!();
                },
        ),
        AppSizes.micHome / 2,
      ),
    };

    return Scaffold(
      // Đáy: footer tự tính từ đáy màn (mốc thiết kế đã gồm thanh home).
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSizes.headerTop,
                AppSpacing.s20,
                AppSpacing.s8,
              ),
              child: Row(
                children: [
                  const AppLogo(),
                  const SizedBox(width: AppSpacing.s10),
                  Text(l10n.appTitle, style: AppTextStyles.brand),
                  const Spacer(),
                  HeaderIconButton(
                    icon: AppIcons.more,
                    semanticLabel: l10n.a11ySettings,
                    color: AppColors.textSecondary,
                    onPressed: onSettings == null
                        ? null
                        : () => onSettings!(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s32,
                  0,
                  AppSpacing.s32,
                  AppSpacing.s40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (i, w) in main.indexed) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.s40),
                      w,
                    ],
                  ],
                ),
              ),
            ),
            ActionFooter(primary: primary, anchor: anchor),
            if (syncFailed)
              SyncFailedBanner(
                text: l10n.homeSyncFailed,
                onTap: onConnect == null ? null : () => onConnect!(context),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nút mic + nhãn "Bắt đầu" là một vùng bấm (design: thẻ `<a>` bao cả hai). [onTap] null → mic tắt, nhãn xám
/// (giữ chỗ, bố cục không nhảy — `HomeEmpty`, `HomeSyncing`).
class _StartButton extends StatelessWidget {
  const _StartButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MicButton.home(enabled: enabled),
            const SizedBox(height: AppSpacing.s14),
            Text(
              label,
              style: AppTextStyles.button.copyWith(
                color: enabled
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
