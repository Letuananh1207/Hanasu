import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/db/app_database.dart';
import 'package:hanasu/core/speech/stt_log_repository.dart';
import 'package:hanasu/features/cards/data/drift_card_repository.dart';

import '../../fakes/cards.dart';

SttLogEntry _entry(int i) => SttLogEntry(
      at: DateTime(2026, 12, 8, 10).add(Duration(seconds: i)),
      target: '諦める',
      transcript: 'câu $i',
      matched: i.isEven,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('R-CHAM-10: ghi văn bản, giữ 500 dòng mới nhất', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final log = DriftSttLogRepository(db);
    for (var i = 1; i <= SttLogRepository.keep + 1; i++) {
      await log.add(_entry(i));
    }
    final recent = await log.recent();
    expect(recent, hasLength(500));
    expect(recent.first.transcript, 'câu 501');
    expect(recent.last.transcript, 'câu 2');
    expect((recent.first.target, recent.first.matched, recent.first.at), ('諦める', false, _entry(501).at));
  });

  test('R-CHAM-10: bản trong bộ nhớ cũng giữ 500 dòng', () async {
    final log = InMemorySttLogRepository();
    for (var i = 1; i <= SttLogRepository.keep + 1; i++) {
      await log.add(_entry(i));
    }
    expect((await log.recent()).map((e) => e.transcript), hasLength(500));
    expect((await log.recent()).last.transcript, 'câu 2');
  });

  test('nâng DB phiên bản 1 → 2: thẻ cũ còn nguyên, có bảng log', () async {
    final dir = await Directory.systemTemp.createTemp('hanasu_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/hanasu.sqlite');

    // Dựng DB như bản 1: có thẻ, chưa có bảng log.
    final v1 = AppDatabase(NativeDatabase(file));
    await DriftCardRepository(v1).save(card(id: 7));
    await v1.customStatement('DROP TABLE stt_log_entries');
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    final v2 = AppDatabase(NativeDatabase(file));
    addTearDown(v2.close);
    expect((await DriftCardRepository(v2).all()).single.ankiNoteId, 7);
    await DriftSttLogRepository(v2).add(_entry(1));
    expect(await DriftSttLogRepository(v2).recent(), hasLength(1));
  });
}
