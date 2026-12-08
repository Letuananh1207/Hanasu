import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/reading_lookup.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/data/models/anki_note.dart';
import 'package:hanasu/features/anki/data/models/waiting_word.dart';
import 'package:hanasu/features/anki/data/waiting_repository.dart';
import 'package:hanasu/features/anki/logic/anki_sync.dart';
import 'package:hanasu/features/anki/logic/field_mapper.dart';
import 'package:hanasu/features/anki/logic/intake.dart';
import 'package:hanasu/features/anki/logic/word_queue.dart';
import 'package:hanasu/features/budget/data/budget_repository.dart';
import 'package:hanasu/features/budget/data/models/budget.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../fakes/anki_fake.dart';
import '../fakes/cards.dart';
import '../fakes/morph_fixtures.dart';

AnkiNote note(int id, {String target = '諦める'}) => AnkiNote(
  noteId: id,
  target: target,
  reading: 'あきらめる',
  meaningVi: 'từ bỏ, bỏ cuộc',
  situationsVi: const [situationA, situationB, situationC],
);

const coreMapping = FieldMapping(
  target: 'Expression',
  reading: 'Reading',
  meaningVi: 'Meaning',
  situations: ['Situations'],
);

final class _FixedClock implements Clock {
  _FixedClock(this.t);
  DateTime t;
  @override
  DateTime now() => t;
}

/// Đồng bộ với deck `N2` đã chọn, ngày học [n] (10:00 sáng).
({
  AnkiSync sync,
  InMemoryCardRepository cards,
  FakeAnkiSource source,
  _FixedClock clock,
  InMemoryBudgetRepository budget,
  InMemoryWaitingRepository waiting,
})
setup({
  List<FakeAnkiNote> notes = const [],
  AnkiConfig config = const AnkiConfig(
    deckNames: ['N2'],
    mappings: {100: coreMapping},
  ),
  int n = 0,
}) {
  final source = FakeAnkiSource(notes: notes);
  final cards = InMemoryCardRepository();
  final clock = _FixedClock(day(n).add(const Duration(hours: 10)));
  final budget = InMemoryBudgetRepository();
  final waiting = InMemoryWaitingRepository();
  return (
    sync: AnkiSync(
      source: source,
      config: InMemoryAnkiConfigRepository(config),
      cards: cards,
      clock: clock,
      budget: budget,
      waiting: waiting,
      readings: MorphReadingLookup(FixtureTokenizer()),
    ),
    cards: cards,
    source: source,
    clock: clock,
    budget: budget,
    waiting: waiting,
  );
}

