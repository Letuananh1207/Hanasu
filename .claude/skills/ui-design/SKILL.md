---
name: ui-design
description: Phiên THIẾT KẾ của Hanasu (chạy ngoài VS Code — claude.ai/code hoặc tab Code của app máy tính). Vẽ màn trên canvas theo phiếu, chốt thì xuất vào design/ và commit. Không sửa code ứng dụng. Dùng khi người dùng gõ /ui-design, dán một phiếu thiết kế, hoặc nhờ vẽ/sửa màn trên canvas.
argument-hint: "[<phiếu dán vào> | <yêu cầu vẽ> | chot]"
---

# /ui-design — phiên thiết kế

Canvas gốc của người dùng: **https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB** ("Giao diện app luyện nói từ vựng
tiếng Nhật", slug `641e38a8-0d20-4ff0-a332-677d1bbc981e`). Artboard gốc: `Main` (Trang chủ), `Practice` (Luyện
tầng 1), `Timed` (Luyện tầng 2–3), `Sentence` (kết quả đạt); thêm `Home*`, `Practice*`, `Hint*`, `Session*`, `Fail*`,
`Mic*`, `SttMissing`, `*NotHeard`, `VoiceMissing`, `Settings`, `Anki*` (danh sách đủ: `design/source/canvas.json`). Không tạo canvas khác.

**Mọi câu trả lời mở đầu bằng dòng:** `Canvas: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB`

Phong cách (`design/DESIGN.md`): tối giản, nền trắng, chữ gần đen, nút đen bo tròn hoàn toàn, **chỉ một màu xanh cho
"Đạt"**. Đặc tả sản phẩm: `docs/SPEC.md` — §7 liệt kê thứ cố ý không có (không vẽ chúng).

Yêu cầu: $ARGUMENTS

## Hai phiên, hai vai

| Phiên | Được sửa | Không sửa |
|---|---|---|
| `/ui-design` (đây) | canvas, `design/**` | `lib/`, `test/`, `tool/`, `.claude/` (trừ skill này), `docs/` ngoài `docs/phieu_thiet_ke/` (chỉ đổi trạng thái phiếu) |
| `/ui-apply` (VS Code) | `lib/`, `test/`, `docs/` | `design/**`, canvas |

## Trước khi vẽ — đọc

1. Phiếu (`docs/phieu_thiet_ke/<…>.md`, khối "Dán vào canvas") hoặc yêu cầu người dùng.
2. `design/docs/screen_specs.md` — chỉ mục của màn liên quan.
3. `design/tokens/design_tokens.json` — chỉ dùng token có sẵn; cần token mới thì nói rõ, thêm khi chốt.
4. `docs/testing/quy_tac.md` — luật `R-…` mà phiếu nhắc tới. Không vẽ trái luật; thấy luật vô lý → ghi vào báo cáo.
5. Canvas hiện tại (`project/canvas.json` + artboard liên quan) — người dùng có thể đã sửa tay.

## Vẽ

- Theo cách canvas gốc đang làm: mỗi trạng thái một artboard `<TenTrangThai>.dc.html` khung 390 × 844, `lang="vi"`,
  đặt cùng hàng, cách 80 (x tăng 470); `title` ghi màn + trạng thái (vd. "Luyện · kết quả trượt").
- Font Inter + Noto Sans JP (link Google Fonts như artboard có sẵn), token đúng `design/tokens/design_tokens.json`.
- Chữ tiếng Việt cho giao diện, câu tiếng Nhật cho nội dung học (`lang="ja"`).
- Trạng thái đang chờ vẽ: xem phiếu `chờ thiết kế` trong `docs/phieu_thiet_ke/` (2026-12-08: không còn phiếu nào).
- Chưa "chốt" thì **không ghi gì vào repo**.

## Chốt (`/ui-design chot` hoặc người dùng nói "chốt")

1. Mã mục mới: `<YYYY-MM-DD>.<n>` (n tăng trong ngày, xem `design/CHANGELOG.md`).
2. Xuất canvas: `project/canvas.json` + các `.dc.html` đã đổi → `design/source/`.
3. Ảnh màn → `design/screens/@3x/<Man>.png` (chụp từ canvas nếu công cụ cho phép; không được thì ghi "chưa có ảnh").
4. `design/docs/screen_specs.md`: mục của màn (trạng thái, số đo theo token, khoá chuỗi, luật `R-…`).
   Widget mới dùng lại → `design/docs/components.md`. Màn / đường chuyển mới → `design/docs/navigation.json`.
5. Chuỗi mới → `design/l10n/vi.arb` (khoá camelCase, không tiền tố `dev`). Khoá `dev…` có trong code mà thiết kế
   duyệt → đặt khoá chính thức ở đây.
6. Token mới → `design/tokens/design_tokens.json` (kèm `code` = tên hằng dự kiến).
7. `design/CHANGELOG.md`: mục mới ở trên cùng — màn, loại, phiếu đáp, file đổi.
8. Phiếu đã đáp: đổi trạng thái thành `đã vẽ (<mã>)` (phiên code sẽ đổi thành `đã áp`).
9. Commit `design <mã>: <tóm tắt>` và đẩy lên nhánh chính. Báo: mã, màn, việc cho `/ui-apply`.
