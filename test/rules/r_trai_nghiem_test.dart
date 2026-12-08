import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/features/anki/data/anki_sync_status.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/widgets/session_done.dart';

import '../fakes/cards.dart';
import '../helpers/practice_harness.dart';
import '../helpers/pump_app.dart';

/// Kho thẻ chưa đọc xong số từ hôm nay (đĩa chậm).
final class _SlowCountRepository implements CardRepository {
  @override
  Stream<int> watchDueCount(DateTime day) => StreamController<int>().stream;

  @override
  Future<List<Card>> all() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Synced extends AnkiSyncStatusNotifier {
  @override
  AnkiSyncStatus build() => const AnkiSyncStatus(SyncPhase.done);
}

void main() {
  testWidgets(
    'R-TN-1: giữ mic → "Đang nghe…" ngay ở khung kế, không đợi dịch vụ nhận giọng mở xong',
    (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      h.speech.startGate = Completer<void>();
      unawaited(h.n.holdStart());
      await tester.pump();
      expect(h.view!.phase, PracticePhase.listening);
      expect(find.text('Đang nghe…'), findsOneWidget);
      h.speech.startGate!.complete();
    },
  );

  testWidgets(
    'R-TN-3: Trang chủ chưa đọc xong số từ → không hiện "0" / "không có từ", nút Bắt đầu chưa bật',
    (tester) async {
      await tester.pumpApp(
        HomeScreen(onStart: () {}),
        overrides: [
          ankiSyncStatusProvider.overrideWith(_Synced.new),
          cardRepositoryProvider.overrideWithValue(_SlowCountRepository()),
        ],
      );
      await tester.pump();
      expect(find.text('0'), findsNothing);
      expect(find.textContaining('không còn từ nào'), findsNothing);
      expect(tester.widget<MicButton>(find.byType(MicButton)).enabled, isFalse);
    },
  );

  testWidgets(
    'R-TN-3: Luyện chưa đọc xong kiểm nhận giọng → không hiện "hết phiên"',
    (tester) async {
      final h = Harness(tester, [card()]);
      h.speech.checkGate = Completer<void>();
      await h.start();
      expect(find.byType(SessionDone), findsNothing);
      await tester.pump(speechCheckWait);
    },
  );

  testWidgets(
    'R-TN-4: kiểm "máy nhận được tiếng Nhật" không trả lời → thẻ đầu hiện ngay, không đợi',
    (tester) async {
      final h = Harness(tester, [card()]);
      h.speech.checkGate = Completer<void>();
      await h.start();
      expect(h.view, isNotNull);
      expect(h.view!.phase, PracticePhase.waiting);
      expect(find.byType(MicButton), findsOneWidget);
      await tester.pump(speechCheckWait);
    },
  );

  testWidgets(
    'R-TN-4: kết quả kiểm đến sau (thiếu gói) → khay hiện đè lên thẻ, đồng hồ tầng 2 dừng',
    (tester) async {
      final h = Harness(tester, [card(tier: CardTier.tier2)]);
      h.speech
        ..checkGate = Completer<void>()
        ..checkFault = SpeechFault.sttMissing;
      await h.start();
      expect(h.view!.fault, isNull);
      await tester.pump(const Duration(milliseconds: 500));
      h.speech.checkGate!.complete();
      await tester.pump();
      expect(h.view!.fault, SpeechFault.sttMissing);
      final left = h.view!.timeRemaining;
      await tester.pump(const Duration(seconds: 2));
      expect(h.view!.timeRemaining, left);
      expect(h.view!.phase, PracticePhase.waiting);
    },
  );
}
