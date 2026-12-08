part of 'practice_notifier.dart';

/// Dựng [PracticeViewState] từ trạng thái của [PracticeNotifier].
extension _PracticeView on PracticeNotifier {
  PracticeViewState _view() {
    final card = _before;
    if (_session.isDone || card == null) {
      return const PracticeViewState.sessionDone();
    }
    final limit = _limit;
    final lastCard = _lastCard;
    return PracticeViewState(
      progress: lastCard ? 1 : _session.progress,
      promptKind: promptKindFor(card),
      prompt: promptFor(card),
      phase: _phase(),
      timeLimited: limit != null,
      timeRemaining: limit == null
          ? 1
          : (1 - _elapsed.inMicroseconds / limit.inMicroseconds).clamp(
              0.0,
              1.0,
            ),
      sentence: _sentence,
      highlightStart: _span?.start ?? 0,
      highlightEnd: _span?.end ?? 0,
      target: card.target,
      reading: card.reading,
      hintsOpened: _hints,
      hints: _hints == 0
          ? null
          : hintsFor(
              card,
              _ref.read(kanjiRadicalsProvider).value ??
                  const MapKanjiRadicals({}),
            ),
      lastCard: lastCard,
      fault: _fault,
      notHeard: _notHeard,
      noVoice: _noVoice,
      turn: _turn,
      voiceHelp: _voiceHelp,
      needSentence: _needSentence,
      readingChoices: _askReading ? card.readingChoices : const [],
      readingChosen: _readingChosen,
    );
  }

  PracticePhase _phase() {
    final repeat = _repeat;
    if (repeat == null) {
      return switch (_answer) {
        _Answer.waiting => PracticePhase.waiting,
        _Answer.listening => PracticePhase.listening,
        _Answer.recognizing => PracticePhase.recognizing,
        _Answer.passed => PracticePhase.passed,
      };
    }
    return switch (repeat.phase) {
      RepeatPhase.failed =>
        repeat.reason == FailReason.timeUp
            ? PracticePhase.failTimeUp
            : PracticePhase.failHintsUsedUp,
      RepeatPhase.playingModel => PracticePhase.failPlayingModel,
      RepeatPhase.awaitRepeat => PracticePhase.failAwaitRepeat,
      RepeatPhase.listening => PracticePhase.failRepeatListening,
      RepeatPhase.mismatchReplaying => PracticePhase.failRepeatMismatch,
      RepeatPhase.done =>
        _leavesOnFail ? PracticePhase.failDoneLast : PracticePhase.failDone,
      RepeatPhase.claimed => PracticePhase.failClaimed,
    };
  }
}
