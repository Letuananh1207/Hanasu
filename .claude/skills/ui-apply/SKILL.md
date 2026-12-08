---
name: ui-apply
description: Áp thiết kế từ design/ vào code Hanasu, kiểm màn lệch thiết kế, soạn phiếu yêu cầu thiết kế. Dùng khi người dùng gõ /ui-apply, hoặc nói "thiết kế vừa cập nhật", "áp thiết kế", "màn này lệch thiết kế", "cần thiết kế cho …".
argument-hint: "[tiep | <mã mục> | kiem <Màn> | phieu <yêu cầu>]"
---

# /ui-apply — áp thiết kế vào code

Tham số: $ARGUMENTS

| Lệnh | Làm gì |
|---|---|
| `/ui-apply` | Lấy bản mới → chia loại → kế hoạch → làm |
| `/ui-apply tiep` | Làm tiếp từ tiến độ |
| `/ui-apply <mã>` | Chỉ áp một mục (vd. `2026-12-20.1`) |
| `/ui-apply kiem <Màn>` | So màn trong code với thiết kế, chỉ báo, không sửa |
| `/ui-apply phieu <yêu cầu>` | Soạn phiếu yêu cầu thiết kế, không sửa code |

## Đường dẫn

| Thứ | Ở đâu |
|---|---|
| Canvas gốc | https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB (phiên `/ui-design` vẽ, phiên này không sửa) |
| Thông số gốc | `design/DESIGN.md` · đặc tả sản phẩm `docs/SPEC.md` |
| Nhật ký thiết kế | `design/CHANGELOG.md` (mã `<YYYY-MM-DD>.<n>`) |
| **Tiến độ** | `docs/thiet_ke_da_ap.md` → `appliedVersion: <mã>` |
| Token | `design/tokens/design_tokens.json` → `lib/core/theme/app_colors.dart` (`AppColors`), `app_text_styles.dart` (`AppTextStyles`, `AppFonts`), `app_spacing.dart` (`AppSpacing`, `AppRadius`, `AppSizes`) |
| Đặc tả màn / widget | `design/docs/screen_specs.md`, `design/docs/components.md` |
| **Bộ icon** | artboard `design/source/Icons.dc.html` + `components.md` → Icon → `lib/core/widgets/app_icon.dart` (`AppIcons`, SVG chép nguyên path, `flutter_svg`) |
| **Chuyển động** | artboard `design/source/Motion.dc.html` + `components.md` → Chuyển động + token `motion.*` → `lib/core/theme/app_motion.dart` (`AppMotion`), widget dùng chung `lib/core/widgets/motion.dart` |
| **Bố cục** | artboard `design/source/Layout.dc.html` + `DESIGN.md` → Bố cục + `components.md` → Khung máy + token `size.safeTop` / `safeBottom` / `headerTop` / `contentTop` / `actionCenter` / `sheetTop` → `AppSizes` |
| **Icon ứng dụng** | artboard `design/source/AppIcon.dc.html` + `screen_specs.md` → Icon ứng dụng → `flutter_launcher_icons`, `flutter_native_splash` |
| Nguồn màn | `design/source/Main.dc.html` (Trang chủ) · `Practice.dc.html` (Luyện tầng 1) · `Timed.dc.html` (tầng 2–3) · `Sentence.dc.html` (kết quả đạt) — HTML/số đo là chuẩn; ảnh `design/screens/@3x/` chưa có |
| Điều hướng | `design/docs/navigation.json` → `lib/app/router.dart` |
| Chuỗi | `design/l10n/vi.arb` → `lib/l10n/app_vi.arb` (rồi `flutter gen-l10n`) |
| Màn trong code | `lib/features/<f>/ui/<x>_screen.dart` |
| Phiếu | `docs/phieu_thiet_ke/<YYYY-MM-DD>-<ten>.md` |

Thiết kế gốc có sẵn (mục `2026-12-07.1`), **chưa áp vào code** (`appliedVersion: none`) — lần `/ui-apply` đầu tiên
dựng Trang chủ và Luyện từ đầu. Trạng thái chưa có thiết kế (Đang nghe tầng 1, gợi ý đã mở, hết phiên,
Cài đặt) → phiếu, không dựng tạm.

## Màn hình + hệ thống

Thiết kế gồm màn hình **và** ba hệ thống đi kèm; áp màn nào cũng áp đúng hệ thống của nó:
- **Icon**: chỉ qua `AppIcons` (path đúng `Icons.dc.html`, nét 1.8; dấu trong vòng 22 nét 2.5). Không `Icons.*` của
  Material, không gói icon ngoài, không SVG/emoji viết thẳng trong màn. Thiết kế thêm icon → thêm vào `AppIcons` trước.
  Màn cần icon mà `Icons` chưa có → phiếu, không tự vẽ.
- **Chuyển động**: thời lượng / đường cong chỉ qua `AppMotion` (không `Duration(milliseconds: …)`, không `Curves.*` viết
  thẳng trong màn); dùng widget có sẵn trong `motion.dart` trước khi viết cái mới. Mỗi chuyển động theo đúng ô trong
  `Motion` mà mục màn trỏ tới; tôn trọng giảm chuyển động (`MediaQuery.disableAnimations`) và chỉ rung máy ở các lúc
  `components.md` cho phép. Trạng thái đổi mà thiết kế chưa nói cách chuyển → phiếu, không tự chế hiệu ứng.
