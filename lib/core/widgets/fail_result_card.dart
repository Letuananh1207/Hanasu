import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';
import 'motion.dart';
import 'playing_speaker.dart';
import 'result_card.dart';

/// Icon loa gạch nhỏ ở hàng "Cách thêm" (design: 16 — không có token riêng).
const _noteIcon = 16.0;

/// Dấu trong thẻ kết quả trượt.
enum FailMark {
  /// "Chưa đạt": vòng đen, gạch ngang trắng.
  failed,

  /// "Đã ghi nhận" (sau "Tôi đã nói đúng"): vòng đen, dấu tích trắng — không xanh, chỉ đạt thật mới dùng `success`.
  claimed,
}

/// Thẻ kết quả trượt (design: Fail*): từ đích + cách đọc + nút loa; dấu Chưa đạt / Đã ghi nhận,
/// (tuỳ) nút chữ "Tôi đã nói đúng" (R-CHAM-9); (tuỳ) dòng cuối. Máy không có giọng đọc (FailNoVoice, R-CHAM-12): loa tắt,
/// (tuỳ) hàng "Máy chưa có giọng đọc tiếng Nhật. Cách thêm".
class FailResultCard extends StatelessWidget {
  const FailResultCard({
    super.key,
    required this.target,
    required this.reading,
    this.mark = FailMark.failed,
    this.speakerPlaying = false,
    this.onReplay,
    this.showClaimCorrect = false,
    this.onClaimCorrect,
    this.footnote,
    this.voiceAvailable = true,
    this.onVoiceHelp,
    this.readingChoices = const [],
    this.readingChosen,
    this.onChooseReading,
  });

  /// Từ đích tiếng Nhật.
  final String target;

  /// Cách đọc (kana).
  final String reading;
  final FailMark mark;

  /// Đang phát âm mẫu → nút loa nền đen.
  final bool speakerPlaying;
  final VoidCallback? onReplay;

  /// Hiện nút "Tôi đã nói đúng" — chỉ ở các trạng thái trượt cho phép (design screen_specs "Kết quả trượt").
  final bool showClaimCorrect;
  final VoidCallback? onClaimCorrect;

  /// Dòng cuối thẻ ("gặp lại trong phiên" / "gặp lại vào ngày mai"); null = không có.
  final String? footnote;

  /// false → nút loa tắt (nền `track`, loa gạch).
  final bool voiceAvailable;

  /// Có → hàng "Cách thêm" cuối thẻ, bấm mở khay VoiceMissing.
  final VoidCallback? onVoiceHelp;

  /// Hỏi cách đọc lần đầu khi trượt (FailReading*, R-VAO-7): có [readingChoices] → bỏ dòng cách đọc, hiện khối hỏi;
  /// chưa chọn ([readingChosen] null) thì chưa có nút loa (âm mẫu phụ thuộc cách đọc).
  final List<String> readingChoices;
  final String? readingChosen;
  final ValueChanged<String>? onChooseReading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asking = readingChoices.isNotEmpty;
    final speaker = asking && readingChosen == null
        ? null
        : voiceAvailable
        ? _SpeakerButton(
            playing: speakerPlaying,
            semanticLabel: l10n.a11yReplayModel,
            onPressed: onReplay,
          )
        : _SpeakerOff(semanticLabel: l10n.a11yNoVoice);
    return Semantics(
      container: true,
      label: l10n.a11yResult,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target,
                        style: AppTextStyles.targetJa,
                        locale: const Locale('ja'),
                      ),
                      if (!asking) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          reading,
                          style: AppTextStyles.body.copyWith(
                            fontFamily: AppFonts.japanese,
                          ),
                          locale: const Locale('ja'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                // Nút loa hiện sau khi chọn cách đọc: mờ vào (Motion #11).
                FadeSwitcher(child: speaker ?? const SizedBox.shrink()),
              ],
            ),
            if (asking) ...[
              const SizedBox(height: AppSpacing.s12),
              ReadingAsk(
                choices: readingChoices,
                chosen: readingChosen,
                onChoose: onChooseReading,
              ),
            ],
            const SizedBox(height: AppSpacing.s12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FailBadge(
                        mark: mark,
                        label: mark == FailMark.failed
                            ? l10n.practiceFailed
                            : l10n.practiceClaimed,
                      ),
                    ),
                  ),
                  if (showClaimCorrect) ...[
                    const SizedBox(width: AppSpacing.s12),
                    _ClaimCorrectButton(
                      label: l10n.practiceClaimCorrect,
                      onPressed: onClaimCorrect,
                    ),
                  ],
                ],
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: AppSpacing.s12),
              Text(footnote!, style: AppTextStyles.caption),
            ],
            if (onVoiceHelp != null) ...[
              const SizedBox(height: AppSpacing.s12),
              _VoiceHelpRow(
                note: l10n.noVoiceNote,
                link: l10n.noVoiceHowTo,
                onTap: onVoiceHelp!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dấu "Chưa đạt" / "Đã ghi nhận": vòng 22 `textPrimary`, icon trắng 14, chữ `bodyStrong`. Không dùng màu `success*`.
class FailBadge extends StatelessWidget {
  const FailBadge({super.key, required this.mark, required this.label});

  final FailMark mark;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.badge,
          height: AppSizes.badge,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.textPrimary,
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            mark == FailMark.failed ? AppIcons.minus : AppIcons.check,
            size: 14,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(child: Text(label, style: AppTextStyles.bodyStrong)),
      ],
    );
  }
}

