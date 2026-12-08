# SPEC 2026-12-08: deck JLPT cố định (GUID), ngân sách phút mỗi ngày, kiểm tra nhanh N5–N4

- Yêu cầu: "Tài liệu spec đã có sự thay đổi" → "đây là spec mới" (docs/SPEC.md đã cập nhật nguyên văn)
- Loại: sửa hành vi + dữ liệu · Cỡ: lớn · Trạng thái: xong (SPEC bản 2 bỏ N5–N4; phần còn lại → `2026-12-08-spec-ban-2-tu-cho-vao-app.md`)

## SPEC đổi gì so với app hiện tại

| Mục SPEC | App đang có | SPEC mới |
|---|---|---|
| §3 nguồn từ | người dùng chọn deck bất kỳ + ghép trường (R-VAO-5, khay Kết nối Anki) | chỉ deck `Hanasu::JLPT N3-N2 speak` (file `Hanasu_JLPT_N3-N2_speak.apkg`) |
| §2, §3 khớp thẻ | `ankiNoteId` (id note Anki) | trường `GUID` của deck = guid gốc danh sách JLPT |
| §3 từ mới mỗi ngày | tối đa 5 (R-VAO-2) | tính từ `dailyMinutes` (§6a) |
| §3 thứ tự vào app | thứ tự nguồn trả về | theo thứ tự học trong Anki (deck đã sắp theo `Dot`, `Order`) |
| §3 N5–N4 | không có | 1.273 từ đóng gói sẵn, **kiểm tra nhanh** ≤ 20/ngày, chạy trước thẻ đến hạn; đạt không gợi ý → đã biết; bí → vào hàng luyện tầng 1 |
| §1 số từ hôm nay | đến hạn + từ mới (≤ 5) | đến hạn + từ mới (ngân sách) + kiểm tra nhanh hôm nay |
| §6a | không có | `dailyMinutes` ∈ {10,15,20,30,45,60} (mặc định 20, có hiệu lực từ hôm sau); công thức `newToday`; quick check ≤ 25 % ngân sách; tự hiệu chỉnh `secPerCard` (7 ngày), `cardsPerWord` (30 ngày); chốt chất lượng tỉ lệ trượt > 30 % → giảm nửa tới ≤ 20 % |
| §6a màn hình | khay Cài đặt chỉ có "Kết nối Anki" | thêm "Mỗi ngày bạn luyện được bao lâu?" + 6 nút phút + dòng "≈ N từ mới mỗi ngày · Đợt 1 xong khoảng <ngày>" |

Phần SPEC còn lại (bảng chuyển tầng, chèn lại sau 5 thẻ, tối đa 2 lần, 4:00 sáng, "Tôi đã nói đúng", bước nhắc lại) đã
có trong sổ quy tắc và code — không đổi.

## Đã quyết (người dùng, 2026-12-08)
- **Giữ nguyên khay Kết nối Anki** (chọn deck + ghép trường) và cách nhận thẻ hiện tại: thẻ mature (interval ≥ 21) của
  các deck người dùng chọn, khoá bằng `ankiNoteId` (R-VAO-1, 4, 5, 6 không đổi). Phần SPEC §2–§3 về deck cố định
  `Hanasu::JLPT N3-N2 speak` và khớp bằng `GUID` **không áp** — ghi vào sổ quy tắc mục "Đã quyết" là lệch SPEC có chủ ý.
  → Bỏ quyết định A, B cũ; không đổi khoá thẻ, không xoá dữ liệu. Không cần file `.apkg`.
- Vẫn áp: ngân sách phút (§6a), số từ hôm nay (§1), kiểm tra nhanh N5–N4 (§3), màn cài đặt phút (chờ thiết kế).

## Cần có trước khi làm
1. **File dữ liệu** đặt vào `docs/data/`:
   - danh sách 1.273 từ N5–N4 `speak = Có` (Excel hoặc bản xuất) — cột nào: guid, từ, cách đọc, nghĩa, **tình huống**
     (từ bí sẽ vào hàng luyện → cần ≥ 3 tình huống cho tầng 3).
