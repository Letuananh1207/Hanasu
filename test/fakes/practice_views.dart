import 'package:hanasu/features/practice/logic/practice_view_state.dart';

/// Trạng thái màn Luyện cho test — nội dung lấy đúng ví dụ trong thiết kế gốc (design/source/*.dc.html).
abstract final class PracticeViews {
  /// design `Practice`: tầng 1, chờ nói.
  static const tier1Waiting = PracticeViewState(
    progress: 0.33,
    promptKind: PromptKind.meaning,
    prompt: 'từ bỏ, bỏ cuộc',
    phase: PracticePhase.waiting,
  );

  static const situation = 'Kể rằng bạn từng định học tiếng Hàn, nhưng giữa chừng thì bỏ.';

  /// design `Timed`: tầng 3, đang nghe, còn 60% thời gian.
  static const tier3Listening = PracticeViewState(
    progress: 0.83,
    promptKind: PromptKind.situation,
    prompt: situation,
    phase: PracticePhase.listening,
    timeLimited: true,
    timeRemaining: 0.6,
  );

  /// design `Sentence`: tầng 3, đạt.
  static const tier3Passed = PracticeViewState(
    progress: 0.83,
    promptKind: PromptKind.situation,
    prompt: situation,
    phase: PracticePhase.passed,
    timeLimited: true,
    sentence: '韓国語を勉強しようと思ったけど、途中で諦めました。',
    highlightStart: 19,
    highlightEnd: 21,
  );

  /// design `Fail*`: trượt với từ đích 諦める. Tầng 3 (tình huống, có giới hạn thời gian) trừ `FailHints` (tầng 1).
  static PracticeViewState fail(PracticePhase phase) {
    final tier1 = phase == PracticePhase.failHintsUsedUp;
    return PracticeViewState(
      progress: tier1 ? 0.33 : 0.83,
      promptKind: tier1 ? PromptKind.meaning : PromptKind.situation,
      prompt: tier1 ? 'từ bỏ, bỏ cuộc' : situation,
      phase: phase,
      timeLimited: !tier1,
      timeRemaining: 0,
      target: '諦める',
      reading: 'あきらめる',
    );
  }
}
