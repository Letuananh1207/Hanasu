import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';

import '../fakes/cards.dart';
import '../helpers/practice_harness.dart';

/// Trượt thẻ tầng 1 hiện tại: mở hết 3 gợi ý rồi nói sai.
Future<void> fail(Harness h) async {
  h.n
    ..openHint()
    ..openHint()
    ..openHint();
  await h.say('はい');
}

void main() {
  group('Báo nhẹ (R-CHAM-11)', () {
    testWidgets('R-CHAM-11: không nghe được gì → báo nhẹ 3 giây rồi về dòng thường', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await h.say('');
      expect(h.view!.notHeard, isTrue);
      expect(h.view!.speechFaultOpen, isFalse);
      await tester.pump(notHeardDuration);
      expect(h.view!.notHeard, isFalse);
    });

    testWidgets('R-CHAM-11: báo nhẹ tắt ngay khi giữ mic lần kế', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await h.say('');
      await h.n.holdStart();
      await tester.pump();
      expect(h.view!.notHeard, isFalse);
      expect(h.view!.phase, PracticePhase.listening);
    });
  });

  group('Không có giọng đọc (R-CHAM-12)', () {
    testWidgets('R-CHAM-12: trượt → bỏ phát mẫu, vào thẳng chờ nhắc lại, loa tắt, có hàng "Cách thêm"', (tester) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      h.voice.hasVoice = false;
      await h.start();
      await fail(h);
      expect(h.view!.phase, PracticePhase.failAwaitRepeat);
      expect(h.view!.noVoice, isTrue);
      expect(h.view!.voiceHelp, isTrue);
      expect(h.voice.plays, 0);
      await h.n.replayModel();
      expect(h.voice.plays, 0);
      // Nhắc lại chưa khớp lần 1: không phát mẫu, quay lại chờ nhắc lại.
      await h.say('はい');
      expect(h.view!.phase, PracticePhase.failAwaitRepeat);
      expect(h.voice.plays, 0);
    });

    testWidgets('R-CHAM-12: hàng "Cách thêm" chỉ ở lần trượt đầu tiên trong phiên', (tester) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      h.voice.hasVoice = false;
      await h.start();
      await fail(h);
      await h.say('諦める');
      await h.advance();
      expect(h.view!.target, '気を配る');
      await fail(h);
      expect(h.view!.noVoice, isTrue);
      expect(h.view!.voiceHelp, isFalse);
    });

    testWidgets('R-CHAM-12: có giọng đọc → phát mẫu như thường, không có hàng "Cách thêm"', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await fail(h);
      expect(h.voice.plays, 1);
      expect(h.view!.noVoice, isFalse);
      expect(h.view!.voiceHelp, isFalse);
    });
  });

  group('Khay lỗi cố định (R-CHAM-13)', () {
    testWidgets('R-CHAM-13: từ chối quyền → khay; "Để sau" chỉ đóng khay, vẫn thẻ đó; giữ mic lại → khay hiện lại', (tester) async {
      final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
      await h.start();
      h.speech.startFault = SpeechFault.micDenied;
      await h.n.holdStart();
      await tester.pump();
      expect(h.view!.fault, SpeechFault.micDenied);
      expect(h.view!.notHeard, isFalse);
      h.n.dismissSpeechFault();
      expect(h.view!.fault, isNull);
      expect(h.view!.target, '諦める');
      expect(h.view!.phase, PracticePhase.waiting);
      await h.n.holdStart();
      await tester.pump();
      expect(h.view!.fault, SpeechFault.micDenied);
      expect((await h.stored(1)).dueDate, day(0));
    });

    testWidgets('R-CHAM-13: "Cho phép micro" → cho phép thì khay đóng; từ chối hẳn thì đổi sang khay MicBlocked', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      h.speech.startFault = SpeechFault.micDenied;
      await h.n.holdStart();
      h.system.onRequest = MicPermission.blocked;
      await h.n.allowMic();
      expect(h.view!.fault, SpeechFault.micBlocked);
      expect(h.system.opened, ['request']);
      h.n.dismissSpeechFault();
      h.speech.startFault = SpeechFault.micDenied;
      await h.n.holdStart();
      h.system.onRequest = MicPermission.granted;
      await h.n.allowMic();
      expect(h.view!.fault, isNull);
    });

    testWidgets('R-CHAM-13: quay lại app đã có quyền micro → khay MicBlocked tự đóng', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      h.speech.startFault = SpeechFault.micBlocked;
      h.system.permission = MicPermission.blocked;
      await h.n.holdStart();
      await h.n.recheckFault();
      expect(h.view!.fault, SpeechFault.micBlocked);
      h.system.permission = MicPermission.granted;
      await h.n.recheckFault();
      expect(h.view!.fault, isNull);
    });

    testWidgets('R-CHAM-13: thiếu nhận giọng tiếng Nhật → khay ngay khi vào Luyện, đồng hồ tầng 2 chưa chạy', (tester) async {
      final h = Harness(tester, [card(tier: CardTier.tier2)]);
      h.speech.checkFault = SpeechFault.sttMissing;
      await h.start();
      expect(h.speech.checks, 1);
      expect(h.view!.fault, SpeechFault.sttMissing);
      await tester.pump(const Duration(seconds: 5));
      expect(h.view!.timeRemaining, 1);
      expect(h.view!.phase, PracticePhase.waiting);
      // "Thử lại" khi đã tải gói → khay đóng, đồng hồ chạy.
      h.speech.checkFault = null;
      await h.n.recheckFault();
      expect(h.view!.fault, isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(h.view!.timeRemaining, lessThan(1));
    });

    testWidgets('R-CHAM-13: dịch vụ báo thiếu gói tiếng Nhật lúc thả mic → khay SttMissing, không tính lần nói', (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      h.speech.stopFault = SpeechFault.sttMissing;
      await h.say('諦める');
      expect(h.view!.fault, SpeechFault.sttMissing);
      expect(h.view!.phase, PracticePhase.waiting);
      expect((await h.stored(1)).tier, CardTier.tier1);
      expect(await h.log.recent(), isEmpty);
    });
  });
}
