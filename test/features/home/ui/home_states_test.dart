import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/features/anki/data/anki_sync_status.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/home/logic/home_providers.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';

import '../../../fakes/cards.dart';
import '../../../helpers/pump_app.dart';

final class _Status extends AnkiSyncStatusNotifier {
  _Status(this.initial);
  final AnkiSyncStatus initial;
  @override
  AnkiSyncStatus build() => initial;
}

Future<void> pumpHome(
  WidgetTester tester, {
  required AnkiSyncStatus status,
  int due = 0,
  bool hasCards = false,
  VoidCallback? onRetry,
  void Function(BuildContext)? onConnect,
}) async {
  await tester.pumpApp(
    HomeScreen(onRetrySync: onRetry, onConnect: onConnect, onStart: () {}),
    overrides: [
      ankiSyncStatusProvider.overrideWith(() => _Status(status)),
      dueTodayCountProvider.overrideWithValue(due),
      cardRepositoryProvider.overrideWithValue(
        InMemoryCardRepository([if (hasCards) card()]),
      ),
    ],
  );
  await tester.pump();
}

bool micEnabled(WidgetTester tester) =>
    tester.widget<MicButton>(find.byType(MicButton)).enabled;

void main() {
  testWidgets('chưa kết nối: thông báo + nút Kết nối Anki, không số, không mic', (tester) async {
    var opened = 0;
    await pumpHome(
      tester,
      status: const AnkiSyncStatus(SyncPhase.notConfigured),
      onConnect: (_) => opened++,
    );
    expect(find.text('Kết nối Anki để bắt đầu'), findsOneWidget);
    expect(find.byType(MicButton), findsNothing);
    expect(find.text('0'), findsNothing);
    await tester.tap(find.text('Kết nối Anki'));
    expect(opened, 1);
  });

  testWidgets('đồng bộ lần đầu: vòng xoay + câu đang lấy từ, mic tắt', (tester) async {
    await pumpHome(tester, status: const AnkiSyncStatus(SyncPhase.syncing, firstSync: true));
    expect(find.text('Đang lấy từ của bạn từ Anki…'), findsOneWidget);
    expect(micEnabled(tester), isFalse);
  });

  testWidgets('đồng bộ các lần sau: không hiện gì, vẫn số từ', (tester) async {
    await pumpHome(tester, status: const AnkiSyncStatus(SyncPhase.syncing), due: 7);
    expect(find.text('Đang lấy từ của bạn từ Anki…'), findsNothing);
    expect(find.text('7'), findsOneWidget);
    expect(micEnabled(tester), isTrue);
  });

  testWidgets('0 từ hôm nay: số 0, câu giải thích, mic tắt', (tester) async {
    await pumpHome(tester, status: const AnkiSyncStatus(SyncPhase.done), hasCards: true);
    expect(find.text('0'), findsOneWidget);
    expect(find.textContaining('Hôm nay không còn từ nào để nói.'), findsOneWidget);
    expect(micEnabled(tester), isFalse);
  });

  testWidgets('lỗi đọc, đã có từ: vẫn luyện được + dải báo dưới đáy', (tester) async {
    var opened = 0;
    await pumpHome(
      tester,
      status: const AnkiSyncStatus(SyncPhase.failed),
      due: 12,
      hasCards: true,
      onConnect: (_) => opened++,
    );
    expect(find.text('12'), findsOneWidget);
    expect(micEnabled(tester), isTrue);
    await tester.tap(find.text('Không đọc được Anki lần này. Đang dùng từ đã có.'));
    expect(opened, 1);
  });

  testWidgets('lỗi đọc, chưa có từ: thông báo + Thử lại', (tester) async {
    var retried = 0;
    await pumpHome(
      tester,
      status: const AnkiSyncStatus(SyncPhase.failed),
      onRetry: () => retried++,
    );
    expect(find.text('Không đọc được AnkiDroid'), findsOneWidget);
    expect(find.text('Không đọc được Anki lần này. Đang dùng từ đã có.'), findsNothing);
    await tester.tap(find.text('Thử lại'));
    expect(retried, 1);
  });

  testWidgets('không có nút Đồng bộ ở mọi trạng thái (R-VAO-3)', (tester) async {
    for (final s in SyncPhase.values) {
      await pumpHome(tester, status: AnkiSyncStatus(s), hasCards: true, due: 3);
      expect(find.textContaining('Đồng bộ'), findsNothing);
    }
  });
}
