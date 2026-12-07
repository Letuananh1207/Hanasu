# Hanasu

App luyện nói tiếng Nhật cho người Việt. Giao diện tiếng Việt (nội dung học: tiếng Nhật). Trả lời người dùng bằng
tiếng Việt. Flutter (Android, iOS) · gói Dart `hanasu` · bundle id `com.hanasu.app`.

## Nguồn sự thật

| File | Dùng cho |
|---|---|
| `design/` (canvas https://claude.ai/artifact/RxRz9wVdUm1EdF8g4o3Ygf) | giao diện: token, màn, chuỗi mới, điều hướng |
| `docs/testing/quy_tac.md` | quy tắc nghiệp vụ |

`design/` chỉ phiên thiết kế ghi — phiên code **không sửa tay**, sẽ bị ghi đè.

## File sinh tự động — không sửa tay

| File | Tạo lại |
|---|---|
| `lib/l10n/gen/*` | `flutter gen-l10n` (sửa `lib/l10n/app_vi.arb`) |

## Lệnh thường dùng

```
flutter run
flutter analyze
flutter test -r failures-only test/<phần>
flutter gen-l10n
dart tool/check.dart --changed        # quy tắc bộ chuẩn trên file vừa đổi
dart tool/rule_trace.dart             # quy tắc nghiệp vụ ↔ test
dart tool/guard.dart pre-commit       # chốt chặn (hook Stop và pre-commit cũng gọi)
```

## Quy tắc khi viết code

Đọc skill **`hanasu-dev`** (`.claude/skills/hanasu-dev/SKILL.md`) trước khi viết/sửa/review code trong `lib/`, `test/`.

- Kiến trúc feature-first: `lib/features/<f>/{data,logic,ui}/`, dùng chung ở `lib/core/`, router ở `lib/app/`.
- State và DI bằng Riverpod; điều hướng bằng go_router (`AppRoutes` trong `lib/app/router.dart`).
- Màu qua `AppColors`, chữ qua `AppTextStyles`, khoảng cách qua `AppSpacing`/`AppRadius` — không `Color(0x…)`, không `fontSize:` bằng số.
- Chuỗi hiển thị qua l10n (`lib/l10n/app_vi.arb`); chuỗi mới chưa có trong thiết kế → khoá tiền tố `dev`.
- Nội dung học tiếng Nhật là dữ liệu, đọc qua repository — không viết thẳng trong widget hay `.arb`.
- Logic mới kèm unit test; repository có lớp trừu tượng + provider để test ghi đè.

## Quy tắc nghiệp vụ

Sổ `docs/testing/quy_tac.md`. Đổi hành vi nghiệp vụ: sửa sổ trước → test (`test/rules/`, tên bắt đầu `R-…`) → code.

## Hai phiên, hai vai

- **Phiên code** (VS Code): sửa `lib/`, `test/`, `docs/`. Không sửa `design/`, canvas.
- **Phiên thiết kế** `/ui-design` (claude.ai/code hoặc tab Code của app máy tính): sửa canvas và `design/`. Không sửa code.

## Thiết kế trước, code sau

Giao diện chưa có thiết kế → không dựng tạm; soạn phiếu `/ui-apply phieu <yêu cầu>`. Màn cũ chưa có trên canvas giữ
theo code, chạm tới đâu vẽ tới đó.

## Khi thiết kế được cập nhật

`/ui-apply` (tiến độ ở `docs/thiet_ke_da_ap.md`).

## Yêu cầu tính năng

`/lead <yêu cầu>` — kế hoạch ở `docs/tasks/`.

## Báo lỗi

`/loi <mô tả>` ghi vào `docs/loi.md`; `/loi sua [L-…]` để sửa. Người dùng báo lỗi trong chat mà không gõ `/loi` thì vẫn
ghi vào sổ.

## Trợ giúp

`/guide` — các lệnh có sẵn và nên dùng lệnh nào.
