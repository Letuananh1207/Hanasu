import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';

/// Một lần nói (R-CHAM-10): chỉ văn bản speech-to-text, không âm thanh.
final class SttLogEntry {
  const SttLogEntry({
    required this.at,
    required this.target,
    required this.transcript,
    required this.matched,
  });

  final DateTime at;
  final String target;
  final String transcript;

  /// Bộ so khớp có tìm thấy từ đích không.
  final bool matched;
}

/// Log văn bản STT để chỉnh bộ so khớp sau này. Giữ [keep] dòng mới nhất; không có màn xem (SPEC §7).
abstract interface class SttLogRepository {
  static const keep = 500;

  Future<void> add(SttLogEntry entry);

  /// Mới nhất trước.
  Future<List<SttLogEntry>> recent();
}

final class InMemorySttLogRepository implements SttLogRepository {
  final _entries = <SttLogEntry>[];

  @override
  Future<void> add(SttLogEntry entry) async {
    _entries.insert(0, entry);
    if (_entries.length > SttLogRepository.keep) _entries.removeLast();
  }

  @override
  Future<List<SttLogEntry>> recent() async => List.unmodifiable(_entries);
}

final class DriftSttLogRepository implements SttLogRepository {
  DriftSttLogRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> add(SttLogEntry entry) => _db.transaction(() async {
    await _db
        .into(_db.sttLogEntries)
        .insert(
          SttLogEntriesCompanion.insert(
            at: entry.at,
            target: entry.target,
            transcript: entry.transcript,
            matched: entry.matched,
          ),
        );
    await _db.customStatement(
      'DELETE FROM stt_log_entries WHERE id NOT IN '
      '(SELECT id FROM stt_log_entries ORDER BY id DESC LIMIT ${SttLogRepository.keep})',
    );
  });

  @override
  Future<List<SttLogEntry>> recent() async {
    final rows = await (_db.select(
      _db.sttLogEntries,
    )..orderBy([(t) => OrderingTerm.desc(t.id)])).get();
    return [
      for (final r in rows)
        SttLogEntry(
          at: r.at,
          target: r.target,
          transcript: r.transcript,
          matched: r.matched,
        ),
    ];
  }
}

/// Mặc định trong bộ nhớ; app thật ghi đè bằng [DriftSttLogRepository] (`app/bootstrap.dart`).
final sttLogRepositoryProvider = Provider<SttLogRepository>(
  (ref) => InMemorySttLogRepository(),
);
