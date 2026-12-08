# 0005 · Bộ icon, chuyển động, rung máy, icon ứng dụng

Ngày: 2026-12-08 · Trạng thái: chốt (người dùng duyệt kế hoạch `docs/tasks/2026-12-08-ap-he-thong.md`, design 2026-12-08.6)

## Quyết định

- **Icon** = `enum AppIcons` (`lib/core/widgets/app_icon.dart`): path SVG chép nguyên `design/source/Icons.dc.html`, vẽ
  bằng `flutter_svg`, nét 1.8 (`AppIcons.stroke`), dấu tích / gạch ngang trong vòng nét 2.5 (`strokeBadge`). Không dùng
  gói icon có sẵn. Icon cần vẽ từng phần (loa đang phát) dùng `AppIconPart` với các hằng `volumeBody`, `volumeWave*`.
- **Chuyển động**: token `AppMotion` (`lib/core/theme/app_motion.dart`), không viết số thời lượng / đường cong rời.
  Widget dùng chung ở `lib/core/widgets/motion.dart`: `FadeSlideIn` (thẻ kết quả), `CardSwitcher` (chuyển thẻ, theo
  `PracticeViewState.turn`), `FadeSwitcher` (gợi ý, báo nhẹ). Chuyển màn: `CustomTransitionPage` trong `router.dart`.
- **Giảm chuyển động** = `MediaQuery.disableAnimationsOf` (`AppMotion.reduced`): chỉ mờ `fast`, không trượt / co /
  vẽ; vòng mic đứng ở 22; vòng thời gian vẫn chạy.
- **Âm lượng mic**: `SpeechRecognizer.soundLevel` (0…1, Android dB ≈ -2…10 → 0…1) → `micLevelProvider` riêng, chỉ nút
  mic vẽ lại. Màn Luyện luôn bọc nút mic trong `Consumer` để cây không đổi lúc bắt đầu nghe (đổi cây làm mất lần thả).
- **Rung máy** qua `Haptics` (`lib/core/utils/haptics.dart`, test ghi đè `hapticsProvider`): bắt đầu nghe + thả mic =
  `lightImpact`, Đạt = `mediumImpact` (Flutter không có kiểu "success"; người dùng chọn rung vừa).
- **Icon ứng dụng + splash**: ảnh gốc dựng bằng `tool/make_branding.py` (font Noto Sans JP 700 trong `assets/fonts/`)
  → `assets/branding/`; file nền tảng sinh bằng `flutter_launcher_icons` (`flutter_launcher_icons.yaml`, lớp trước
  adaptive `inset 0` vì ảnh đã dựng đúng khung 108 dp) và `flutter_native_splash` (`flutter_native_splash.yaml`).

## Lý do

- Lucide trong Flutter nét 2, dày hơn thiết kế; chép path giữ đúng nét.
- `AnimatedSwitcher` theo khoá lượt thẻ thay vì theo nội dung: thẻ chèn lại có cùng đề vẫn phải chạy chuyển thẻ.

## Hệ quả

- Test widget sau thao tác đổi nội dung phải đợi hết mờ chéo (~2 × 200 ms) trước khi kiểm "không còn" chữ cũ.
- `flutter_launcher_icons` 0.14 ghi sai `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon` vào
  `project.pbxproj` và định dạng lại `Info.plist`; `flutter_native_splash` thêm `UIStatusBarHidden` — sau khi sinh lại
  thì hoàn hai file đó (`git checkout`).
- Kéo khay xuống: ngưỡng đóng là của `showModalBottomSheet` (1/2), chưa phải 1/3 như thiết kế.
