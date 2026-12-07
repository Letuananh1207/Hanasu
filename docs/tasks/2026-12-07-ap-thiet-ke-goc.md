# Áp thiết kế gốc 2026-12-07.1 — Trang chủ + Luyện

- Yêu cầu: "/ui-apply" (mục thiết kế `2026-12-07.1` · Nhập thiết kế gốc)
- Loại: giao diện + luồng · Cỡ: lớn · Trạng thái: xong

## Quyết định của người dùng (2026-12-07)

- Dữ liệu: **chỉ UI**, màn đọc từ provider trạng thái; dữ liệu giả chỉ nằm trong `test/`. App thật hiện 0 từ tới khi
  có logic thẻ/Anki/speech-to-text.
- Font: **đóng gói** Inter + Noto Sans JP (bản variable, OFL) vào `assets/fonts/`.
- Icon: **SVG chép từ thiết kế** qua gói `flutter_svg`.
- Làm hết + soạn phiếu cho các trạng thái chưa có thiết kế.

## Phạm vi

**Sẽ sửa**: `pubspec.yaml` (flutter_svg, fonts) · `assets/fonts/*` · `lib/core/theme/app_text_styles.dart`
(fontVariations cho font variable) · `lib/core/widgets/*` (8 widget + icon) · `lib/features/home/{logic,ui}` ·
`lib/features/practice/{logic,ui}` · `lib/app/router.dart` · `lib/l10n/app_vi.arb` · test · `docs/phieu_thiet_ke/*` ·
`docs/testing/quy_tac.md` (R-CHAM-8, R-PHIEN-4 → ok khi có test) · `docs/thiet_ke_da_ap.md`.

**Không đụng**: `design/` (cột "Code" trong components.md để phiên thiết kế điền), logic thẻ/Anki/STT.

## Nhiệm vụ

- [x] 1. Chuỗi thiết kế → `app_vi.arb`, gen-l10n
- [x] 2. Gói + font: flutter_svg, assets/fonts, fontVariations
- [x] 3. Widget dùng chung `lib/core/widgets/` — icon, logo, nút icon, nút mic, vòng thời gian, thanh tiến độ, nút Gợi ý, thẻ kết quả + dấu Đạt
- [x] 4. Trang chủ — `features/home/logic/home_providers.dart`, `ui/home_screen.dart` — test: hiển thị + bấm Bắt đầu sang Luyện
- [x] 5. Luyện — `features/practice/logic/practice_view_state.dart` + provider, `ui/practice_screen.dart` — test: 3 trạng thái + Đóng
- [x] 6. Route `/practice`
- [x] 7. Phiếu: Trang chủ 0 từ/đồng bộ · kết quả trượt · Đang nghe tầng 1 · gợi ý đã mở · hết phiên · Cài đặt
- [x] 8. Sổ quy tắc (R-CHAM-8, R-PHIEN-4 → ok), `appliedVersion: 2026-12-07.1`

## Kiểm tra cuối

dart tool/check.dart && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart
