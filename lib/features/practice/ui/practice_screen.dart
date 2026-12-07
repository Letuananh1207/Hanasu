import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/fail_result_card.dart';
import '../../../core/widgets/header_icon_button.dart';
import '../../../core/widgets/hint_button.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/timer_ring.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../logic/practice_notifier.dart';
import '../logic/practice_view_state.dart';

/// Màn Luyện (design `Practice`, `Timed`, `Sentence`, `Fail*`): đề bài, mic giữ để nói, Gợi ý; kết quả hiện tại chỗ.
/// Chỉ có Đóng, mic, Gợi ý — không Bỏ qua / Tiếp / tự đánh giá (R-CHAM-8); ngoại lệ duy nhất là nút
/// "Tôi đã nói đúng" trên màn trượt (R-CHAM-9).
class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key, this.onClose});

  /// Bấm Đóng (X) → về Trang chủ. Router truyền vào.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(practiceViewProvider);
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
                  HeaderIconButton(
                    icon: AppIconKind.close,
                    semanticLabel: l10n.a11yClose,
                    color: AppColors.textPrimary,
                    onPressed: onClose,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s16),
                      child: AppProgressBar(value: view?.progress ?? 0),
                    ),
                  ),
                ],
              ),
            ),
            // Chưa có thẻ: trạng thái trống / hết phiên chưa có thiết kế — chỉ còn header.
            if (view != null) ...[
              Expanded(
                child: _Body(
                  view,
                  onReplay: () => ref.read(practiceProvider.notifier).replayModel(),
                  onClaimCorrect: () =>
                      ref.read(practiceProvider.notifier).claimCorrect(),
                ),
              ),
              _Footer(
                view,
                onHoldStart: () => ref.read(practiceProvider.notifier).holdStart(),
                onHoldEnd: () => ref.read(practiceProvider.notifier).holdEnd(),
                onHint: () => ref.read(practiceProvider.notifier).openHint(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.view, {this.onReplay, this.onClaimCorrect});

  final PracticeViewState view;
  final VoidCallback? onReplay;
  final VoidCallback? onClaimCorrect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMeaning = view.promptKind == PromptKind.meaning;
    final phase = view.phase;
    final passed = phase == PracticePhase.passed;
    final hasCard = passed || phase.isFail;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s28,
        0,
        AppSpacing.s28,
        hasCard ? AppSpacing.s24 : AppSpacing.s40,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMeaning ? l10n.practicePromptMeaning : l10n.practicePromptSituation,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            view.prompt,
            style: isMeaning ? AppTextStyles.meaning : AppTextStyles.situation,
          ),
          if (passed) ...[
            const SizedBox(height: AppSpacing.s28),
            ResultCard(
              sentence: view.sentence,
              highlightStart: view.highlightStart,
              highlightEnd: view.highlightEnd,
            ),
          ],
          if (phase.isFail) ...[
            const SizedBox(height: AppSpacing.s28),
            FailResultCard(
              onReplay: onReplay,
              onClaimCorrect: onClaimCorrect,
              target: view.target,
              reading: view.reading,
              mark: phase == PracticePhase.failClaimed
                  ? FailMark.claimed
                  : FailMark.failed,
              speakerPlaying: phase.playingModel,
              showClaimCorrect: phase.canClaimCorrect,
              footnote: switch (phase) {
                PracticePhase.failDone => l10n.practiceCardReturns,
                PracticePhase.failDoneLast ||
                PracticePhase.failClaimed =>
                  l10n.practiceCardTomorrow,
                _ => null,
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer(this.view, {this.onHoldStart, this.onHoldEnd, this.onHint});

  final PracticeViewState view;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final VoidCallback? onHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phase = view.phase;
    final caption = switch (phase) {
      PracticePhase.waiting => l10n.practiceHoldToSpeak,
      PracticePhase.listening ||
      PracticePhase.failRepeatListening =>
        l10n.practiceListening,
      PracticePhase.passed ||
      PracticePhase.failDone ||
      PracticePhase.failDoneLast ||
      PracticePhase.failClaimed =>
        l10n.practiceNextCard,
      PracticePhase.failTimeUp => l10n.practiceTimeUp,
      PracticePhase.failHintsUsedUp => l10n.practiceHintsUsedUp,
      PracticePhase.failPlayingModel => l10n.practicePlayingModel,
      PracticePhase.failAwaitRepeat => l10n.practiceHoldToRepeat,
      PracticePhase.failRepeatMismatch => l10n.practiceRepeatMismatch,
    };
    // Vòng thời gian: tầng 2–3 lúc chờ/đang nghe (Timed); trượt vì hết giờ còn vòng rỗng (FailTimeout).
    // Kết quả đạt (Sentence) và các bước sau trượt không có vòng.
    final timed = phase == PracticePhase.failTimeUp ||
        (view.timeLimited &&
            (phase == PracticePhase.waiting ||
                phase == PracticePhase.listening));
    final micEnabled = !phase.isFail || phase.micEnabledInFail;
    final mic = MicButton.practice(
      onHoldStart: onHoldStart,
      onHoldEnd: onHoldEnd,
      ring: micEnabled && !timed,
      enabled: micEnabled,
      semanticLabel: l10n.practiceHoldToSpeak,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        0,
        AppSpacing.s20,
        AppSpacing.s48,
      ),
      child: Column(
        children: [
          Text(caption, style: AppTextStyles.caption),
          SizedBox(height: timed ? AppSpacing.s16 : AppSpacing.s20),
          if (timed)
            TimerRing(
              remaining: phase == PracticePhase.failTimeUp
                  ? 0
                  : view.timeRemaining,
              semanticLabel: l10n.a11yTimeLeft,
              child: mic,
            )
          else
            mic,
          // Không có Gợi ý sau khi trượt (design Fail*).
          if (!phase.isFail) ...[
            SizedBox(height: timed ? AppSpacing.s16 : AppSpacing.s20),
            // Nội dung gợi ý đã mở: chờ thiết kế (docs/phieu_thiet_ke/2026-12-07-goi-y-da-mo.md).
            HintButton(onPressed: onHint),
          ],
        ],
      ),
    );
  }
}
