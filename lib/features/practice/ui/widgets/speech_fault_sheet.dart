import 'package:flutter/material.dart';

import '../../../../core/speech/speech.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/message_block.dart';
import '../../../../core/widgets/sheet_buttons.dart';
import '../../../../core/widgets/step_list.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// Khay nào trên màn Luyện (design 2026-12-08.4): 3 lỗi cố định + khay hướng dẫn thêm giọng đọc.
enum SpeechHelp { micDenied, micBlocked, sttMissing, voiceMissing }

SpeechHelp helpFor(SpeechFault fault) => switch (fault) {
  SpeechFault.micDenied => SpeechHelp.micDenied,
  SpeechFault.micBlocked => SpeechHelp.micBlocked,
  SpeechFault.sttMissing => SpeechHelp.sttMissing,
};

/// Nội dung khay lỗi: khối thông báo + (tuỳ) danh sách bước; footer nút chính + nút chữ.
/// Đóng / nút chữ "Để sau" → đóng khay (không bỏ qua thẻ, R-CHAM-13). "Thử lại" (SttMissing) không đóng khay.
class SpeechFaultSheet extends StatelessWidget {
  const SpeechFaultSheet({
    super.key,
    required this.help,
    required this.onPrimary,
    this.onRetry,
  });

  final SpeechHelp help;

  /// Nút chính: cho phép micro / mở cài đặt.
  final VoidCallback onPrimary;

  /// SttMissing: "Thử lại" (kiểm lại).
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, title, body, steps, primary) = switch (help) {
      SpeechHelp.micDenied => (
        AppIconKind.micOff,
        l10n.micDeniedTitle,
        l10n.micDeniedBody,
        const <String>[],
        l10n.micAllow,
      ),
      SpeechHelp.micBlocked => (
        AppIconKind.micOff,
        l10n.micBlockedTitle,
        l10n.micBlockedBody,
        [l10n.micBlockedStep1, l10n.micBlockedStep2, l10n.micBlockedStep3],
        l10n.ankiOpenAppSettings,
      ),
      SpeechHelp.sttMissing => (
        AppIconKind.wave,
        l10n.sttMissingTitle,
        l10n.sttMissingBody,
        [l10n.sttMissingStep1, l10n.sttMissingStep2, l10n.sttMissingStep3],
        l10n.sttOpenSettings,
      ),
      SpeechHelp.voiceMissing => (
        AppIconKind.speaker,
        l10n.voiceMissingTitle,
        l10n.voiceMissingBody,
        [
          l10n.voiceMissingStep1,
          l10n.voiceMissingStep2,
          l10n.voiceMissingStep3,
        ],
        l10n.voiceOpenSettings,
      ),
    };
    final secondary = help == SpeechHelp.sttMissing
        ? TextLinkButton(label: l10n.ankiRetry, onPressed: onRetry)
        : TextLinkButton(
            label: l10n.micLater,
            onPressed: () => Navigator.of(context).maybePop(),
          );
    return AppSheetFrame(
      closeLabel: l10n.a11yClose,
      expand: false,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s28,
          0,
          AppSpacing.s28,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MessageBlock(
              icon: icon,
              title: title,
              body: body,
              padding: EdgeInsets.zero,
            ),
            if (steps.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              StepList(steps: steps),
            ],
          ],
        ),
      ),
      footer: [
        PrimaryButton(label: primary, onPressed: onPrimary),
        Center(child: secondary),
      ],
    );
  }
}
