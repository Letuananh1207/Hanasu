# design/ — nguồn sự thật giao diện Hanasu

Canvas gốc: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB ("Giao diện app luyện nói từ vựng tiếng Nhật").

Chỉ phiên thiết kế (`/ui-design`) ghi vào thư mục này. Phiên code (`/ui-apply`) chỉ đọc.

| File | Dùng cho |
|---|---|
| `DESIGN.md` | thông số giao diện gốc của người dùng (chép nguyên) |
| `tokens/design_tokens.json` | token máy đọc được, dựng từ `DESIGN.md` + HTML; `code` = tên hằng trong `lib/core/theme/` |
| `source/` | bản xuất canvas: `canvas.json` + mỗi artboard một `.dc.html` (`Main`, `Home*`, `Practice*`, `Timed`, `Sentence`, `Hint*`, `Session*`, `Fail*`, `Mic*`, `Stt*`, `*NotHeard`, `VoiceMissing`, `Settings`, `Anki*`) |
| `screens/@3x/<Man>.png` | ảnh chuẩn từng màn (chưa có) |
| `docs/screen_specs.md` | đặc tả màn: trạng thái, số đo, luật `R-…`, chuỗi |
| `docs/components.md` | widget dùng lại |
| `docs/navigation.json` | các màn và đường chuyển |
| `l10n/vi.arb` | chuỗi giao diện trong thiết kế |
| `CHANGELOG.md` | nhật ký, mỗi mục một mã `<YYYY-MM-DD>.<n>` |

Đặc tả sản phẩm (nghiệp vụ): `docs/SPEC.md`.
