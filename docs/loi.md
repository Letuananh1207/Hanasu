# Sổ lỗi Hanasu

| Lệnh | Làm gì |
|---|---|
| `/loi` | Liệt kê lỗi chưa `xong` (theo mức độ rồi mã) |
| `/loi <mô tả>` | Ghi lỗi, chưa sửa |
| `/loi sua [L-…]` | Sửa lỗi (không mã → lỗi đầu danh sách mở) |
| `/loi xong L-…` | Thử máy đạt → `xong` |
| `/loi mo L-…` | Thử máy vẫn lỗi → mở lại |

**Trạng thái:** `mới` → `đang sửa` → `chờ thử máy` → `xong` · `không sửa (<lý do>)` · `chờ thiết kế (<phiếu>)`

**Mức độ:**
- `chặn dùng` — không mở được app / không luyện tiếp được, văng app, mất tiến độ thẻ (tầng, lịch ôn), micro không thu, không đồng bộ được từ Anki.
- `khó chịu` — dùng được nhưng sai (nói đúng mà bị chấm trượt, sai tầng hoặc sai ngày đến hạn, vòng thời gian sai, chữ/âm sai).
- `nhỏ` — lệch giao diện, chính tả, hiệu ứng.

Mã `L-<số>` tăng dần, không dùng lại.

## Đang mở

## Đã xong

### L-3 · Máy không có dịch vụ nhận giọng nói được chọn → giữ mic chỉ báo "Chưa nghe rõ", không hướng dẫn gì

- Trạng thái: xong · Mức độ: chặn dùng (trên máy này không luyện được thẻ nào, người học không biết vì sao) · Phần:
  speech, practice · Quy tắc: R-CHAM-11, R-CHAM-13
- Báo: 2026-12-08 — Claude tìm thấy khi đo trải nghiệm (`python tool/device_check.py`, R-TN-5 không có số đo).
- Các bước: 1. Máy không có / chưa chọn dịch vụ nhận giọng nói mặc định. 2. Luyện → giữ mic, nói → thả.
- Mong đợi / thực tế: khay lỗi "máy chưa nhận được giọng nói / tiếng Nhật" kèm cách sửa (R-CHAM-13) / chỉ "Chưa nghe
  rõ, giữ mic và nói lại" mãi, micro không thu âm.
- Bằng chứng: PKG110 (Android 17). logcat `E SpeechRecognizer: no selected voice recognition service`;
  `settings get secure voice_recognition_service` rỗng; dịch vụ `android.speech.RecognitionService` duy nhất trên máy
  là của app Claude (chưa chọn); app Google có cài nhưng không cung cấp dịch vụ này. Cũng là gốc của L-2 (dịch vụ
  không trả danh sách ngôn ngữ).

**Sửa**
- Nguyên nhân: `voice_recognition_service` của máy rỗng (chưa chọn dịch vụ nhận giọng). Gói `speech_to_text` vẫn báo
  khởi tạo được, danh sách ngôn ngữ không trả về (→ "chưa kết luận"), nên app không nhận ra thiếu; lúc nghe dịch vụ báo
  lỗi, app coi như "không nghe thấy" (R-CHAM-11) thay vì lỗi cố định (R-CHAM-13).
- Test: `test/core/speech/stt_speech_recognizer_test.dart` — `'R-CHAM-13 (L-3): máy chưa chọn dịch vụ nhận giọng nói → …'`
- Code: `SpeechSystem.recognizerSelected()` (`lib/core/speech/speech.dart`, `device_speech_system.dart`); kênh
  `hanasu/system` → `recognizerSelected` đọc `Settings.Secure voice_recognition_service` và kiểm dịch vụ còn cài
  (`SystemSettingsChannel.kt`); `SttSpeechRecognizer.check()` / `start()` → `sttMissing`.
- Thử máy (Claude, 2026-12-08, PKG110, bản demo nhận giọng thật): bấm Bắt đầu → khay "Máy chưa nhận được tiếng Nhật"
  hiện ngay; "Mở cài đặt giọng nói" mở trang chọn ứng dụng trợ lý của máy. Máy chỉ có dịch vụ nhận giọng của app Claude
  → muốn luyện, người dùng phải cài / chọn một dịch vụ nhận giọng (ngoài app). Chữ các bước trong khay nói về Google, chưa
  khớp trường hợp này → phiếu `docs/phieu_thiet_ke/2026-12-08-stt-chua-chon-dich-vu.md`.
- Commit: chưa

**Lịch sử**
- 2026-12-08: ghi lỗi.
- 2026-12-08: sửa, thử máy đạt (khay hiện đúng) → xong.

### L-2 · Mỗi lần vào Luyện màn trắng 1–1,5 giây rồi mới hiện đề

- Trạng thái: xong · Mức độ: khó chịu (dùng được nhưng chậm, như treo) · Phần: practice, speech · Quy tắc: R-CHAM-13
- Báo: 2026-12-08 — "đã sửa được nhưng ở lần mở sau vẫn bị trắng 1 lúc rồi mới hiện" (sau khi sửa L-1)
- Các bước: 1. Trang chủ → Bắt đầu. 2. Đợi.
- Mong đợi / thực tế: đề + mic hiện ngay / ~1–1,5 giây chỉ có X + thanh tiến độ.
- Bằng chứng: Claude đo trên PKG110 (bản Hanasu Demo): chụp mỗi 0,5 s sau khi bấm — 2 ảnh đầu trống, ảnh thứ 3 mới có
  đề + mic; lặp 2 lần như nhau, kể cả khi trước đó không giữ mic.

