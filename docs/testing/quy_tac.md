# Sổ quy tắc nghiệp vụ Hanasu

Nguồn sự thật cho test, rút từ `docs/SPEC.md` (đặc tả của người dùng). **Đổi hành vi nghiệp vụ: sửa SPEC/sổ này
trước → test → code.**

- Mỗi test theo quy tắc đặt ở `test/rules/`, tên bắt đầu bằng mã: `test('R-TANG-1: tầng 1 đạt không gợi ý → tầng 2', …)`.
- Mã: `R-<NHÓM chữ hoa>-<số>`, không dùng lại mã đã xoá. Ví dụ dùng số cụ thể.
- Cột **App** bắt đầu bằng trạng thái:
  - `ok` — code đã đúng, phải có ít nhất một test.
  - `sửa` — code phải đổi/làm theo quy tắc; test viết trước, đỏ tới khi xong.
  - `tk` — code đúng, thiết kế (`design/`) ghi sai; đã ghi vào danh sách gửi thiết kế.
  - Có thể thêm `miễn test (<lý do>)`.
- Kiểm truy vết: `dart tool/rule_trace.dart` (`-v` in số test từng mã).
- Ký hiệu SPEC: **[NC]** dựa trên nghiên cứu · **[TK]** lựa chọn thiết kế, cần thử thực tế.

Mẫu một nhóm:

```markdown
## <Tên nhóm> (R-<NHÓM>)

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-XX-1 | … | … | sửa |
```

Trạng thái lúc lập sổ (2026-12-07): chưa có code nghiệp vụ → mọi quy tắc `sửa`.

## Đầu vào (R-VAO) — SPEC §3

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-VAO-1 | Thẻ Anki được vào app khi interval ≥ 21 ngày [TK] | interval 21 → vào; interval 20 → không vào | sửa |
| R-VAO-2 | Tối đa 5 từ mới mỗi ngày; số còn lại chờ sang hôm sau [TK] | ngày 1 có 8 thẻ đủ điều kiện → 5 thẻ vào ngày 1, 3 thẻ vào ngày 2 | sửa |
| R-VAO-3 | Đồng bộ với Anki tự động, chạy ngầm, không cần người dùng bấm | không có nút "Đồng bộ"; thẻ mature mới tự xuất hiện ở lần mở app sau | sửa |
| R-VAO-4 | Thẻ là từ hoặc cụm; từ đích là cả cụm | thẻ `気を配る` → từ đích `気を配る`, không phải `配る` | sửa |

## Đề bài và chấm điểm (R-CHAM) — SPEC §1, §4

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-CHAM-1 | Đề bài: tầng 1–2 là nghĩa tiếng Việt; tầng 3 là một tình huống tiếng Việt | `諦める` tầng 2 → "từ bỏ, bỏ cuộc"; tầng 3 → "Kể rằng bạn từng định học tiếng Hàn, nhưng giữa chừng thì bỏ." | sửa |
| R-CHAM-2 | Tầng 3: mỗi ngày đạt dùng một tình huống khác (thẻ có ≥ 3 tình huống) | đạt ngày 4 với tình huống A → ngày 11 dùng B, ngày 25 dùng C | sửa |
| R-CHAM-3 | Đạt khi speech-to-text tìm thấy từ đích trước khi hết giờ, so theo **dạng gốc** (phân tích hình thái) và **cách đọc**, không so mặt chữ | đích `諦める`: nói "途中で諦めました" → đạt; nói "あきらめた" → đạt; nói "やめました" → chưa đạt | sửa |
| R-CHAM-4 | Không chấm ngữ pháp, không chấm phát âm | "途中で諦めるました" (chia sai) vẫn đạt vì có `諦める` | sửa |
| R-CHAM-5 | Giới hạn thời gian cố định: tầng 1 không có · tầng 2: 3 giây · tầng 3: 8 giây [TK] | tầng 2 nói đúng ở giây 3,5 → trượt; tầng 1 nói đúng ở giây 30 → đạt | sửa |
| R-CHAM-6 | Gợi ý có 3 mức, mở lần lượt: âm đầu → bộ kanji → số mora | `諦める`: mức 1 "あ…" · mức 2 bộ `言` · mức 3 "5 mora" | sửa |
| R-CHAM-7 | Trượt khi đã mở hết 3 gợi ý mà chưa nói được, hoặc hết giờ | tầng 3, hết 8 giây chưa có từ đích → trượt | sửa |
| R-CHAM-8 | Phải nói thành tiếng; không có nút tự đánh giá ("Good"), nút Bỏ qua hay Tiếp | màn Luyện chỉ có Đóng, mic, Gợi ý | sửa |

