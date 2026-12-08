import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/app/app.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/ui/settings_sheet.dart';
import 'package:hanasu/features/home/logic/home_providers.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../../../fakes/anki_fake.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('R-PHIEN-4: Trang chủ chỉ có số từ hôm nay và nút Bắt đầu', (
    tester,
  ) async {
    await tester.pumpApp(
      const HomeScreen(),
      overrides: [dueTodayCountProvider.overrideWithValue(12)],
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.text('từ để nói hôm nay'), findsOneWidget);
    expect(find.text('Bắt đầu'), findsOneWidget);
    expect(find.byType(MicButton), findsOneWidget);
    expect(find.bySemanticsLabel('Cài đặt'), findsOneWidget);
    // Không thanh tab, không thống kê.
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });

  testWidgets('Chưa có logic thẻ → 0 từ', (tester) async {
    await tester.pumpApp(const HomeScreen());
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Bắt đầu mở Luyện, Đóng về Trang chủ', (tester) async {
    tester.usePhoneSize();
    // Có từ đến hạn — 0 từ thì mic tắt (design HomeEmpty).
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dueTodayCountProvider.overrideWithValue(3)],
        child: const HanasuApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(PracticeScreen), findsNothing);
  });

  testWidgets(
    'ba chấm → khay Cài đặt (một dòng Kết nối Anki) → khay Kết nối Anki',
    (tester) async {
      await tester.pumpApp(
        const HomeScreen(onSettings: showSettingsSheet),
        overrides: [
          dueTodayCountProvider.overrideWithValue(0),
          ankiSourceProvider.overrideWithValue(
            FakeAnkiSource(accessState: AnkiAccess.notInstalled),
          ),
        ],
      );
      await tester.tap(find.bySemanticsLabel('Cài đặt'));
      await tester.pumpAndSettle();
      expect(find.text('Cài đặt'), findsOneWidget);
      expect(find.text('Kết nối Anki'), findsOneWidget);
      expect(find.text('Chưa kết nối'), findsOneWidget);

      await tester.tap(find.text('Kết nối Anki'));
      await tester.pumpAndSettle();
      expect(find.text('Cài đặt'), findsNothing);
      expect(find.text('Cần cài AnkiDroid'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Cần cài AnkiDroid'), findsNothing);

      // Dòng "Từ chờ vào app" (2026-12-08.8): không trạng thái, mở khay Từ chờ vào app.
      await tester.tap(find.bySemanticsLabel('Cài đặt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Từ chờ vào app'));
      await tester.pumpAndSettle();
      expect(find.text('Cài đặt'), findsNothing);
      expect(find.text('Chưa kết nối Anki'), findsOneWidget);
    },
  );
}
