# Kiến trúc

Bảng phụ thuộc đầy đủ: `../decisions/0001-kien-truc.md`. Tóm tắt:

```
app ──► features/<f>/ui ──► features/<f>/logic ──► features/<f>/data ──► core (không UI)
  └──► core/theme, core/widgets, l10n
```

## File mới đặt ở đâu

| Thêm | Đặt |
|---|---|
| Tính năng mới | `lib/features/<tên_snake>/{data,logic,ui}/` (chỉ tạo thư mục cần) + dòng mới trong Bản đồ tính năng của `/lead` |
| Màn mới | `lib/features/<f>/ui/<x>_screen.dart` + hằng trong `AppRoutes` + `GoRoute` ở `lib/app/router.dart` |
| Widget dùng ≥ 2 tính năng | `lib/core/widgets/` |
| Tiện ích thuần (ngày giờ, chuỗi…) | `lib/core/utils/` |
| Dịch vụ hệ thống (micro, ghi âm, nhận dạng giọng nói, TTS) | `lib/core/<tên>/` — lớp trừu tượng + provider, để test ghi đè |

## Đặt tên file

`snake_case.dart`. Hậu tố theo vai: `_screen`, `_provider`, `_notifier`, `_repository`, `_test`.

## Router (mẫu: `lib/app/router.dart`)

```dart
abstract final class AppRoutes {
  static const home = '/';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen()),
    ],
  );
});
```

Điều hướng: `context.go(AppRoutes.x)` / `context.push(...)`, không dùng `Navigator.push` với `MaterialPageRoute`.

## Import

Trong `lib/`: dùng đường dẫn tương đối như code hiện có (`'../../../core/theme/app_spacing.dart'`).
Trong `test/`: dùng `package:hanasu/...`.
