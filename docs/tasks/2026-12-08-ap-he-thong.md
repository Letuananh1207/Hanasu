# Áp thiết kế 2026-12-08.6 — Hệ thống: icon ứng dụng, bộ icon, chuyển động

- Yêu cầu: "/ui-apply" (mục 2026-12-08.6)
- Loại: token · giao diện · luồng · Cỡ: lớn · Trạng thái: xong

## Mục thiết kế

| Phần | Loại | Nội dung |
|---|---|---|
| Bộ icon | giao diện | 17 icon `AppIcons.*` theo `design/source/Icons.dc.html`, nét 1.8 (ba chấm, bóng đèn 1.7 → 1.8; một dấu tích `check`; cảnh báo nét 1.8) |
| Token | token | `motion.fast/base/slow/easeOut/easeIn/shift/shiftCard` → `AppMotion` |
| Chuyển động | giao diện · luồng | 10 chỗ: chuyển màn, chuyển thẻ, nhấn mic, vòng mic theo âm lượng, vòng thời gian tuyến tính, hiện kết quả (vẽ dấu tích), mở gợi ý, khay đáy, loa đang phát / vòng tải (chỉ hiện sau 400 ms), báo nhẹ |
| Giảm chuyển động | luồng | cài đặt máy bật → chỉ mờ `fast`, vòng mic đứng ở 22, vòng thời gian vẫn chạy |
| Rung máy | luồng | chỉ 3 lúc: bắt đầu nghe, thả mic (nhẹ), Đạt (thành công) |
| Icon ứng dụng + màn khởi động | giao diện | 話 trắng trên nền `#1A1A1A`; adaptive + đơn sắc Android 13; splash nền trắng icon ~56 |

## Phạm vi
**Sẽ sửa**
- `lib/core/widgets/app_icon.dart` — đổi tên `AppIconKind` → `AppIcons` theo tên thiết kế (`speaker`→`volume`,
  `speakerOff`→`volumeOff`, `wave`→`audioLines`, `dash`→`minus`, `warning`→`alert`; bỏ `tick`, `warningBold`
  gộp vào `check`, `alert`); nét theo `Icons.dc.html`. Mọi chỗ dùng (≈ 20 file).
- `lib/core/theme/app_motion.dart` (mới) — `AppMotion` (thời lượng, đường cong, độ trượt) + đọc "giảm chuyển động".
- `lib/app/router.dart` — chuyển màn mờ + trượt lên (#1).
- `lib/features/practice/ui/` + `lib/core/widgets/` — chuyển thẻ (#2), mic nhấn (#3), vòng mic theo âm lượng (#4),
  hiện kết quả + vẽ dấu tích (#6), mở gợi ý (#7), loa đang phát (#9), báo nhẹ mờ chéo (#10), thanh tiến độ dài ra.
- `lib/core/widgets/app_sheet.dart` — thời lượng / đường cong khay (#8); vòng tải chỉ hiện sau 400 ms (#9).
- `lib/core/speech/` — `SpeechRecognizer.soundLevel` (luồng âm lượng từ `speech_to_text` `onSoundLevelChange`) cho #4.
- `lib/features/practice/logic/` — rung máy 3 lúc (qua lớp trừu tượng để test được).
- Icon ứng dụng + splash: ảnh gốc `assets/branding/app_icon_1024.png`, lớp trước adaptive, bản đơn sắc, splash —
  dựng từ font Noto Sans JP 700 có sẵn trong `assets/fonts/`; `flutter_launcher_icons` + `flutter_native_splash`
  (dev) sinh file Android/iOS.

**Cần kiểm tra** mọi test widget dùng icon / `pumpAndSettle` (chuyển động làm `pumpAndSettle` chờ lâu hơn).
**Không đụng** logic chấm / phiên / Anki; chuỗi.

## Cần quyết định
1. Thêm 2 gói dev `flutter_launcher_icons`, `flutter_native_splash` (thiết kế đề xuất) để sinh icon / splash.
2. Rung "thành công" khi Đạt: Flutter chỉ có `HapticFeedback.lightImpact / mediumImpact / heavyImpact`, không có kiểu
   "success" riêng → dùng `mediumImpact` (bắt đầu / thả mic dùng `lightImpact`).

## Nhiệm vụ
- [x] 1. Token `AppMotion` + giảm chuyển động.
- [x] 2. Bộ icon `AppIcons` theo `Icons.dc.html`, đổi mọi chỗ dùng — test icon render.
- [x] 3. Âm lượng mic (`soundLevel`) + vòng mic theo âm lượng, mic nhấn scale — test với nguồn giả.
- [x] 4. Rung máy 3 lúc — test với bản giả.
- [x] 5. Chuyển động màn Luyện: chuyển thẻ, kết quả (vẽ dấu tích), gợi ý, loa, báo nhẹ, thanh tiến độ — test trạng thái
      cuối + giảm chuyển động.
- [x] 6. Chuyển màn (router), khay đáy, vòng tải trễ 400 ms.
- [x] 7. Icon ứng dụng + màn khởi động (ảnh gốc + 2 gói sinh file) — `flutter build apk --debug`.
- [x] 8. `appliedVersion` 2026-12-08.6, bản đồ `lead`, `decisions/0005-icon-chuyen-dong.md`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart && flutter build apk --debug
