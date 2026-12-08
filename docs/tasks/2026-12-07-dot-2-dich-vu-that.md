# Đợt 2: dịch vụ thật — lưu thẻ, Anki, giọng nói

- Yêu cầu: "ghi việc cần làm tiếp theo vào chỗ lead" (tiếp sau `docs/tasks/2026-12-07-logic-loi.md`)
- Loại: thêm · Cỡ: lớn · Trạng thái: xong (còn thử máy; quyết định 9 mở)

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

## Đã chốt (2026-12-07)
- 1 → **SQLite qua drift** (`decisions/0002-luu-the-drift.md`). Sao lưu: chưa quyết.
- 2 → **Android trước, AnkiDroid API**; iOS để đợt sau.
- 3 → **trường riêng trong Anki** do người dùng thêm vào note type (đã cân nhắc bổ sung trong app — người dùng
  quyết giữ nhập từ Anki).
- 2a → **Người dùng tự chọn** deck / note type trong app.
- 2b → **Ghép trường linh hoạt** (đề xuất, chờ xác nhận): mỗi note type một cách ghép; mỗi ô của app (`target`,
  `reading`, `meaningVi`, `situationsVi`) chọn trường Anki tương ứng, app đoán sẵn theo tên trường; tình huống lấy từ
  một trường (mỗi dòng một tình huống) hoặc nhiều trường cộng lại; bỏ thẻ HTML. Cần màn chọn deck / ghép trường →
  chờ thiết kế.
- 4 → **dịch vụ nhận giọng của hệ điều hành** (gói `speech_to_text`, ja-JP).
- 5 → **phân tích hình thái native** (Kuromoji trên Android) — 2026-12-08.
- 6 → **giọng đọc của máy** (`flutter_tts`, ja-JP) — 2026-12-08.
- 7 → bộ thủ KANJIDIC2 đóng gói (2026-12-08). 10 → xác nhận qua thiết kế 2026-12-08.3.
- 8 → **bảng log trong DB, giữ 500 dòng**, không màn xem — 2026-12-08.
- Nhiệm vụ 3, 4, 5, 7: kế hoạch con `docs/tasks/2026-12-08-giong-noi-that.md`.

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
- [x] 1. Kho thẻ lưu thật (quyết định 1) — `cards/data/drift_card_repository.dart`, `core/db/app_database.dart`,
      nối ở `app/bootstrap.dart` — test: `test/features/cards/data/drift_card_repository_test.dart` (lưu, đọc lại,
      ghi đè, đếm đến hạn, phát lại khi đổi, sống qua lần mở lại). Cần thử máy: mở app lần đầu tạo được DB.
- [x] 2. Đọc thẻ Anki + đồng bộ ngầm (quyết định 2, 3 — đã chốt; sổ quy tắc: R-VAO-5, R-VAO-6, R-TANG-8 mới)
  - [x] 2.1 R-TANG-8: thẻ < 3 tình huống dừng ở tầng 2 — `practice/logic/grading.dart` — test `test/rules/`.
  - [x] 2.2 Chuyển cơ sở dữ liệu sang `lib/core/db/app_database.dart` (thẻ + cấu hình Anki); chưa phát hành nên
        vẫn `schemaVersion` 1.
  - [x] 2.3 Model Anki (deck, note type, note thô, cách ghép, cấu hình) + ghép trường / bỏ HTML / tách tình huống /
        đoán cách ghép theo tên trường — `anki/data/models/`, `anki/logic/field_mapper.dart` — test R-VAO-5.
  - [x] 2.4 `AnkiSource` (lớp trừu tượng + provider, bản giả trong test) + kho cấu hình `AnkiConfigRepository`
        (bộ nhớ + drift) — `anki/data/`.
  - [x] 2.5 Đồng bộ: lấy thẻ mature (`prop:ivl>=21`) trong deck đã chọn → ghép → `intake` thẻ mới + cập nhật nội
        dung thẻ cũ giữ tiến độ — `anki/logic/anki_sync.dart` — test R-VAO-1, 3, 6.
  - [x] 2.6 Bản Android: kênh `hanasu/anki` (Kotlin, ContentProvider của AnkiDroid), quyền
        `com.ichi2.anki.permission.READ_WRITE_DATABASE`, `<queries>` gói `com.ichi2.anki` — `flutter build apk --debug`
        qua; **cần thử máy** (AnkiDroid thật, câu tìm `prop:ivl>=21` trên URI `notes`).
  - [x] 2.7 Chạy đồng bộ ngầm khi mở app — `app/bootstrap.dart` (`createAppContainer`, `syncAnkiInBackground`).
        Chỉ chạy lúc khởi động; mở lại từ nền chưa đồng bộ (chưa quyết).
  - [x] 2.8 Phiếu thiết kế `docs/phieu_thiet_ke/2026-12-07-ket-noi-anki.md` (chọn deck, ghép trường, quyền).
  - [x] 2.9 Giao diện Kết nối Anki — đã áp thiết kế 2026-12-08.1 (`docs/tasks/2026-12-08-ap-ket-noi-anki.md`); trước đây chờ thiết kế (`2026-12-07-ket-noi-anki.md`). Xem trước thẻ mẫu (nếu thiết kế có)
        cần thêm hàm đọc vài note mẫu ở `AnkiSource`.
- [x] 3. Speech-to-text + quyền micro (quyết định 4) — `core/speech/` — cần thử máy.
- [x] 4. Bộ so từ đích theo hình thái (quyết định 5) — `core/speech/` — test: ví dụ R-CHAM-3, R-CHAM-4, R-NHAC-2
      (`諦めました`, `あきらめた` đạt; `やめました` không; `諦めるました` vẫn đạt).
- [x] 5. Phát âm mẫu (quyết định 6) — `core/speech/` — cần thử máy.
- [x] 6. Dữ liệu gợi ý 3 mức (quyết định 7) — KANJIDIC2 đóng gói; logic + giao diện đã áp (`docs/tasks/2026-12-08-ap-luyen.md`).
- [x] 7. Log văn bản STT (quyết định 8) — test R-CHAM-10.
- [x] 8. Sổ quy tắc: các mã còn `sửa` → `ok`; ghi `decisions/` cho từng gói đã chọn (`0002`, `0003`).

## Song song — việc của phiên thiết kế (`/ui-design`)
Phiếu `chờ thiết kế`: Đang nghe tầng 1, gợi ý đã mở, hết phiên, Trang chủ 0 từ, Cài đặt, Kết nối Anki (`docs/phieu_thiet_ke/`).
Thiết kế về → `/ui-apply`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only test/ && dart tool/rule_trace.dart
