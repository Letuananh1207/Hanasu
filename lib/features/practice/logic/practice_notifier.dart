import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/speech/speech.dart';
import '../../../core/utils/clock.dart';
import '../../cards/data/card_repository.dart';
import '../../cards/data/models/card.dart';
import '../data/kanji_radicals.dart';
import 'grading.dart';
import 'hints.dart';
import 'practice_view_state.dart';
import 'prompt.dart';
import 'repeat_step.dart';
import 'session.dart';

/// Thời gian hiện kết quả trước khi tự chuyển thẻ (R-PHIEN-3). SPEC/thiết kế chưa ghi số — [TK], chờ người dùng chốt.
const autoAdvanceDelay = Duration(milliseconds: 1500);

/// Nhịp cập nhật vòng thời gian.
const _tick = Duration(milliseconds: 50);

/// Pha của lần thử chính (trước khi trượt).
enum _Answer { waiting, listening, recognizing, passed }

/// Một phiên luyện: nối hàng đợi (R-PHIEN), chấm (R-CHAM), chuyển tầng / lịch ôn (R-TANG, R-LICH) và bước nhắc
/// lại (R-NHAC) với speech-to-text, so từ đích, phát âm mẫu. Trạng thái là thứ màn Luyện vẽ; hết thẻ →
/// [PracticeViewState.sessionDone].
class PracticeNotifier extends AsyncNotifier<PracticeViewState> {
  late DateTime _today;
  late Session _session;
  final _cards = <int, Card>{};

  /// Thẻ hiện tại lúc hiện đề — "Tôi đã nói đúng" chấm lại từ bản này (R-CHAM-9).
  Card? _before;
  _Answer _answer = _Answer.waiting;
  int _hints = 0;
  Duration _elapsed = Duration.zero;
  RepeatStep? _repeat;

  /// Lần trượt hiện tại có phải lần thử đầu trong phiên (chỉ lần này được chấm, R-TANG-5).
  bool _failedOnFirstAttempt = false;
  bool _leavesOnFail = false;
  String _sentence = '';
  MatchSpan? _span;
  Timer? _ticker;
  Timer? _advance;

  CardRepository get _repo => ref.read(cardRepositoryProvider);

  @override
  Future<PracticeViewState> build() async {
    ref.onDispose(_stopTimers);
    // Bảng bộ kanji tải nền; chưa xong thì mức 2 tạm là "—", xong thì vẽ lại (R-CHAM-6).
    ref.listen(kanjiRadicalsProvider, (_, _) => _emit());
    _today = studyDay(ref.read(clockProvider).now());
    final due = await _repo.dueCards(_today);
    _cards
      ..clear()
      ..addEntries(due.map((c) => MapEntry(c.ankiNoteId, c)));
    _session = Session.start([for (final c in due) c.ankiNoteId]);
    _startCard();
    return _view();
  }

  Card? get _card => _session.current == null ? null : _cards[_session.current];

  Duration? get _limit => _before == null ? null : timeLimitFor(_before!.tier);

  // ---- thao tác của người học ----

  /// Giữ mic: nói đáp án, hoặc nhắc lại sau khi trượt.
  Future<void> holdStart() async {
    final repeat = _repeat;
    if (repeat != null) {
      if (repeat.phase != RepeatPhase.awaitRepeat) return;
      _repeat = repeat.holdStarted();
    } else if (_answer == _Answer.waiting) {
      _answer = _Answer.listening;
    } else {
      return;
    }
    _emit();
    await ref.read(speechRecognizerProvider).start();
  }

  /// Thả mic: chấm (R-CHAM-3, 5, 7) hoặc kiểm câu nhắc lại (R-NHAC-2, 3).
  Future<void> holdEnd() async {
    final card = _card;
    if (card == null) return;
    final repeat = _repeat;
    final listeningRepeat = repeat?.phase == RepeatPhase.listening;
    if (!listeningRepeat && _answer != _Answer.listening) return;
    if (!listeningRepeat) {
      // Thả trước khi hết giờ: dừng đồng hồ, chấm theo lúc thả.
      _ticker?.cancel();
      _answer = _Answer.recognizing;
      _emit();
    }
    final transcript = await ref.read(speechRecognizerProvider).stop();
    if (!ref.mounted) return;
    final span = ref
        .read(targetMatcherProvider)
        .find(transcript, target: card.target, reading: card.reading);
    if (listeningRepeat) {
      _repeat = _repeat!.heard(matched: span != null);
      _emit();
      if (_repeat!.phase == RepeatPhase.mismatchReplaying) {
        await _playModel();
      } else if (_repeat!.isFinished) {
        _scheduleAdvance();
      }
      return;
    }
    final result = gradeUtterance(
      matched: span != null,
      elapsed: _elapsed,
      timeLimit: _limit,
      hintsOpened: _hints,
    );
    if (result == null) {
      _answer = _Answer.waiting;
      _startTicker();
      _emit();
      return;
    }
    _sentence = transcript;
    _span = span;
    await _finishAttempt(result, FailReason.hintsUsedUp);
  }

