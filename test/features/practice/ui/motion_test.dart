import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/theme/app_spacing.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/core/widgets/result_card.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../../../fakes/cards.dart';
import '../../../helpers/practice_harness.dart';

/// Vòng ngoài (BoxShadow đầu) của nút mic đang nghe.
double outerRing(WidgetTester tester) {
  final box = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(MicButton),
          matching: find.byType(Container),
        )
        .first,
  );
  return (box.decoration! as BoxDecoration).boxShadow!.first.spreadRadius;
}

void main() {
  group('Rung máy (design 2026-12-08.6)', () {
    testWidgets('bắt đầu nghe và thả mic: rung nhẹ; Đạt: rung thành công', (
      tester,
    ) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      await h.start();
      await h.n.holdStart();
      expect(h.haptics.calls, ['light']);
      h.speech.say.add('途中で諦めました');
      await h.n.holdEnd();
      await tester.pump();
      expect(h.haptics.calls, ['light', 'light', 'success']);
    });

    testWidgets('trượt: không rung thành công', (tester) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      await h.start();
      h.n
        ..openHint()
        ..openHint()
        ..openHint();
      await h.say('はい');
      expect(h.haptics.calls, ['light', 'light']);
    });
  });

  group('Vòng mic theo âm lượng (Motion #4)', () {
    testWidgets('im lặng = 12, to = 22', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await h.n.holdStart();
      await tester.pump();
      await tester.pump(MicButton.levelSmoothing);
      expect(outerRing(tester), MicButton.ringQuiet);
      h.speech.levels.add(1);
      // Một nhịp để luồng báo provider, một nhịp để nút mic vẽ lại.
      await tester.pump();
      await tester.pump();
      await tester.pump(MicButton.levelSmoothing);
      expect(outerRing(tester), AppSizes.micRingListening);
    });

    testWidgets('giảm chuyển động: đứng ở 22, không theo âm lượng', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final h = Harness(tester, [card()]);
      await h.start();
      await h.n.holdStart();
      await tester.pump();
      expect(outerRing(tester), AppSizes.micRingListening);
    });
  });

  group('Chuyển động màn Luyện', () {
    testWidgets('Đạt: vòng phóng xong và dấu tích vẽ đủ', (tester) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      await h.start();
      await h.say('途中で諦めました');
      await tester.pump(const Duration(milliseconds: 400));
      final draw = tester.widget<Align>(
        find.descendant(
          of: find.byType(PassedBadge),
          matching: find.byWidgetPredicate(
            (w) => w is Align && w.alignment == Alignment.centerLeft,
          ),
        ),
      );
      expect(draw.widthFactor, 1);
    });

    testWidgets('chuyển thẻ: đề cũ đi hẳn sau chuyển động, chỉ còn đề mới', (
      tester,
    ) async {
      final h = Harness(tester, [
        card(),
        card(id: 2, target: '気を配る', tier: CardTier.tier3),
      ]);
      await h.start();
      final first = h.view!.prompt;
      await h.say(h.view!.target);
      await h.advance();
      final second = h.view!.prompt;
      expect(second, isNot(first));
      await tester.pump();
      expect(find.text(first), findsOneWidget, reason: 'đang mờ đi');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.text(first), findsNothing);
      expect(find.text(second), findsOneWidget);
    });
  });
}
