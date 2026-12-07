# Phiếu: Luyện · đang nghe ở tầng 1

- Ngày: 2026-12-07 · Trạng thái: đã vẽ (2026-12-08.3)
- Đợi: không (code tạm hiện dòng "Đang nghe…" theo SPEC §1, giữ nguyên bố cục `Practice`)

## Dán vào canvas
- Màn / widget: Luyện tầng 1 — trạng thái **đang nghe** (cạnh artboard `Practice`).
- Cần gì: người học đang giữ mic ở tầng 1 (không giới hạn thời gian). Nút mic lúc đang thu trông thế nào (có khác lúc chờ không), dòng chữ phía trên.
- Các trạng thái phải vẽ: đang giữ mic · vừa thả, đang chờ kết quả nhận dạng (nếu cần thể hiện).
- Luật phải theo: R-CHAM-5 "Giới hạn thời gian cố định: tầng 1 không có…" — **không** vẽ vòng thời gian.
- Chuỗi có sẵn: `practiceListening` = "Đang nghe…", `practiceHoldToSpeak` = "Giữ để nói" · chuỗi mới cần: (nếu có) trạng thái chờ nhận dạng.
- Dùng lại được: mic 88 + vòng ngoài 10, nút Gợi ý, header.
- App đang có: bố cục `Practice`, dòng trên mic đổi thành "Đang nghe…", mic không đổi.
