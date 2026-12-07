# Phiếu: Kết nối Anki — chọn deck, ghép trường

- Ngày: 2026-12-07 · Trạng thái: đã vẽ (2026-12-08.1)
- Đợi: kế hoạch `docs/tasks/2026-12-07-dot-2-dich-vu-that.md` (nhiệm vụ 2.8). Liên quan phiếu
  `2026-12-07-cai-dat.md` (mở từ đâu) và `2026-12-07-trang-chu-trong.md` (Trang chủ khi chưa kết nối Anki).

## Dán vào canvas
- Màn / widget: nơi người dùng kết nối Hanasu với AnkiDroid: chọn deck nào được lấy thẻ, và với mỗi note type thì
  trường Anki nào là từ đích / cách đọc / nghĩa / tình huống. Mở từ nút ba chấm ở Trang chủ (Cài đặt), và có thể từ
  Trang chủ khi chưa kết nối. SPEC §1: app chỉ 2 màn → nên là bảng/khay hoặc luồng phủ trên Trang chủ; phiên thiết kế
  quyết định hình thức.
- Cần gì:
  1. **Chọn deck** — danh sách deck AnkiDroid (tên dạng `Cha::Con`, chọn deck cha là gồm deck con), chọn nhiều.
  2. **Ghép trường** cho từng note type có trong các deck đã chọn. 4 ô, mỗi ô chọn một trường Anki từ danh sách tên
     trường của note type đó:
     - Từ đích (bắt buộc) — cả cụm, vd. `気を配る`.
     - Nghĩa tiếng Việt (bắt buộc) — đề bài tầng 1–2.
     - Cách đọc (không bắt buộc).
     - Tình huống (chọn được **nhiều** trường; trong một trường, mỗi dòng là một tình huống) — đề bài tầng 3.
     App đoán sẵn theo tên trường (`Expression`, `Reading`, `Meaning`, `Nghĩa`, `Tình huống`…), người dùng chỉ sửa
     nếu sai. Note type chưa ghép → thẻ của nó không vào app.
  3. Cho người dùng hiểu: thẻ cần **≥ 3 tình huống** mới lên tầng 3; thiếu thì dừng ở tầng 2, bổ sung trong Anki là
     lần mở app sau tự cập nhật.
  4. Không có nút "Đồng bộ" — đồng bộ tự chạy ngầm mỗi lần mở app (R-VAO-3).
- Các trạng thái phải vẽ:
  - chưa cài AnkiDroid (Android) — hướng dẫn cài;
  - iOS — chưa hỗ trợ (đợt sau);
  - chưa cấp quyền đọc AnkiDroid — nút xin quyền (hộp thoại hệ thống); đã từ chối;
  - đang tải danh sách deck / note type;
  - chọn deck (chưa chọn gì · đã chọn vài deck);
  - ghép trường: một note type · nhiều note type · trường đoán sẵn · thiếu ô bắt buộc;
  - đã kết nối (xem lại / đổi deck, đổi cách ghép);
  - đọc AnkiDroid lỗi.
- Luật phải theo (trích nguyên văn `docs/testing/quy_tac.md`):
  - R-VAO-1: "Thẻ Anki được vào app khi interval ≥ 21 ngày"
  - R-VAO-3: "Đồng bộ với Anki tự động, chạy ngầm, không cần người dùng bấm"
  - R-VAO-5: "Nội dung thẻ lấy từ các trường Anki theo cách ghép người dùng chọn cho từng note type (từ đích, cách
    đọc, nghĩa, tình huống); bỏ thẻ HTML; tình huống lấy từ một trường (mỗi dòng một tình huống) hoặc nhiều trường;
    chỉ đọc thẻ trong các deck người dùng chọn; chưa chọn deck → không đồng bộ"
  - R-TANG-8: "Thẻ có ít hơn 3 tình huống không lên tầng 3"
  - SPEC §7: không thống kê, điểm, chuỗi ngày, xếp hạng — không hiện số thẻ đã nhập kiểu thống kê.
- Chuỗi có sẵn: `a11ySettings` = "Cài đặt". Chuỗi mới cần: toàn bộ (tiêu đề, nhãn 4 ô, hướng dẫn, các trạng thái).
- Dùng lại được: nút icon header 44 × 44, icon ba chấm; token màu/chữ/khoảng cách hiện có.
- Gợi ý (không bắt buộc): xem trước một thẻ mẫu theo cách ghép đang chọn (từ đích · nghĩa · tình huống) để người dùng
  thấy ngay ghép đúng chưa.
- App đang có: chưa có giao diện. Logic có sẵn ở `lib/features/anki/`: xin quyền, đọc deck / note type, đoán cách
  ghép (`guessMapping`), lưu cấu hình (`AnkiConfigRepository`), đồng bộ ngầm khi mở app. Nút ba chấm hiện, bấm không
  làm gì.