  /// Mở gợi ý mức tiếp theo (R-CHAM-6): chỉ lúc chờ nói; đồng hồ tầng 2–3 vẫn chạy.
  void openHint() {
    if (_repeat != null || _answer != _Answer.waiting) return;
    if (_hints >= hintLevels) return;
    _hints++;
    _emit();
  }

  /// Bấm loa lúc chờ nhắc lại → nghe lại âm mẫu.
  Future<void> replayModel() async {
    final repeat = _repeat;
    if (repeat == null || repeat.phase != RepeatPhase.awaitRepeat) return;
    _repeat = repeat.replayStarted();
    await _playModel();
  }

  /// "Tôi đã nói đúng" (R-CHAM-9, R-NHAC-4).
  Future<void> claimCorrect() async {
    final repeat = _repeat;
    if (repeat == null || !repeat.canClaim) return;
    _repeat = repeat.claim();
    _emit();
    // Lần làm lại trong phiên: chỉ cho thẻ rời phiên, kết quả trượt lần đầu giữ nguyên.
    if (_failedOnFirstAttempt) {
      await _save(applyClaimCorrect(_before!, _today));
    }
    _scheduleAdvance();
  }

  // ---- bên trong ----

  void _startCard() {
    _stopTimers();
    _before = _card;
    _answer = _Answer.waiting;
    _hints = 0;
    _elapsed = Duration.zero;
    _repeat = null;
    _sentence = '';
    _span = null;
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    if (_limit != null) _ticker = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    _elapsed += _tick;
    if (_elapsed < _limit!) {
      _emit();
      return;
    }
    _ticker?.cancel();
    if (_answer == _Answer.listening) {
      unawaited(ref.read(speechRecognizerProvider).cancel());
    }
    unawaited(_finishAttempt(AttemptResult.failed, FailReason.timeUp));
  }

  Future<void> _finishAttempt(AttemptResult result, FailReason reason) async {
    _ticker?.cancel();
    final first = _session.isFirstAttempt;
    // Ghi ngay để thoát bằng X lúc nào cũng không đổi kết quả (R-NHAC-1, R-TANG-5).
    if (first) await _save(applyResult(_before!, result, _today));
    if (!ref.mounted) return;
    if (result == AttemptResult.failed) {
      _failedOnFirstAttempt = first;
      _leavesOnFail = _session.currentLeavesOnFail;
      _repeat = RepeatStep.start(reason);
      _emit();
      _repeat = _repeat!.modelStarted();
      await _playModel();
    } else {
      _answer = _Answer.passed;
      _emit();
      _scheduleAdvance();
    }
  }

  Future<void> _playModel() async {
    final card = _card!;
    _emit();
    await ref
        .read(modelVoiceProvider)
        .play(target: card.target, reading: card.reading);
    if (!ref.mounted || _repeat == null) return;
    _repeat = _repeat!.modelFinished();
    _emit();
  }

  void _scheduleAdvance() {
    _advance?.cancel();
    _advance = Timer(autoAdvanceDelay, _next);
  }

  void _next() {
    _session = _nextSession();
    _startCard();
    _emit();
  }

  /// Hàng đợi sau khi thẻ hiện tại xong: trượt (chưa "Tôi đã nói đúng") → chèn lại; còn lại → rời phiên.
  Session _nextSession() {
    final failed = _repeat != null && _repeat!.phase != RepeatPhase.claimed;
    return failed ? _session.failCurrent() : _session.removeCurrent();
  }

  /// Kết quả đang hiện là của thẻ cuối phiên (SessionLastCard).
  bool get _lastCard {
    final finished =
        _answer == _Answer.passed || (_repeat?.isFinished ?? false);
    return finished && _nextSession().isDone;
  }

  Future<void> _save(Card card) async {
    _cards[card.ankiNoteId] = card;
    await _repo.save(card);
  }

  void _stopTimers() {
    _ticker?.cancel();
    _advance?.cancel();
  }

  void _emit() {
    if (ref.mounted) state = AsyncData(_view());
  }

  PracticeViewState _view() {
    final card = _before;
    if (_session.isDone || card == null) {
      return const PracticeViewState.sessionDone();
    }
    final limit = _limit;
    final lastCard = _lastCard;
    return PracticeViewState(
      progress: lastCard ? 1 : _session.progress,
      promptKind: promptKindFor(card.tier),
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
              ref.read(kanjiRadicalsProvider).value ??
                  const MapKanjiRadicals({}),
            ),
      lastCard: lastCard,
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

final practiceProvider =
    AsyncNotifierProvider.autoDispose<PracticeNotifier, PracticeViewState>(
      PracticeNotifier.new,
    );

/// Trạng thái màn Luyện vẽ. null = đang tải.
final practiceViewProvider = Provider.autoDispose<PracticeViewState?>(
  (ref) => ref.watch(practiceProvider).value,
);
