# 0003 · Giọng nói: nhận giọng, so từ đích, âm mẫu, log STT

Ngày: 2026-12-08 · Trạng thái: chốt (người dùng chọn)

## Quyết định

- **Nhận giọng**: dịch vụ của hệ điều hành qua `speech_to_text`, `ja_JP` — `lib/core/speech/stt_speech_recognizer.dart`.
  Giữ để nói: `start` khi đặt ngón tay, `stop` khi thả rồi chờ kết quả cuối (tối đa 3 giây, quá thì lấy kết quả tạm).
  Lỗi / bị từ chối quyền → `SpeechUnavailable`; màn Luyện coi như không nói (R-CHAM-11).
- **So từ đích**: phân tích hình thái bằng **Kuromoji IPADIC 0.9.0** (`com.atilika.kuromoji`, Apache 2.0) chạy trong
  app Android — `android/.../MorphChannel.kt`, kênh `hanasu/morph` (`warmUp`, `tokenize`). Native **chỉ tách từ**;
  luật so khớp viết bằng Dart (`lib/core/speech/morph_target_matcher.dart`) để test không cần máy. Không có Kuromoji
  (iOS, kênh lỗi) → bộ dự phòng so mặt chữ / cách đọc / phần gốc.
- **Âm mẫu**: giọng đọc của máy qua `flutter_tts`, `ja-JP`, đọc `reading` — `lib/core/speech/tts_model_voice.dart`.
  Lỗi / treo → coi như phát xong.
- **Log STT**: bảng `stt_log_entries` trong `AppDatabase` (schema 2), giữ 500 dòng mới nhất —
  `lib/core/speech/stt_log_repository.dart`. Không có màn xem.
- Nối bản thật ở `lib/app/bootstrap.dart`; nạp từ điển Kuromoji ngầm khi mở app (`warmUpSpeech`).

## Lý do

- Kuromoji có dạng gốc và cách đọc cho từng từ → khớp được động từ chia, câu viết toàn kana. Đổi lại APK nặng thêm
  ~13 MB và lần nạp đầu 1–3 giây.
- Kuromoji tách sai câu toàn kana khá thường (`がっこうに行った` → `がっ`/`こう`) → luôn chạy bộ dự phòng khi bước tách
  từ không khớp.

## Hệ quả

- Test luật so khớp dùng đầu ra Kuromoji **thật** chép vào `test/fakes/morph_fixtures.dart`. Thêm ví dụ: chạy lại
  Kuromoji (jar từ Maven Central) và chép đúng đầu ra, không tự viết token.
- Bản phát hành: `android/app/proguard-rules.pro` giữ lớp `com.atilika.kuromoji.**` (từ điển nạp theo tên gói).
- Cần thử máy: quyền micro, gói nhận giọng tiếng Nhật, giọng đọc tiếng Nhật, bộ nhớ khi nạp Kuromoji.