void main() {
  test('R-VAO-1: thẻ Anki vào app khi interval ≥ 21 ngày', () async {
    expect(
      ankiSearchQuery(deckNames: ['N2'], minIntervalDays: matureIntervalDays),
      '(deck:"N2") prop:ivl>=21',
    );
    final s = setup(
      notes: [fakeNote(1, intervalDays: 21), fakeNote(2, intervalDays: 20)],
    );
    await s.sync.run();
    expect(s.source.minIntervals.first, 21);
    final cards = await s.cards.all();
    expect(cards.map((c) => c.ankiNoteId), [1]);
    expect(cards.single.tier, CardTier.tier1);
    expect(cards.single.dueDate, day(0));
  });

  test(
    'R-VAO-2: số từ mới theo ngân sách của ngày, số còn lại sang hôm sau; thấy sớm hơn vào trước, cùng ngày nấc khoảng ôn lớn trước',
    () {
      WaitingWord w(int id, {int seen = 1, int tier = 21, int? order}) =>
          WaitingWord(
            note: note(id),
            firstSeen: day(seen),
            intervalTier: tier,
            sourceOrder: order ?? id,
          );
      final waiting = [for (var i = 1; i <= 8; i++) w(i)];
      final d1 = pickToEnter(
        waiting: waiting,
        existing: const [],
        today: day(1),
        newToday: 3,
      );
      expect(d1.map((w) => w.noteId), [1, 2, 3]);
      final entered = [for (final x in d1) enterCard(x.note, day(1))];
      expect(
        pickToEnter(
          waiting: waiting.skip(3),
          existing: entered,
          today: day(1),
          newToday: 3,
        ),
        isEmpty,
      );
      expect(
        pickToEnter(
          waiting: waiting.skip(3),
          existing: entered,
          today: day(2),
          newToday: 15,
        ).map((w) => w.noteId),
        [4, 5, 6, 7, 8],
      );

      // Cùng thấy ngày 1: ivl 90 trước ivl 25; thấy ngày 2 (ivl 400) sau mọi thẻ ngày 1.
      expect(
        pickToEnter(
          waiting: [
            w(1, tier: 21, order: 0),
            w(2, tier: 90, order: 1),
            w(3, seen: 2, tier: 365, order: 0),
          ],
          existing: const [],
          today: day(2),
          newToday: 15,
        ).map((w) => w.noteId),
        [2, 1, 3],
      );
    },
  );

  test(
    'R-VAO-2: đồng bộ xếp theo nấc khoảng ôn; từ chưa vào được nằm trong danh sách chờ, giữ ngày thấy đầu',
    () async {
      final s = setup(
        notes: [
          fakeNote(1, intervalDays: 25),
          fakeNote(2, intervalDays: 90),
          fakeNote(3, intervalDays: 40),
        ],
      );
      await s.budget.saveMinutes(const DailyMinutes(current: 10));
      await s.budget.saveState(
        const BudgetState(secPerCard: 100, cardsPerWord: 3),
      );
      await s.sync.run();
      // 600 / 300 = 2 từ mới: ivl 90 rồi 40.
      expect((await s.cards.all()).map((c) => c.ankiNoteId), [2, 3]);
      final left = await s.waiting.all();
      expect(left.single.noteId, 1);
      expect(left.single.firstSeen, day(0));
    },
  );

  test(
    'R-VAO-2: đồng bộ dùng ngân sách 20 phút mặc định — 0 thẻ đến hạn → 15 từ mới',
    () async {
      final s = setup(notes: [for (var i = 1; i <= 20; i++) fakeNote(i)]);
      await s.sync.run();
      expect(await s.cards.all(), hasLength(15));
    },
  );

  test(
    'R-VAO-3: đồng bộ tự chạy, thẻ mature mới tự xuất hiện ở lần mở app sau',
    () async {
      final s = setup(notes: [fakeNote(1)]);
      expect(await s.sync.run(), SyncOutcome.done);
      expect((await s.cards.all()).map((c) => c.ankiNoteId), [1]);

      // Thẻ 2 vừa mature trong Anki → lần mở app hôm sau tự có, không bấm gì.
      s.source.notes = [fakeNote(1), fakeNote(2)];
      s.clock.t = day(1).add(const Duration(hours: 10));
      await s.sync.run();
      final all = await s.cards.all();
      expect(all.map((c) => c.ankiNoteId), unorderedEquals([1, 2]));
      expect(all.firstWhere((c) => c.ankiNoteId == 2).addedOn, day(1));
    },
  );

  test('R-VAO-4: từ đích là cả cụm', () {
    final c = enterCard(note(1, target: '気を配る'), day(0));
    expect(c.target, '気を配る');
  });

  test(
    'R-VAO-5: nội dung lấy theo cách ghép trường; chỉ deck đã chọn; chưa chọn deck → không đồng bộ',
    () async {
      final s = setup(
        notes: [
          fakeNote(1, target: '<b>諦める</b>', situations: 'A<br>B<br>C'),
          fakeNote(2, deck: 'N3'),
          fakeNote(3, deck: 'N2::Động từ'),
        ],
      );
      await s.sync.run();
      final cards = {for (final c in await s.cards.all()) c.ankiNoteId: c};
      expect(cards.keys, unorderedEquals([1, 3]));
      expect(cards[1]!.target, '諦める');
      expect(cards[1]!.reading, 'あきらめる');
      expect(cards[1]!.meaningVi, 'từ bỏ, bỏ cuộc');
      expect(cards[1]!.situationsVi, ['A', 'B', 'C']);

      final none = setup(notes: [fakeNote(1)], config: AnkiConfig.empty);
      expect(await none.sync.run(), SyncOutcome.notConfigured);
      expect(await none.cards.all(), isEmpty);

      // Note type chưa có cách ghép → bỏ qua.
      final unmapped = setup(
        notes: [fakeNote(1)],
        config: const AnkiConfig(deckNames: ['N2']),
      );
      await unmapped.sync.run();
      expect(await unmapped.cards.all(), isEmpty);

      // Ghép bằng nhiều trường tình huống.
      expect(
        mapNote(
          fakeNote(4, reading: 'X', situations: 'Y').raw,
          coreType,
          const FieldMapping(
            target: 'Expression',
            meaningVi: 'Meaning',
            situations: ['Reading', 'Situations'],
          ),
        )!.situationsVi,
        ['X', 'Y'],
      );
    },
  );

  test(
    'R-VAO-6: đồng bộ cập nhật nội dung thẻ đã có, giữ nguyên tiến độ',
    () async {
      final s = setup(notes: [fakeNote(1, situations: 'A')], n: 1);
      await s.cards.save(
        card(
          id: 1,
          tier: CardTier.tier2,
          intervalStep: 2,
          due: day(4),
          addedOn: day(0),
          situations: const ['A'],
        ),
      );

      s.source.notes = [fakeNote(1, situations: 'A<br>B<br>C')];
      await s.sync.run();
      final c = (await s.cards.all()).single;
      expect(c.situationsVi, ['A', 'B', 'C']);
      expect(c.tier, CardTier.tier2);
      expect(c.intervalStep, 2);
      expect(c.tier3PassDays, 0);
      expect(c.dueDate, day(4));
      expect(c.addedOn, day(0));
    },
  );

  test(
    'R-VAO-5: đọc trường — furigana, HTML, âm thanh; Nghĩa chỉ dòng đầu; thiếu Nghĩa → không vào app',
    () {
      const type = AnkiNoteType(
        id: 200,
        name: 'Japanese (recognition)',
        fieldNames: ['Expression', 'Meaning', 'Reading', 'Situation', 'Audio'],
      );
      const mapping = FieldMapping(
        target: 'Expression',
        reading: 'Reading',
        meaningVi: 'Meaning',
        situations: ['Situation'],
      );
      final n = mapNote(
        const RawAnkiNote(
          noteId: 24,
          noteTypeId: 200,
          fields: [
            '<b>諦[あきら]める</b>',
            'từ bỏ, bỏ cuộc<br><span style="color:grey">(諦めない: không bỏ cuộc)</span>',
            '',
            'Bạn khuyên bạn mình đừng bỏ cuộc dù kỳ thi khó.<div>Bạn kể đã thôi không học piano nữa.</div>',
            '[sound:akirameru.mp3]',
          ],
        ),
        type,
        mapping,
      )!;
      expect(n.target, '諦める');
      expect(n.reading, 'あきらめる');
      expect(n.meaningVi, 'từ bỏ, bỏ cuộc');
      expect(n.situationsVi, [
        'Bạn khuyên bạn mình đừng bỏ cuộc dù kỳ thi khó.',
        'Bạn kể đã thôi không học piano nữa.',
      ]);
      expect(furiganaReading('日本[にほん] 語[ご]'), 'にほんご');
      expect(
        mapNote(
          const RawAnkiNote(
            noteId: 25,
            noteTypeId: 200,
            fields: ['気を配る', '', 'きをくばる', '', ''],
          ),
          type,
          mapping,
        ),
        isNull,
      );
    },
  );

  test(
    'R-VAO-7: cách đọc trống → app tự lấy; nhiều cách đọc → chờ người học chọn một lần',
    () async {
      final s = setup(
        notes: [
          fakeNote(16, target: '今日', reading: '', meaning: 'hôm nay'),
          fakeNote(6, target: '休憩', reading: '', meaning: 'nghỉ giải lao'),
          fakeNote(1),
        ],
      );
      await s.sync.run();
      final cards = {for (final c in await s.cards.all()) c.ankiNoteId: c};
      expect(cards[16]!.reading, 'きょう');
      expect(cards[16]!.readingSource, ReadingSource.auto);
      expect(cards[16]!.readingChoices, ['きょう', 'こんにち']);
      expect(cards[6]!.reading, 'きゅうけい');
      expect(cards[6]!.readingChoices, isEmpty);
      expect(cards[1]!.readingSource, ReadingSource.anki);

      final chosen = chooseReading(cards[16]!, 'こんにち');
      expect(chosen.reading, 'こんにち');
      expect(chosen.readingSource, ReadingSource.user);
      expect(chosen.readingChoices, isEmpty);
      await s.cards.save(chosen);
      // Đồng bộ lại (Anki vẫn trống cách đọc) → giữ lựa chọn, không hỏi lại.
      await s.sync.run();
      final again = (await s.cards.all()).firstWhere((c) => c.ankiNoteId == 16);
      expect(again.reading, 'こんにち');
      expect(again.readingChoices, isEmpty);
    },
  );

  test(
    'R-VAO-7: từ đang chờ nhiều cách đọc → chọn trong danh sách Từ chờ vào app, vào app với cách đã chọn',
    () async {
      final s = setup(
        notes: [
          fakeNote(1),
          fakeNote(16, target: '今日', reading: '', meaning: 'hôm nay'),
        ],
      );
      await s.budget.saveMinutes(const DailyMinutes(current: 10));
      await s.budget.saveState(
        const BudgetState(secPerCard: 300, cardsPerWord: 2),
      );
      // Ngân sách 1 từ: 今日 còn chờ, app đã tìm sẵn hai cách đọc để hỏi trước.
      await s.sync.run();
      final queued = waitingList(await s.waiting.all()).single;
      expect(queued.noteId, 16);
      expect(queued.reading, 'きょう');
      expect(queued.readingChoices, ['きょう', 'こんにち']);

      await setWordReading(
        noteId: 16,
        reading: 'こんにち',
        waiting: s.waiting,
        cards: s.cards,
      );
      expect(waitingList(await s.waiting.all()).single.needsReading, isFalse);

      // Hôm sau: bỏ chọn thẻ 1 để ngân sách dành cho 今日.
      await setWordSelected(
        noteId: 1,
        selected: false,
        waiting: s.waiting,
        cards: s.cards,
      );
      s.clock.t = day(1).add(const Duration(hours: 10));
      await s.sync.run();
      final entered = (await s.cards.all()).firstWhere(
        (c) => c.ankiNoteId == 16,
      );
      expect(entered.reading, 'こんにち');
      expect(entered.readingSource, ReadingSource.user);
      expect(entered.needsReading, isFalse);

      // Thẻ đã vào app: chọn trong danh sách lưu như chọn trên màn Luyện.
      final cards = InMemoryCardRepository();
      await cards.save(
        enterCard(
          const AnkiNote(
            noteId: 30,
            target: '上手',
            reading: '',
            meaningVi: 'giỏi',
            situationsVi: [],
          ),
          day(0),
          readings: const ['じょうず', 'うわて', 'かみて'],
        ),
      );
      await setWordReading(
        noteId: 30,
        reading: 'うわて',
        waiting: InMemoryWaitingRepository(),
        cards: cards,
      );
      final picked = (await cards.all()).single;
      expect(picked.reading, 'うわて');
      expect(picked.readingSource, ReadingSource.user);
    },
  );

  test(
    'R-VAO-8: bỏ chọn từ đang chờ → không vào app; thẻ đã vào app bỏ chọn → không ra trong phiên, giữ tiến độ',
    () async {
      final s = setup(notes: [fakeNote(1), fakeNote(2), fakeNote(3)]);
      await s.budget.saveMinutes(const DailyMinutes(current: 10));
      await s.budget.saveState(
        const BudgetState(secPerCard: 100, cardsPerWord: 3),
      );
      // Lần đầu: 2 từ vào, từ 3 chờ.
      await s.sync.run();
      expect((await s.waiting.all()).single.noteId, 3);
      await setWordSelected(
        noteId: 3,
        selected: false,
        waiting: s.waiting,
        cards: s.cards,
      );
      s.clock.t = day(1).add(const Duration(hours: 10));
      await s.sync.run();
      expect((await s.cards.all()).map((c) => c.ankiNoteId), [1, 2]);
      expect((await s.waiting.all()).single.selected, isFalse);

      await setWordSelected(
        noteId: 1,
        selected: false,
        waiting: s.waiting,
        cards: s.cards,
      );
      final due = await s.cards.dueCards(day(5));
      expect(due.map((c) => c.ankiNoteId), [2]);
      final kept = (await s.cards.all()).firstWhere((c) => c.ankiNoteId == 1);
      expect(kept.selected, isFalse);
      expect(kept.tier, CardTier.tier1);

      // Chọn lại → vào lại hàng chờ, ngày sau vào app.
      await setWordSelected(
        noteId: 3,
        selected: true,
        waiting: s.waiting,
        cards: s.cards,
      );
      s.clock.t = day(2).add(const Duration(hours: 10));
      await s.sync.run();
      expect((await s.cards.all()).map((c) => c.ankiNoteId), contains(3));
    },
  );

  test(
    'R-VAO-9: Thiếu tình huống — cả đang chờ lẫn đã vào app, sắp lên tầng 3 trước',
    () {
      final list = missingSituationList(
        [
          card(id: 13, target: '蕎麦屋', situations: const [], due: day(1)),
          card(
            id: 12,
            target: 'チャンス',
            tier: CardTier.tier3,
            situations: const [],
          ),
          card(id: 1),
        ],
        [
          WaitingWord(
            note: const AnkiNote(
              noteId: 22,
              target: '祝日',
              reading: 'しゅくじつ',
              meaningVi: 'ngày lễ',
              situationsVi: [],
            ),
            firstSeen: day(0),
            intervalTier: 21,
            sourceOrder: 0,
          ),
          WaitingWord(
            note: note(30),
            firstSeen: day(0),
            intervalTier: 21,
            sourceOrder: 1,
          ),
        ],
      );
      expect(list.map((w) => w.target), ['チャンス', '蕎麦屋', '祝日']);
      expect(list.last.card, isNull);
    },
  );
}
