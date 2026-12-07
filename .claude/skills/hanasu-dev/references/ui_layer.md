# Tầng UI (`features/<f>/ui/`, `core/theme`, `core/widgets`)

**Thiết kế trước, code sau:** giao diện chưa có trên canvas (`design/`) thì không dựng tạm — soạn phiếu bằng
`/ui-apply phieu <yêu cầu>`. Áp thiết kế bằng `/ui-apply`.

## Màn (mẫu: `lib/features/home/ui/home_screen.dart`)

```dart
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(l10n.homeGreeting, style: AppTextStyles.title),
      ),
    );
  }
}
```

- Màn là `ConsumerWidget`; cần state cục bộ thuần giao diện (controller, animation) → `ConsumerStatefulWidget`.
- State nghiệp vụ nằm ở `logic/` (provider/notifier), màn chỉ `ref.watch` / gọi `ref.read(x.notifier).method()`.
- Không gọi repository trực tiếp từ màn.
- `AsyncValue` hiển thị bằng `switch` / `.when(data:, loading:, error:)`; cả 3 trạng thái phải có trong thiết kế.

## Màu, chữ, khoảng cách

| Dùng | Không dùng |
|---|---|
| `AppColors.primary` | `Color(0xFFD94F45)`, `Colors.red` (`W-COLOR` bắt `Color(0x…)`) |
| `AppTextStyles.title`, `.copyWith(color: …)` | `TextStyle(fontSize: 22)` (`W-FONT`) |
| `AppSpacing.lg`, `AppRadius.md` | số trần `16`, `12` cho padding/bo góc |

Token mới: thêm vào `design/tokens/design_tokens.json` (phiên thiết kế) → `/ui-apply` thêm hằng vào `lib/core/theme/`.

## Chuỗi

- Mọi chuỗi hiển thị qua `AppLocalizations.of(context).<khoá>` (`W-STRING` dò chữ tiếng Việt có dấu trong `lib/`).
- Thêm chuỗi: sửa `lib/l10n/app_vi.arb` (kèm `@khoá` có `description`) → `flutter gen-l10n`.
- Chuỗi có trong thiết kế (`design/l10n/vi.arb`) dùng đúng khoá đó. Chuỗi mới chưa có trong thiết kế → khoá có tiền tố
  `dev` (vd. `devRecordRetry`) để phiên thiết kế biết mà vẽ/duyệt.
- Nội dung học tiếng Nhật (câu mẫu, từ vựng) là **dữ liệu**, không đặt trong `.arb`, không viết thẳng trong widget.

## Route

Xem `architecture.md` → Router.