/// Nút loa 44 tròn: đang phát → nền `textPrimary`, icon `onPrimary`; nghỉ → nền `background`, viền `border`.
class _SpeakerButton extends StatelessWidget {
  const _SpeakerButton({
    required this.playing,
    required this.semanticLabel,
    this.onPressed,
  });

  final bool playing;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: playing ? AppColors.textPrimary : AppColors.background,
        shape: CircleBorder(
          side: playing
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppSizes.touchMin,
            child: Center(
              child: playing
                  ? const PlayingSpeaker()
                  : const AppIcon(
                      AppIcons.volume,
                      size: AppSizes.iconHeader,
                      color: AppColors.textPrimary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút loa tắt khi máy không có giọng đọc tiếng Nhật: nền `track`, loa gạch `textSecondary`, không bấm được.
class _SpeakerOff extends StatelessWidget {
  const _SpeakerOff({required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: false,
      label: semanticLabel,
      child: Container(
        width: AppSizes.touchMin,
        height: AppSizes.touchMin,
        decoration: const BoxDecoration(
          color: AppColors.track,
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: AppIcon(
            AppIcons.volumeOff,
            size: AppSizes.iconHeader,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Hàng cuối thẻ: viền trên `border`, cao ≥ 44, loa gạch 16 + ghi chú `caption` + liên kết 500 `textPrimary` gạch chân.
class _VoiceHelpRow extends StatelessWidget {
  const _VoiceHelpRow({
    required this.note,
    required this.link,
    required this.onTap,
  });

  final String note;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final linkStyle = AppTextStyles.caption.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w500,
      fontVariations: const [FontVariation('wght', 500)],
      decoration: TextDecoration.underline,
      decorationColor: AppColors.textPrimary,
    );
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.touchMin),
          padding: const EdgeInsets.only(top: AppSpacing.s4),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const AppIcon(
                AppIcons.volumeOff,
                size: _noteIcon,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppTextStyles.caption,
                    children: [
                      TextSpan(text: '$note '),
                      TextSpan(text: link, style: linkStyle),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nút chữ nhỏ "Tôi đã nói đúng": `caption`, gạch chân cách 3, không nền/viền, cao 44.
class _ClaimCorrectButton extends StatelessWidget {
  const _ClaimCorrectButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.touchMin,
          child: Center(
            // Gạch chân cách chữ 3: đẩy chữ lên bằng bóng chữ, gạch chân dưới phần trong suốt.
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.transparent,
                shadows: const [
                  Shadow(color: AppColors.textSecondary, offset: Offset(0, -3)),
                ],
                decoration: TextDecoration.underline,
                decorationColor: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
