# Gửi phiên thiết kế — 2026-12-07

Mục thiết kế `2026-12-07.2` (Luyện · kết quả trượt) được vẽ trước khi người dùng chốt thêm quy tắc. Cần bổ sung:

## 1. Thiếu nút "Tôi đã nói đúng" (R-CHAM-9)

- Quy tắc: "Nút chữ nhỏ 'Tôi đã nói đúng' **chỉ** hiện trên màn trượt. Bấm → kết quả trượt được thay hẳn bằng đạt nhờ
  gợi ý: không lùi tầng, không reset, không chèn lại trong phiên, gặp lại hôm sau. Không bao giờ giúp lên tầng."
- Hiện trạng: không artboard `Fail*` nào có nút này; `design/l10n/vi.arb` chưa có chuỗi.
- Cần: vị trí nút (chữ nhỏ, không nổi bật như nút chính — không phải nút bỏ qua) ở các trạng thái trượt nào (hết giờ,
  hết gợi ý, phát mẫu, chờ nhắc lại…), và trạng thái **sau khi bấm** (màn hiện gì rồi chuyển thẻ).
- Phiếu: `docs/phieu_thiet_ke/2026-12-07-ket-qua-truot.md` (đã ghi yêu cầu này ở mục "Nút Tôi đã nói đúng").

## 2. Dòng "Từ này sẽ gặp lại trong phiên này" ở lần trượt thứ 3 (R-PHIEN-5)

- Quy tắc: "Mỗi phiên một thẻ được chèn lại tối đa 2 lần; trượt lần thứ 3 thì không chèn nữa, để sang ngày hôm sau."
- Hiện trạng: `FailDone` luôn có `practiceCardReturns` = "Từ này sẽ gặp lại trong phiên này".
- Cần: lần trượt thứ 3 thì `FailDone` hiện gì (bỏ dòng, hay câu khác như "gặp lại ngày mai" — chuỗi mới).

## 3. Bước nhắc lại — người dùng đã trả lời 2 câu hỏi của thiết kế (R-NHAC-1…5)

- Người học không nhắc lại → app **chờ**, không tự chuyển, không vòng thời gian; thoát bằng X (R-NHAC-1).
- Câu nhắc lại phải **chứa từ đích** (R-NHAC-2). Cần vẽ thêm:
  - **Nhắc lại không khớp lần 1** → app phát âm mẫu lần nữa (như `FailModel`) rồi cho nói lại (như `FailRepeat`) —
    cần cách báo "chưa khớp, nghe lại và nói lại" (chuỗi mới) (R-NHAC-3).
  - **Không khớp lần 2** → chấp nhận, chuyển thẻ (như `FailDone`) (R-NHAC-3).
- "Tôi đã nói đúng" (mục 1) cũng kết thúc bước nhắc lại (R-NHAC-4) — nút phải có ở `FailRepeat`.
- Mục "Còn mở" trong `design/docs/screen_specs.md` → "Kết quả trượt" có thể xoá sau khi vẽ.
