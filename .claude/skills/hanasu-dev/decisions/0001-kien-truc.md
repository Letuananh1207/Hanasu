# 0001 · Kiến trúc: feature-first + Riverpod

Ngày: 2026-12-07 · Trạng thái: chốt

## Hiện trạng

Dự án mới (khung `flutter create` + bộ khung tối thiểu). Người dùng chọn:
- **Riverpod 3** (`flutter_riverpod`) cho state và DI — không dùng `get_it`, không dùng `setState` cho state nghiệp vụ.
- **go_router** cho điều hướng, một router ở `lib/app/router.dart`.
- **gen-l10n** cho chuỗi, file gốc `lib/l10n/app_vi.arb` (giao diện tiếng Việt).
- **Feature-first**: mỗi tính năng một thư mục, bên trong chia `data/ · logic/ · ui/`.

## Cấu trúc thư mục đã chốt (`E-STRUCT`)

```
lib/
  main.dart
  app/            bootstrap, HanasuApp, router
  core/           dùng chung: theme/, widgets/, utils/, … (không chứa nghiệp vụ của tính năng)
  l10n/           *.arb + gen/ (sinh tự động)
  features/<f>/
    data/         model, repository, nguồn dữ liệu
    logic/        provider, notifier, logic thuần
    ui/           màn, widgets/
```

## Bảng phụ thuộc (đầu vào cho `tool/check.dart`)

| Lớp (file ở…) | Được import | Không được import |
|---|---|---|
| `main.dart` | `app/` | — |
| `app/` | `core/`, `l10n/`, `features/*/` | — |
| `features/<f>/ui/` | `features/<f>/logic/`, `features/<f>/data/` (model), `core/`, `l10n/` | `app/` |
| `features/<f>/logic/` | `features/<f>/data/`, `core/` (không UI) | `app/`, `l10n/`, `features/<f>/ui/` |
| `features/<f>/data/` | `core/` (không UI) | `app/`, `l10n/`, `features/<f>/logic/`, `features/<f>/ui/` |
| `core/` | `core/`, `l10n/` (chỉ `core/widgets`) | `app/`, `features/` |
| `l10n/` | — (sinh tự động) | — |

- Gói UI Flutter (`material`, `widgets`, `cupertino`) chỉ dùng trong `main.dart`, `app/`, `*/ui/`,
  `core/theme/`, `core/widgets/`. `core/theme` dùng `package:flutter/painting.dart` khi chỉ cần `Color`/`TextStyle`.
- Tính năng A dùng tính năng B: chỉ qua `features/b/data/` (model/repository). Dùng `ui`/`logic` của B → cảnh báo
  `W-CROSS`; lặp lại nhiều thì chuyển phần chung xuống `core/`.

## Lý do

Feature-first giữ mỗi tính năng (luyện nói, bài học, tiến độ…) trong một thư mục, dễ khoanh phạm vi cho `/lead`.
Riverpod cho phép ghi đè provider trong test (bản giả repository, đồng hồ) mà không cần thư viện DI riêng.
