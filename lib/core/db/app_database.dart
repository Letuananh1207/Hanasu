import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Bảng thẻ: nội dung từ Anki + tiến độ luyện nói (SPEC §2). Khoá là `ankiNoteId`.
@DataClassName('CardRow')
class CardEntries extends Table {
  IntColumn get ankiNoteId => integer()();
  TextColumn get target => text()();
  TextColumn get reading => text()();
  TextColumn get meaningVi => text()();

  /// Danh sách tình huống, lưu dạng JSON.
  TextColumn get situationsVi => text()();

  /// Tên `CardTier` (`tier1` · `tier2` · `tier3` · `graduated`).
  TextColumn get tier => text()();
  IntColumn get tier3PassDays => integer()();
  IntColumn get intervalStep => integer()();

  /// Nửa đêm giờ máy của ngày đến hạn.
  DateTimeColumn get dueDate => dateTime()();
  DateTimeColumn get addedOn => dateTime()();

  @override
  Set<Column> get primaryKey => {ankiNoteId};
}

/// Cấu hình đồng bộ Anki (deck đã chọn, cách ghép trường) — một dòng, lưu JSON (`AnkiConfig`).
@DataClassName('AnkiConfigRow')
class AnkiConfigEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Log văn bản speech-to-text (R-CHAM-10): mỗi lần nói một dòng, giữ 500 dòng mới nhất. Không lưu âm thanh.
@DataClassName('SttLogRow')
class SttLogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get target => text()();
  TextColumn get transcript => text()();
  BoolColumn get matched => boolean()();
}

/// Cơ sở dữ liệu trên máy (quyết định `0002-luu-the-drift.md`). Bảng không chứa nghiệp vụ; repository của từng tính
/// năng chuyển dòng ↔ model.
@DriftDatabase(tables: [CardEntries, AnkiConfigEntries, SttLogEntries])
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Tệp `hanasu.sqlite` trong thư mục dữ liệu của app.
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'hanasu'));

  /// Đổi cấu trúc bảng → tăng số này và thêm bước chuyển đổi ở [migration], kèm test cho dữ liệu cũ.
  /// 1 → 2: thêm bảng log STT.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await m.createIndex(Index(
            'card_entries_due_date',
            'CREATE INDEX card_entries_due_date ON card_entries (due_date)',
          ));
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(sttLogEntries);
        },
      );
}
