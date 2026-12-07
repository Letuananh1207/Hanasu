# Đợt 2: dịch vụ thật — lưu thẻ, Anki, giọng nói

- Yêu cầu: "ghi việc cần làm tiếp theo vào chỗ lead" (tiếp sau `docs/tasks/2026-12-07-logic-loi.md`)
- Loại: thêm · Cỡ: lớn · Trạng thái: chờ duyệt (cần người dùng quyết định từng mục trước khi làm)

## Bối cảnh
Logic lõi đã xong và chạy với bản giả (62 test). App thật vẫn hiện 0 từ vì thiếu: nơi lưu thẻ, nguồn thẻ (Anki),
speech-to-text, bộ so từ đích, phát âm mẫu. Lớp trừu tượng đã có — đợt này chỉ viết bản thật và ghi đè provider:
`cardRepositoryProvider` (`lib/features/cards/data/card_repository.dart`), `speechRecognizerProvider`,
`targetMatcherProvider`, `modelVoiceProvider` (`lib/core/speech/speech.dart`).

Quy tắc còn `sửa`: R-VAO-3, R-CHAM-3, R-CHAM-4, R-CHAM-6, R-CHAM-10.

## Phạm vi
**Sẽ sửa** `lib/features/cards/data/` (kho thật) · `lib/features/anki/data/` (đọc Anki) + nối `logic/intake.dart` ·
`lib/core/speech/` (bản thật) · `lib/main.dart` (ghi đè provider) · `pubspec.yaml` (gói mới) ·
`android/` / `ios/` (quyền micro, quyền đọc AnkiDroid) · `.claude/skills/hanasu-dev/references/data_layer.md` +
`decisions/000N-*.md` (mỗi gói lưu trữ / dịch vụ là một quyết định).
**Cần kiểm tra** `practice_notifier.dart`, `home_providers.dart` (dùng các provider trên).
**Không đụng** logic chuyển tầng / lịch ôn / phiên (đã `ok`), giao diện.

## Cần quyết định (hỏi người dùng trước khi làm mục tương ứng)
1. **Lưu thẻ trên máy**: SQLite (drift / sqflite) hay tệp JSON / key-value. Có cần sao lưu không.
2. **Nguồn thẻ Anki** (R-VAO-1, 3): Android đọc qua AnkiDroid API (cần cài AnkiDroid + cấp quyền); iOS không có API
   chính thức của AnkiMobile → nhập tệp `.apkg`/xuất từ Anki máy tính, hay chỉ làm Android trước? Thẻ Anki nào /
   trường nào là `target`, `reading`, `meaningVi` (người dùng chọn deck / note type?).
3. **Nguồn `situationsVi`** (≥ 3 tình huống / thẻ, đề tầng 3): Anki thường không có. Người dùng tự thêm trường trong
   Anki, sinh bằng AI, hay bộ dữ liệu soạn sẵn?
4. **Speech-to-text tiếng Nhật**: nhận dạng trên máy (gói `speech_to_text` dùng dịch vụ của hệ điều hành) hay dịch vụ
   đám mây. Ảnh hưởng: chạy offline, độ chính xác, riêng tư (R-CHAM-10: chỉ giữ văn bản).
5. **So từ đích theo dạng gốc + cách đọc** (R-CHAM-3, 4): Sudachi / Kuromoji không có bản Dart thuần — dùng gói
   phân tích hình thái Dart (vd. `kuromoji` port, `mecab_dart` + từ điển), gọi native, hay so theo cách đọc kana
   (chuyển câu nghe được sang kana rồi tìm gốc từ)? Cỡ từ điển đi kèm app.
6. **Phát âm mẫu**: TTS của hệ điều hành (`flutter_tts`, giọng ja-JP) hay âm thanh có sẵn trong Anki.
7. **Nội dung gợi ý** (R-CHAM-6): âm đầu, số mora lấy từ `reading`; **bộ kanji** cần dữ liệu (KRADFILE / bảng bộ
   thủ) — đóng gói vào app? Phần hiển thị chờ thiết kế (`docs/phieu_thiet_ke/2026-12-07-goi-y-da-mo.md`).
8. **Log văn bản STT** (R-CHAM-10): lưu ở đâu, giữ bao lâu, có cách xem / xuất không (không có màn thống kê — SPEC §7).
9. **Thời gian hiện kết quả trước khi tự chuyển thẻ**: đang đặt 1,5 giây (`autoAdvanceDelay`), chờ chốt.
10. **Trượt vì mở hết gợi ý**: đang hiểu là sau gợi ý thứ 3, lần nói sai tiếp theo mới tính trượt — xác nhận.

## Nhiệm vụ (thứ tự đề xuất — làm đến đâu app dùng được đến đó)
- [ ] 1. Kho thẻ lưu thật (quyết định 1) — `cards/data/` (data) — test: lưu, đọc lại, đếm đến hạn, dữ liệu sống
      qua lần mở app.
- [ ] 2. Đọc thẻ Anki + đồng bộ ngầm khi mở app (quyết định 2, 3) — `anki/data/`, nối `intake` — test: R-VAO-3 với
      nguồn Anki giả; thẻ đã có không bị ghi đè tiến độ.
- [ ] 3. Speech-to-text + quyền micro (quyết định 4) — `core/speech/` — cần thử máy.
- [ ] 4. Bộ so từ đích theo hình thái (quyết định 5) — `core/speech/` — test: ví dụ R-CHAM-3, R-CHAM-4, R-NHAC-2
      (`諦めました`, `あきらめた` đạt; `やめました` không; `諦めるました` vẫn đạt).
- [ ] 5. Phát âm mẫu (quyết định 6) — `core/speech/` — cần thử máy.
- [ ] 6. Dữ liệu gợi ý 3 mức (quyết định 7) — logic + test R-CHAM-6; giao diện chờ thiết kế.
- [ ] 7. Log văn bản STT (quyết định 8) — test R-CHAM-10.
- [ ] 8. Sổ quy tắc: các mã còn `sửa` → `ok`; ghi `decisions/` cho từng gói đã chọn.

## Song song — việc của phiên thiết kế (`/ui-design`)
Phiếu `chờ thiết kế`: Đang nghe tầng 1, gợi ý đã mở, hết phiên, Trang chủ 0 từ, Cài đặt (`docs/phieu_thiet_ke/`).
Thiết kế về → `/ui-apply`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only test/ && dart tool/rule_trace.dart
