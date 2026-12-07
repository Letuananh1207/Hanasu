# Dọn phần tự bịa, lấy tài liệu gốc làm nguồn sự thật

- Yêu cầu: "dự án này phải trống rỗng và phải làm theo tài liệu tôi để bên trong folder hanasu ở download"
- Đã chốt với người dùng: bỏ phần tự bịa, giữ công cụ (khung Flutter, CLAUDE.md, skill, tool/) · dừng ở nền móng
  (token, sổ quy tắc, bản đồ tính năng — chưa dựng màn, chưa Anki/speech-to-text).
- Loại: xoá + dữ liệu (tài liệu) · Cỡ: lớn · Trạng thái: xong

Tài liệu gốc: `C:/Users/Admin/Downloads/hanasu-docs/` — `SPEC.md`, `DESIGN.md`, `design/1-home.html`,
`2-practice-tier1.html`, `3-practice-timed.html`, `4-practice-result.html` (= bản xuất canvas gốc
https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB: `Main`, `Practice`, `Timed`, `Sentence`).

## Phạm vi

**Sẽ sửa**
- `docs/SPEC.md` (mới) — chép nguyên `SPEC.md`: đặc tả sản phẩm, nguồn sự thật nghiệp vụ.
- `design/` — thay toàn bộ phần mình tự đặt bằng bản nhập từ canvas gốc:
  `source/` (canvas.json + Main/Practice/Timed/Sentence.dc.html từ canvas gốc), `DESIGN.md` (chép nguyên),
  `tokens/design_tokens.json` (dựng lại từ DESIGN.md), `docs/screen_specs.md` (SPEC §1 + số đo DESIGN.md),
  `docs/navigation.json` (Trang chủ ↔ Luyện), `docs/components.md` (nút mic, vòng thời gian, thanh tiến độ, thẻ kết
  quả, nút Gợi ý), `l10n/vi.arb` (chuỗi trong HTML), `README.md`, `CHANGELOG.md` (mục `2026-12-07.1` "Nhập thiết kế
  gốc" thay mục token cũ). Ngoại lệ một lần cho quy tắc "phiên code không sửa design/": đây là nhập ban đầu.
- `lib/core/theme/app_colors.dart`, `app_text_styles.dart`, `app_spacing.dart`, `app_theme.dart` — thay bảng màu đỏ
  tự đặt bằng token DESIGN.md (background, surface, surfaceMuted, border, track, textPrimary, textSecondary, success,
  successTint, successText; chữ 64/36/24/18/16/14; kích thước mic, vòng thời gian, bo góc 20…).
- `lib/features/home/ui/home_screen.dart` — bỏ câu chào tự bịa, để Scaffold trống (màn thật dựng sau bằng `/ui-apply`).
- `lib/l10n/app_vi.arb` — bỏ `homeGreeting`, chỉ giữ `appTitle`. Chạy `flutter gen-l10n`.
- `test/features/home/ui/home_screen_test.dart` → thay bằng `test/app/app_test.dart`: app dựng được (smoke test).
- `docs/testing/quy_tac.md` — quy tắc rút từ SPEC §3–6, nhóm VAO / CHAM / TANG / LICH / PHIEN, cột App = `sửa`
  (chưa có code). Điểm mở SPEC §8 ghi cuối sổ.
- `CLAUDE.md` — mục đích đúng (luyện nói từ đã thuộc trong Anki), nguồn sự thật = SPEC + DESIGN + canvas gốc,
  bỏ canvas tự tạo, đổi chế độ thiết kế từ "C" sang "đã có thiết kế gốc".
- Skill: `ui-apply`, `ui-design` (link canvas gốc, tên artboard thật), `hanasu-dev/references/ui_layer.md` +
  `SKILL.md` (tên token mới), `lead` (Bản đồ tính năng: trang chủ, luyện, thẻ/tầng, lịch ôn, đồng bộ Anki,
  nhận dạng giọng nói), `hanasu-dev/CHANGELOG.md`.
- Memory: link canvas → canvas gốc.

**Cần kiểm tra**: `lib/app/app.dart`, `lib/app/router.dart`, `test/helpers/pump_app.dart` (dùng theme/l10n).

**Không đụng**: `android/`, `ios/`, `pubspec.yaml` (chưa thêm gói font/icon), `tool/*`, `docs/loi.md`, hook.

## Giả định / cần quyết định

1. Canvas token mình tự tạo (https://claude.ai/artifact/RxRz9wVdUm1EdF8g4o3Ygf) — đề xuất **xoá** (cần bạn xác nhận
   trong hộp thoại xoá).
2. Font Inter + Noto Sans JP và icon (lucide): chưa thêm — quyết định khi dựng màn đầu tiên (đề xuất: đóng gói font
   vào assets để chạy offline). Token chữ ghi sẵn tên font.
3. SPEC là quyết định của bạn → quy tắc ghi "đã chốt theo SPEC", không đánh dấu "cần xác nhận"; các con số [TK] vẫn
   ghi chú "cần thử thực tế" như SPEC.
4. Thiết kế gốc chưa vẽ: trạng thái **Kết quả trượt** (phát âm mẫu + nhắc lại), **Đang nghe** ở tầng 1, màn sau nút
   **Cài đặt** (ba chấm). Ghi vào `screen_specs.md` là "chưa có thiết kế"; soạn phiếu khi tới lượt dựng.

## Nhiệm vụ

- [x] 1. Chép SPEC → `docs/SPEC.md`; nhập thiết kế gốc vào `design/` (source, DESIGN.md, token, đặc tả, điều hướng, widget, chuỗi, README, CHANGELOG); `docs/thiet_ke_da_ap.md` = `2026-12-07.1` chưa áp (ghi `appliedVersion: none`) — xong khi: `design/` không còn gì của canvas tự tạo
- [x] 2. Token code theo DESIGN.md — `lib/core/theme/*` (lớp: ui) — xong khi: mọi giá trị khớp `design_tokens.json`
- [x] 3. Bỏ nội dung tự bịa ở Home + chuỗi — `home_screen.dart`, `app_vi.arb`, gen-l10n — test: `test/app/app_test.dart` — xong khi: không còn chuỗi/ màu tự đặt
- [x] 4. Sổ quy tắc từ SPEC — `docs/testing/quy_tac.md` — xong khi: `dart tool/rule_trace.dart` liệt kê đủ, tất cả `sửa`
- [x] 5. CLAUDE.md + skill + memory theo tài liệu gốc — xong khi: không còn nhắc canvas tự tạo / màu đỏ / "phương án C"
- [x] 6. Xoá canvas tự tạo (nếu bạn đồng ý ở điểm 1)

## Kiểm tra cuối

dart tool/check.dart && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart && dart tool/guard.dart pre-commit
