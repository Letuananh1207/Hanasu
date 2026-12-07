# Phiếu: Trang chủ · 0 từ, đang đồng bộ, chưa kết nối Anki

- Ngày: 2026-12-07 · Trạng thái: đã áp (2026-12-08.2)
- Đợi: logic đồng bộ Anki (R-VAO)

## Dán vào canvas
- Màn / widget: Trang chủ (cạnh artboard `Main`).
- Cần gì: Trang chủ khi không có từ nào để nói hôm nay, khi đang đồng bộ từ Anki lần đầu, và khi chưa kết nối được Anki. Nút "Bắt đầu" lúc 0 từ thì sao (ẩn, mờ, hay vẫn bấm được).
- Các trạng thái phải vẽ: 0 từ hôm nay · đang đồng bộ lần đầu · chưa kết nối / không đọc được Anki.
- Luật phải theo:
  - R-PHIEN-4: "Trang chủ chỉ hiện số từ cần nói hôm nay và nút Bắt đầu; không thống kê, chuỗi ngày, điểm, bảng xếp hạng."
  - R-VAO-3: "Đồng bộ với Anki tự động, chạy ngầm, không cần người dùng bấm" — **không** có nút Đồng bộ.
  - R-VAO-1: chỉ thẻ interval ≥ 21 ngày mới vào app (giải thích vì sao 0 từ, nếu cần).
- Chuỗi có sẵn: `homeCountLabel` = "từ để nói hôm nay", `homeStart` = "Bắt đầu" · chuỗi mới cần: câu cho từng trạng thái.
- Dùng lại được: header (logo, Hanasu, ba chấm), số `count` 64, mic 96.
- App đang có: luôn hiện "0 · từ để nói hôm nay" + nút Bắt đầu (chưa có logic thẻ).
