import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/core/db/app_database.dart';
import 'package:hanasu/features/anki/data/models/anki_note.dart';
import 'package:hanasu/features/anki/data/models/waiting_word.dart';
import 'package:hanasu/features/anki/data/waiting_repository.dart';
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
    expect(
      (recent.first.target, recent.first.matched, recent.first.at),
      ('諦める', false, _entry(501).at),
    );
  });

  test('R-CHAM-10: bản trong bộ nhớ cũng giữ 500 dòng', () async {
    final log = InMemorySttLogRepository();
    for (var i = 1; i <= SttLogRepository.keep + 1; i++) {
      await log.add(_entry(i));
    }
    expect((await log.recent()).map((e) => e.transcript), hasLength(500));
    expect((await log.recent()).last.transcript, 'câu 2');
  });

  test(
    'nâng DB phiên bản 1 → 5: thẻ cũ còn nguyên (mặc định được chọn, cách đọc từ Anki), có bảng log',
    () async {
      final dir = await Directory.systemTemp.createTemp('hanasu_db');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/hanasu.sqlite');

      // Dựng DB như bản 1: có thẻ, chưa có bảng log.
      final v1 = AppDatabase(NativeDatabase(file));
      await DriftCardRepository(v1).save(card(id: 7));
      for (final t in [
        'stt_log_entries',
        'lap_entries',
        'budget_entries',
        'waiting_entries',
      ]) {
        await v1.customStatement('DROP TABLE $t');
      }
      for (final c in ['selected', 'reading_source', 'reading_choices']) {
        await v1.customStatement('ALTER TABLE card_entries DROP COLUMN $c');
      }
      await v1.customStatement('PRAGMA user_version = 1');
      await v1.close();

      final v2 = AppDatabase(NativeDatabase(file));
      addTearDown(v2.close);
      final old = (await DriftCardRepository(v2).all()).single;
      expect(old.ankiNoteId, 7);
      expect(old.selected, isTrue);
      expect(old.readingSource, ReadingSource.anki);
      await DriftSttLogRepository(v2).add(_entry(1));
      expect(await DriftSttLogRepository(v2).recent(), hasLength(1));
    },
  );

  test(
    'nâng DB phiên bản 4 → 5: từ đang chờ còn nguyên, chưa có cách đọc app tự lấy',
    () async {
      final dir = await Directory.systemTemp.createTemp('hanasu_db');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/hanasu.sqlite');

      final v4 = AppDatabase(NativeDatabase(file));
      await DriftWaitingRepository(v4).save(
        WaitingWord(
          note: const AnkiNote(
            noteId: 16,
            target: '今日',
            reading: '',
            meaningVi: 'hôm nay',
            situationsVi: [],
          ),
          firstSeen: DateTime(2026, 12, 8),
          intervalTier: 21,
          sourceOrder: 0,
          selected: false,
        ),
      );
      for (final c in ['readings', 'reading_chosen']) {
        await v4.customStatement('ALTER TABLE waiting_entries DROP COLUMN $c');
      }
      await v4.customStatement('PRAGMA user_version = 4');
      await v4.close();

      final v5 = AppDatabase(NativeDatabase(file));
      addTearDown(v5.close);
      final w = (await DriftWaitingRepository(v5).all()).single;
      expect(w.noteId, 16);
      expect(w.selected, isFalse);
      expect(w.readings, isEmpty);
      expect(w.readingChosen, isFalse);
    },
  );
}
