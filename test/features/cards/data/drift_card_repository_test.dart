import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/db/app_database.dart';
import 'package:hanasu/features/cards/data/drift_card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../../../fakes/cards.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late DriftCardRepository repo;

  setUp(() => repo = DriftCardRepository(AppDatabase(NativeDatabase.memory())));
  tearDown(() => repo.close());

  test('lưu rồi đọc lại đủ nội dung và tiến độ', () async {
    final c = card(
      id: 42,
      target: '気を配る',
      tier: CardTier.tier3,
      tier3PassDays: 2,
      intervalStep: 3,
      due: day(11),
      addedOn: day(4),
    );
    await repo.save(c);

    final read = (await repo.all()).single;
    expect(read, c);
    expect(read.target, '気を配る');
    expect(read.reading, c.reading);
    expect(read.meaningVi, c.meaningVi);
    expect(read.situationsVi, c.situationsVi);
    expect(read.addedOn, day(4));
  });

  test('lưu lại cùng ankiNoteId thì ghi đè, không nhân đôi', () async {
    await repo.save(card(id: 1));
    await repo.save(card(id: 1, tier: CardTier.tier2, due: day(1)));

    final all = await repo.all();
    expect(all, hasLength(1));
    expect(all.single.tier, CardTier.tier2);
    expect(all.single.dueDate, day(1));
  });

  test('thẻ đến hạn: hạn đúng ngày hoặc trước đó, cả thẻ tốt nghiệp', () async {
    await repo.save(card(id: 1, due: day(3)));
    await repo.save(card(id: 2, due: day(5)));
    await repo.save(card(id: 3, due: day(6)));
    await repo.save(card(id: 4, tier: CardTier.graduated, due: day(2)));

    final due = await repo.dueCards(day(5));
    expect(due.map((c) => c.ankiNoteId), unorderedEquals([1, 2, 4]));
  });

  test('số thẻ đến hạn phát lại khi kho đổi', () async {
    final counts = repo.watchDueCount(day(0));
    final expectation = expectLater(counts, emitsInOrder([0, 1, 2]));

    await pumpEventQueue();
    await repo.save(card(id: 1));
    await pumpEventQueue();
    await repo.save(card(id: 2));
    await expectation;
  });

  test('dữ liệu còn nguyên sau khi đóng và mở lại app', () async {
    final dir = await Directory.systemTemp.createTemp('hanasu_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/hanasu.sqlite');

    final first = DriftCardRepository(AppDatabase(NativeDatabase(file)));
    await first.save(card(id: 7, tier: CardTier.tier2, intervalStep: 1, due: day(4)));
    await first.close();

    final second = DriftCardRepository(AppDatabase(NativeDatabase(file)));
    addTearDown(second.close);
    final read = (await second.all()).single;
    expect(read, card(id: 7, tier: CardTier.tier2, intervalStep: 1, due: day(4)));
    expect(await second.dueCards(day(4)), hasLength(1));
    expect(await second.dueCards(day(3)), isEmpty);
  });
}
