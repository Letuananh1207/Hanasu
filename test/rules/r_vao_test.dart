import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/data/models/anki_note.dart';
import 'package:hanasu/features/anki/logic/anki_sync.dart';
import 'package:hanasu/features/anki/logic/field_mapper.dart';
import 'package:hanasu/features/anki/logic/intake.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../fakes/anki_fake.dart';
import '../fakes/cards.dart';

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
({AnkiSync sync, InMemoryCardRepository cards, FakeAnkiSource source, _FixedClock clock}) setup({
  List<FakeAnkiNote> notes = const [],
  AnkiConfig config = const AnkiConfig(deckNames: ['N2'], mappings: {100: coreMapping}),
  int n = 0,
}) {
  final source = FakeAnkiSource(notes: notes);
  final cards = InMemoryCardRepository();
  final clock = _FixedClock(day(n).add(const Duration(hours: 10)));
  return (
    sync: AnkiSync(
      source: source,
      config: InMemoryAnkiConfigRepository(config),
      cards: cards,
      clock: clock,
    ),
    cards: cards,
    source: source,
    clock: clock,
  );
}

void main() {
  test('R-VAO-1: thẻ Anki vào app khi interval ≥ 21 ngày', () async {
    expect(
      ankiSearchQuery(deckNames: ['N2'], minIntervalDays: matureIntervalDays),
      '(deck:"N2") prop:ivl>=21',
    );
    final s = setup(notes: [fakeNote(1, intervalDays: 21), fakeNote(2, intervalDays: 20)]);
    await s.sync.run();
    expect(s.source.lastMinInterval, 21);
    final cards = await s.cards.all();
    expect(cards.map((c) => c.ankiNoteId), [1]);
    expect(cards.single.tier, CardTier.tier1);
    expect(cards.single.dueDate, day(0));
  });

  test('R-VAO-2: tối đa 5 từ mới mỗi ngày, số còn lại sang hôm sau', () {
    final notes = [for (var i = 1; i <= 8; i++) note(i)];
    final d1 = intake(notes: notes, existing: const [], today: day(1));
    expect(d1, hasLength(5));
    expect(intake(notes: notes, existing: d1, today: day(1)), isEmpty);
    final d2 = intake(notes: notes, existing: d1, today: day(2));
    expect(d2.map((c) => c.ankiNoteId), [6, 7, 8]);
  });

  test('R-VAO-3: đồng bộ tự chạy, thẻ mature mới tự xuất hiện ở lần mở app sau', () async {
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
  });

  test('R-VAO-4: từ đích là cả cụm', () {
    final c = intake(
      notes: [note(1, target: '気を配る')],
      existing: const [],
      today: day(0),
    ).single;
    expect(c.target, '気を配る');
  });

  test('R-VAO-5: nội dung lấy theo cách ghép trường; chỉ deck đã chọn; chưa chọn deck → không đồng bộ', () async {
    final s = setup(notes: [
      fakeNote(1, target: '<b>諦める</b>', situations: 'A<br>B<br>C'),
      fakeNote(2, deck: 'N3'),
      fakeNote(3, deck: 'N2::Động từ'),
    ]);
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
      )!
          .situationsVi,
      ['X', 'Y'],
    );
  });

  test('R-VAO-6: đồng bộ cập nhật nội dung thẻ đã có, giữ nguyên tiến độ', () async {
    final s = setup(notes: [fakeNote(1, situations: 'A')], n: 1);
    await s.cards.save(card(
      id: 1,
      tier: CardTier.tier2,
      intervalStep: 2,
      due: day(4),
      addedOn: day(0),
      situations: const ['A'],
    ));

    s.source.notes = [fakeNote(1, situations: 'A<br>B<br>C')];
    await s.sync.run();
    final c = (await s.cards.all()).single;
    expect(c.situationsVi, ['A', 'B', 'C']);
    expect(c.tier, CardTier.tier2);
    expect(c.intervalStep, 2);
    expect(c.tier3PassDays, 0);
    expect(c.dueDate, day(4));
    expect(c.addedOn, day(0));
  });
}
