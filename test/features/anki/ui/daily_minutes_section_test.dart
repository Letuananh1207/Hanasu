import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/anki/logic/anki_setup_notifier.dart';
import 'package:hanasu/features/anki/ui/settings_sheet.dart';
import 'package:hanasu/features/budget/data/budget_repository.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';

import '../../../fakes/cards.dart';
import '../../../fakes/speech_fake.dart';
import '../../../helpers/pump_app.dart';

/// Khay Cài đặt — phút luyện mỗi ngày (thiết kế 2026-12-08.7, `SettingsMinutes*`).
void main() {
  late InMemoryBudgetRepository budget;

  Future<void> open(
    WidgetTester tester, {
    int due = 30,
    bool connected = true,
  }) async {
    budget = InMemoryBudgetRepository();
    await tester.pumpApp(
      const Scaffold(body: SettingsSheet()),
      overrides: [
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 12, 1, 10))),
        budgetRepositoryProvider.overrideWithValue(budget),
        cardRepositoryProvider.overrideWithValue(
          InMemoryCardRepository([
            for (var i = 0; i < due; i++) card(id: i + 1, addedOn: day(-30)),
          ]),
        ),
        ankiConnectedProvider.overrideWith((ref) async => connected),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'R-NGAN-1: câu hỏi + 6 nút, mặc định 20; chọn 30 → lưu ngay, "Áp dụng từ ngày mai"; chọn lại 20 → bỏ dòng đó',
    (tester) async {
      await open(tester);
      expect(find.text('Mỗi ngày bạn luyện được bao lâu?'), findsOneWidget);
      for (final m in [10, 15, 20, 30, 45, 60]) {
        expect(find.text('$m phút'), findsOneWidget);
      }
      // R-NGAN-2: 20 phút, 30 thẻ đến hạn → 10.
      expect(find.text('≈ 10 từ mới mỗi ngày'), findsOneWidget);
      expect(find.text('Áp dụng từ ngày mai'), findsNothing);

      await tester.tap(find.text('30 phút'));
      await tester.pumpAndSettle();
      expect((await budget.minutes()).chosen, 30);
      expect((await budget.minutes()).valueOn(day(0)), 20);
      // 1800 − 360 = 1440 → ⌊1440 / 78⌋ = 18.
      expect(find.text('≈ 18 từ mới mỗi ngày'), findsOneWidget);
      expect(find.text('Áp dụng từ ngày mai'), findsOneWidget);

      await tester.tap(find.text('20 phút'));
      await tester.pumpAndSettle();
      expect(find.text('≈ 10 từ mới mỗi ngày'), findsOneWidget);
      expect(find.text('Áp dụng từ ngày mai'), findsNothing);
    },
  );

  testWidgets(
    'R-NGAN-3: thẻ đến hạn dùng hết ngân sách → "Chỉ đủ thời gian ôn từ đến hạn"',
    (tester) async {
      await open(tester, due: 150);
      expect(find.text('Chỉ đủ thời gian ôn từ đến hạn'), findsOneWidget);
    },
  );

  testWidgets('chưa kết nối Anki → ẩn dòng ước lượng, vẫn chọn phút được', (
    tester,
  ) async {
    await open(tester, connected: false);
    expect(find.textContaining('từ mới mỗi ngày'), findsNothing);
    await tester.tap(find.text('45 phút'));
    await tester.pumpAndSettle();
    expect((await budget.minutes()).chosen, 45);
  });
}
