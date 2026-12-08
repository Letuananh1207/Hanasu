import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/theme/app_spacing.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/core/widgets/sheet_buttons.dart';
import 'package:hanasu/features/home/logic/home_providers.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../../fakes/practice_views.dart';
import '../../helpers/pump_app.dart';

/// Lưới bố cục (design `Layout`, 2026-12-08.10): khung 390 × 844, thanh trạng thái 47, thanh home 34.
void main() {
  Future<void> frame(WidgetTester tester) async {
    // pumpApp dựng khung 390 × 844 @3x → vùng an toàn tính theo điểm ảnh thật.
    tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);
  }

  double fromBottom(WidgetTester tester, Finder f) =>
      844 - tester.getCenter(f).dy;

  testWidgets(
    'nút chính: tâm y 676 ở Trang chủ, Luyện (mọi trạng thái), hết phiên',
    (tester) async {
      await frame(tester);
      await tester.pumpApp(
        const HomeScreen(),
        overrides: [dueTodayCountProvider.overrideWithValue(12)],
      );
      expect(
        fromBottom(tester, find.byType(MicButton)),
        AppSizes.actionCenterFromBottom,
      );

      for (final view in [
        PracticeViews.tier1Waiting,
        PracticeViews.tier3Listening,
        PracticeViews.tier3Passed,
        PracticeViews.fail(PracticePhase.failAwaitRepeat),
        PracticeViews.fail(PracticePhase.failTimeUp),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpApp(
          const PracticeScreen(),
          overrides: [practiceViewProvider.overrideWithValue(view)],
        );
        expect(
          fromBottom(tester, find.byType(MicButton)),
          AppSizes.actionCenterFromBottom,
          reason: view.phase.name,
        );
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pumpApp(
        const PracticeScreen(),
        overrides: [
          practiceViewProvider.overrideWithValue(
            const PracticeViewState.sessionDone(),
          ),
        ],
      );
      expect(
        fromBottom(tester, find.byType(PrimaryButton)),
        AppSizes.actionCenterFromBottom,
      );
    },
  );

  testWidgets('đề neo y 183, có thẻ kết quả thì đề không nhảy', (tester) async {
    await frame(tester);
    double promptTop(PracticeViewState view) => tester
        .getTopLeft(
          find.text(
            view.promptKind == PromptKind.meaning
                ? 'Nói bằng tiếng Nhật'
                : 'Nói một câu',
          ),
        )
        .dy;
    await tester.pumpApp(
      const PracticeScreen(),
      overrides: [
        practiceViewProvider.overrideWithValue(PracticeViews.tier3Listening),
      ],
    );
    final before = promptTop(PracticeViews.tier3Listening);
    expect(before, 183);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpApp(
      const PracticeScreen(),
      overrides: [
        practiceViewProvider.overrideWithValue(PracticeViews.tier3Passed),
      ],
    );
    await tester.pumpAndSettle();
    expect(promptTop(PracticeViews.tier3Passed), before);
  });
}
