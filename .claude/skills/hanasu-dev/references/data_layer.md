# Tầng dữ liệu (`features/<f>/data/`)

Lưu trữ: SQLite qua drift (`decisions/0002-luu-the-drift.md`). Code mẫu: `lib/features/cards/data/`
(`card_repository.dart`, `drift_card_repository.dart`); bảng ở `lib/core/db/app_database.dart`. Quy ước đã chốt:

- Không import gói UI Flutter (`E-UIIMPORT`), không import `logic/`, `ui/` (`E-LAYER`).
- Mỗi repository có **lớp trừu tượng + một bản thật + provider**, để test ghi đè bằng bản giả:

```dart
// lib/features/cards/data/card_repository.dart
abstract interface class CardRepository {
  Future<List<Card>> dueCards(DateTime day);
  Future<void> save(Card card);
}

// mặc định: bản trong bộ nhớ (test); app thật ghi đè bằng bản drift trong lib/app/bootstrap.dart
final cardRepositoryProvider =
    Provider<CardRepository>((ref) => InMemoryCardRepository());
```

- Bảng drift khai ở `lib/core/db/app_database.dart` (một DB cho cả app), sửa xong chạy `dart run build_runner build`; không sửa tay `*.g.dart`.

- Model `Card` theo SPEC §2: `target`, `reading`, `meaningVi`, `situationsVi` (≥ 3), `tier` (1 · 2 · 3 · graduated),
  `tier3PassDays` (0–3), `intervalStep`, `dueDate`, `ankiNoteId`.
- Model: lớp `final`, trường `final`, `fromJson`/`toJson` viết tay, `==`/`hashCode` khi cần so sánh.
- Nội dung học (từ, nghĩa, tình huống) đến từ Anki qua đồng bộ (R-VAO-3) — không viết thẳng trong code.
- Đồng bộ Anki, speech-to-text, phân tích hình thái (Sudachi/Kuromoji), phát âm mẫu: bọc sau lớp trừu tượng để test
  dùng bản giả. Chọn gói/cách làm là quyết định lớn → hỏi người dùng.
- Thêm gói lưu trữ / mạng là quyết định lớn → ghi `decisions/000N-<tên>.md` + cập nhật file này.
- Đổi định dạng dữ liệu đã lưu trên máy người dùng → phải có bước chuyển đổi và test cho dữ liệu cũ.
