# SPEC 2026-12-08 bản 2: từ chờ vào app, cách đọc tự lấy, tầng 3 thiếu tình huống

- Yêu cầu: "Dữ liệu giả tôi sẽ để ở file khác không còn là N5-N4 nữa hãy đọc spec đính kèm và cập nhật"
  (`docs/SPEC.md` đã thay nguyên văn)
- Loại: sửa hành vi + dữ liệu · Cỡ: lớn · Trạng thái: xong (giao diện áp từ thiết kế 2026-12-08.8)

## Đã làm cùng lúc nhận SPEC (không cần duyệt)
- SPEC bỏ deck cố định / `GUID` / N5–N4 → app vốn đã theo deck người học chọn + `ankiNoteId`: sổ quy tắc mục "Đã quyết"
  sửa lại, bỏ điểm mở "Kiểm tra nhanh N5–N4", bỏ phần kiểm tra nhanh khỏi công thức R-NGAN-2 và code.
- Thiết kế 2026-12-08.7 (phút luyện mỗi ngày) đã áp — dòng ước lượng chỉ "≈ N từ mới mỗi ngày" như SPEC §6a mới.
- Kế hoạch `2026-12-08-spec-ngan-sach-thoi-gian.md`: xong (nhiệm vụ N5–N4 bỏ theo SPEC).

## SPEC đổi gì so với app

| # | SPEC bản 2 | App đang có | Quy tắc |
|---|---|---|---|
| 1 | Tầng 3 dùng Tình huống, **xoay vòng nếu ít hơn 3**; không có tình huống nào → đề **Nghĩa + nói một câu** chứa từ đích **và ít nhất một từ nội dung khác**, trong 8 giây; thẻ đánh dấu `missingSituation` | thẻ < 3 tình huống **không lên tầng 3** (dừng ở tầng 2) | R-TANG-8 (đổi), R-CHAM-3 (thêm), R-CHAM-1 |
| 2 | `situationIndex` bắt đầu ở tình huống **thứ 2**; tình huống thứ nhất (đã hiện trong Anki) dùng sau cùng | bắt đầu ở tình huống thứ nhất | mới |
| 3 | Cách đọc **không bắt buộc**: trống → app tự lấy bằng phân tích hình thái; từ **nhiều cách đọc** → hỏi người học chọn **một lần** khi thẻ vào app, lưu lại (`readingSource`) | cần trường Cách đọc | R-VAO-5 (đổi) + mới |
| 4 | Nghĩa nhiều dòng → chỉ dòng đầu làm đề | cả trường | R-VAO-5 |
| 5 | Danh sách **Từ chờ vào app** trong menu ba chấm: thẻ đủ điều kiện, mặc định đều chọn; bỏ chọn → không vào app, không hiện lại trừ khi chọn lại (`selected`) | không có — mọi thẻ mature đều vào | mới (R-VAO) |
| 6 | Mục lọc **Thiếu tình huống** trong danh sách đó: cả từ đã vào app, xếp theo thứ tự sắp lên tầng 3 trước; không nhắc ở Trang chủ, không chặn luyện | không có | mới |
| 7 | Thứ tự vào app: **thẻ đạt điều kiện sớm hơn vào trước** | thứ tự Anki trả về | R-VAO-2 (đổi) |
| 8 | Dữ liệu giả cho bản demo | `assets/demo/demo_notes.json` | — |

## Đã quyết (người dùng 2026-12-08): A đồng ý · B file `hanasu_mock.json` (đã dùng) · C theo đề xuất

