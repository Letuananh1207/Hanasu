---
name: ui-design
description: Phiên THIẾT KẾ của Hanasu (chạy ngoài VS Code — claude.ai/code hoặc tab Code của app máy tính). Vẽ màn trên canvas theo phiếu, giữ bộ icon và hệ thống chuyển động đi cùng, chốt thì xuất vào design/ và commit. Không sửa code ứng dụng. Dùng khi người dùng gõ /ui-design, dán một phiếu thiết kế, hoặc nhờ vẽ/sửa màn trên canvas.
argument-hint: "[<phiếu dán vào> | <yêu cầu vẽ> | he-thong | chot]"
---

# /ui-design — phiên thiết kế

Canvas gốc của người dùng: **https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB** ("Giao diện app luyện nói từ vựng
tiếng Nhật", slug `641e38a8-0d20-4ff0-a332-677d1bbc981e`). Artboard gốc: `Main` (Trang chủ), `Practice` (Luyện
tầng 1), `Timed` (Luyện tầng 2–3), `Sentence` (kết quả đạt); thêm `Home*`, `Practice*`, `Hint*`, `Session*`, `Fail*`,
`Mic*`, `SttMissing`, `*NotHeard`, `VoiceMissing`, `Settings`, `Anki*` (danh sách đủ: `design/source/canvas.json`).
Hàng **Hệ thống** (dưới hàng màn, y = 1224): `AppIcon` (icon ứng dụng, màn khởi động), `Icons` (bộ icon `AppIcons.*`),
`Motion` (hệ thống chuyển động `motion.*`). Không tạo canvas khác.

**Mọi câu trả lời mở đầu bằng dòng:** `Canvas: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB`

Phong cách (`design/DESIGN.md`): tối giản, nền trắng, chữ gần đen, nút đen bo tròn hoàn toàn, **chỉ một màu xanh cho
"Đạt"**. Đặc tả sản phẩm: `docs/SPEC.md` — §7 liệt kê thứ cố ý không có (không vẽ chúng).

Yêu cầu: $ARGUMENTS

## Canvas = màn hình + hệ thống

Canvas luôn có đủ ba phần, đi cùng nhau — vẽ màn mà làm lệch hệ thống là chưa xong:

| Phần | Artboard | Tài liệu khi chốt |
|---|---|---|
| Màn hình | mỗi trạng thái một artboard 390 × 844 (hàng trên) | `screen_specs.md`, `navigation.json` |
| Bộ icon | `Icons` — mọi icon app dùng, một kiểu: lưới 24, nét 1.8, đầu/góc tròn, không tô, `currentColor`; ngoại lệ dấu trong vòng 22: 14, nét 2.5 | `components.md` → Icon, token `icon.*` |
| Chuyển động | `Motion` — mỗi chuyển động một ô chạy lặp (CSS `@keyframes` trong `<helmet>`) + chú thích thời lượng / đường cong; ô "Không dùng"; rung máy; giảm chuyển động | `components.md` → Chuyển động, token `motion.*` |
| Icon ứng dụng | `AppIcon` — bản gốc, theo nền tảng, cỡ nhỏ, màn khởi động | `screen_specs.md` → Icon ứng dụng |

Luật giữ hệ thống:
- **Icon**: màn chỉ dùng icon có trong `Icons`, chép đúng đường SVG. Cần icon mới → thêm ô vào `Icons` trước (cùng kiểu,
  đặt tên `AppIcons.<tên>`), rồi mới dùng trên màn. Không emoji, không icon tô đặc, không nét khác 1.8.
- **Chuyển động**: thứ gì xuất hiện / biến mất / đổi trạng thái trên màn mới vẽ phải có cách chuyển trong `Motion`
  (dùng lại ô có sẵn thì ghi số ô vào `screen_specs.md`; kiểu mới → thêm ô). Chỉ dùng token `motion.*`; cần giá trị mới
  thì nói rõ. Giữ tinh thần: ngắn, mờ + trượt nhẹ, không nảy / rung lắc / mừng rỡ (SPEC §7), không động khi không có
  thông tin thật; luôn ghi cách giảm chuyển động.
- **Xem lại hệ thống** khi người dùng nhờ (`/ui-design he-thong`) hoặc khi thêm ≥ 3 icon / chuyển động mới: rà mọi
  artboard màn, icon nào lệch bộ (nét, hình) → sửa trên artboard cho khớp, báo danh sách.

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
6. `design/docs/components.md` → mục **Icon** và **Chuyển động** — icon / chuyển động có sẵn để dùng lại.

## Vẽ

- Theo cách canvas gốc đang làm: mỗi trạng thái một artboard `<TenTrangThai>.dc.html` khung 390 × 844, `lang="vi"`,
  đặt cùng hàng, cách 80 (x tăng 470); `title` ghi màn + trạng thái (vd. "Luyện · kết quả trượt").
- Artboard hệ thống (`AppIcon`, `Icons`, `Motion`): khổ 1280, cao theo nội dung, ở hàng Hệ thống (x tăng 1360).
  Sửa tại chỗ, không tạo bản thứ hai.
- Mỗi lượt vẽ màn, báo kèm: icon dùng (có sẵn / mới thêm vào `Icons`) và chuyển động (số ô trong `Motion` / ô mới).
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
   Icon mới → bảng `components.md` → Icon (+ `icon.set` trong token). Chuyển động mới / đổi → bảng `components.md` →
   Chuyển động; mục của màn ghi số ô chuyển động nó dùng.
5. Chuỗi mới → `design/l10n/vi.arb` (khoá camelCase, không tiền tố `dev`). Khoá `dev…` có trong code mà thiết kế
   duyệt → đặt khoá chính thức ở đây.
6. Token mới → `design/tokens/design_tokens.json` (kèm `code` = tên hằng dự kiến), gồm `motion.*`, `icon.*`.
7. `design/CHANGELOG.md`: mục mới ở trên cùng — màn, loại, phiếu đáp, file đổi.
8. Phiếu đã đáp: đổi trạng thái thành `đã vẽ (<mã>)` (phiên code sẽ đổi thành `đã áp`).
9. Commit `design <mã>: <tóm tắt>` và đẩy lên nhánh chính. Báo: mã, màn, việc cho `/ui-apply` (kể cả icon mới,
   chuyển động mới cần áp).
