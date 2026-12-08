import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/speech/stt_log_repository.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/core/utils/haptics.dart';
import 'package:hanasu/features/budget/data/budget_repository.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/data/kanji_radicals.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';
import 'package:hanasu/features/practice/ui/practice_screen.dart';

import '../fakes/speech_fake.dart';
import 'pump_app.dart';

/// Luồng một phiên qua notifier + màn Luyện, với speech/so khớp/âm mẫu giả. Ngày học: ngày 0.
class Harness {
  Harness(this.tester, List<Card> cards) : repo = InMemoryCardRepository(cards);

  final WidgetTester tester;
  final InMemoryCardRepository repo;
  final speech = FakeRecognizer();
  final voice = FakeVoice();
  final log = InMemorySttLogRepository();
  final system = FakeSpeechSystem();
  final haptics = FakeHaptics();
  final budget = InMemoryBudgetRepository();
  final clock = FakeClock(DateTime(2026, 12, 1, 10));

  Future<void> start() async {
    await tester.pumpApp(
      const PracticeScreen(),
      overrides: [
        cardRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(clock),
        budgetRepositoryProvider.overrideWithValue(budget),
        speechRecognizerProvider.overrideWithValue(speech),
        speechSystemProvider.overrideWithValue(system),
        hapticsProvider.overrideWithValue(haptics),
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
