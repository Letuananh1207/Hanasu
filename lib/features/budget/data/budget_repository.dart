import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import 'models/budget.dart';

/// Nơi lưu ngân sách thời gian (R-NGAN): số phút đã chọn, trạng thái hiệu chỉnh, các lượt thẻ.
abstract interface class BudgetRepository {
  Future<DailyMinutes> minutes();

  Future<void> saveMinutes(DailyMinutes minutes);

  Future<BudgetState> state();

  Future<void> saveState(BudgetState state);

  /// Ghi một lượt; trả mã để sửa lại khi "Tôi đã nói đúng" thay kết quả trượt (R-CHAM-9).
  Future<int> addLap(LapRecord lap);

  /// Lượt [id] không còn tính là trượt.
  Future<void> markLapPassed(int id);

  /// Mọi lượt đã ghi, cũ trước.
  Future<List<LapRecord>> laps();
}

/// Trong bộ nhớ — mặc định cho test; app thật dùng [DriftBudgetRepository].
final class InMemoryBudgetRepository implements BudgetRepository {
  DailyMinutes _minutes = const DailyMinutes();
  BudgetState _state = const BudgetState();
  final _laps = <int, LapRecord>{};
  var _nextId = 1;

  @override
  Future<DailyMinutes> minutes() async => _minutes;

  @override
  Future<void> saveMinutes(DailyMinutes minutes) async => _minutes = minutes;

  @override
  Future<BudgetState> state() async => _state;

  @override
  Future<void> saveState(BudgetState state) async => _state = state;

  @override
  Future<int> addLap(LapRecord lap) async {
    _laps[_nextId] = lap;
    return _nextId++;
  }

  @override
  Future<void> markLapPassed(int id) async {
    final lap = _laps[id];
    if (lap == null) return;
    _laps[id] = LapRecord(
      day: lap.day,
      cardId: lap.cardId,
      took: lap.took,
      first: lap.first,
      failed: false,
      review: lap.review,
    );
  }

  @override
  Future<List<LapRecord>> laps() async => _laps.values.toList();
}

/// Bảng `lap_entries` + hai dòng JSON trong `budget_entries`.
final class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final AppDatabase _db;
  static const _minutesId = 0;
  static const _stateId = 1;

  Future<Map<String, Object?>?> _read(int id) async {
    final row = await (_db.select(
      _db.budgetEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : (jsonDecode(row.json) as Map).cast<String, Object?>();
  }

  Future<void> _write(int id, Map<String, Object?> json) => _db
      .into(_db.budgetEntries)
      .insertOnConflictUpdate(
        BudgetEntriesCompanion.insert(id: Value(id), json: jsonEncode(json)),
      );

  @override
  Future<DailyMinutes> minutes() async {
    final j = await _read(_minutesId);
    return j == null ? const DailyMinutes() : DailyMinutes.fromJson(j);
  }

  @override
  Future<void> saveMinutes(DailyMinutes minutes) =>
      _write(_minutesId, minutes.toJson());

  @override
  Future<BudgetState> state() async {
    final j = await _read(_stateId);
    return j == null ? const BudgetState() : BudgetState.fromJson(j);
  }

  @override
  Future<void> saveState(BudgetState state) => _write(_stateId, state.toJson());

  @override
  Future<int> addLap(LapRecord lap) => _db
      .into(_db.lapEntries)
      .insert(
        LapEntriesCompanion.insert(
          day: lap.day,
          cardId: lap.cardId,
          tookMs: lap.took.inMilliseconds,
          first: lap.first,
          failed: lap.failed,
          review: lap.review,
        ),
      );

  @override
  Future<void> markLapPassed(int id) =>
      (_db.update(_db.lapEntries)..where((t) => t.id.equals(id))).write(
        const LapEntriesCompanion(failed: Value(false)),
      );

  @override
  Future<List<LapRecord>> laps() async {
    final rows = await (_db.select(
      _db.lapEntries,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return [
      for (final r in rows)
        LapRecord(
          day: r.day,
          cardId: r.cardId,
          took: Duration(milliseconds: r.tookMs),
          first: r.first,
          failed: r.failed,
          review: r.review,
        ),
    ];
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => InMemoryBudgetRepository(),
);