- **Bố cục**: mọi màn trong `SafeArea` (thanh trạng thái / thanh home trên artboard là khung máy — không vẽ). Đề /
  nội dung chính neo trên (`AppSizes.contentTop` dưới header), không `Center` cả cột; thứ hiện theo trạng thái mọc xuống
  dưới đề. Nút chính đặt theo `AppSizes.actionCenterFromBottom` (tâm cách đáy màn 168), cùng chỗ trên mọi màn; nút phụ
  dưới nó giữ chỗ 44 khi ẩn để nút chính không dịch. Khay cao từ `AppSizes.sheetTop`. Không số khoảng cách viết thẳng
  thay cho các mốc này.
- **Kiểm**: `kiem <Màn>` so cả icon (đúng `AppIcons`, đúng cỡ), chuyển động (có / đúng ô / giảm chuyển động) và bố cục
  (không gì nằm dưới thanh trạng thái / thanh home; đề không nhảy khi trạng thái đổi; tâm nút chính đúng mốc — đo trên
  máy thật hoặc widget test với `MediaQuery` có padding 47/34).

## Thiết kế trước, code sau

Giao diện chưa có thiết kế → **không dựng tạm trong code**. Soạn phiếu (`phieu`):

```markdown
# Phiếu: <tên>

- Ngày: <YYYY-MM-DD> · Trạng thái: chờ thiết kế   (→ đã vẽ (<mã>) → đã áp (<mã>) · bỏ (<lý do>))
- Đợi: <kế hoạch docs/tasks/… | lỗi L-… | không>

## Dán vào canvas
- Màn / widget: …
- Cần gì: …
- Icon cần (nếu chưa có trong `Icons`): … · Chuyển động cần (trạng thái nào đổi, cần cách chuyển gì): …
- Các trạng thái phải vẽ: đang tải · có dữ liệu · trống · lỗi · …
- Luật phải theo: R-… (trích nguyên văn)
- Chuỗi có sẵn: `<khoá>` = "…" · chuỗi mới cần: …
- Dùng lại được: <widget / màn có sẵn>
- Gợi ý (không bắt buộc): …
- App đang có: <mô tả ngắn màn hiện tại / chưa có>
```

Phiếu nói **cần gì**, không vẽ hộ. Báo lại nguyên khối "Dán vào canvas" trong một khối code để người dùng chép sang
phiên `/ui-design`. Phần việc không dính giao diện → hỏi làm trước hay đợi.

## Quy trình `/ui-apply`

1. **Lấy bản mới**: `git status` sạch phần code → `git pull`. Mục cần làm = mục trong `design/CHANGELOG.md` mới hơn
   `appliedVersion`. Xem file đổi thật bằng `git log --stat -- design/`. Không có mục mới → liệt kê phiếu `chờ thiết kế`
   / `đã vẽ` trong `docs/phieu_thiet_ke/`.
2. **Chia loại** từng mục: token/chuỗi · icon · chuyển động · bố cục · giao diện · luồng/luật · dữ liệu. Khoanh file:
   `dart .claude/skills/lead/scripts/impact.dart <tên màn/widget>`.
3. **Đối chiếu sổ quy tắc** `docs/testing/quy_tac.md` với mục luồng/luật: khớp → làm; thiết kế đổi luật chưa có trong
   sổ → hỏi người dùng, chốt thì sửa sổ trước → test đỏ → code; thiết kế trái luật đã chốt → **không làm theo thiết
   kế**, ghi vào `docs/testing/gui_thiet_ke_<YYYY-MM-DD>.md`, cột App của quy tắc ghi `tk`.
4. **Đối chiếu sổ lỗi** `docs/loi.md`: mục chạm màn có lỗi đang mở → báo cùng kế hoạch; áp xong sinh lỗi mới → `/loi`.
5. **Duyệt**: chỉ token/chuỗi hoặc giao diện nhỏ (≤ 2 file, không màn mới) → làm luôn. Có luồng/luật, dữ liệu, màn mới,
   trái luật → trình bảng `mã · loại · file · cần quyết định`, chờ duyệt. Mục lớn → kế hoạch `docs/tasks/` (như `/lead`).
6. **Áp từng mục**, cũ → mới: đọc đúng mục đặc tả + ảnh/HTML của màn (không đọc cả file đặc tả); sửa theo skill
   `hanasu-dev` (token qua `AppColors`/`AppTextStyles`/`AppSpacing`, chuỗi qua l10n); test cho logic và trạng thái giao
   diện (`tester.pumpApp`); kiểm `dart tool/check.dart --changed` · `flutter analyze` ·
   `flutter test -r failures-only test/<phần>`; **ghi `appliedVersion` = mã vừa áp** (sau mỗi mục, không đợi hết);
   phiếu đáp đúng → `đã áp (<mã>)`, mở lại kế hoạch `/lead` / lỗi `/loi` đang đợi.
   Nguồn mâu thuẫn → HTML/số đo/token > ảnh; ghi vào báo cáo.
7. **Báo**: mục đã áp · mục gửi lại thiết kế · việc chờ quyết định · danh sách màn cần **xem trên máy** để so với ảnh.

## `kiem <Màn>`

Đọc mục đặc tả + nguồn HTML của màn, đọc màn trong code. Báo bảng `chỗ · thiết kế · code` (màu, chữ, khoảng cách, chuỗi,
icon, chuyển động, trạng thái thiếu). Không sửa.

## Khi sửa quy tắc

Sửa sổ `docs/testing/quy_tac.md` trước → test đỏ → code. Chạy `dart tool/rule_trace.dart`.
