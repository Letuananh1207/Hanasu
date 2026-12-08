# 0004 · Quyền micro và lỗi giọng nói trên màn Luyện

Ngày: 2026-12-08 · Trạng thái: chốt (người dùng duyệt kế hoạch `docs/tasks/2026-12-08-ap-loi-micro.md`)

## Quyết định

- **Quyền micro** qua `permission_handler` **12.x** (13.x cần AGP 9 + Kotlin 2.3; dự án đang AGP 8.11.1 — nâng AGP thì mới lên 13) — `lib/core/speech/device_speech_system.dart` (`DeviceSpeechSystem`, lớp
  trừu tượng `SpeechSystem` ở `speech.dart`). Phân biệt `denied` (còn hỏi lại → khay MicDenied, nút "Cho phép micro"
  gọi lại hộp thoại) và `permanentlyDenied` (→ khay MicBlocked, mở cài đặt ứng dụng).
- **Phân loại lỗi nhận giọng** trong `SttSpeechRecognizer`: khởi tạo thất bại → hỏi quyền micro để biết MicDenied /
  MicBlocked, có quyền mà vẫn lỗi → SttMissing; lỗi `error_language_not_supported` / `error_language_unavailable`
  khi nghe → SttMissing lúc thả mic; lỗi khác → văn bản rỗng (báo nhẹ). Kiểm trước khi vào Luyện (`check`) chỉ khi
  đã có quyền — không hỏi quyền lúc kiểm.
- **Giọng đọc**: `TtsModelVoice.available()` = `isLanguageAvailable('ja-JP')` (+ `isLanguageInstalled` trên Android).
- **Mở trang cài đặt** nhận giọng (`Settings.ACTION_VOICE_INPUT_SETTINGS`) và giọng đọc
  (`com.android.settings.TTS_SETTINGS`) qua kênh `hanasu/system` — `android/.../SystemSettingsChannel.kt`. Máy không
  có trang đó → mở cài đặt ứng dụng.

## Lý do

- `speech_to_text` chỉ báo "không khởi tạo được", không nói vì sao; thiết kế cần 3 khay khác nhau.
- Tự viết kênh quyền phải tự nhớ "đã từng hỏi chưa" để đoán từ chối hẳn; `permission_handler` đã làm việc đó.

## Hệ quả

- iOS: khi tạo `ios/Podfile` (lần build iOS đầu), thêm macro `PERMISSION_MICROPHONE=1` (và `PERMISSION_SPEECH_RECOGNIZER=1`)
  vào `post_install` theo hướng dẫn của `permission_handler`, nếu không quyền luôn báo bị từ chối.
- Cần thử máy: tín hiệu thiếu gói tiếng Nhật / thiếu giọng đọc khác nhau theo hãng máy (Samsung, Xiaomi dùng dịch vụ
  riêng); danh sách ngôn ngữ rỗng thì chưa kết luận SttMissing.
