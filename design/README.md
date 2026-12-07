# design/ — nguồn sự thật giao diện Hanasu

Canvas: https://claude.ai/artifact/RxRz9wVdUm1EdF8g4o3Ygf ("Hanasu – giao diện app")

Chỉ phiên thiết kế (`/ui-design`, ngoài VS Code) ghi vào thư mục này. Phiên code (`/ui-apply`) chỉ đọc.

| File | Dùng cho |
|---|---|
| `tokens/design_tokens.json` | màu, chữ, khoảng cách, bo góc; `code` = tên hằng trong `lib/core/theme/` |
| `source/` | bản xuất canvas (`canvas.json` + `*.dc.html`), mỗi màn một artboard |
| `screens/@3x/<Màn>.png` | ảnh chuẩn từng màn, khổ 390 × 844 @3x |
| `docs/screen_specs.md` | đặc tả từng màn: trạng thái, số đo, luật `R-…`, chuỗi |
| `docs/components.md` | widget dùng lại |
| `docs/navigation.json` | các màn và đường chuyển |
| `l10n/vi.arb` | chuỗi mới do thiết kế đặt (khoá + văn bản) |
| `CHANGELOG.md` | nhật ký, mỗi mục một mã `<YYYY-MM-DD>.<n>` |

Cách làm: **C — thiết kế trước chỉ cho phần mới.** Màn cũ theo code; chạm tới màn nào thì vẽ màn đó.
