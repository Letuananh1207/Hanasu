# Phiếu: Khay SttMissing khi máy chưa có / chưa chọn dịch vụ nhận giọng nói

- Ngày: 2026-12-08 · Trạng thái: đã vẽ (2026-12-08.11)
- Đợi: lỗi L-3 (đã sửa phần app nhận ra lỗi; còn chữ hướng dẫn)

## Dán vào canvas

```
- Màn / widget: khay SttMissing trên màn Luyện.
- Cần gì: khay hiện giờ chỉ hướng dẫn tải gói tiếng Nhật của Google ("Mở cài đặt giọng nói (Google)" → "Nhận dạng
  giọng nói ngoại tuyến" → "Tải Tiếng Nhật"). Có một trường hợp khác: máy CHƯA CHỌN / CHƯA CÓ dịch vụ nhận giọng nói
  (Android: `voice_recognition_service` rỗng). Trên máy thử (OPPO PKG110, Android 17) nút "Mở cài đặt giọng nói" mở
  trang "Ứng dụng trợ lý kỹ thuật số" (Breeno, ChatGPT, Claude, Google, Không có); máy chỉ có một dịch vụ nhận giọng (của
  app Claude). Cần chữ / bước cho trường hợp này — hoặc một biến thể khay riêng — để người học biết phải cài hay chọn
  dịch vụ nhận giọng.
- Icon cần: không · Chuyển động cần: như khay hiện có (#8).
- Các trạng thái phải vẽ: chưa có dịch vụ nhận giọng · có nhưng chưa chọn (nếu tách).
- Luật phải theo: R-CHAM-13 "Lỗi cố định (… máy chưa nhận được tiếng Nhật) → khay lỗi trên màn Luyện; "Để sau" / Đóng
  chỉ đóng khay … Lỗi hết … → khay tự đóng".
- Chuỗi có sẵn: `sttMissingTitle`, `sttMissingBody`, `sttMissingStep1…3`, `sttOpenSettings`, `ankiRetry`.
- Dùng lại được: khay SttMissing.
- App đang có: app phân biệt được "chưa chọn dịch vụ" (kênh `recognizerSelected`), hiện vẫn dùng khay SttMissing như cũ.
```
