# Áp thiết kế 2026-12-08.2: Trang chủ — 0 từ, đang đồng bộ, chưa kết nối, không đọc được Anki

- Yêu cầu: "làm tiếp" (sau `/ui-apply`, mục `2026-12-08.2`, đáp phiếu `2026-12-07-trang-chu-trong.md`)
- Loại: giao diện + luồng + dữ liệu (thêm trường) · Cỡ: vừa · Trạng thái: xong

## Phạm vi
**Đã sửa**
- `lib/features/anki/data/anki_sync_status.dart` (mới) — trạng thái đồng bộ cho Trang chủ, ở tầng dữ liệu để `home`
  đọc được mà không import logic `anki`.
- `lib/features/anki/data/models/anki_config.dart` — thêm `syncedOnce` (**dữ liệu đã lưu**: khoá JSON mới, JSON cũ
  thiếu khoá → `false`; test ở `test/features/anki/data/anki_config_repository_test.dart`).
- `lib/features/anki/logic/anki_sync.dart` — báo pha (`notConfigured` / `syncing` (lần đầu?) / `done` / `failed`),
  lưu `syncedOnce` sau lần xong đầu tiên. `anki_setup_notifier.dart` giữ `syncedOnce` khi Lưu.
- `lib/features/home/logic/home_providers.dart` — `homeViewProvider` theo thứ tự ưu tiên trong `screen_specs.md`,
  `homeSyncFailedProvider`.
- `lib/features/home/ui/home_screen.dart`, `widgets/sync_failed_banner.dart`; `core/widgets`: mic Trang chủ tắt,
  nút chính vừa chữ, khối thông báo không lề.
- `lib/app/router.dart` — `onConnect` (khay Kết nối Anki), `onRetrySync` (đồng bộ lại).
- Chuỗi: `homeEmptyNote`, `homeSyncing`, `homeConnectTitle`, `homeConnectBody`, `homeSyncFailed`, `homeReadErrorBody`.

## Nhiệm vụ
- [x] 1. Trạng thái đồng bộ + `syncedOnce` — test: `anki_sync_test.dart`, `anki_config_repository_test.dart`.
- [x] 2. Trạng thái Trang chủ — test: `test/features/home/ui/home_states_test.dart`.
- [x] 3. Sửa test "Bắt đầu mở Luyện": 0 từ thì mic tắt (đúng thiết kế `HomeEmpty`) → test đặt 3 từ đến hạn.

## Ghi chú
- Dải lỗi đồng bộ mở khay Kết nối Anki; khay tự kiểm tra lại và hiện `AnkiError` / quyền / chưa cài tuỳ máy.
- Đồng bộ chỉ chạy lúc mở app (và sau khi Lưu, sau "Thử lại"); mở lại từ nền chưa đồng bộ.
- Xem trên máy: 5 trạng thái Trang chủ.
