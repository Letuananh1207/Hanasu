import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/theme/app_motion.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';

import '../fakes/cards.dart';
import '../helpers/practice_harness.dart';

/// Hỏi cách đọc lần đầu trên màn Luyện (thiết kế 2026-12-08.8 `PracticeReading*`).
void main() {
  Card kyou({ReadingSource source = ReadingSource.auto}) =>
      card(target: '今日', reading: 'きょう', addedOn: day(-30)).copyWith(
        readingSource: source,
        readingChoices: source == ReadingSource.user
            ? const []
            : const ['きょう', 'こんにち'],
      );

  testWidgets(
    'R-VAO-7: đạt thẻ nhiều cách đọc chưa chọn → hỏi sau kết quả, chưa chọn không tự chuyển; chọn → lưu `user`, chuyển thẻ',
    (tester) async {
      final h = Harness(tester, [kyou(), card(id: 2, addedOn: day(-30))]);
      await h.start();
      // Trước khi nói: không lộ cách đọc.
      expect(find.text('Từ này đọc là'), findsNothing);
      await h.say('今日');
      expect(h.view!.phase, PracticePhase.passed);
      expect(h.view!.readingChoices, ['きょう', 'こんにち']);
      await tester.pump(AppMotion.slow);
      expect(find.text('Từ này đọc là'), findsOneWidget);
      expect(find.text('Chọn cách đọc để sang từ tiếp theo'), findsOneWidget);

      // Chưa chọn → không tự chuyển.
      await h.advance();
      await h.advance();
      expect(h.view!.turn, 1);

      await tester.tap(find.text('こんにち'));
      await tester.pump(AppMotion.slow);
      expect(find.text('Đã lưu, lần sau không hỏi nữa'), findsOneWidget);
      expect(find.text('Đang chuyển sang từ tiếp theo…'), findsOneWidget);
      final saved = (await h.repo.all()).firstWhere((c) => c.ankiNoteId == 1);
      expect(saved.reading, 'こんにち');
      expect(saved.readingSource, ReadingSource.user);
      expect(saved.needsReading, isFalse);

      await h.advance();
      expect(h.view!.turn, 2);
    },
  );

  testWidgets(
    'R-VAO-7: đã chọn cách đọc → không hỏi nữa, tự chuyển như thường',
    (tester) async {
      final h = Harness(tester, [
        kyou(source: ReadingSource.user),
        card(id: 2, addedOn: day(-30)),
      ]);
      await h.start();
      await h.say('今日');
      expect(h.view!.readingChoices, isEmpty);
      await h.advance();
      expect(h.view!.turn, 2);
      expect(autoAdvanceDelay, isNot(Duration.zero));
    },
  );

  Future<void> failByHints(Harness h) async {
    for (var i = 0; i < 3; i++) {
      h.n.openHint();
    }
    await h.say('明日');
  }

  testWidgets(
    'R-VAO-7, R-NHAC-1: trượt thẻ nhiều cách đọc chưa chọn → hỏi trước khi phát mẫu, không loa, mic tắt; chọn → phát mẫu theo cách đã chọn, nhắc lại như cũ',
    (tester) async {
      final h = Harness(tester, [kyou(), card(id: 2, addedOn: day(-30))]);
      await h.start();
      await failByHints(h);
      expect(h.view!.phase, PracticePhase.failHintsUsedUp);
      expect(h.view!.awaitingReading, isTrue);
      expect(h.voice.plays, 0);
      await tester.pump(AppMotion.slow);
      expect(find.text('Từ này đọc là'), findsOneWidget);
      expect(find.text('Chọn cách đọc để nghe âm mẫu'), findsOneWidget);
      expect(find.bySemanticsLabel('Nghe lại'), findsNothing);
      expect(find.text('Tôi đã nói đúng'), findsOneWidget);
      // Không tự chuyển, không giới hạn giờ.
      await h.advance();
      await h.advance();
      expect(h.view!.turn, 1);

      await tester.tap(find.text('こんにち'));
      await tester.pump();
      await tester.pump();
      expect(h.voice.plays, 1);
      expect(h.voice.lastReading, 'こんにち');
      expect(h.view!.phase, PracticePhase.failAwaitRepeat);
      await tester.pump(AppMotion.slow);
      expect(find.text('Đã lưu, lần sau không hỏi nữa'), findsOneWidget);
      expect((await h.stored(1)).readingSource, ReadingSource.user);
    },
  );

  testWidgets(
    'R-CHAM-9: đang hỏi cách đọc mà bấm "Tôi đã nói đúng" → ghi nhận, cách đọc chưa chọn (hỏi lại lần sau)',
    (tester) async {
      final h = Harness(tester, [kyou(), card(id: 2, addedOn: day(-30))]);
      await h.start();
      await failByHints(h);
      await h.n.claimCorrect();
      await tester.pump();
      expect(h.view!.phase, PracticePhase.failClaimed);
      expect(h.view!.readingChoices, isEmpty);
      expect(h.voice.plays, 0);
      expect((await h.stored(1)).needsReading, isTrue);
    },
  );
}
