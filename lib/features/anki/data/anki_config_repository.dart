import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import 'models/anki_config.dart';

/// Nơi lưu cấu hình đồng bộ Anki (deck đã chọn, cách ghép trường).
abstract interface class AnkiConfigRepository {
  Future<AnkiConfig> load();

  Future<void> save(AnkiConfig config);
}

/// Trong bộ nhớ — mặc định cho test; app thật dùng [DriftAnkiConfigRepository].
final class InMemoryAnkiConfigRepository implements AnkiConfigRepository {
  InMemoryAnkiConfigRepository([this._config = AnkiConfig.empty]);

  AnkiConfig _config;

  @override
  Future<AnkiConfig> load() async => _config;

  @override
  Future<void> save(AnkiConfig config) async => _config = config;
}

/// Lưu một dòng JSON trong bảng `anki_config_entries`.
final class DriftAnkiConfigRepository implements AnkiConfigRepository {
  DriftAnkiConfigRepository(this._db);

  final AppDatabase _db;
  static const _rowId = 0;

  @override
  Future<AnkiConfig> load() async {
    final row = await (_db.select(_db.ankiConfigEntries)
          ..where((t) => t.id.equals(_rowId)))
        .getSingleOrNull();
    if (row == null) return AnkiConfig.empty;
    return AnkiConfig.fromJson(
      (jsonDecode(row.json) as Map).cast<String, Object?>(),
    );
  }

  @override
  Future<void> save(AnkiConfig config) =>
      _db.into(_db.ankiConfigEntries).insertOnConflictUpdate(
            AnkiConfigEntriesCompanion.insert(
              id: const Value(_rowId),
              json: jsonEncode(config.toJson()),
            ),
          );
}

final ankiConfigRepositoryProvider = Provider<AnkiConfigRepository>(
  (ref) => InMemoryAnkiConfigRepository(),
);
