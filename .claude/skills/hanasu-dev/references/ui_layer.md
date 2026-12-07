# Tầng UI (`features/<f>/ui/`, `core/theme`, `core/widgets`)

**Thiết kế trước, code sau:** giao diện chưa có trên canvas (`design/`) thì không dựng tạm — soạn phiếu bằng
`/ui-apply phieu <yêu cầu>`. Áp thiết kế bằng `/ui-apply`.

## Màn

Chưa có màn nào dựng theo thiết kế (`lib/features/home/ui/home_screen.dart` là Scaffold trống chờ `/ui-apply`).
Đặc tả: `design/docs/screen_specs.md`; widget dùng lại: `design/docs/components.md`. Khi màn đầu tiên xong, thay
đoạn này bằng mẫu trích từ code.

- App chỉ có 2 màn: Trang chủ (`features/home/`) và Luyện (`features/practice/`). Thêm màn thứ ba = trái SPEC §1 → hỏi.
- Màn là `ConsumerWidget`; cần state cục bộ thuần giao diện (controller, animation) → `ConsumerStatefulWidget`.
- State nghiệp vụ nằm ở `logic/` (provider/notifier), màn chỉ `ref.watch` / gọi `ref.read(x.notifier).method()`.
- Không gọi repository trực tiếp từ màn.
- `AsyncValue` hiển thị bằng `switch` / `.when(data:, loading:, error:)`; cả 3 trạng thái phải có trong thiết kế.

## Màu, chữ, khoảng cách

| Dùng | Không dùng |
|---|---|
| `AppColors.textPrimary`, `AppColors.success` | `Color(0xFF1A1A1A)`, `Colors.green` (`W-COLOR` bắt `Color(0x…)`) |
| `AppTextStyles.meaning`, `.copyWith(color: …)` | `TextStyle(fontSize: 36)` (`W-FONT`) |
| `AppSpacing.s28`, `AppRadius.card`, `AppSizes.micPractice` | số trần `28`, `20`, `88` |

Màu xanh (`success*`) **chỉ** cho trạng thái "Đạt" (DESIGN.md). Icon: nét mảnh 1.7–1.8, đầu nét tròn.
Font Inter / Noto Sans JP chưa đóng gói vào app — quyết định khi dựng màn đầu tiên.

Token mới: thêm vào `design/tokens/design_tokens.json` (phiên thiết kế) → `/ui-apply` thêm hằng vào `lib/core/theme/`.

## Chuỗi

- Mọi chuỗi hiển thị qua `AppLocalizations.of(context).<khoá>` (`W-STRING` dò chữ tiếng Việt có dấu trong `lib/`).
- Thêm chuỗi: sửa `lib/l10n/app_vi.arb` (kèm `@khoá` có `description`) → `flutter gen-l10n`.
- Chuỗi có trong thiết kế (`design/l10n/vi.arb`) dùng đúng khoá đó. Chuỗi mới chưa có trong thiết kế → khoá có tiền tố
  `dev` (vd. `devRecordRetry`) để phiên thiết kế biết mà vẽ/duyệt.
- Nội dung học tiếng Nhật (câu mẫu, từ vựng) là **dữ liệu**, không đặt trong `.arb`, không viết thẳng trong widget.

## Route

Xem `architecture.md` → Router.
