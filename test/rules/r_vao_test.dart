import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/models/anki_note.dart';
import 'package:hanasu/features/anki/logic/intake.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../fakes/cards.dart';

AnkiNote note(int id, {int interval = 30, String target = '諦める'}) => AnkiNote(
      noteId: id,
      intervalDays: interval,
      target: target,
      reading: 'あきらめる',
      meaningVi: 'từ bỏ, bỏ cuộc',
      situationsVi: const [situationA, situationB, situationC],
    );

void main() {
  test('R-VAO-1: thẻ Anki vào app khi interval ≥ 21 ngày', () {
    final cards = intake(
      notes: [note(1, interval: 21), note(2, interval: 20)],
      existing: const [],
      today: day(0),
    );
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

  test('R-VAO-4: từ đích là cả cụm', () {
    final c = intake(
      notes: [note(1, target: '気を配る')],
      existing: const [],
      today: day(0),
    ).single;
    expect(c.target, '気を配る');
  });
}
