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
import 'widgets/hint_card.dart';
import 'widgets/not_heard_status.dart';
import 'widgets/speech_fault_host.dart';
import 'widgets/session_done.dart';

/// Màn Luyện (design `Practice`, `Timed`, `Sentence`, `Fail*`, `Hint*`, `Session*`): đề bài, mic giữ để nói, Gợi ý; kết quả hiện tại chỗ.
/// Chỉ có Đóng, mic, Gợi ý — không Bỏ qua / Tiếp / tự đánh giá (R-CHAM-8); ngoại lệ duy nhất là nút
/// "Tôi đã nói đúng" trên màn trượt (R-CHAM-9).
class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key, this.onClose});

  /// Bấm Đóng (X) hoặc "Về Trang chủ" lúc hết phiên → về Trang chủ. Router truyền vào.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(practiceViewProvider);
    return SpeechFaultHost(
      child: Scaffold(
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
              if (view != null && view.sessionDone)
                Expanded(child: SessionDone(onBackHome: onClose))
              else if (view != null) ...[
                Expanded(
                  child: _Body(
                    view,
                    onReplay: () =>
                        ref.read(practiceProvider.notifier).replayModel(),
                    onClaimCorrect: () =>
                        ref.read(practiceProvider.notifier).claimCorrect(),
                    onVoiceHelp: () => showVoiceMissingSheet(context, ref),
                  ),
                ),
                _Footer(
                  view,
                  onHoldStart: () =>
                      ref.read(practiceProvider.notifier).holdStart(),
                  onHoldEnd: () =>
                      ref.read(practiceProvider.notifier).holdEnd(),
                  onHint: () => ref.read(practiceProvider.notifier).openHint(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(
    this.view, {
    this.onReplay,
    this.onClaimCorrect,
    this.onVoiceHelp,
  });

  final PracticeViewState view;
  final VoidCallback? onReplay;
  final VoidCallback? onClaimCorrect;
  final VoidCallback? onVoiceHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMeaning = view.promptKind == PromptKind.meaning;
    final phase = view.phase;
    final passed = phase == PracticePhase.passed;
    final hints = view.hints;
    final showHints = hints != null && !passed && !phase.isFail;
    final hasCard = passed || phase.isFail || showHints;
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
            isMeaning
                ? l10n.practicePromptMeaning
                : l10n.practicePromptSituation,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            view.prompt,
            style: isMeaning ? AppTextStyles.meaning : AppTextStyles.situation,
          ),
          if (showHints) ...[
            const SizedBox(height: AppSpacing.s28),
            HintCard(hints: hints, opened: view.hintsOpened),
          ],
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
              speakerPlaying: phase.playingModel && !view.noVoice,
              voiceAvailable: !view.noVoice,
              onVoiceHelp: view.voiceHelp ? onVoiceHelp : null,
              showClaimCorrect: phase.canClaimCorrect,
              footnote: switch (phase) {
                PracticePhase.failDone => l10n.practiceCardReturns,
                PracticePhase.failDoneLast ||
                PracticePhase.failClaimed => l10n.practiceCardTomorrow,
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
    final allHints = view.hintsOpened >= 3;
    final caption = view.lastCard
        ? l10n.practiceLastCardDone
        : switch (phase) {
            // Tầng 1 mở hết gợi ý → lần nói này là lần cuối (R-CHAM-7).
            PracticePhase.waiting when allHints && !view.timeLimited =>
              l10n.practiceLastTry,
            PracticePhase.waiting => l10n.practiceHoldToSpeak,
            PracticePhase.recognizing => l10n.practiceRecognizing,
            PracticePhase.listening ||
            PracticePhase.failRepeatListening => l10n.practiceListening,
            PracticePhase.passed ||
            PracticePhase.failDone ||
            PracticePhase.failDoneLast ||
            PracticePhase.failClaimed => l10n.practiceNextCard,
            PracticePhase.failTimeUp => l10n.practiceTimeUp,
            PracticePhase.failHintsUsedUp => l10n.practiceHintsUsedUp,
            PracticePhase.failPlayingModel => l10n.practicePlayingModel,
            PracticePhase.failAwaitRepeat when view.noVoice =>
              l10n.practiceReadThenRepeat,
            PracticePhase.failAwaitRepeat => l10n.practiceHoldToRepeat,
            PracticePhase.failRepeatMismatch => l10n.practiceRepeatMismatch,
          };
    // Vòng thời gian: tầng 2–3 lúc chờ/đang nghe (Timed); trượt vì hết giờ còn vòng rỗng (FailTimeout).
    // Kết quả đạt (Sentence) và các bước sau trượt không có vòng.
    final timed =
        !view.lastCard &&
        (phase == PracticePhase.failTimeUp ||
            (view.timeLimited &&
                (phase == PracticePhase.waiting ||
                    phase == PracticePhase.listening ||
                    phase == PracticePhase.recognizing)));
    final listening =
        phase == PracticePhase.listening ||
        phase == PracticePhase.failRepeatListening;
    final micEnabled =
        !view.lastCard &&
        phase != PracticePhase.recognizing &&
        (!phase.isFail || phase.micEnabledInFail);
    final mic = MicButton.practice(
      onHoldStart: onHoldStart,
      onHoldEnd: onHoldEnd,
      ring: micEnabled && !timed,
      listening: listening,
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
          // Không nghe được gì → báo nhẹ thay dòng chữ 3 giây (PracticeNotHeard / TimedNotHeard, R-CHAM-11).
          if (view.notHeard)
            NotHeardStatus(
              text: view.timeLimited && !phase.isFail
                  ? l10n.practiceNotHeardShort
                  : l10n.practiceNotHeard,
            )
          else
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
          // Không có Gợi ý sau khi trượt (design Fail*) và ở thẻ cuối (SessionLastCard).
          if (!phase.isFail && !view.lastCard) ...[
            SizedBox(height: timed ? AppSpacing.s16 : AppSpacing.s20),
            HintButton(
              opened: view.hintsOpened,
              // Tắt khi đang nghe / nhận dạng (PracticeListening) và khi đã mở đủ 3 (HintAll).
              onPressed: phase == PracticePhase.waiting && !allHints
                  ? onHint
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
