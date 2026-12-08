import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import 'models/anki_note.dart';
import 'models/waiting_word.dart';

/// Kho **Từ chờ vào app** (R-VAO-2, R-VAO-8).
abstract interface class WaitingRepository {
  Future<List<WaitingWord>> all();

  /// Thêm hoặc ghi đè theo `noteId`.
  Future<void> save(WaitingWord word);

  Future<void> remove(int noteId);

  /// Phát lại mỗi khi kho đổi (danh sách trong khay Cài đặt).
  Stream<void> get changes;
}

/// Trong bộ nhớ — mặc định cho test; app thật dùng [DriftWaitingRepository].
final class InMemoryWaitingRepository implements WaitingRepository {
  final _words = <int, WaitingWord>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<WaitingWord>> all() async => _words.values.toList();

  @override
  Future<void> save(WaitingWord word) async {
    _words[word.noteId] = word;
    _changes.add(null);
  }

  @override
  Future<void> remove(int noteId) async {
    if (_words.remove(noteId) != null) _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;
}

/// Bảng `waiting_entries`.
final class DriftWaitingRepository implements WaitingRepository {
  DriftWaitingRepository(this._db);

  final AppDatabase _db;

  $WaitingEntriesTable get _t => _db.waitingEntries;

  @override
  Future<List<WaitingWord>> all() async => [
    for (final r in await _db.select(_t).get())
      WaitingWord(
        note: AnkiNote.fromJson((jsonDecode(r.note) as Map).cast()),
        firstSeen: r.firstSeen,
        intervalTier: r.intervalTier,
        sourceOrder: r.sourceOrder,
        selected: r.selected,
        readings: (jsonDecode(r.readings) as List).cast<String>(),
        readingChosen: r.readingChosen,
      ),
  ];

  @override
  Future<void> save(WaitingWord w) => _db
      .into(_t)
      .insertOnConflictUpdate(
        WaitingEntriesCompanion.insert(
          ankiNoteId: Value(w.noteId),
          firstSeen: w.firstSeen,
          intervalTier: w.intervalTier,
          sourceOrder: w.sourceOrder,
          selected: Value(w.selected),
          note: jsonEncode(w.note.toJson()),
          readings: Value(jsonEncode(w.readings)),
          readingChosen: Value(w.readingChosen),
        ),
      );

  @override
  Future<void> remove(int noteId) =>
      (_db.delete(_t)..where((r) => r.ankiNoteId.equals(noteId))).go();

  @override
  Stream<void> get changes => _db.select(_t).watch().map((_) {});
}

final waitingRepositoryProvider = Provider<WaitingRepository>(
  (ref) => InMemoryWaitingRepository(),
);