2. **Thiết kế** phần cài đặt phút trong khay Cài đặt → phiếu `/ui-apply phieu` (SPEC đã cho chữ, chưa có bản vẽ).

## Cần quyết định
- B'. Từ N5–N4 bí → vào hàng luyện nhưng không có note Anki: lưu cùng bảng thẻ với khoá riêng (mã trong danh sách
  N5–N4, không trùng `ankiNoteId`), không bao giờ bị đồng bộ Anki ghi đè. (đề xuất — xem lại khi có file)
- C. "Có hiệu lực từ hôm sau" của `dailyMinutes`: dòng "≈ N từ mới mỗi ngày" trong cài đặt tính theo giá trị mới
  ngay khi chọn (đề xuất: có).
- D. Lần đầu dùng app (chưa có dữ liệu thời gian): dùng mặc định 12 s / 6,5 lượt như SPEC — không cần hỏi.

## Phạm vi
**Sẽ sửa**
- `docs/testing/quy_tac.md`: sửa R-VAO-2, R-PHIEN-6; ghi lệch SPEC (giữ chọn deck, `ankiNoteId`); thêm
  nhóm R-NGAN (ngân sách §6a) và R-KTN (kiểm tra nhanh N5–N4).
- `lib/features/cards/data/` + `lib/core/db/app_database.dart`: schema 3 (thêm, không xoá dữ liệu); bảng ghi lượt thử
  (thời điểm, thời gian, lần đầu/không, đạt/trượt) cho tự hiệu chỉnh + chốt chất lượng; trạng thái từ N5–N4 (đã hỏi /
  đã biết).
- `lib/features/anki/logic/intake.dart`: số từ mới theo ngân sách thay cho 5 (khay Kết nối Anki giữ nguyên).
- Mới `lib/features/budget/` (hoặc trong `practice/logic`): công thức `newToday`, hiệu chỉnh, chốt chất lượng — logic
  thuần, test kỹ.
- Mới: tài sản `assets/data/n5n4_speak.json` + công cụ xuất `tool/gen_n5n4.py`; kho kiểm tra nhanh.
- `lib/features/practice/logic/`: phiên = kiểm tra nhanh trước, rồi thẻ đến hạn; đo thời gian mỗi thẻ.
- `lib/features/home/logic/home_providers.dart`: số từ hôm nay mới.
- Khay Cài đặt: chờ thiết kế.
- Bản demo (`assets/demo/`, `lib/app/demo/`): dữ liệu theo deck mới.

**Cần kiểm tra** toàn bộ `test/rules/r_vao_test.dart`, `r_luong_phien_test.dart`, test Anki, `device_check.py`.

## Nhiệm vụ (sau khi duyệt và có file)
- [x] 1. Sổ quy tắc: sửa R-VAO-2, R-PHIEN-6; thêm R-NGAN-1..6 (ok, `test/rules/r_ngan_test.dart`). R-KTN hoãn cùng nhiệm vụ 5
- [x] 2. Dữ liệu: schema 3 — bảng `LapEntries` (lượt thẻ), `BudgetEntries` (phút, hiệu chỉnh); `lib/features/budget/data/`. Phần N5–N4 hoãn
- [x] 3. Ngân sách §6a: `newToday`, hiệu chỉnh, chốt chất lượng — `anki/logic/daily_budget.dart`, `daily_plan.dart` (quick check = 0 tới khi có N5–N4)
- [x] 4. Anki: `intake` theo ngân sách (lớp: logic)
- [x] 5. (bỏ — SPEC bản 2 không còn N5–N4) N5–N4: xuất JSON, kho, kiểm tra nhanh trong phiên (lớp: data/logic)
- [x] 6. Phiên đo thời gian mỗi thẻ (`practice_notifier_laps.dart`); số từ hôm nay giữ công thức đến hạn + từ mới
- [x] 7. Cài đặt phút trong khay Cài đặt — đã áp thiết kế 2026-12-08.7 (`anki/ui/daily_minutes_section.dart`)
- [x] 8. Bản demo thêm dữ liệu N5–N4; tự thử trên máy (giọng nói giả) + `device_check.py`

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart
python tool/device_check.py --build && python tool/device_speak.py --build
