import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/action_footer.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/fail_result_card.dart';
import '../../../core/widgets/header_icon_button.dart';
import '../../../core/widgets/hint_button.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/motion.dart';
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
        // Đáy: footer tự tính từ đáy màn (mốc thiết kế đã gồm thanh home, design `Layout`).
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
                    HeaderIconButton(
                      icon: AppIcons.close,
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
                  // Sang thẻ kế: đề cũ lùi trái, đề mới vào từ phải (design Motion #2).
                  child: CardSwitcher(
                    turn: view.turn,
                    child: _Body(
                      view,
                      onReplay: () =>
                          ref.read(practiceProvider.notifier).replayModel(),
                      onClaimCorrect: () =>
                          ref.read(practiceProvider.notifier).claimCorrect(),
                      onVoiceHelp: () => showVoiceMissingSheet(context, ref),
                      onChooseReading: (r) =>
                          ref.read(practiceProvider.notifier).chooseReading(r),
                    ),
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
    this.onChooseReading,
  });

  final PracticeViewState view;
  final ValueChanged<String>? onChooseReading;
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
    // Đề neo cố định dưới header (design `Layout`, 2026-12-08.10): thẻ kết quả / gợi ý mọc xuống, đề không nhảy.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s28,
        AppSizes.contentTop,
        AppSpacing.s28,
        AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (view.promptKind) {
            PromptKind.meaning => l10n.practicePromptMeaning,
            PromptKind.situation => l10n.practicePromptSituation,
            // Tầng 3 không tình huống: nghĩa ở cỡ chữ tình huống (TimedNoSituation, R-CHAM-1).
            PromptKind.sentence => l10n.practicePromptNoSituation,
          }, style: AppTextStyles.body),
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
            // Thẻ kết quả mờ vào + lên (design Motion #6).
            FadeSlideIn(
              child: ResultCard(
                sentence: view.sentence,
                highlightStart: view.highlightStart,
                highlightEnd: view.highlightEnd,
                target: view.target,
                readingChoices: view.readingChoices,
                readingChosen: view.readingChosen,
                onChooseReading: onChooseReading,
              ),
            ),
          ],
          if (phase.isFail) ...[
            const SizedBox(height: AppSpacing.s28),
            FadeSlideIn(
              child: FailResultCard(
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
                readingChoices: view.readingChoices,
                readingChosen: view.readingChosen,
                onChooseReading: onChooseReading,
                footnote: switch (phase) {
                  PracticePhase.failDone => l10n.practiceCardReturns,
                  PracticePhase.failDoneLast ||
                  PracticePhase.failClaimed => l10n.practiceCardTomorrow,
                  _ => null,
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Báo nhẹ mờ về dòng thường (design Motion #10).
const _statusFadeBack = Duration(milliseconds: 200);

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
    final caption = view.awaitingReading
        ? (phase.isFail
              ? l10n.practiceReadingNeededFail
              : l10n.practiceReadingNeeded)
        : view.lastCard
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
    MicButton micWith(double level) => MicButton.practice(
      onHoldStart: onHoldStart,
      onHoldEnd: onHoldEnd,
      ring: micEnabled && !timed,
      listening: listening,
      level: level,
      enabled: micEnabled,
      semanticLabel: l10n.practiceHoldToSpeak,
    );
    // Chỉ nút mic vẽ lại theo âm lượng (design Motion #4). Luôn bọc Consumer để cây không đổi lúc bắt đầu nghe
    // (nút mic giữ trạng thái nhấn, lần thả vẫn tới đúng chỗ).
    final Widget mic = Consumer(
      builder: (_, ref, _) => micWith(
        listening && !timed ? ref.watch(micLevelProvider).value ?? 0 : 0,
      ),
    );
    final status = FadeSwitcher(
      duration: view.notHeard || view.needSentence
          ? AppMotion.fast
          : _statusFadeBack,
      child: view.notHeard
          ? NotHeardStatus(
              key: const ValueKey('notHeard'),
              text: view.timeLimited && !phase.isFail
                  ? l10n.practiceNotHeardShort
                  : l10n.practiceNotHeard,
            )
          // Tầng 3 không tình huống, mới nói mỗi từ đích (TimedNoSituationShort, Motion #10).
          : view.needSentence
          ? NotHeardStatus(
              key: const ValueKey('needSentence'),
              text: l10n.practiceNeedSentence,
              icon: false,
            )
          : Text(
              caption,
              key: ValueKey(caption),
              style: view.awaitingReading
                  ? AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontVariations: const [FontVariation('wght', 500)],
                    )
                  : AppTextStyles.caption,
            ),
    );
    // Tâm mic luôn ở y 676; Gợi ý ẩn (sau khi trượt, thẻ cuối) vẫn giữ chỗ (design `Layout`).
    return ActionFooter(
      status: status,
      gap: timed ? AppSpacing.s16 : AppSpacing.s20,
      anchor: (timed ? AppSizes.timerRing : AppSizes.micPractice) / 2,
      primary: timed
          ? TimerRing(
              remaining: phase == PracticePhase.failTimeUp
                  ? 0
                  : view.timeRemaining,
              semanticLabel: l10n.a11yTimeLeft,
              child: mic,
            )
          : mic,
      // Không có Gợi ý sau khi trượt (design Fail*) và ở thẻ cuối (SessionLastCard).
      secondary: phase.isFail || view.lastCard
          ? null
          : HintButton(
              opened: view.hintsOpened,
              // Tắt khi đang nghe / nhận dạng (PracticeListening) và khi đã mở đủ 3 (HintAll).
              onPressed: phase == PracticePhase.waiting && !allHints
                  ? onHint
                  : null,
            ),
    );
  }
}
