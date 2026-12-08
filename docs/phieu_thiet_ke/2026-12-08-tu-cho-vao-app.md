# Phiếu: Từ chờ vào app · chọn cách đọc · đề tầng 3 không có tình huống

- Ngày: 2026-12-08 · Trạng thái: đã áp (2026-12-08.8)
- Đợi: kế hoạch `docs/tasks/2026-12-08-spec-ban-2-tu-cho-vao-app.md` (nhiệm vụ 6). Logic đã xong và có test; chỉ thiếu
  giao diện.

## Dán vào canvas

### 1. Danh sách "Từ chờ vào app" + mục lọc "Thiếu tình huống"
- Màn / widget: trong khay Cài đặt (nút ba chấm ở Trang chủ), cùng chỗ với Kết nối Anki và phút luyện mỗi ngày. SPEC §3:
  "chọn deck, chọn trường và danh sách Từ chờ vào app nằm trong menu ba chấm ở Trang chủ, cùng chỗ với cài đặt số
  phút. Không thêm màn hình chính."
- Cần gì:
  - Danh sách các từ đủ điều kiện (Anki ≥ 21 ngày) chưa vào app, theo **thứ tự sẽ vào app**. Mỗi dòng: từ + nghĩa +
    ô chọn. Mặc định đều được chọn. Bỏ chọn → từ không vào app; chọn lại → vào lại hàng chờ.
  - Từ đã vào app cũng bỏ chọn được (ví dụ từ chỉ cần đọc hiểu). Bỏ chọn → không ra khi luyện, tiến độ giữ nguyên.
    Người thiết kế đề xuất chỗ làm việc này (trong cùng danh sách hay chỗ khác).
  - Mục lọc **Thiếu tình huống**: các từ (cả đang chờ lẫn đã vào app) chưa có Tình huống, xếp theo thứ tự sắp lên
    tầng 3 trước. Chỉ để người học biết mà bổ sung trong Anki — không có nút sửa trong app.
- Các trạng thái phải vẽ: có từ chờ · không có từ chờ · có từ đã bỏ chọn · mục lọc Thiếu tình huống (có / trống) ·
  chưa kết nối Anki.
- Luật phải theo:
  - R-VAO-8: "Thẻ đủ điều kiện chưa vào app, mặc định đều được chọn. Bỏ chọn → không vào app; thẻ đã vào app bị bỏ chọn
    → không hiện trong phiên và không tính vào số từ hôm nay, tiến độ giữ nguyên. Lựa chọn giữ qua các lần đồng bộ;
    chọn lại → vào lại hàng chờ / luyện tiếp."
  - R-VAO-9: "Thiếu tình huống … xếp theo thứ tự sắp lên tầng 3: tầng 3 / tốt nghiệp → tầng 2 → tầng 1 → đang chờ …
    Không nhắc ở Trang chủ, không chặn luyện."
  - R-VAO-2: thứ tự vào app — thấy đủ điều kiện sớm hơn trước.
  - SPEC §7: không thống kê, không điểm — **không hiện tầng, số lượt, tỉ lệ** của từng từ.
- Chuỗi có sẵn: `settingsTitle` = "Cài đặt" · `ankiFieldSituations` = "Tình huống".
- Chuỗi mới cần: tiêu đề "Từ chờ vào app", tên mục lọc "Thiếu tình huống", trạng thái trống, (tuỳ) dòng giải thích.
- Dùng lại được: khay cao `AnkiConnected` (khung, header, danh sách), ô tích tròn của danh sách deck (`AnkiDecks`),
  dòng `listRow`.

### 2. Chọn cách đọc cho từ nhiều cách đọc
- Cần gì: từ không có Cách đọc trong Anki và có nhiều cách đọc (ví dụ `今日` → きょう / こんにち, `上手` → じょうず /
  うわて / かみて) → hỏi người học chọn **một lần**, lưu lại, không hỏi nữa. Tới lúc chọn, app tạm dùng cách đọc phổ biến
  nhất.
- Luật: R-VAO-7 "Từ có nhiều cách đọc → hỏi người học chọn một lần khi thẻ vào app, lưu lại (`user`); tới lúc chọn, thẻ
  dùng cách đọc bộ phân tích ưu tiên."
- Cần chốt: hỏi **ở đâu, lúc nào** — thẻ vào app lúc đồng bộ chạy ngầm, nên không thể hỏi đúng lúc đó. Gợi ý (không bắt
  buộc): một dòng trong danh sách mục 1, hoặc hỏi ngay trên thẻ đó lần đầu gặp ở màn Luyện.
- Trạng thái: có từ chờ chọn (2 cách, 3 cách) · đã chọn.

### 3. Màn Luyện — tầng 3, thẻ không có tình huống
- Hiện app đang hiện: nhãn `practicePromptSituation` "Nói một câu" + **nghĩa** (cỡ chữ tình huống). Cần xác nhận hoặc
  vẽ lại.
- Luật: R-CHAM-1 "thẻ không có tình huống → tầng 3 dùng nghĩa + yêu cầu nói một câu"; R-CHAM-14 "đạt khi câu có từ
  đích và ít nhất một từ nội dung khác … trong 8 giây". Nói đúng từ mà thiếu từ khác → như nói chưa đúng (còn giờ thì
  nói tiếp được).

### 4. Chuỗi cũ sai luật mới
- `ankiSituationsNote` (khay Kết nối Anki, bước ghép trường) đang ghi "Thẻ cần ít nhất 3 tình huống mới lên tầng 3;
  thiếu thì dừng ở tầng 2". Luật mới R-TANG-8: thiếu tình huống vẫn lên tầng 3 (ít hơn 3 → xoay vòng; không có → nghĩa
  + nói một câu). Cần câu mới.

- App đang có: khay Cài đặt gồm "Kết nối Anki" + phút luyện mỗi ngày (2026-12-08.7). Chưa có danh sách từ, chưa có chỗ
  chọn cách đọc.
