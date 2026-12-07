import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/app/app.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/features/home/logic/home_providers.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'R-PHIEN-4: Trang chủ chỉ có số từ hôm nay và nút Bắt đầu',
    (tester) async {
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
    },
  );

  testWidgets('Chưa có logic thẻ → 0 từ', (tester) async {
    await tester.pumpApp(const HomeScreen());
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Bắt đầu mở Luyện, Đóng về Trang chủ', (tester) async {
    tester.usePhoneSize();
    await tester.pumpWidget(const ProviderScope(child: HanasuApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(PracticeScreen), findsNothing);
  });
}
