# Áp thiết kế kết quả trượt (2026-12-07.2, .3)

- Yêu cầu: "/ui-apply"
- Loại: chỉ giao diện · Cỡ: vừa · Trạng thái: xong

## Phạm vi
**Sẽ sửa**
- `lib/core/theme/app_text_styles.dart` — thêm `targetJa` (32/500, Noto Sans JP, lh 1.3).
- `lib/l10n/app_vi.arb` (+ `flutter gen-l10n`) — 11 chuỗi mới.
- `lib/core/widgets/app_icon.dart` — thêm icon loa, gạch ngang (chép SVG từ `design/source/Fail*.dc.html`).
- `lib/core/widgets/mic_button.dart` — trạng thái tắt (nền `track`, icon `textSecondary`, không vòng, disabled).
- `lib/core/widgets/` mới: thẻ kết quả trượt, dấu Chưa đạt / Đã ghi nhận, nút loa, nút chữ "Tôi đã nói đúng".
- `lib/features/practice/logic/practice_view_state.dart` — thêm các pha trượt + dữ liệu từ đích/cách đọc.
- `lib/features/practice/ui/practice_screen.dart` — dựng 9 trạng thái Fail*, bỏ nút Gợi ý khi trượt.
- `test/fakes/practice_views.dart`, `test/features/practice/ui/practice_screen_test.dart` — test từng trạng thái.

**Cần kiểm tra** `test/features/home/…`, `test/app/app_test.dart` (dùng chung MicButton).
**Không đụng** logic phiên, chấm điểm, phát âm, STT — chưa có; màn chỉ đọc `practiceViewProvider` như lần trước.

## Giả định / cần quyết định
- Chỉ UI như lần áp trước: bấm loa / "Tôi đã nói đúng" / giữ mic chỉ gọi callback, logic làm sau (`/lead`).
- `FailRepeatListening`: chỉ dòng chữ "Đang nghe…", phần thể hiện khác chờ phiếu "Đang nghe tầng 1".
- Đối chiếu sổ quy tắc: khớp R-CHAM-7/8/9, R-TANG-4, R-NHAC-1…5, R-PHIEN-1/5 — không trái luật. Sổ lỗi: trống.

## Nhiệm vụ
- [x] 1. Token `targetJa` + 11 chuỗi + gen-l10n — xong khi: analyze sạch.
- [x] 2. Icon loa, gạch ngang; mic tắt — test widget mic tắt không gọi callback.
- [x] 3. Widget thẻ kết quả trượt (dấu, nút loa nghỉ/đang phát, nút "Tôi đã nói đúng", dòng cuối).
- [x] 4. View state pha trượt + màn Luyện 9 trạng thái — test: mỗi artboard đúng chữ footer, có/không nút "Tôi đã nói đúng" (R-CHAM-9), không có Gợi ý/Bỏ qua (R-CHAM-8).
- [x] 5. `appliedVersion` → `2026-12-07.3`, phiếu ket-qua-truot → `đã áp (2026-12-07.3)`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only test/ && dart tool/rule_trace.dart
