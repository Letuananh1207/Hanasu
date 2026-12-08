import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/action_footer.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/sheet_buttons.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// Hết phiên (design `SessionDone`, R-PHIEN-2): vòng đen có dấu tích · "Xong hôm nay" · "Hẹn gặp lại ngày mai." và nút
/// về Trang chủ. Không số liệu, không tự về (SPEC §7).
class SessionDone extends StatelessWidget {
  const SessionDone({super.key, this.onBackHome});

  final VoidCallback? onBackHome;

  /// Cỡ dấu tích trong vòng 64.
  static const _tickSize = 28.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s28,
              0,
              AppSpacing.s28,
              AppSpacing.s40,
            ),
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSizes.messageIcon,
                      height: AppSizes.messageIcon,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.textPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const AppIcon(
                        AppIcons.check,
                        size: _tickSize,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      l10n.sessionDoneTitle,
                      style: AppTextStyles.meaning,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      l10n.sessionDoneBody,
                      style: AppTextStyles.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Nút đen cùng chỗ với mic (tâm y 676, design `Layout`).
        ActionFooter(
          anchor: AppSizes.buttonHeight / 2,
          primary: PrimaryButton(
            label: l10n.sessionBackHome,
            onPressed: onBackHome,
            fitContent: true,
          ),
        ),
      ],
    );
  }
}
