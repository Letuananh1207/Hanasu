import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/practice/logic/repeat_step.dart';
import 'package:hanasu/features/practice/logic/session.dart';

// Thẻ A…G = id 1…7.
const a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7;

List<int> order(Session s) {
  final out = <int>[];
  while (!s.isDone) {
    out.add(s.current!);
    s = s.removeCurrent();
  }
  return out;
}

void main() {
  group('Phiên (R-PHIEN)', () {
    test('R-PHIEN-1: thẻ trượt chèn lại sau 5 thẻ khác; còn ít hơn 5 thì cuối phiên', () {
      expect(order(Session.start([a, b, c, d, e, f, g]).failCurrent()), [b, c, d, e, f, a, g]);
      expect(order(Session.start([a, b, c]).failCurrent()), [b, c, a]);
    });

    test('R-PHIEN-5: chèn lại tối đa 2 lần; trượt lần 3 rời phiên', () {
      var s = Session.start([a]);
      expect(s.currentLeavesOnFail, isFalse);
      s = s.failCurrent();
      expect(s.current, a);
      s = s.failCurrent();
      expect(s.current, a);
      expect(s.currentLeavesOnFail, isTrue);
      s = s.failCurrent();
      expect(s.isDone, isTrue);
    });

    test('R-PHIEN-2: hết thẻ → kết thúc phiên', () {
      expect(Session.start(const []).isDone, isTrue);
      expect(Session.start([a]).removeCurrent().isDone, isTrue);
    });

    test('R-PHIEN-6: mỗi thẻ trừ ngay sau lần thử đầu; thẻ chèn lại không làm tăng số', () {
      var s = Session.start([for (var i = 1; i <= 12; i++) i]);
      expect(s.remainingNew, 12);
      s = s.failCurrent();
      expect(s.remainingNew, 11);
      s = s.removeCurrent();
      expect(s.remainingNew, 10);
      // Thẻ 1 quay lại vẫn không làm tăng số.
      while (s.current != 1) {
        s = s.removeCurrent();
      }
      expect(s.remainingNew, 6);
    });

    test('R-TANG-5: chỉ lần thử đầu trong phiên được tính', () {
      var s = Session.start([a, b]);
      expect(s.isFirstAttempt, isTrue);
      s = s.failCurrent();
      expect(s.current, b);
      s = s.removeCurrent();
      expect(s.current, a);
      expect(s.isFirstAttempt, isFalse);
    });
  });

  group('Nhắc lại (R-NHAC)', () {
    RepeatStep ready() => const RepeatStep.start(FailReason.timeUp)
        .modelStarted()
        .modelFinished();

    test('R-NHAC-1: bước nhắc lại chờ mãi — chỉ đổi khi có sự kiện', () {
      final s = ready();
      expect(s.phase, RepeatPhase.awaitRepeat);
      expect(s.modelFinished().phase, RepeatPhase.awaitRepeat);
      expect(s.isFinished, isFalse);
    });

    test('R-NHAC-2: câu nhắc lại khớp → xong', () {
      expect(ready().holdStarted().heard(matched: true).phase, RepeatPhase.done);
    });

    test('R-NHAC-3: không khớp lần 1 → phát mẫu lại, nói lại; lần 2 → chấp nhận', () {
      var s = ready().holdStarted().heard(matched: false);
      expect(s.phase, RepeatPhase.mismatchReplaying);
      s = s.modelFinished();
      expect(s.phase, RepeatPhase.awaitRepeat);
      s = s.holdStarted().heard(matched: false);
      expect(s.phase, RepeatPhase.done);
    });

    test('R-NHAC-4: "Tôi đã nói đúng" kết thúc bước nhắc lại', () {
      expect(ready().claim().phase, RepeatPhase.claimed);
      expect(const RepeatStep.start(FailReason.hintsUsedUp).claim().phase, RepeatPhase.claimed);
      // Không bấm được khi đang nghe.
      expect(ready().holdStarted().claim().phase, RepeatPhase.listening);
    });
  });
}
