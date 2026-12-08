import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/speech/speech.dart';
import '../../../core/speech/stt_log_repository.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/perf_probe.dart';
import '../../budget/data/budget_repository.dart';
import '../../budget/data/models/budget.dart';
import '../../cards/data/card_repository.dart';
import '../../cards/data/models/card.dart';
import '../data/kanji_radicals.dart';
import 'grading.dart';
import 'hints.dart';
import 'practice_view_state.dart';
import 'prompt.dart';
import 'repeat_step.dart';
import 'session.dart';

part 'practice_notifier_faults.dart';
part 'practice_notifier_laps.dart';
part 'practice_notifier_voice.dart';
part 'practice_notifier_log.dart';
part 'practice_notifier_reading.dart';
part 'practice_notifier_view.dart';

/// Thời gian hiện kết quả trước khi tự chuyển thẻ (R-PHIEN-3). SPEC/thiết kế chưa ghi số — [TK], chờ người dùng chốt.
const autoAdvanceDelay = Duration(milliseconds: 1500);

/// Báo nhẹ "Chưa nghe rõ" giữ ngần này (design 2026-12-08.4).
const notHeardDuration = Duration(seconds: 3);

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

  /// Lượt thẻ trong phiên ([PracticeViewState.turn]).
  int _turn = 0;

  /// Khay lỗi cố định đang mở (từ chối quyền micro, thiếu / lỗi nhận giọng) → đồng hồ tạm dừng (R-CHAM-11, 13).
  SpeechFault? _fault;
  bool get _speechFault => _fault != null;

  /// Báo nhẹ "Chưa nghe rõ" đang hiện (PracticeNotHeard / TimedNotHeard, 3 giây).
  bool _notHeard = false;
  Timer? _notHeardTimer;

  /// Báo nhẹ "Nói thành câu" (R-CHAM-14); hỏi cách đọc sau kết quả đạt: đang hỏi / cách vừa chọn (R-VAO-7).
  bool _needSentence = false, _askReading = false;
  String? _readingChosen;

  /// Máy không có giọng đọc tiếng Nhật (kiểm lúc trượt, R-CHAM-12).
  bool _noVoice = false;

  /// Hàng "Cách thêm" giọng đọc: chỉ ở lần trượt đầu tiên trong phiên (R-CHAM-12).
  bool _voiceHelp = false;
  bool _hadFail = false;

  /// Lần trượt hiện tại có phải lần thử đầu trong phiên (chỉ lần này được chấm, R-TANG-5).
  bool _failedOnFirstAttempt = false;
  bool _leavesOnFail = false;
  String _sentence = '';
  MatchSpan? _span;
  Timer? _ticker;
  Timer? _advance;
  DateTime? _shownAt;
  Future<int?>? _lapId;

  CardRepository get _repo => ref.read(cardRepositoryProvider);

  /// Cho các phần mở rộng ở `part` (`ref` chỉ dùng được trong thân lớp).
  Ref get _ref => ref;

  @override
  Future<PracticeViewState> build() async {
    ref.onDispose(_stopTimers);
    // Rời màn Luyện lúc đang nghe (vuốt quay về) → tắt micro, không để dịch vụ nhận giọng chạy tiếp (L-1).
    // Lấy sẵn: lúc huỷ không dùng `ref` được nữa.
    final recognizer = ref.read(speechRecognizerProvider);
    ref.onDispose(() => _releaseMic(recognizer));
    // Bảng bộ kanji tải nền; chưa xong thì mức 2 tạm là "—", xong thì vẽ lại (R-CHAM-6).
    ref.listen(kanjiRadicalsProvider, (_, _) => _emit());
    _today = studyDay(ref.read(clockProvider).now());
    final due = await _repo.dueCards(_today);
    _cards
      ..clear()
      ..addEntries(due.map((c) => MapEntry(c.ankiNoteId, c)));
    _session = Session.start([for (final c in due) c.ankiNoteId]);
    _startCard();
    // R-CHAM-13, R-TN-4: kiểm máy nhận được tiếng Nhật chạy nền, không chặn thẻ đầu; thiếu thì khay hiện đè lên thẻ.
    if (!_session.isDone) unawaited(_checkOnEntry());
    _probe.end('open');
    return _view();
  }

  Card? get _card => _session.current == null ? null : _cards[_session.current];

  Duration? get _limit => _before == null ? null : timeLimitFor(_before!.tier);

  // ---- thao tác của người học ----

  /// Giữ mic: nói đáp án, hoặc nhắc lại sau khi trượt.
  Future<void> holdStart() async {
    if (_speechFault) return;
    _probe
      ..start('hold')
      ..start('mic');
    _clearNotHeard();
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
    _probe.end('hold');
    try {
      await ref.read(speechRecognizerProvider).start();
      if (ref.mounted) unawaited(ref.read(hapticsProvider).light());
    } on SpeechFaultException catch (e) {
      // Không tính lần nói; khay lỗi mở, đồng hồ dừng (R-CHAM-11, 13).
      if (ref.mounted) _faultWhileSpeaking(e.fault);
    } on Object {
      if (ref.mounted) _faultWhileSpeaking(SpeechFault.sttMissing);
    }
  }

  /// Thả mic: chấm (R-CHAM-3, 5, 7) hoặc kiểm câu nhắc lại (R-NHAC-2, 3).
  Future<void> holdEnd() async {
    final card = _card;
    if (card == null) return;
    final repeat = _repeat;
    final listeningRepeat = repeat?.phase == RepeatPhase.listening;
    if (!listeningRepeat && _answer != _Answer.listening) return;
    unawaited(ref.read(hapticsProvider).light());
    _probe.start('result');
    _timingResult = true;
    if (!listeningRepeat) {
      // Thả trước khi hết giờ: dừng đồng hồ, chấm theo lúc thả.
      _ticker?.cancel();
      _answer = _Answer.recognizing;
      _emit();
    }
    String transcript;
    try {
      transcript = await ref.read(speechRecognizerProvider).stop();
    } on SpeechFaultException catch (e) {
      if (ref.mounted) _faultWhileSpeaking(e.fault);
      return;
    } on Object {
      transcript = '';
    }
    if (!ref.mounted) return;
    if (transcript.trim().isEmpty) {
      _heardNothing();
      return;
    }
    final span = await ref
        .read(targetMatcherProvider)
        .find(transcript, target: card.target, reading: card.reading);
    if (!ref.mounted) return;
    // Ghi log nền: không bắt người học chờ đĩa mới thấy kết quả (R-TN-6).
    unawaited(_log(card, transcript, matched: span != null));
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
    // R-CHAM-14: tầng 3 không có tình huống → câu phải có thêm một từ nội dung khác.
    final matched =
        span != null &&
        (promptKindFor(card) != PromptKind.sentence ||
            await ref
                .read(targetMatcherProvider)
                .hasOtherContentWord(transcript, span));
    if (!ref.mounted) return;
    final result = gradeUtterance(
      matched: matched,
      elapsed: _elapsed,
      timeLimit: _limit,
      hintsOpened: _hints,
    );
    if (result == null) {
      _answer = _Answer.waiting;
      if (span != null) _shortSentence();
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
    if (_speechFault || _repeat != null || _answer != _Answer.waiting) return;
    if (_hints >= hintLevels) return;
    _hints++;
    _emit();
  }

  /// "Tôi đã nói đúng" (R-CHAM-9, R-NHAC-4).
  Future<void> claimCorrect() async {
    final repeat = _repeat;
    if (repeat == null || !repeat.canClaim) return;
    _repeat = repeat.claim();
    // Đang hỏi cách đọc mà bấm "Tôi đã nói đúng" → thôi hỏi, lần sau hỏi lại.
    if (_readingChosen == null) _askReading = false;
    _lapClaimed();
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
    _turn++;
    _answer = _Answer.waiting;
    _fault = null;
    _clearNotHeard();
    _noVoice = false;
    _voiceHelp = false;
    _hints = 0;
    _elapsed = Duration.zero;
    _repeat = null;
    _sentence = '';
    _span = null;
    _askReading = false;
    _readingChosen = null;
    _lapId = null;
    if (_card != null) _lapStarted();
    _startTicker();
    _probe.event('card', '${_card?.ankiNoteId ?? 'done'}');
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
    _lapDone(_before!, first: first, failed: result == AttemptResult.failed);
    // Ghi ngay để thoát bằng X lúc nào cũng không đổi kết quả (R-NHAC-1, R-TANG-5).
    if (first) await _save(applyResult(_before!, result, _today));
    if (!ref.mounted) return;
    if (result == AttemptResult.failed) {
      _failedOnFirstAttempt = first;
      _leavesOnFail = _session.currentLeavesOnFail;
      _clearNotHeard();
      _noVoice = !await _voiceAvailable();
      if (!ref.mounted) return;
      // R-CHAM-12: hàng "Cách thêm" chỉ ở lần trượt đầu tiên trong phiên.
      _voiceHelp = _noVoice && !_hadFail;
      _hadFail = true;
      _repeat = RepeatStep.start(reason);
      // Nhiều cách đọc chưa chọn → hỏi trước khi phát mẫu (FailReadingAsk); chọn xong mới phát.
      _askReading = _before!.needsReading;
      _emit();
      if (!_askReading) await _startModel();
    } else {
      _answer = _Answer.passed;
      unawaited(ref.read(hapticsProvider).success());
      // Từ nhiều cách đọc chưa chọn → hỏi, chưa chọn thì không tự chuyển thẻ.
      _askReading = _before!.needsReading;
      _emit();
      if (!_askReading) _scheduleAdvance();
    }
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
    _notHeardTimer?.cancel();
  }

  void _emit() {
    if (!ref.mounted) return;
    final view = _view();
    state = AsyncData(view);
    // Thả mic → có kết quả (đạt, trượt, "Chưa nghe rõ", khay lỗi, nhắc lại xong): xong mốc đo R-TN-6.
    final waiting =
        _answer == _Answer.recognizing ||
        _repeat?.phase == RepeatPhase.listening;
    if (_timingResult && !waiting) {
      _timingResult = false;
      _probe
        ..end('result')
        ..event(
          'result',
          view.notHeard ? 'notHeard' : view.fault?.name ?? view.phase.name,
        );
    }
  }

  PerfProbe get _probe => ref.read(perfProbeProvider);
  bool _timingResult = false;
}

final practiceProvider =
    AsyncNotifierProvider.autoDispose<PracticeNotifier, PracticeViewState>(
      PracticeNotifier.new,
    );

/// Trạng thái màn Luyện vẽ. null = đang tải.
final practiceViewProvider = Provider.autoDispose<PracticeViewState?>(
  (ref) => ref.watch(practiceProvider).value,
);

/// Vào Luyện: kiểm "máy nhận được tiếng Nhật" chờ tối đa ngần này rồi vào thẻ đầu (L-1).
const speechCheckWait = Duration(seconds: 3);

/// Âm lượng mic lúc đang nghe (0…1) — vòng ngoài nút mic co giãn theo (design Motion #4). Tách khỏi
/// [practiceProvider] để chỉ nút mic vẽ lại theo âm lượng.
final micLevelProvider = StreamProvider.autoDispose<double>(
  (ref) => ref.watch(speechRecognizerProvider).soundLevel,
);
