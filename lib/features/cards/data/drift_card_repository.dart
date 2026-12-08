import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import 'card_repository.dart';
import 'models/card.dart';

/// Kho thẻ lưu trong SQLite trên máy (drift).
final class DriftCardRepository implements CardRepository {
  DriftCardRepository(this._db);

  final AppDatabase _db;

  $CardEntriesTable get _t => _db.cardEntries;

  SimpleSelectStatement<$CardEntriesTable, CardRow> _due(DateTime day) =>
      _db.select(_t)..where(
        (c) => c.dueDate.isSmallerOrEqualValue(day) & c.selected.equals(true),
      );

  @override
  Future<List<Card>> dueCards(DateTime day) async =>
      (await _due(day).get()).map(_toCard).toList();

  @override
  Stream<int> watchDueCount(DateTime day) {
    final count = _t.ankiNoteId.count();
    final query = _db.selectOnly(_t)
      ..addColumns([count])
      ..where(_t.dueDate.isSmallerOrEqualValue(day) & _t.selected.equals(true));
    return query.map((r) => r.read(count) ?? 0).watchSingle();
  }

  @override
  Future<List<Card>> all() async =>
      (await _db.select(_t).get()).map(_toCard).toList();

  @override
  Future<void> save(Card card) =>
      _db.into(_t).insertOnConflictUpdate(_toRow(card));

  /// Đóng cơ sở dữ liệu (test, hoặc khi app thoát).
  Future<void> close() => _db.close();

  static Card _toCard(CardRow r) => Card(
    ankiNoteId: r.ankiNoteId,
    target: r.target,
    reading: r.reading,
    meaningVi: r.meaningVi,
    situationsVi: (jsonDecode(r.situationsVi) as List).cast<String>(),
    tier: CardTier.values.byName(r.tier),
    tier3PassDays: r.tier3PassDays,
    intervalStep: r.intervalStep,
    dueDate: r.dueDate,
    addedOn: r.addedOn,
    selected: r.selected,
    readingSource: ReadingSource.values.byName(r.readingSource),
    readingChoices: (jsonDecode(r.readingChoices) as List).cast<String>(),
  );

  static CardEntriesCompanion _toRow(Card c) => CardEntriesCompanion.insert(
    ankiNoteId: Value(c.ankiNoteId),
    target: c.target,
    reading: c.reading,
    meaningVi: c.meaningVi,
    situationsVi: jsonEncode(c.situationsVi),
    tier: c.tier.name,
    tier3PassDays: c.tier3PassDays,
    intervalStep: c.intervalStep,
    dueDate: c.dueDate,
    addedOn: c.addedOn,
    selected: Value(c.selected),
    readingSource: Value(c.readingSource.name),
    readingChoices: Value(jsonEncode(c.readingChoices)),
  );
}
