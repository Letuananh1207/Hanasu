# Phiếu: Phút luyện mỗi ngày (trong khay Cài đặt)

- Ngày: 2026-12-08 · Trạng thái: đã vẽ (2026-12-08.7)
- Đợi: kế hoạch `docs/tasks/2026-12-08-spec-ngan-sach-thoi-gian.md` (nhiệm vụ 7). Logic đã xong, chỉ thiếu giao diện.

## Dán vào canvas
- Màn / widget: khay Cài đặt (mở từ nút ba chấm ở Trang chủ, thiết kế 2026-12-08.1). Hiện khay chỉ có một dòng "Kết nối Anki". Thêm phần chọn số phút luyện mỗi ngày.
- Cần gì (SPEC §6a, nguyên văn): "cài đặt nằm trong menu ba chấm ở Trang chủ: "Mỗi ngày bạn luyện được bao lâu?" + các nút 10/15/20/30/45/60 phút + một dòng: "≈ N từ mới mỗi ngày · Đợt 1 xong khoảng <ngày>". Trang chủ không thêm gì khác."
- Các trạng thái phải vẽ:
  - mặc định 20 phút đang chọn;
  - vừa chọn giá trị khác: giá trị mới được đánh dấu, có hiệu lực **từ ngày học hôm sau** (cần thấy được là hôm nay vẫn theo giá trị cũ không, hay chỉ ngầm — người thiết kế đề xuất);
  - dòng "≈ N từ mới mỗi ngày" với N = 0 (đến hạn nhiều, hết ngân sách);
  - chưa kết nối Anki (dòng ước tính có hiện không?).
- Luật phải theo:
  - R-NGAN-1: "Cài đặt duy nhất `dailyMinutes` ∈ {10, 15, 20, 30, 45, 60}, mặc định **20**. Đổi lúc nào cũng được; **có hiệu lực từ ngày học hôm sau**".
  - R-NGAN-3: "Thẻ đến hạn **luôn hiện đủ**, không bị cắt theo ngân sách".
  - SPEC §1 (chỉ 2 màn — đây là khay, không phải màn), SPEC §7 (không thống kê, chuỗi ngày, điểm, xếp hạng).
- Chuỗi có sẵn: `settingsTitle` = "Cài đặt" · `ankiTitle` = "Kết nối Anki".
- Chuỗi mới cần: "Mỗi ngày bạn luyện được bao lâu?" · nhãn nút "<n> phút" · "≈ {n} từ mới mỗi ngày" · phần "Đợt 1 xong khoảng <ngày>" (xem điểm mở bên dưới).
- Dùng lại được: khay Cài đặt và dòng "Kết nối Anki" hiện có; token nút/viên chọn trong `design/tokens/`.
- Điểm mở: app **không** dùng deck JLPT cố định của SPEC (người dùng chọn deck Anki của mình — đã quyết 2026-12-08), nên "Đợt 1" không có nghĩa sẵn. Cần chốt: bỏ nửa sau, hay đổi thành "xong <số thẻ mature đang chờ> từ khoảng <ngày>".
- App đang có: khay Cài đặt chỉ một dòng "Kết nối Anki". Số phút hiện cố định 20 (mặc định), chưa đổi được trên giao diện.
