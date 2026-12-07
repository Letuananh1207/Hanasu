# Sổ quy tắc nghiệp vụ Hanasu

Nguồn sự thật cho test. **Đổi hành vi nghiệp vụ: sửa file này trước → test → code.**

- Mỗi test theo quy tắc đặt ở `test/rules/`, tên bắt đầu bằng mã: `test('R-HOC-4: học xong → đến hạn ngày mai', …)`.
- Mã: `R-<NHÓM chữ hoa>-<số>`, không dùng lại mã đã xoá. Ví dụ dùng số cụ thể.
- Cột **App** bắt đầu bằng trạng thái:
  - `ok` — code đã đúng, phải có ít nhất một test.
  - `sửa` — code phải đổi theo quy tắc; test viết trước, đỏ tới khi sửa xong.
  - `tk` — code đúng, thiết kế (`design/`) ghi sai; đã ghi vào danh sách gửi thiết kế.
  - Có thể thêm `miễn test (<lý do>)`.
- Kiểm truy vết: `dart tool/rule_trace.dart` (`-v` in số test từng mã).

Mẫu một nhóm:

```markdown
## <Tên nhóm> (R-<NHÓM>)

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-HOC-1 | Một bài luyện có 5 câu | bắt đầu bài → thấy "1/5" | ok |
```

---

Chưa có quy tắc — app mới có khung (2026-12-07). Thêm nhóm đầu tiên khi làm tính năng nghiệp vụ đầu tiên
(vd. luyện nói, chấm phát âm, lịch ôn, chuỗi ngày học).
