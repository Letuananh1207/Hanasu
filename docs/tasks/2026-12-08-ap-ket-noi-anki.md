# Áp thiết kế 2026-12-08.1: Cài đặt (khay) · Kết nối Anki

- Yêu cầu: "/ui-apply" (mục thiết kế `2026-12-08.1`, đáp phiếu `2026-12-07-ket-noi-anki.md`, `2026-12-07-cai-dat.md`)
- Loại: giao diện + luồng · Cỡ: lớn · Trạng thái: xong
- Mở lại khi xong: `docs/tasks/2026-12-07-dot-2-dich-vu-that.md` nhiệm vụ 2.9.

## Phạm vi
**Sẽ sửa**
- `lib/core/theme/` — token mới: `AppColors.scrim`, `AppTextStyles.label`, `AppSizes.buttonHeight/listRow/sheetTop/
  sheetHandleWidth/sheetHandleHeight/messageIcon`, `AppSpacing.s2/s6/s34`, `AppRadius.field`.
- `lib/core/widgets/app_icon.dart` — icon mới chép path từ `design/source/Anki*.dc.html`: thẻ, khoá, điện thoại,
  cảnh báo, đồng bộ, chevron phải/xuống (không thêm gói `lucide_icons`).
- `lib/core/widgets/` — widget dùng chung mới: khay đáy (thấp/cao/con), nút chính 52, nút chữ, khối thông báo, dòng
  chọn (ô tích tròn), vòng xoay tải.
- `lib/l10n/app_vi.arb` — ~50 khoá `settings*`, `anki*`, `a11yClose` từ `design/l10n/vi.arb` → `flutter gen-l10n`.
- `lib/features/anki/data/` — `AnkiAccess` tách `notInstalled` / `unsupported` (iOS); `AnkiSource.noteTypeSamples`
  (một note thật mỗi note type trong deck đã chọn — cho thẻ mẫu và để biết note type nào có mặt); `openPlayStore`,
  `openAppSettings`.
- `android/.../AnkiDroidChannel.kt` — 3 phương thức trên (intent Google Play, cài đặt ứng dụng).
- `lib/features/anki/logic/` — cây deck (`Cha::Con`, gồm theo cha); `AnkiSetupNotifier` (máy trạng thái của luồng:
  kiểm tra → quyền → tải → chọn deck → ghép → lưu → đồng bộ ngầm); trạng thái "chưa ghép đủ".
- `lib/features/anki/ui/` — khay Kết nối Anki (13 trạng thái), khay con chọn trường; `lib/features/home/ui/` — khay
  Cài đặt, nút ba chấm mở khay.
**Cần kiểm tra** `home_screen.dart` (nút ba chấm), `app/bootstrap.dart` (đồng bộ sau khi Lưu dùng chung
`ankiSyncProvider`), `test/features/home/ui/home_screen_test.dart`, `test/app/app_test.dart`.
**Không đụng** router (khay không phải route — `navigation.json`: `route: null`), logic luyện, dữ liệu đã lưu
(`AnkiConfig` giữ nguyên định dạng).

## Đối chiếu
- Sổ quy tắc: khớp R-VAO-1, 3, 5, 6, R-TANG-8, SPEC §1, §7 — không có mục trái luật.
- Sổ lỗi: không có lỗi đang mở chạm Trang chủ / Anki.
- Còn mở (không thuộc đợt này): lối vào từ Trang chủ khi chưa kết nối — phiếu `2026-12-07-trang-chu-trong.md`.

## Giả định / cần quyết định
- Thẻ mẫu và danh sách note type đọc bằng câu tìm `(deck:…)` **không** lọc interval (để note type có thẻ chưa mature
  vẫn ghép trước được); Kotlin chỉ giữ note đầu tiên mỗi note type nên không chuyển cả deck qua kênh.
- "Đã từ chối quyền": hiện khi hộp thoại hệ thống trả về từ chối; mở lại khay lần sau → lại `AnkiPermission`.
- Bấm "Lưu" → lưu cấu hình, chuyển `AnkiConnected`, chạy đồng bộ ngầm (không chờ). Trang chủ tự cập nhật số từ
  (`watchDueCount`).

## Nhiệm vụ
- [x] 1. Token + icon + chuỗi — `core/theme`, `app_icon.dart`, `app_vi.arb` (lớp: ui) — xong khi: `flutter gen-l10n`,
      analyze sạch.
- [x] 2. Nguồn Anki mở rộng — `anki/data/anki_source.dart`, `android_anki_source.dart`, `AnkiDroidChannel.kt`
      (lớp: data) — test: bản giả cập nhật; build apk qua.
- [x] 3. Logic luồng — `anki/logic/deck_tree.dart`, `anki_setup_notifier.dart` (lớp: logic) — test: cây deck,
      chuyển trạng thái (chưa cài, iOS, quyền cho/từ chối, lỗi → thử lại, chọn deck → ghép đoán sẵn → lưu → đã kết
      nối, đổi deck / đổi cách ghép, đóng giữa chừng không lưu).
- [x] 4. Widget dùng chung — `core/widgets/` (lớp: ui) — test widget cơ bản.
- [x] 5. Khay Cài đặt + nút ba chấm — `home/ui/` (lớp: ui) — test: mở khay, trạng thái chưa/đã kết nối.
- [x] 6. Khay Kết nối Anki + khay con chọn trường — `anki/ui/` (lớp: ui) — test widget từng trạng thái thiết kế.
- [x] 7. `docs/thiet_ke_da_ap.md` → `2026-12-08.1`; phiếu → `đã áp (2026-12-08.1)`; bản đồ tính năng `/lead`
      (`settings`).

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only test/ && dart tool/rule_trace.dart
Xem trên máy: khay Cài đặt, 13 trạng thái Kết nối Anki (với AnkiDroid thật).

## Kết quả (2026-12-08)
- Khay Cài đặt: `lib/features/anki/ui/settings_sheet.dart` (Trang chủ nhận `onSettings` từ router — tránh W-CROSS).
- Khay Kết nối Anki: `lib/features/anki/ui/anki_sheet.dart` + `widgets/` (chọn deck, ghép trường, ô chọn trường, khay
  con chọn trường, thẻ mẫu, đã kết nối). Logic: `logic/anki_setup_notifier.dart`, `deck_tree.dart`, `mapping_draft.dart`.
- Widget dùng chung: `core/widgets/app_sheet.dart`, `sheet_buttons.dart`, `message_block.dart`, `select_row.dart`.
- Lệch giữa nguồn: đặc tả ghi ô Tình huống "(không bắt buộc)", HTML không ghi → làm theo HTML.
- Chuỗi dev: `devAnkiSituationsBold` (cụm in đậm trong `ankiSituationsNote`, thiết kế không có khoá riêng).
