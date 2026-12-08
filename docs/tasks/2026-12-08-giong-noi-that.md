# Giọng nói thật: nhận giọng, so từ đích, âm mẫu, log STT

- Yêu cầu: "/lead tiep" (đợt 2, nhiệm vụ 3, 4, 5, 7 — `docs/tasks/2026-12-07-dot-2-dich-vu-that.md`)
- Loại: thêm · Cỡ: lớn · Trạng thái: xong

Hiện ba dịch vụ trong `lib/core/speech/speech.dart` ném `UnimplementedError` → màn Luyện chỉ chạy trong test. Kế hoạch
này làm cả ba cùng lúc để app dùng được trên Android.

## Đã chốt (2026-12-08)
- Quyết định 4 → `speech_to_text`, ja-JP, dịch vụ của hệ điều hành.
- Quyết định 5 → **phân tích hình thái native**: Kuromoji (atilika `kuromoji-ipadic`, Apache 2.0, từ điển IPADIC kèm
  thư viện) trên Android qua kênh `hanasu/morph`. Native chỉ tách từ (mặt chữ, dạng gốc, cách đọc, vị trí); luật so
  khớp viết bằng Dart để test được. iOS làm sau — tạm dùng bộ so mặt chữ/cách đọc.
- Quyết định 6 → giọng đọc của máy (`flutter_tts`, ja-JP), đọc theo `reading`.
- Quyết định 8 → bảng log trong DB (thời điểm, từ đích, văn bản nghe được, khớp hay không), giữ 500 dòng mới nhất,
  không có màn xem.

## Phạm vi
**Sẽ sửa**
- `lib/core/speech/speech.dart` — `TargetMatcher.find` thành bất đồng bộ (native trả kết quả qua kênh).
- `lib/core/speech/` (mới): `stt_speech_recognizer.dart` (speech_to_text), `morph_tokenizer.dart` (lớp trừu tượng +
  kênh Android), `morph_target_matcher.dart` (luật so khớp), `surface_target_matcher.dart` (dự phòng), `tts_model_voice.dart`.
- `lib/core/db/app_database.dart` — bảng `SttLogEntries`, `schemaVersion` 2 + migration tạo bảng (đã có DB trên máy thử).
- `lib/core/speech/stt_log_repository.dart` (mới) — ghi log, cắt còn 500.
- `lib/features/practice/logic/practice_notifier.dart` — `await` so khớp, ghi log mỗi lần nói.
- `lib/app/bootstrap.dart` — nối bản thật.
- Android: `AndroidManifest.xml` (`RECORD_AUDIO`, `<queries>` RecognitionService + TTS_SERVICE),
  `app/build.gradle.kts` (dependency Kuromoji), `MorphChannel.kt` (mới), `MainActivity.kt`.
- `pubspec.yaml` — `speech_to_text`, `flutter_tts`.
- `docs/testing/quy_tac.md` — R-CHAM-3, 4, 10 → ok; dòng quyết định; `.claude/skills/hanasu-dev/decisions/0003-…`.

**Cần kiểm tra** `test/fakes/speech_fake.dart`, `test/rules/r_luong_phien_test.dart`, `test/rules/r_cham_test.dart`.

**Không đụng** giao diện màn Luyện (trạng thái đã có thiết kế đủ: đang nghe, đang nhận dạng, kết quả).

## Giả định / cần quyết định
- **Lỗi micro chưa có thiết kế** (bị từ chối quyền, máy không có dịch vụ nhận giọng / gói tiếng Nhật, không có giọng
  đọc tiếng Nhật). Không dựng tạm: soạn phiếu `/ui-apply phieu`; trong lúc chờ, lần nói lỗi trả về chờ nói (không
  chấm), âm mẫu lỗi → coi như phát xong.
- Kuromoji khởi động mất 1–3 giây và vài chục MB bộ nhớ → khởi động nền lúc mở màn Luyện; APK nặng thêm khoảng 13 MB.
- Luật so khớp (R-CHAM-3): khớp khi trong câu có một dãy token mà **dạng gốc** (ghép các token) bằng từ đích, hoặc
  **cách đọc** gốc bằng `reading`; dự phòng so mặt chữ/cách đọc (gốc bỏ đuôi chia) để `諦めるました` vẫn đạt (R-CHAM-4).
- Thêm R-CHAM-11 (không nghe được gì → không tính) — khoảng trống phát hiện khi làm, cần người dùng xác nhận.
- Quyết định 9 (1,5 giây trước khi tự chuyển thẻ) vẫn mở, không đụng.

## Nhiệm vụ
- [x] 1. Sổ quy tắc: R-CHAM-3 ghi rõ cách so (dạng gốc / cách đọc / dự phòng), R-CHAM-10 ghi 500 dòng; dòng quyết định
      4, 5, 6, 8 — `docs/testing/quy_tac.md`.
- [x] 2. `TargetMatcher` bất đồng bộ + `MorphTokenizer` (token: mặt chữ, gốc, cách đọc, vị trí) + luật so khớp Dart +
      bộ dự phòng — `lib/core/speech/` (lớp: logic) — test: `test/rules/r_cham_test.dart` R-CHAM-3, 4, R-NHAC-2 với
      token giả (đầu ra Kuromoji thật chép lại) — xong khi: các ví dụ trong sổ qua.
- [x] 3. Kênh Kuromoji Android — `MorphChannel.kt`, gradle — `flutter build apk --debug` qua; **cần thử máy**.
- [x] 4. Nhận giọng `SttSpeechRecognizer` (ja-JP, giữ để nói: `start` → `listen`, `stop` → chờ kết quả cuối, `cancel`)
      + quyền micro — test với nền giả của gói; **cần thử máy**.
- [x] 5. Âm mẫu `TtsModelVoice` (ja-JP, chờ đọc xong; lỗi → xong ngay) — **cần thử máy**.
- [x] 6. Log STT: bảng + repository (giữ 500) + ghi từ notifier — test R-CHAM-10, test migration 1 → 2.
- [x] 7. Nối bản thật ở `bootstrap.dart` (Android: Kuromoji; nơi khác: bộ dự phòng) — app không còn ném lỗi.
- [x] 8. Phiếu thiết kế lỗi micro / giọng đọc — `docs/phieu_thiet_ke/2026-12-08-loi-micro.md`.
- [x] 9. `decisions/0003`, bản đồ tính năng `lead`, đánh dấu kế hoạch đợt 2.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart && flutter build apk --debug
