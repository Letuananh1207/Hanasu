import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/speech/stt_log_repository.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/data/kanji_radicals.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../fakes/cards.dart';
import '../fakes/speech_fake.dart';
import '../helpers/pump_app.dart';

/// Luồng một phiên qua notifier + màn Luyện, với speech/so khớp/âm mẫu giả. Ngày học: ngày 0.
class Harness {
  Harness(this.tester, List<Card> cards) : repo = InMemoryCardRepository(cards);

  final WidgetTester tester;
  final InMemoryCardRepository repo;
  final speech = FakeRecognizer();
  final voice = FakeVoice();
  final log = InMemorySttLogRepository();

  Future<void> start() async {
    await tester.pumpApp(
      const PracticeScreen(),
      overrides: [
        cardRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 12, 1, 10))),
        speechRecognizerProvider.overrideWithValue(speech),
        targetMatcherProvider.overrideWithValue(FakeMatcher()),
        modelVoiceProvider.overrideWithValue(voice),
        sttLogRepositoryProvider.overrideWithValue(log),
        kanjiRadicalsProvider.overrideWithValue(
          const AsyncData(MapKanjiRadicals({'諦': '言'})),
        ),
      ],
    );
    await tester.pump();
  }

  ProviderContainer get _c =>
      ProviderScope.containerOf(tester.element(find.byType(PracticeScreen)));

  PracticeNotifier get n => _c.read(practiceProvider.notifier);

  PracticeViewState? get view => _c.read(practiceViewProvider);

  Future<void> say(String text) async {
    speech.say.add(text);
    await n.holdStart();
    await n.holdEnd();
    await tester.pump();
  }

  Future<void> advance() => tester.pump(autoAdvanceDelay);

  Future<Card> stored(int id) async =>
      (await repo.all()).firstWhere((c) => c.ankiNoteId == id);
}