**Sửa**
- Nguyên nhân: trước thẻ đầu, màn Luyện kiểm máy có nhận được tiếng Nhật không (R-CHAM-13) bằng cách hỏi danh sách
  ngôn ngữ của dịch vụ nhận giọng. Trên PKG110 (Android 17) gói `speech_to_text` không bao giờ trả lời câu hỏi này →
  mỗi lần vào đều chờ hết hạn 2 giây, và kết quả "chưa kết luận" không được nhớ nên lần vào sau lại chờ.
- Test: `test/core/speech/stt_speech_recognizer_test.dart` — `'(L-2): dịch vụ không trả lời (máy PKG110 Android 17) →
  nhớ "chưa kết luận", lần vào sau không chờ lại'` (cùng 3 test L-2 trước: nhớ khi thấy tiếng Nhật, dùng chung lần kiểm
  đang chạy, không nhớ khi thiếu tiếng Nhật).
- Code: `lib/core/speech/stt_speech_recognizer.dart` — kiểm một lần cho cả lần chạy app khi đã thấy tiếng Nhật hoặc dịch
  vụ không liệt kê ngôn ngữ (thiếu gói lúc đó vẫn lộ ra khi giữ mic, R-CHAM-13); `lib/app/bootstrap.dart` kiểm sẵn lúc
  mở app; màn Luyện chờ kiểm tối đa 3 giây (`speechCheckWait`).
- Thử máy (Claude, PKG110, bản Hanasu Demo): vào Luyện 5 lần liên tiếp, ảnh chụp ở mốc 0,3 giây sau khi bấm đều đã có
  đề + mic (trước: lần 2 trở đi trắng ~0,6–2 giây). Giữ mic sau đó vẫn "Đang nghe…" → thả không nói thì "Chưa nghe rõ".

**Lịch sử**
- 2026-12-08: ghi lỗi.
- 2026-12-08: sửa, Claude thử máy đạt → xong.

### L-1 · Đang nói mà vuốt quay về, vào Luyện lại thì màn trắng (chỉ còn X + thanh tiến độ)

- Trạng thái: xong · Mức độ: chặn dùng (không luyện tiếp được) · Phần: practice, speech · Quy tắc: chưa có
- Báo: 2026-12-08 — "sau khi khi đang trong bắt đầu nói tôi quay về sau đó nhấn lại thì trắng"
- Các bước: 1. Vào Luyện (bản Hanasu Demo). 2. Giữ mic, đang nói. 3. Vuốt / nút Back của máy về Trang chủ.
  4. Nhấn Bắt đầu lại.
- Mong đợi / thực tế: màn Luyện hiện đề và nút mic như thường / chỉ còn nút X và thanh tiến độ, không có đề, không có mic.
- Bằng chứng: máy PKG110 (Android 17), bản Hanasu Demo release; chưa có ảnh.

**Sửa**
- Nguyên nhân: rời màn Luyện lúc đang nghe thì app không tắt micro — dịch vụ nhận giọng vẫn chạy. Vào lại, màn Luyện
  kiểm "máy nhận được tiếng Nhật chưa" (`check` → `locales()` của gói `speech_to_text`); trên Android ≥ 13 gói này
  **không bao giờ trả lời** khi dịch vụ báo lỗi (micro đang bận) → màn chờ mãi, chỉ vẽ được X + thanh tiến độ.
- Test: `test/features/practice/ui/leave_practice_test.dart` — `'(L-1): rời màn Luyện lúc đang nghe → tắt micro…'`,
  `'(L-1): kiểm … không trả lời → vẫn vào được thẻ đầu…'`; `test/core/speech/stt_speech_recognizer_test.dart` —
  `'(L-1): dịch vụ không trả danh sách ngôn ngữ…'`, `'(L-1): đang nghe thì kiểm không hỏi dịch vụ…'`.
- Code: `lib/features/practice/logic/practice_notifier.dart` (huỷ nghe khi rời màn; `speechCheckWait` 3 s),
  `practice_notifier_faults.dart` (kiểm có hạn), `lib/core/speech/stt_speech_recognizer.dart` (đang nghe thì không
  kiểm; chờ danh sách ngôn ngữ tối đa 2 s).
- Thử máy (bản Hanasu Demo): vào Luyện → giữ mic, đang nói thì vuốt quay về → nhấn Bắt đầu lại → phải thấy đề + mic
  ngay (chậm nhất ~3 giây). Thử thêm: thanh trạng thái không còn chấm micro đang thu sau khi quay về. Còn lỗi → gửi ảnh
  màn hình.
- Commit: chưa

**Lịch sử**
- 2026-12-08: ghi lỗi; sửa, chờ thử máy.
- 2026-12-08: Claude tự thử trên PKG110 bằng adb (bản Hanasu Demo release): giữ mic (`input motionevent DOWN`) → màn
  "Đang nghe…" → nhấn Back → Trang chủ → nhả tay → Bắt đầu → màn Luyện hiện đủ đề + mic + Gợi ý. Lặp nhiều lần đều đạt.
  Kèm: giữ mic 4 giây trong im lặng vẫn ở "Đang nghe…"; thả → báo nhẹ rồi về "Giữ để nói". → xong.