## Cần quyết định (đã trả lời)
- A. (#7) AnkiDroid không cho biết ngày thẻ vượt 21 ngày. Đề xuất: app ghi **ngày đầu tiên thấy thẻ đủ điều kiện**;
  các thẻ thấy cùng ngày (ví dụ lần đồng bộ đầu) xếp theo interval **giảm dần** (interval lớn ≈ đã đủ điều kiện lâu hơn).
- B. (#8) File dữ liệu giả mới: anh/chị đặt ở đâu, khi nào có? Tới lúc đó bản demo giữ `demo_notes.json` hiện tại.
- C. (#1) Thẻ đang ở tầng 2 vì thiếu tình huống (R-TANG-8 cũ) → sau khi đổi luật, lần đạt sau lên tầng 3 bình thường
  (không cần sửa dữ liệu). Đề xuất: đúng vậy.

## Cần thiết kế (phiếu `/ui-apply phieu`, phần UI chờ thiết kế)
- Danh sách **Từ chờ vào app** + mục lọc **Thiếu tình huống** (#5, #6) — trong khay Cài đặt.
- Hỏi chọn cách đọc khi từ đa âm (#3): ở đâu, lúc nào (khi thẻ vào app — lúc đồng bộ chạy ngầm).
- Tầng 3 đề "Nghĩa + nói một câu" (#1): chữ hướng dẫn trên màn Luyện.

## Phạm vi
**Sẽ sửa**
- `docs/testing/quy_tac.md`: R-TANG-8, R-CHAM-1/3, R-VAO-2, R-VAO-5; thêm quy tắc chọn từ, thiếu tình huống, cách đọc.
- `lib/core/db/app_database.dart` (schema 4, chỉ thêm cột/bảng): `selected`, ngày đủ điều kiện, `readingSource`,
  `situationIndex`, danh sách thẻ chờ.
- `lib/features/cards/data/models/card.dart`, repository.
- `lib/features/anki/logic/`: `field_mapper.dart` (dòng đầu nghĩa, cách đọc trống), `intake.dart` (chọn từ, thứ tự),
  `anki_sync.dart`; `data/anki_source.dart` + Kotlin (trả interval).
- `lib/core/speech/`: lấy cách đọc (Kuromoji, đa âm); so câu tầng 3 thiếu tình huống (từ nội dung khác).
- `lib/features/practice/logic/`: `prompt.dart` (xoay vòng từ tình huống 2, đề nghĩa + câu), `grading.dart` (bỏ chặn
  tầng 3).
- UI: chờ thiết kế.

**Cần kiểm tra** `test/rules/r_vao_test.dart`, `r_tang_test.dart`, `r_cham_test.dart`, test Anki, bản demo.

## Nhiệm vụ
- [x] 1. Sổ quy tắc + test cho #1–#7: R-VAO-2, 5, 7, 8, 9; R-CHAM-1, 2, 14; R-TANG-8
- [x] 2. Tầng 3: xoay vòng từ tình huống 2; thiếu tình huống → đề nghĩa + câu, chấm thêm từ nội dung (logic)
- [x] 3. Đọc trường (cách đọc: tra nguyên từ trong từ điển IPADIC, `MorphChannel.readings`): dòng đầu của Nghĩa; cách đọc trống → tự lấy; đa âm → đánh dấu chờ chọn (logic, speech)
- [x] 4. Dữ liệu schema 4 (cột `selected`, `reading_source`, `reading_choices`; bảng `waiting_entries`) + thứ tự vào app (A) + `selected` (data, logic)
- [x] 5. Phiếu thiết kế `2026-12-08-tu-cho-vao-app.md`: Từ chờ vào app / Thiếu tình huống; chọn cách đọc; đề tầng 3 không có tình huống
- [x] 6. UI theo thiết kế 2026-12-08.8 — khay `anki/ui/words_sheet.dart` (+ `widgets/word_row.dart`, `widgets/reading_pick_sheet.dart`, `logic/words_notifier.dart`); từ đang chờ lưu sẵn cách đọc (DB v5, `WaitingWord.readings`/`readingChosen`); màn Luyện hỏi cách đọc sau kết quả đạt (`practice_notifier_reading.dart`), đề "Nói một câu có từ" + báo "Nói thành câu". Hỏi cách đọc khi **trượt** áp từ thiết kế 2026-12-08.9
- [x] 7. Bản demo: `assets/demo/hanasu_mock.json` (B); tự thử trên máy (`device_check.py --build`, `device_speak.py --build`)

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart
python tool/device_check.py --build && python tool/device_speak.py --build
