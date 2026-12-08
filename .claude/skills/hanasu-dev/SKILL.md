---
name: hanasu-dev
description: Bộ chuẩn code của Hanasu (Flutter, Riverpod, go_router, feature-first). Đọc TRƯỚC khi viết, sửa, review bất kỳ code Dart nào trong lib/, test/.
---

# Bộ chuẩn code Hanasu

Ưu tiên khi mâu thuẫn: thiết kế trong `design/` > `CLAUDE.md` > bộ chuẩn này > thói quen chung.

## Quy trình mỗi lần sửa

1. Xác định lớp của việc → đọc **đúng một** reference trong bảng dưới, không đọc hết.
2. Mở file theo bảng "Đường dẫn đoán được", không quét thư mục. Không đọc `lib/l10n/gen/`, `*.g.dart`, `*.freezed.dart`.
3. Sửa theo mẫu. Logic mới → kèm unit test. Quy tắc nghiệp vụ → test ở `test/rules/` mang mã `R-…`.
4. Kiểm bằng lệnh đầu ra ngắn:
   - `dart tool/check.dart --changed`
   - `flutter analyze`
   - `flutter test -r failures-only test/<phần vừa sửa>`

   Toàn bộ `flutter test` để dành cho lúc commit.
5. **Trải nghiệm (R-TN, sổ quy tắc)** — "chạy được" chưa đủ. Việc chạm màn hình, thao tác, chờ dịch vụ:
   - Không `await` dịch vụ ngoài (nhận giọng, giọng đọc, Anki, kênh native) trong `build()` / `FutureProvider` của
     màn: chạy nền, có kết quả thì cập nhật (`E-BUILDWAIT`). Mọi lần chờ dịch vụ phải có `timeout`.
   - Chạm → đổi giao diện trước, gọi dịch vụ sau (R-TN-1). Đang đọc dữ liệu → không hiện trạng thái sai ("0", "hết").
   - Ghi đĩa / log không chặn kết quả người dùng đang chờ.
   - Thao tác mới cần đo → thêm mốc `PerfProbe` (`lib/core/utils/perf_probe.dart`) và ngưỡng trong
     `tool/device_check.py`.
   - Xong thì **tự đo trên máy**: `python tool/device_check.py --build` (cắm máy) — mọi dòng phải "đạt"; ghi số đo
     vào kế hoạch / sổ lỗi. Không có máy → nói rõ "chưa đo trên máy", không báo xong.

## Việc → đọc reference nào

| Việc | Reference |
|---|---|
| Thêm tính năng / file mới, không biết đặt đâu, import chéo | `references/architecture.md` |
| Màn, widget, theme, chuỗi, route | `references/ui_layer.md` |
| Provider, Notifier, logic nghiệp vụ | `references/logic_layer.md` |
| Model, repository, lưu trữ, API | `references/data_layer.md` |
| Viết test, bản giả, sửa lỗi | `references/testing.md` |
| Đặt tên, comment, async, lỗi | `references/dart_style.md` |

## Đường dẫn đoán được

| Cần | Đường dẫn |
|---|---|
| Màn X của tính năng F | `lib/features/<f>/ui/<x>_screen.dart` |
| Widget riêng của F | `lib/features/<f>/ui/widgets/<tên>.dart` |
| Provider / Notifier của F | `lib/features/<f>/logic/<tên>_provider.dart`, `<tên>_notifier.dart` |
| Logic thuần (không Riverpod) | `lib/features/<f>/logic/<tên>.dart` |
| Model của F | `lib/features/<f>/data/models/<tên>.dart` |
| Repository của F | `lib/features/<f>/data/<tên>_repository.dart` |
| Route | `lib/app/router.dart` (`AppRoutes` + `GoRoute`) |
| Màu / chữ / khoảng cách | `lib/core/theme/app_colors.dart`, `app_text_styles.dart`, `app_spacing.dart` |
| Widget dùng chung nhiều tính năng | `lib/core/widgets/<tên>.dart` |
| Chuỗi giao diện | `lib/l10n/app_vi.arb` (rồi `flutter gen-l10n`) |
| Test của `lib/a/b.dart` | `test/a/b_test.dart` |
| Helper dựng widget | `test/helpers/pump_app.dart` (`tester.pumpApp(...)`) |

## Điều cấm

| Điều cấm | Máy kiểm |
|---|---|
| Import sai lớp (bảng ở `decisions/0001-kien-truc.md`) | `E-LAYER` |
| `package:flutter/material.dart`, `widgets.dart`, `cupertino.dart` trong `logic/`, `data/`, `core/` ngoài `core/theme`, `core/widgets` | `E-UIIMPORT` |
| File `.dart` nằm ngoài cấu trúc thư mục đã chốt | `E-STRUCT` |
| Tính năng A import `ui/` hoặc `logic/` của tính năng B | `W-CROSS` |
| `Color(0x…)` ngoài `app_colors.dart` | `W-COLOR` |
| `fontSize:` bằng số ngoài `app_text_styles.dart` | `W-FONT` |
| Chuỗi tiếng Việt viết thẳng trong `lib/` (phải qua l10n) | `W-STRING` |
| File > 400 dòng | `W-LONG` |
| `build()` / `FutureProvider` trong `features/` chờ thứ không phải kho dữ liệu (R-TN-4) | `E-BUILDWAIT` |
| Sửa tay file sinh tự động (`lib/l10n/gen/`) | không (quy ước) |
| Dựng tạm giao diện chưa có thiết kế | không (quy ước — xem `/ui-apply phieu`) |

## Cập nhật bộ chuẩn

Đổi quy tắc → sửa reference tương ứng + thêm một dòng vào `CHANGELOG.md`. Quyết định lớn → thêm
`decisions/000N-<tên>.md`. Giữ mỗi reference ≤ ~150 dòng. Đổi bảng phụ thuộc → sửa cả `tool/check.dart`.