## Chuyển tầng (R-TANG) — SPEC §5

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-TANG-1 | Đạt, không dùng gợi ý → lên một tầng | tầng 1 đạt không gợi ý → tầng 2; tầng 2 đạt trong 3 giây không gợi ý → tầng 3 | sửa |
| R-TANG-2 | Ở tầng 3, đạt không gợi ý → tính thêm một ngày đạt (`tier3PassDays` + 1) | tầng 3, `tier3PassDays` 1 → đạt → 2 | sửa |
| R-TANG-3 | Đạt nhờ gợi ý → giữ nguyên tầng, gặp lại ngày hôm sau | tầng 2, mở 1 gợi ý rồi đạt ngày 5 → vẫn tầng 2, đến hạn ngày 6 | sửa |
| R-TANG-4 | Trượt → phát âm mẫu, người học nhắc lại thành tiếng một lần, thẻ quay lại trong phiên; lùi một tầng (tầng 1 giữ nguyên) | tầng 3 trượt → tầng 2; tầng 1 trượt → tầng 1 | sửa |
| R-TANG-5 | Mỗi thẻ chỉ được tính một lần mỗi phiên; làm lại sau khi trượt không giúp lên tầng | tầng 2 trượt (→ tầng 1), làm lại trong phiên đạt không gợi ý → vẫn tầng 1 | sửa |
| R-TANG-6 | Tốt nghiệp khi đạt tầng 3 không gợi ý ở 3 ngày khác nhau, mỗi lần một tình huống khác | đạt tầng 3 ngày 4 (A), 11 (B), 25 (C) → `graduated` | sửa |
| R-TANG-7 | Sau tốt nghiệp: kiểm tra lại một lần sau 30 ngày, ở tầng 3; trượt thì về tầng 2 [TK] | tốt nghiệp ngày 25 → đến hạn ngày 55, đề tầng 3; trượt → tầng 2 | sửa |

## Lịch ôn (R-LICH) — SPEC §6

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-LICH-1 | Sau mỗi lần đạt không gợi ý, khoảng cách đến lần gặp sau theo dãy 1 → 3 → 7 → 14 ngày [TK] | đạt ngày 0 → hạn ngày 1; đạt ngày 1 → hạn ngày 4; đạt ngày 4 → hạn ngày 11; đạt ngày 11 → hạn ngày 25 | sửa |
| R-LICH-2 | Đạt nhờ gợi ý hoặc trượt → gặp lại sau 1 ngày | trượt ngày 7 → đến hạn ngày 8 | sửa |
| R-LICH-3 | Đường suôn sẻ: tầng 1 → tốt nghiệp sau 5 lần gặp, khoảng 25 ngày | gặp ngày 0 (t1), 1 (t2), 4 (t3), 11 (t3), 25 (t3) → tốt nghiệp ngày 25 | sửa |

## Phiên luyện (R-PHIEN) — SPEC §1, §6

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-PHIEN-1 | Trong phiên, thẻ trượt được chèn lại sau vài thẻ khác, không lặp ngay | phiên A B C D E, A trượt → A không đứng ngay sau A | sửa |
| R-PHIEN-2 | Phiên kết thúc khi hết thẻ đến hạn; không giới hạn số phút | còn 0 thẻ đến hạn → kết thúc phiên | sửa |
| R-PHIEN-3 | Kết quả hiện tại chỗ rồi tự chuyển sang thẻ tiếp theo | đạt → hiện thẻ kết quả + "Đang chuyển sang từ tiếp theo…" → thẻ kế | sửa |
| R-PHIEN-4 | Trang chủ chỉ hiện số từ cần nói hôm nay và nút Bắt đầu; không thống kê, chuỗi ngày, điểm, bảng xếp hạng | 12 thẻ đến hạn → "12 · từ để nói hôm nay" | sửa |

## Điểm còn mở — cần người dùng quyết định trước khi code phần liên quan

1. (SPEC §8) Các con số 21 ngày, 5 từ/ngày, 3 và 8 giây, 1–3–7–14 ngày, 30 ngày: cần thử với người dùng thật.
2. (SPEC §8) Speech-to-text nghe sai dù nói đúng: có cho tự báo "tôi đã nói đúng" không — chưa quyết.
3. R-PHIEN-1: "vài thẻ" là bao nhiêu (đề xuất: chèn sau 3 thẻ, hoặc cuối phiên nếu còn ít hơn 3).
4. R-TANG-7: kiểm tra lại sau tốt nghiệp mà **đạt** thì sao (giữ `graduated`, không hẹn lại?).
5. R-LICH-1/2: trượt hoặc đạt nhờ gợi ý có đưa `intervalStep` về đầu dãy (1 ngày) không; sau 14 ngày thì giữ 14?
6. R-TANG-4: trượt ở tầng 3 có xoá `tier3PassDays` không.
7. R-TANG-4 vs R-PHIEN-1: SPEC §5 nói "quay lại cuối phiên", §6 nói "sau vài thẻ khác" — chọn một.
8. "Ngày" tính theo giờ máy, đổi ngày lúc 0:00 hay giờ khác (Anki mặc định 4:00)?
9. R-PHIEN-4: "số từ hôm nay" gồm thẻ đến hạn + từ mới (≤ 5) — cần xác nhận.
