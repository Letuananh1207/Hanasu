import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';

import '../../../fakes/cards.dart';
import '../../../helpers/practice_harness.dart';

/// Giữ mic khi micro / nhận giọng lỗi → khay hiện.
Future<void> holdWithFault(Harness h, SpeechFault fault) async {
  h.speech.startFault = fault;
  await h.n.holdStart();
  await h.tester.pumpAndSettle();
}

Future<void> resumeApp(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

/// Đợi hết mờ chéo (báo nhẹ, design Motion #10).
const fadeDone = Duration(milliseconds: 200);

void main() {
  testWidgets(
    'MicDenied: khay "Hanasu cần micro"; "Để sau" đóng khay, vẫn thẻ đó',
    (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await holdWithFault(h, SpeechFault.micDenied);
      expect(find.text('Hanasu cần micro'), findsOneWidget);
      expect(find.text('Cho phép micro'), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(find.text('Hanasu cần micro'), findsNothing);
      expect(h.view!.fault, isNull);
      expect(find.text('từ bỏ, bỏ cuộc'), findsOneWidget);
    },
  );

  testWidgets(
    'MicDenied → "Cho phép micro" bị từ chối hẳn → khay đổi sang MicBlocked có 3 bước',
    (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await holdWithFault(h, SpeechFault.micDenied);
      h.system.onRequest = MicPermission.blocked;
      await tester.tap(find.text('Cho phép micro'));
      await tester.pumpAndSettle();
      expect(find.text('Micro đang bị tắt cho Hanasu'), findsOneWidget);
      expect(find.text('Vào Quyền → Micro'), findsOneWidget);
      await tester.tap(find.text('Mở cài đặt ứng dụng'));
      expect(h.system.opened, ['request', 'app']);
    },
  );

  testWidgets('MicBlocked: quay lại app đã có quyền → khay tự đóng', (
    tester,
  ) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.system.permission = MicPermission.blocked;
    await holdWithFault(h, SpeechFault.micBlocked);
    expect(find.text('Micro đang bị tắt cho Hanasu'), findsOneWidget);
    h.system.permission = MicPermission.granted;
    await resumeApp(tester);
    expect(find.text('Micro đang bị tắt cho Hanasu'), findsNothing);
    expect(h.view!.fault, isNull);
  });

  testWidgets(
    'SttMissing: khay ngay khi vào Luyện; "Thử lại" khi đã tải gói → khay đóng',
    (tester) async {
      final h = Harness(tester, [card()]);
      h.speech.checkFault = SpeechFault.sttMissing;
      await h.start();
      await tester.pumpAndSettle();
      expect(find.text('Máy chưa nhận được tiếng Nhật'), findsOneWidget);
      await tester.tap(find.text('Mở cài đặt giọng nói'));
      expect(h.system.opened, ['recognizer']);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Máy chưa nhận được tiếng Nhật'), findsOneWidget);
      h.speech.checkFault = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Máy chưa nhận được tiếng Nhật'), findsNothing);
    },
  );

  testWidgets('PracticeNotHeard: tầng 1 không nghe được gì → báo nhẹ 3 giây', (
    tester,
  ) async {
    final h = Harness(tester, [card()]);
    await h.start();
    await h.say('');
    await tester.pump(fadeDone);
    await tester.pump(fadeDone);
    expect(find.text('Chưa nghe rõ, giữ mic và nói lại'), findsOneWidget);
    expect(find.text('Giữ để nói'), findsNothing);
    await tester.pump(notHeardDuration);
    await tester.pump(fadeDone);
    await tester.pump(fadeDone);
    expect(find.text('Chưa nghe rõ, giữ mic và nói lại'), findsNothing);
    expect(find.text('Giữ để nói'), findsOneWidget);
  });

  testWidgets('TimedNotHeard: tầng 3 không nghe được gì → báo nhẹ ngắn', (
    tester,
  ) async {
    final h = Harness(tester, [card(tier: CardTier.tier3)]);
    await h.start();
    await h.say('');
    expect(find.text('Chưa nghe rõ, nói lại'), findsOneWidget);
  });

  testWidgets(
    'FailNoVoice: loa tắt, dòng "Đọc theo cách đọc…", hàng "Cách thêm" mở khay VoiceMissing',
    (tester) async {
      final h = Harness(tester, [card()]);
      h.voice.hasVoice = false;
      await h.start();
      h.n
        ..openHint()
        ..openHint()
        ..openHint();
      await h.say('はい');
      await tester.pumpAndSettle();
      expect(
        find.text('Đọc theo cách đọc rồi giữ để nhắc lại'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Chưa có giọng đọc tiếng Nhật'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Nghe lại'), findsNothing);
      expect(find.text('Tôi đã nói đúng'), findsOneWidget);
      await tester.tap(find.textContaining('Cách thêm'));
      await tester.pumpAndSettle();
      expect(find.text('Thêm giọng đọc tiếng Nhật'), findsOneWidget);
      await tester.tap(find.text('Mở cài đặt giọng đọc'));
      expect(h.system.opened, ['voice']);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(find.text('Thêm giọng đọc tiếng Nhật'), findsNothing);
    },
  );
}
