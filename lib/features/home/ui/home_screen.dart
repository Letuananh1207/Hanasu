import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/header_icon_button.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../logic/home_providers.dart';

/// Trang chủ (design `Main`): số từ cần nói hôm nay + nút mic "Bắt đầu".
/// Không thống kê, không chuỗi ngày, không thanh tab (SPEC §1, §7).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onStart});

  /// Bấm "Bắt đầu". Router truyền vào để mở màn Luyện.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(dueTodayCountProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s20,
                AppSpacing.s20,
                AppSpacing.s8,
              ),
              child: Row(
                children: [
                  const AppLogo(),
                  const SizedBox(width: AppSpacing.s10),
                  Text(l10n.appTitle, style: AppTextStyles.brand),
                  const Spacer(),
                  // Màn Cài đặt chưa có thiết kế — phiếu docs/phieu_thiet_ke/2026-12-07-cai-dat.md.
                  HeaderIconButton(
                    icon: AppIconKind.more,
                    semanticLabel: l10n.a11ySettings,
                    color: AppColors.textSecondary,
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
                  AppSpacing.s80,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$count', style: AppTextStyles.count),
                    const SizedBox(height: AppSpacing.s8),
                    Text(l10n.homeCountLabel, style: AppTextStyles.bodyLarge),
                    const SizedBox(height: AppSpacing.s40),
                    _StartButton(label: l10n.homeStart, onTap: onStart),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút mic + nhãn "Bắt đầu" là một vùng bấm (design: thẻ `<a>` bao cả hai).
class _StartButton extends StatelessWidget {
  const _StartButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MicButton.home(),
            const SizedBox(height: AppSpacing.s14),
            Text(label, style: AppTextStyles.button),
          ],
        ),
      ),
    );
  }
}
