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

  /// R-VAO-8 (schema 4).
  BoolColumn get selected => boolean().withDefault(const Constant(true))();

  /// `ReadingSource.name` (schema 4).
  TextColumn get readingSource => text().withDefault(const Constant('anki'))();

  /// JSON danh sách cách đọc chờ người học chọn (R-VAO-7, schema 4).
  TextColumn get readingChoices => text().withDefault(const Constant('[]'))();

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

/// Một lượt thẻ trong phiên Luyện (SPEC §6a, R-NGAN-4–6): thời gian từ lúc hiện đề đến lúc có kết quả, để tự hiệu
/// chỉnh ngân sách thời gian và chốt chất lượng. Không lưu câu nói.
@DataClassName('LapRow')
class LapEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Ngày học (nửa đêm giờ máy, R-LICH-5).
  DateTimeColumn get day => dateTime()();
  IntColumn get cardId => integer()();
  IntColumn get tookMs => integer()();

  /// Lần thử đầu của thẻ trong phiên (lần quyết định kết quả, R-TANG-5).
  BoolColumn get first => boolean()();
  BoolColumn get failed => boolean()();

  /// Thẻ ôn (vào app trước hôm nay), không phải từ mới hôm nay.
  BoolColumn get review => boolean()();
}

/// Trạng thái ngân sách thời gian (số phút đã chọn, thông số hiệu chỉnh, kế hoạch ngày) — mỗi khoá một dòng JSON.
@DataClassName('BudgetRow')
class BudgetEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Từ chờ vào app (R-VAO-2, R-VAO-8): thẻ Anki đủ điều kiện chưa vào app (schema 4).
@DataClassName('WaitingRow')
class WaitingEntries extends Table {
  IntColumn get ankiNoteId => integer()();

  /// Ngày học app thấy thẻ đủ điều kiện lần đầu.
  DateTimeColumn get firstSeen => dateTime()();

  /// Nấc khoảng ôn lúc thấy lần đầu (21, 30, 45 … ngày) — cùng ngày, nấc lớn vào trước.
  IntColumn get intervalTier => integer()();

  /// Thứ tự Anki trả về trong lần thấy đầu.
  IntColumn get sourceOrder => integer()();

  BoolColumn get selected => boolean().withDefault(const Constant(true))();

  /// Nội dung đã ghép trường (`AnkiNote`) dạng JSON — để hiện danh sách.
  TextColumn get note => text()();

  /// Cách đọc app tự lấy khi Anki không có (JSON, cách đang dùng tạm đứng đầu) — R-VAO-7.
  TextColumn get readings => text().withDefault(const Constant('[]'))();

  /// Người học đã chọn cách đọc trong danh sách Từ chờ vào app (R-VAO-7).
  BoolColumn get readingChosen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {ankiNoteId};
}

/// Cơ sở dữ liệu trên máy (quyết định `0002-luu-the-drift.md`). Bảng không chứa nghiệp vụ; repository của từng tính
/// năng chuyển dòng ↔ model.
@DriftDatabase(
  tables: [
    CardEntries,
    AnkiConfigEntries,
    SttLogEntries,
    LapEntries,
    BudgetEntries,
    WaitingEntries,
  ],
)
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Tệp `hanasu.sqlite` trong thư mục dữ liệu của app.
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'hanasu'));

  /// Đổi cấu trúc bảng → tăng số này và thêm bước chuyển đổi ở [migration], kèm test cho dữ liệu cũ.
  /// 1 → 2: thêm bảng log STT. 2 → 3: thêm bảng lượt thẻ + ngân sách thời gian (chỉ thêm, không đổi dữ liệu cũ).
  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await m.createIndex(
        Index(
          'card_entries_due_date',
          'CREATE INDEX card_entries_due_date ON card_entries (due_date)',
        ),
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(sttLogEntries);
      if (from < 3) {
        await m.createTable(lapEntries);
        await m.createTable(budgetEntries);
      }
      if (from < 4) {
        await m.addColumn(cardEntries, cardEntries.selected);
        await m.addColumn(cardEntries, cardEntries.readingSource);
        await m.addColumn(cardEntries, cardEntries.readingChoices);
        await m.createTable(waitingEntries);
      }
      if (from == 4) {
        await m.addColumn(waitingEntries, waitingEntries.readings);
        await m.addColumn(waitingEntries, waitingEntries.readingChosen);
      }
    },
  );
}