void main() {
  testWidgets('R-PHIEN-3: đạt → hiện kết quả, tự chuyển thẻ tiếp theo', (tester) async {
    final h = Harness(tester, [card(id: 1), card(id: 2, target: '気を配る')]);
    await h.start();
    expect(h.view!.target, '諦める');
    await h.say('途中で諦めました');
    expect(h.view!.phase, PracticePhase.passed);
    expect(h.view!.sentence, '途中で諦めました');
    expect((await h.stored(1)).tier, CardTier.tier2);
    await h.advance();
    expect(h.view!.target, '気を配る');
    expect(h.view!.phase, PracticePhase.waiting);
  });

  testWidgets('R-CHAM-7: tầng 2 hết 3 giây → trượt vì hết giờ, phát âm mẫu, chờ nhắc lại', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    expect(h.view!.timeLimited, isTrue);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(h.voice.plays, 1);
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    final c = await h.stored(1);
    expect((c.tier, c.dueDate), (CardTier.tier1, day(1)));
  });

  testWidgets('R-CHAM-7: tầng 1 đã mở 3 gợi ý mà nói sai → trượt', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.n
      ..openHint()
      ..openHint();
    await h.say('はい');
    expect(h.view!.phase, PracticePhase.waiting);
    h.n.openHint();
    await h.say('はい');
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
  });

  testWidgets('R-TANG-3: đạt nhờ gợi ý → giữ tầng, gặp lại mai', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2, intervalStep: 1)]);
    await h.start();
    h.n.openHint();
    await h.say('諦める');
    final c = await h.stored(1);
    expect((c.tier, c.intervalStep, c.dueDate), (CardTier.tier2, 1, day(1)));
  });

  testWidgets('R-NHAC-3, R-NHAC-5: nhắc sai 2 lần → chấp nhận; lịch ôn không đổi', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2), card(id: 2)]);
    await h.start();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    final afterFail = await h.stored(1);
    await h.say('はい');
    expect(h.voice.plays, 2);
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    await h.say('はい');
    expect(h.view!.phase, PracticePhase.failDone);
    expect(await h.stored(1), afterFail);
  });

  testWidgets('R-NHAC-1: bước nhắc lại chờ mãi; kết quả trượt đã ghi trước khi nhắc', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(minutes: 2));
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    expect((await h.stored(1)).tier, CardTier.tier1);
  });

  testWidgets('R-TANG-5, R-PHIEN-1: thẻ trượt quay lại trong phiên; làm lại đạt không lên tầng', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2), card(id: 2, target: '気を配る')]);
    await h.start();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await h.say('諦めます');
    expect(h.view!.phase, PracticePhase.failDone);
    await h.advance();
    expect(h.view!.target, '気を配る');
    await h.say('気を配る');
    await h.advance();
    expect(h.view!.target, '諦める');
    await h.say('諦めた');
    expect(h.view!.phase, PracticePhase.passed);
    expect((await h.stored(1)).tier, CardTier.tier1);
    await h.advance();
    expect(h.view!.sessionDone, isTrue);
  });

  testWidgets('R-PHIEN-5: trượt lần 3 → rời phiên (FailDoneLast)', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    for (var i = 1; i <= 3; i++) {
      h.n
        ..openHint()
        ..openHint()
        ..openHint();
      await h.say('はい');
      await h.say('諦める');
      expect(h.view!.phase, i < 3 ? PracticePhase.failDone : PracticePhase.failDoneLast);
      await h.advance();
    }
    expect(h.view!.sessionDone, isTrue);
  });

  testWidgets('R-CHAM-9, R-NHAC-4: "Tôi đã nói đúng" ở lần thử đầu → đạt nhờ gợi ý, rời phiên', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier3, intervalStep: 2, tier3PassDays: 1)]);
    await h.start();
    await tester.pump(const Duration(seconds: 8));
    await tester.pump();
    await h.n.claimCorrect();
    await tester.pump();
    expect(h.view!.phase, PracticePhase.failClaimed);
    final c = await h.stored(1);
    expect((c.tier, c.intervalStep, c.tier3PassDays, c.dueDate), (CardTier.tier3, 2, 1, day(1)));
    await h.advance();
    expect(h.view!.sessionDone, isTrue);
  });

  testWidgets('R-CHAM-9: "Tôi đã nói đúng" ở lần làm lại → chỉ rời phiên, trượt lần đầu giữ nguyên', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await h.say('諦める');
    await h.advance();
    // Lần làm lại (thẻ đã lùi về tầng 1): mở hết gợi ý rồi nói sai → trượt lần 2.
    h.n
      ..openHint()
      ..openHint()
      ..openHint();
    await h.say('はい');
    await h.n.claimCorrect();
    await tester.pump();
    expect((await h.stored(1)).tier, CardTier.tier1);
    await h.advance();
    expect(h.view!.sessionDone, isTrue);
  });

  testWidgets('Màn Luyện: thao tác mic thật gọi notifier', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.speech.say.add('諦めました');
    final gesture = await tester.startGesture(tester.getCenter(find.byType(MicButton)));
    await tester.pump();
    expect(h.view!.phase, PracticePhase.listening);
    await gesture.up();
    await tester.pump();
    expect(h.view!.phase, PracticePhase.passed);
    await h.advance();
    expect(find.text('Xong hôm nay'), findsOneWidget);
    expect(find.byType(MicButton), findsNothing);
  });

  testWidgets('R-CHAM-6: mở gợi ý lần lượt 3 mức, thẻ luôn đủ 3 hàng, mở hết thì nút tắt', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    expect(h.view!.hints, isNull);
    expect(find.text('Gợi ý'), findsOneWidget);

    await tester.tap(find.text('Gợi ý'));
    await tester.pump();
    expect(h.view!.hintsOpened, 1);
    expect(find.text('あ…'), findsOneWidget);
    expect(find.text('Âm đầu'), findsOneWidget);
    expect(find.text('Bộ kanji'), findsOneWidget);
    expect(find.text('Số mora'), findsOneWidget);
    expect(find.bySemanticsLabel('Chưa mở'), findsNWidgets(2));
    expect(find.text('言'), findsNothing);

    await tester.tap(find.text('Gợi ý tiếp'));
    await tester.pump();
    expect(find.text('言'), findsOneWidget);
    expect(find.bySemanticsLabel('Chưa mở'), findsOneWidget);

    await tester.tap(find.text('Gợi ý tiếp'));
    await tester.pump();
    expect(find.text('5 mora'), findsOneWidget);
    expect(find.bySemanticsLabel('Chưa mở'), findsNothing);
    expect(find.text('Hết gợi ý'), findsOneWidget);
    expect(find.text('Lần nói này là lần cuối'), findsOneWidget);
    await tester.tap(find.text('Hết gợi ý'));
    await tester.pump();
    expect(h.view!.hintsOpened, 3);
  });

  testWidgets('R-CHAM-6: không mở gợi ý khi đang nghe; tầng 2 mở gợi ý thì giờ vẫn chạy', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    h.n.openHint();
    await tester.pump(const Duration(seconds: 1));
    expect(h.view!.hintsOpened, 1);
    expect(h.view!.timeRemaining, lessThan(1));
    await h.n.holdStart();
    h.n.openHint();
    await tester.pump();
    expect(h.view!.hintsOpened, 1);
  });

  testWidgets('Thả mic → "Đang nhận dạng…", mic và Gợi ý tắt, có kết quả thì chấm', (tester) async {
    final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
    await h.start();
    h.speech
      ..gate = Completer<void>()
      ..say.add('諦めました');
    await h.n.holdStart();
    final end = h.n.holdEnd();
    await tester.pump();
    expect(h.view!.phase, PracticePhase.recognizing);
    expect(find.text('Đang nhận dạng…'), findsOneWidget);
    expect(tester.widget<MicButton>(find.byType(MicButton)).enabled, isFalse);
    h.speech.gate!.complete();
    await end;
    await tester.pump();
    expect(h.view!.phase, PracticePhase.passed);
  });

  testWidgets('R-PHIEN-2: thẻ cuối → "Xong từ cuối cùng…", rồi hết phiên, không tự về', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    await h.say('諦めました');
    expect(h.view!.lastCard, isTrue);
    expect(h.view!.progress, 1);
    expect(find.text('Xong từ cuối cùng…'), findsOneWidget);
    expect(tester.widget<MicButton>(find.byType(MicButton)).enabled, isFalse);
    expect(find.text('Gợi ý'), findsNothing);
    await h.advance();
    expect(h.view!.sessionDone, isTrue);
    expect(find.text('Xong hôm nay'), findsOneWidget);
    expect(find.text('Hẹn gặp lại ngày mai.'), findsOneWidget);
    expect(find.text('Về Trang chủ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Xong hôm nay'), findsOneWidget);
  });

  testWidgets('R-PHIEN-2: thẻ trượt còn quay lại thì chưa phải thẻ cuối', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.n
      ..openHint()
      ..openHint()
      ..openHint();
    await h.say('はい');
    await h.say('諦める');
    expect(h.view!.phase, PracticePhase.failDone);
    expect(h.view!.lastCard, isFalse);
  });

  testWidgets('R-CHAM-11: không nghe được gì → không tính, vẫn chờ nói (kể cả đã mở hết gợi ý)', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.n
      ..openHint()
      ..openHint()
      ..openHint();
    await h.say('');
    expect(h.view!.phase, PracticePhase.waiting);
    expect(h.view!.hintsOpened, 3);
    expect(find.text('Lần nói này là lần cuối'), findsOneWidget);
    expect((await h.stored(1)).tier, CardTier.tier1);
    expect((await h.stored(1)).dueDate, day(0));
  });

  testWidgets('R-CHAM-11: micro lỗi khi bắt đầu nghe → khay lỗi, đóng khay → quay lại chờ nói', (tester) async {
    final h = Harness(tester, [card()]);
    await h.start();
    h.speech.failStart = true;
    await h.n.holdStart();
    await tester.pump();
    expect(h.view!.phase, PracticePhase.waiting);
    expect(h.view!.speechFaultOpen, isTrue);
    expect((await h.stored(1)).tier, CardTier.tier1);
    h.n.dismissSpeechFault();
    expect(h.view!.speechFaultOpen, isFalse);
    h.speech.failStart = false;
    await h.say('途中で諦めました');
    expect(h.view!.phase, PracticePhase.passed);
  });

  testWidgets('R-CHAM-11: tầng 2 còn 1,5 giây, bị từ chối quyền micro → đồng hồ đứng; đóng khay → chạy tiếp từ 1,5 giây', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    await tester.pump(const Duration(milliseconds: 1500));
    h.speech.failStart = true;
    await h.n.holdStart();
    await tester.pump();
    expect(h.view!.speechFaultOpen, isTrue);
    final left = h.view!.timeRemaining;
    expect(left, closeTo(0.5, 0.02));
    // Khay mở lâu hơn cả giới hạn 3 giây → vẫn không trượt, đồng hồ không chạy, không về đầy.
    await tester.pump(const Duration(seconds: 5));
    expect(h.view!.phase, PracticePhase.waiting);
    expect(h.view!.timeRemaining, left);
    h.n.dismissSpeechFault();
    await tester.pump(const Duration(milliseconds: 500));
    expect(h.view!.timeRemaining, lessThan(left));
    expect(h.view!.timeRemaining, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(h.view!.phase.isFail, isTrue);
  });

  testWidgets('R-CHAM-11: tầng 2 không nghe được gì (văn bản rỗng) → đồng hồ chạy tiếp, không hiện khay lỗi', (tester) async {
    final h = Harness(tester, [card(tier: CardTier.tier2)]);
    await h.start();
    await tester.pump(const Duration(seconds: 1));
    await h.say('');
    final left = h.view!.timeRemaining;
    expect(h.view!.phase, PracticePhase.waiting);
    expect(h.view!.speechFaultOpen, isFalse);
    await tester.pump(const Duration(milliseconds: 500));
    expect(h.view!.timeRemaining, lessThan(left));
  });

  testWidgets('R-CHAM-11: nhắc lại mà không nghe được gì → vẫn chờ nhắc lại, không tính lần không khớp', (tester) async {
    final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
    await h.start();
    h.n
      ..openHint()
      ..openHint()
      ..openHint();
    await h.say('はい');
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    await h.say('');
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    expect(h.voice.plays, 1);
    await h.say('はい');
    expect(h.view!.phase, PracticePhase.failAwaitRepeat);
    expect(h.voice.plays, 2); // lần không khớp đầu tiên → phát mẫu lại (R-NHAC-3)
  });

  testWidgets('R-CHAM-10: mỗi lần nói (cả nhắc lại) ghi một dòng văn bản; không nghe được gì thì không ghi', (tester) async {
    final h = Harness(tester, [card(), card(id: 2, target: '気を配る')]);
    await h.start();
    await h.say('');
    await h.say('やめました');
    h.n
      ..openHint()
      ..openHint()
      ..openHint();
    await h.say('はい');
    await h.say('諦めます');
    final lines = await h.log.recent();
    expect(lines.map((e) => (e.target, e.transcript, e.matched)), [('諦める', '諦めます', true), ('諦める', 'はい', false), ('諦める', 'やめました', false)]);
    expect(lines.first.at, DateTime(2026, 12, 1, 10));
  });
}
