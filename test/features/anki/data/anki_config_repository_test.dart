import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/db/app_database.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const config = AnkiConfig(
    deckNames: ['N2', 'N3::Động từ'],
    mappings: {
      100: FieldMapping(
        target: 'Expression',
        reading: 'Reading',
        meaningVi: 'Meaning',
        situations: ['S1', 'S2'],
      ),
      200: FieldMapping(target: 'Front', meaningVi: 'Back'),
    },
  );

  test('JSON đi rồi về giữ nguyên', () {
    expect(AnkiConfig.fromJson(config.toJson()), config);
    final synced = config.copyWith(syncedOnce: true);
    expect(AnkiConfig.fromJson(synced.toJson()), synced);
  });

  test('dữ liệu đã lưu từ bản trước (không có syncedOnce) vẫn đọc được → chưa đồng bộ lần nào', () {
    final old = <String, Object?>{
      'deckNames': ['N2'],
      'mappings': {
        '100': {'target': 'Expression', 'meaningVi': 'Meaning', 'reading': null, 'situations': <String>[]},
      },
    };
    final c = AnkiConfig.fromJson(old);
    expect(c.deckNames, ['N2']);
    expect(c.mappings[100]!.target, 'Expression');
    expect(c.syncedOnce, isFalse);
  });

  test('drift: chưa lưu → rỗng; lưu rồi đọc lại; lưu lại thì ghi đè', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftAnkiConfigRepository(db);

    expect(await repo.load(), AnkiConfig.empty);
    await repo.save(config);
    expect(await repo.load(), config);
    await repo.save(const AnkiConfig(deckNames: ['N1']));
    expect(await repo.load(), const AnkiConfig(deckNames: ['N1']));
  });
}
