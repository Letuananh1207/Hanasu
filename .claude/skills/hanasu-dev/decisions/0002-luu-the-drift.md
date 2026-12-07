# 0002 · Lưu thẻ trên máy: SQLite qua drift

Ngày: 2026-12-07 · Trạng thái: chốt (người dùng chọn)

## Quyết định

- Thẻ (nội dung từ Anki + tiến độ) lưu trong SQLite bằng **drift** (`drift`, `drift_flutter`; dev: `drift_dev`,
  `build_runner`). Tệp `hanasu.sqlite` trong thư mục dữ liệu của app (`AppDatabase.onDevice()`).
- Bảng `card_entries`, khoá `ankiNoteId`; `situationsVi` lưu JSON; `tier` lưu tên enum; ngày lưu kiểu `DateTime`
  của drift (giây unix, đọc lại giờ máy). Chỉ mục trên `due_date`.
- Một cơ sở dữ liệu cho cả app: `lib/core/db/app_database.dart` (`AppDatabase`, + `.g.dart` sinh bằng
  `dart run build_runner build`) — chỉ khai bảng: `card_entries` (thẻ), `anki_config_entries` (cấu hình Anki, JSON).
  Repository của từng tính năng chuyển dòng ↔ model: `lib/features/cards/data/drift_card_repository.dart`,
  `lib/features/anki/data/anki_config_repository.dart`.
- Nối vào app: `lib/app/bootstrap.dart` (`appOverrides()`), `main.dart` truyền vào `ProviderScope`.
  Provider mặc định vẫn là `InMemoryCardRepository` để test widget không đụng đĩa.
- Test kho: `NativeDatabase.memory()` hoặc tệp tạm (`test/features/cards/data/drift_card_repository_test.dart`).

## Lý do

Đếm thẻ đến hạn và theo dõi thay đổi (`watch`) cho Trang chủ có sẵn; có migration khi đổi cấu trúc; test được
trên máy tính bằng SQLite trong bộ nhớ.

## Hệ quả

- Đổi cấu trúc bảng → tăng `schemaVersion`, thêm bước trong `migration`, test với dữ liệu phiên bản cũ.
- Chưa có sao lưu (chưa quyết định).
