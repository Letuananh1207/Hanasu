import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/hint_button.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/core/widgets/timer_ring.dart';
import 'package:hanasu/features/practice/logic/hints.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';
import 'package:hanasu/features/practice/ui/widgets/hint_card.dart';

import '../../../helpers/pump_app.dart';

const _hints = HintContent(firstSound: 'あ…', radical: '言', moraCount: 5);

PracticeViewState _view({
  PracticePhase phase = PracticePhase.waiting,
  int hintsOpened = 0,
  bool timeLimited = false,
}) =>
    PracticeViewState(
      progress: 0.3,
      promptKind: PromptKind.meaning,
      prompt: 'từ bỏ, bỏ cuộc',
      phase: phase,
      timeLimited: timeLimited,
      timeRemaining: 0.5,
      hintsOpened: hintsOpened,
      hints: hintsOpened == 0 ? null : _hints,
    );

Future<void> _pump(
  WidgetTester tester,
  PracticeViewState view, {
  VoidCallback? onClose,
}) =>
    tester.pumpApp(
      PracticeScreen(onClose: onClose),
      overrides: [practiceViewProvider.overrideWithValue(view)],
    );

HintButton _hintButton(WidgetTester tester) =>
    tester.widget<HintButton>(find.byType(HintButton));

void main() {
  testWidgets('Đang nghe tầng 1 (PracticeListening): mic đang nghe, Gợi ý tắt', (tester) async {
    await _pump(tester, _view(phase: PracticePhase.listening));
    expect(find.text('Đang nghe…'), findsOneWidget);
    final mic = tester.widget<MicButton>(find.byType(MicButton));
    expect((mic.listening, mic.enabled, mic.ring), (true, true, true));
    expect(find.byType(TimerRing), findsNothing);
    expect(_hintButton(tester).onPressed, isNull);
  });

  testWidgets('Đang nhận dạng (PracticeRecognizing): mic tắt, Gợi ý tắt', (tester) async {
    await _pump(tester, _view(phase: PracticePhase.recognizing));
    expect(find.text('Đang nhận dạng…'), findsOneWidget);
    expect(tester.widget<MicButton>(find.byType(MicButton)).enabled, isFalse);
    expect(_hintButton(tester).onPressed, isNull);
  });

  testWidgets('Gợi ý: nhãn nút theo số mức đã mở', (tester) async {
    for (final (opened, label, enabled) in [
      (0, 'Gợi ý', true),
      (1, 'Gợi ý tiếp', true),
      (2, 'Gợi ý tiếp', true),
      (3, 'Hết gợi ý', false),
    ]) {
      await _pump(tester, _view(hintsOpened: opened));
      expect(find.text(label), findsOneWidget);
      expect(_hintButton(tester).onPressed != null, enabled);
      expect(find.byType(HintCard), opened == 0 ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('Gợi ý khi vòng thời gian đang chạy (HintTimed): còn vòng, không "lần cuối"', (tester) async {
    await _pump(tester, _view(hintsOpened: 3, timeLimited: true));
    expect(find.byType(TimerRing), findsOneWidget);
    expect(find.byType(HintCard), findsOneWidget);
    expect(find.text('Lần nói này là lần cuối'), findsNothing);
  });

  testWidgets('Hết phiên (SessionDone): lời kết, tiến độ đầy, "Về Trang chủ" và X về Trang chủ', (tester) async {
    var closed = 0;
    await _pump(
      tester,
      const PracticeViewState.sessionDone(),
      onClose: () => closed++,
    );
    expect(find.text('Xong hôm nay'), findsOneWidget);
    expect(find.text('Hẹn gặp lại ngày mai.'), findsOneWidget);
    expect(find.byType(MicButton), findsNothing);
    expect(find.byType(HintButton), findsNothing);
    expect(find.textContaining(RegExp(r'\d')), findsNothing);
    await tester.tap(find.text('Về Trang chủ'));
    await tester.tap(find.bySemanticsLabel('Đóng'));
    expect(closed, 2);
  });
}
