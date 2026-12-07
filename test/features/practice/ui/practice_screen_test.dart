import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/fail_result_card.dart';
import 'package:hanasu/core/widgets/header_icon_button.dart';
import 'package:hanasu/core/widgets/hint_button.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/core/widgets/result_card.dart';
import 'package:hanasu/core/widgets/timer_ring.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../../../fakes/practice_views.dart';
import '../../../helpers/pump_app.dart';

Future<void> _pump(WidgetTester tester, PracticeViewState? view) =>
    tester.pumpApp(
      const PracticeScreen(),
      overrides: [practiceViewProvider.overrideWithValue(view)],
    );

void main() {
  testWidgets('Tầng 1 chờ nói (Practice): nghĩa tiếng Việt, không vòng thời gian', (tester) async {
    await _pump(tester, PracticeViews.tier1Waiting);
    expect(find.text('Nói bằng tiếng Nhật'), findsOneWidget);
    expect(find.text('từ bỏ, bỏ cuộc'), findsOneWidget);
    expect(find.text('Giữ để nói'), findsOneWidget);
    expect(find.byType(TimerRing), findsNothing);
    expect(tester.widget<MicButton>(find.byType(MicButton)).ring, isTrue);
  });

  testWidgets('Tầng 3 đang nghe (Timed): tình huống + vòng thời gian, không số đếm', (tester) async {
    await _pump(tester, PracticeViews.tier3Listening);
    expect(find.text('Nói một câu'), findsOneWidget);
    expect(find.text(PracticeViews.situation), findsOneWidget);
    expect(find.text('Đang nghe…'), findsOneWidget);
    expect(find.byType(TimerRing), findsOneWidget);
    expect(tester.widget<MicButton>(find.byType(MicButton)).ring, isFalse);
    expect(find.textContaining(RegExp(r'^\d+$')), findsNothing);
  });

  testWidgets('Kết quả đạt (Sentence): câu đã nói, từ đích tô sáng, tự chuyển', (tester) async {
    await _pump(tester, PracticeViews.tier3Passed);
    expect(find.byType(ResultCard), findsOneWidget);
    expect(find.text('諦め'), findsOneWidget);
    expect(find.text('Đạt'), findsOneWidget);
    expect(find.text('Đang chuyển sang từ tiếp theo…'), findsOneWidget);
    expect(find.byType(TimerRing), findsNothing);
  });

  testWidgets('R-CHAM-8: màn Luyện chỉ có Đóng, mic, Gợi ý', (tester) async {
    for (final view in [
      PracticeViews.tier1Waiting,
      PracticeViews.tier3Listening,
      PracticeViews.tier3Passed,
    ]) {
      await _pump(tester, view);
      expect(find.byType(HeaderIconButton), findsOneWidget);
      expect(find.bySemanticsLabel('Đóng'), findsOneWidget);
      expect(find.byType(MicButton), findsOneWidget);
      expect(find.byType(HintButton), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      for (final word in ['Bỏ qua', 'Tiếp', 'Good']) {
        expect(find.text(word), findsNothing);
      }
    }
  });

  group('Kết quả trượt (Fail*)', () {
    // phase → (dòng trên mic, có "Tôi đã nói đúng", dòng cuối thẻ, mic bật, loa đang phát, vòng thời gian)
    const cases = {
      PracticePhase.failTimeUp: ('Hết giờ', true, null, false, false, true),
      PracticePhase.failHintsUsedUp: ('Đã mở hết gợi ý', true, null, false, false, false),
      PracticePhase.failPlayingModel: ('Đang phát âm mẫu…', true, null, false, true, false),
      PracticePhase.failAwaitRepeat: ('Giữ để nhắc lại', true, null, true, false, false),
      PracticePhase.failRepeatListening: ('Đang nghe…', false, null, true, false, false),
      PracticePhase.failRepeatMismatch: ('Chưa khớp, nghe lại rồi nhắc lại', true, null, false, true, false),
      PracticePhase.failDone: (
        'Đang chuyển sang từ tiếp theo…',
        false,
        'Từ này sẽ gặp lại trong phiên này',
        false,
        false,
        false,
      ),
      PracticePhase.failDoneLast: (
        'Đang chuyển sang từ tiếp theo…',
        false,
        'Từ này sẽ gặp lại vào ngày mai',
        false,
        false,
        false,
      ),
      PracticePhase.failClaimed: (
        'Đang chuyển sang từ tiếp theo…',
        false,
        'Từ này sẽ gặp lại vào ngày mai',
        false,
        false,
        false,
      ),
    };

    for (final MapEntry(key: phase, value: c) in cases.entries) {
      testWidgets(phase.name, (tester) async {
        final (caption, claim, footnote, micOn, playing, timed) = c;
        await _pump(tester, PracticeViews.fail(phase));
        expect(find.text(caption), findsOneWidget);
        expect(find.text('諦める'), findsOneWidget);
        expect(find.text('あきらめる'), findsOneWidget);
        expect(find.text('Tôi đã nói đúng'), claim ? findsOneWidget : findsNothing);
        if (footnote != null) expect(find.text(footnote), findsOneWidget);
        final card = tester.widget<FailResultCard>(find.byType(FailResultCard));
        expect(card.speakerPlaying, playing);
        final mic = tester.widget<MicButton>(find.byType(MicButton));
        expect(mic.enabled, micOn);
        expect(mic.ring, micOn);
        expect(find.byType(TimerRing), timed ? findsOneWidget : findsNothing);
        expect(find.byType(HintButton), findsNothing);
      });
    }

    testWidgets('Hết giờ: vòng thời gian rỗng', (tester) async {
      await _pump(tester, PracticeViews.fail(PracticePhase.failTimeUp));
      expect(tester.widget<TimerRing>(find.byType(TimerRing)).remaining, 0);
    });

    testWidgets('Đã ghi nhận: dấu đen "Đã ghi nhận", không "Chưa đạt"', (tester) async {
      await _pump(tester, PracticeViews.fail(PracticePhase.failClaimed));
      final badge = tester.widget<FailBadge>(find.byType(FailBadge));
      expect(badge.mark, FailMark.claimed);
      expect(find.text('Đã ghi nhận'), findsOneWidget);
      expect(find.text('Chưa đạt'), findsNothing);
      expect(find.text('Đạt'), findsNothing);
    });
  });

  testWidgets('R-CHAM-9: "Tôi đã nói đúng" chỉ hiện trên màn trượt', (tester) async {
    for (final view in [
      PracticeViews.tier1Waiting,
      PracticeViews.tier3Listening,
      PracticeViews.tier3Passed,
    ]) {
      await _pump(tester, view);
      expect(find.text('Tôi đã nói đúng'), findsNothing);
    }
    await _pump(tester, PracticeViews.fail(PracticePhase.failAwaitRepeat));
    expect(find.text('Tôi đã nói đúng'), findsOneWidget);
  });

  testWidgets('R-CHAM-8: màn trượt không có Bỏ qua / Tiếp / Gợi ý', (tester) async {
    for (final phase in PracticePhase.values.where((p) => p.isFail)) {
      await _pump(tester, PracticeViews.fail(phase));
      expect(find.byType(HintButton), findsNothing);
      for (final word in ['Bỏ qua', 'Tiếp', 'Good']) {
        expect(find.text(word), findsNothing);
      }
    }
  });

  testWidgets('Chưa có thẻ → chỉ còn header', (tester) async {
    await _pump(tester, null);
    expect(find.bySemanticsLabel('Đóng'), findsOneWidget);
    expect(find.byType(MicButton), findsNothing);
  });
}
