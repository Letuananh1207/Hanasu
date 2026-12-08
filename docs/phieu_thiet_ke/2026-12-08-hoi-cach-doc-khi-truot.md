# Phiếu: Hỏi cách đọc lần đầu khi kết quả **trượt**

- Ngày: 2026-12-08 · Trạng thái: đã áp (2026-12-08.9)
- Đợi: không (app đang chỉ hỏi sau kết quả đạt; thẻ trượt sẽ được hỏi ở lần đạt sau)

## Dán vào canvas

```
- Màn / widget: màn Luyện — thẻ kết quả trượt (Fail*) của thẻ có nhiều cách đọc người học chưa chọn.
- Cần gì: screen_specs mục "Hỏi cách đọc lần đầu (PracticeReading*)" ghi "chỉ hỏi sau khi đã hiện kết quả (đạt hoặc
  trượt)", nhưng mới vẽ cho kết quả đạt. Khi trượt, app tự phát âm mẫu và chờ nhắc lại (R-NHAC) — âm mẫu và câu nhắc lại
  phụ thuộc cách đọc, còn thiết kế nói "không có nút loa cho tới khi chọn xong". Cần biết: hỏi ở bước nào (ngay lúc hiện
  trượt, trước khi phát mẫu? hay sau khi nhắc xong?), nút loa / mic / "Tôi đã nói đúng" ra sao lúc đang hỏi.
- Icon cần: không · Chuyển động cần: như PracticeReading* (#11, #2).
- Các trạng thái phải vẽ: FailTimeout / FailHints đang hỏi cách đọc · vừa chọn xong (rồi phát mẫu / nhắc lại).
- Luật phải theo: R-VAO-7 "Từ có nhiều cách đọc → hỏi người học chọn một lần khi thẻ vào app, lưu lại (user); tới lúc
  chọn, thẻ dùng cách đọc bộ phân tích ưu tiên". R-NHAC-1 (chờ nhắc lại, không tự chuyển). R-CHAM-9.
- Chuỗi có sẵn: `practiceReadingAsk`, `practiceReadingNeeded`, `practiceReadingSaved`.
- Dùng lại được: khối hỏi cách đọc của PracticeReadingAsk, thẻ FailResultCard.
- App đang có: trượt → dùng cách đọc tạm (cách bộ phân tích ưu tiên) để phát mẫu, không hỏi; hỏi ở lần đạt sau.
```
