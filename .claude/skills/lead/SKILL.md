---
name: lead
description: Trưởng nhóm cho yêu cầu tính năng của Hanasu — khoanh phạm vi trước khi đọc code, chia nhiệm vụ theo lớp, ghi kế hoạch vào docs/tasks/, duyệt rồi làm. Dùng khi người dùng gõ /lead hoặc nêu một yêu cầu thêm/sửa/xoá tính năng.
argument-hint: "<yêu cầu bằng lời>"
---

# /lead — từ yêu cầu bằng lời đến nhiệm vụ

Yêu cầu: $ARGUMENTS

Không có tham số hoặc là `tiếp` → mở kế hoạch mới nhất chưa `xong` trong `docs/tasks/` và làm tiếp từ nhiệm vụ `- [ ]`
đầu tiên.

## 1. Hiểu yêu cầu — chưa đọc code

- Phân loại: thêm · sửa hành vi · xoá · chỉ giao diện · sửa lỗi · dữ liệu.
- Dịch tên người dùng nói sang tên trong code bằng **Bản đồ tính năng** cuối file.
- Hai cách hiểu cho ra hai kế hoạch khác nhau → hỏi tối đa 2 câu.
- Báo một lỗi cụ thể → chuyển sang `/loi`. `/lead` chỉ nhận lỗi khi `/loi` chuyển sang vì việc sửa lớn.
- Yêu cầu đồng bộ thiết kế ("thiết kế vừa cập nhật", "áp màn X theo thiết kế") → chuyển `/ui-apply`.
- File sinh tự động (`lib/l10n/gen/`) và thứ thuộc `design/` (canvas, token, ảnh, đặc tả): không sửa tay — ghi vào
  kế hoạch là việc của phiên thiết kế (`/ui-design`) hoặc chạy `flutter gen-l10n`.

## 2. Khoanh phạm vi — rẻ đến đắt, đủ thì dừng

1. `dart .claude/skills/lead/scripts/impact.dart <từ khoá>... [--depth N]`
2. Grep có mục tiêu.
3. Read chỉ file sẽ sửa, chỉ đoạn cần.

Không dùng subagent để dò, trừ khi yêu cầu chạm ≥ 3 tính năng. Kết quả 3 nhóm:
**Sẽ sửa** (mỗi file một dòng lý do) · **Cần kiểm tra** (file dùng phần sẽ sửa) · **Không đụng** (chỉ khi người dùng
có thể nghĩ là có đụng).

## 3. Chia nhiệm vụ — từ dưới lên

model → data → logic → UI → route → l10n → test. Mỗi nhiệm vụ: mục tiêu một câu · file · lớp (để biết đọc reference
nào của `hanasu-dev`) · chuỗi mới · test · "xong khi".

Cờ cảnh báo:
- Đổi dữ liệu đã lưu trên máy người dùng (tiến độ học, bản ghi âm…).
- **Giao diện chưa có thiết kế** → không dựng tạm. Soạn phiếu bằng `/ui-apply phieu <…>`, nhiệm vụ UI để trạng thái
  `chờ thiết kế (<phiếu>)`; kế hoạch có trạng thái `chờ thiết kế` nếu mọi việc còn lại phụ thuộc giao diện. Phần
  không dính giao diện thì hỏi người dùng làm trước hay đợi.
- Đổi hành vi nghiệp vụ → sửa sổ quy tắc `docs/testing/quy_tac.md` trước, rồi test đỏ, rồi code.
- Xoá tính năng → liệt kê chuỗi (`app_vi.arb`), asset, route (`lib/app/router.dart`), test sẽ thành rác.

## 4. Ghi kế hoạch — `docs/tasks/<YYYY-MM-DD>-<ten-khong-dau>.md`

```markdown
# <tên>

- Yêu cầu: "<nguyên văn>"
- Loại: … · Cỡ: nhỏ | vừa | lớn · Trạng thái: chờ duyệt | đang làm | chờ thiết kế | xong

## Phạm vi
**Sẽ sửa** … **Cần kiểm tra** … **Không đụng** …

## Giả định / cần quyết định
- …

## Nhiệm vụ
- [ ] 1. <mục tiêu> — `lib/…` (lớp: logic) — test: `test/…` — xong khi: …

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only test/<phần> && dart tool/rule_trace.dart
python tool/device_check.py --build    # chạm giao diện / luồng: đo trải nghiệm R-TN trên máy, ghi số đo vào đây
```

## 5. Duyệt rồi làm

- **Cỡ nhỏ** (≤ 2 file, không đổi dữ liệu lưu, không xoá, không điểm cần quyết định): báo một dòng rồi làm luôn.
- **Vừa/lớn**: trình tóm tắt (phạm vi + nhiệm vụ + điểm cần quyết định), dừng chờ duyệt.
- Khi làm: đọc skill `hanasu-dev` trước; đánh `[x]` ngay khi xong từng nhiệm vụ. Gặp việc ngoài phạm vi → dừng, báo,
  không tự mở rộng.
- Mỗi kế hoạch chạm màn hình / thao tác: một mục "Trải nghiệm" — quy tắc R-TN nào liên quan, chờ dịch vụ nào, đo
  bằng mốc nào (thêm mốc + ngưỡng nếu thao tác mới). Hành vi mới mà sổ R-TN chưa nói → hỏi người dùng ngưỡng.
- Cuối: chạy Kiểm tra cuối (gồm đo trên máy), đổi trạng thái `xong`, báo đã sửa gì, số đo, và còn chờ gì. Không
  commit khi chưa được yêu cầu.

## Bản đồ tính năng

| Người dùng nói | Từ khoá cho script | Thư mục |
|---|---|---|
| trang chủ, màn chính, số từ hôm nay, nút Bắt đầu | `home` | `lib/features/home/` (artboard `Main`) |
| luyện, màn luyện, đề bài, nút mic, gợi ý, kết quả, vòng thời gian, hết phiên, bộ kanji | `practice` | `lib/features/practice/` (artboard `Practice`, `Timed`, `Sentence`, `Fail*`, `Hint*`, `Session*`, `Mic*`, `SttMissing`, `VoiceMissing`, `*NotHeard`; khay lỗi `ui/widgets/speech_fault_host.dart`; phiên, chấm, nhắc lại, gợi ý ở `logic/`; bảng bộ kanji ở `data/` + `assets/data/`) |
| thẻ, từ, tầng, tốt nghiệp, lịch ôn, đến hạn | `cards` | `lib/features/cards/data/` (model `Card`, `CardRepository`); chuyển tầng / lịch ôn ở `practice/logic/grading.dart` |
| Anki, đồng bộ, deck, ghép trường, từ mới mỗi ngày, interval 21 ngày | `anki` | `lib/features/anki/` (SPEC §3; R-VAO) — đồng bộ `logic/anki_sync.dart`, ghép trường `logic/field_mapper.dart`, AnkiDroid `data/android_anki_source.dart` + Kotlin `AnkiDroidChannel.kt`; khay Kết nối Anki `ui/anki_sheet.dart`, luồng `logic/anki_setup_notifier.dart`; từ chờ vào app / thiếu tình huống / chọn cách đọc `logic/word_queue.dart`, `data/waiting_repository.dart`; cách đọc tự lấy `core/speech/reading_lookup.dart` |
| lưu trữ, cơ sở dữ liệu, drift | `db` | `lib/core/db/app_database.dart` (bảng), repository ở `features/*/data/` |
| nhận giọng nói, speech-to-text, chấm, so từ đích, phát âm mẫu, log STT, Kuromoji, quyền micro, lỗi micro, giọng đọc | `speech` | `lib/core/speech/` (SPEC §4; R-CHAM; `decisions/0003-giong-noi.md`) — nhận giọng `stt_speech_recognizer.dart`, so khớp `morph_target_matcher.dart` + Kuromoji `android/.../MorphChannel.kt`, âm mẫu `tts_model_voice.dart`, log `stt_log_repository.dart`, quyền micro + mở cài đặt `device_speech_system.dart` + `SystemSettingsChannel.kt` (`decisions/0004-quyen-micro.md`) |
| cài đặt, nút ba chấm, khay Cài đặt | `settings` | `lib/features/anki/ui/settings_sheet.dart` — khay trên Trang chủ: dòng "Kết nối Anki" (2026-12-08.1), dòng "Từ chờ vào app" → khay `ui/words_sheet.dart`, `logic/words_notifier.dart`, `logic/word_queue.dart` (2026-12-08.8) + phút luyện mỗi ngày `ui/daily_minutes_section.dart`, `logic/daily_minutes_notifier.dart` (2026-12-08.7); ngân sách §6a `logic/daily_budget.dart`, `daily_plan.dart`, dữ liệu `lib/features/budget/data/` |
| điều hướng, route, chuyển màn | `router` | `lib/app/router.dart` |
| màu, chữ, theme, khoảng cách, kích thước | `theme` | `lib/core/theme/` |
| icon, bộ icon, chuyển động, hiệu ứng, giảm chuyển động, rung máy, vòng tải | `motion` | `lib/core/widgets/app_icon.dart` (`AppIcons`), `lib/core/theme/app_motion.dart` (`AppMotion`), `lib/core/widgets/motion.dart`, rung `lib/core/utils/haptics.dart` (design 2026-12-08.6; `decisions/0005-icon-chuyen-dong.md`) |
| icon ứng dụng, màn khởi động, splash | `branding` | ảnh gốc `tool/make_branding.py` → `assets/branding/`, sinh file nền tảng bằng `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` |
| chế độ thử nghiệm, demo, dữ liệu giả, Hanasu Demo | `demo` | `lib/app/demo/` (nguồn Anki giả `demo_anki_source.dart`, gieo thẻ `demo_seed.dart`), dữ liệu giả của người dùng `assets/demo/hanasu_mock.json` (đọc cho tool Python: `tool/demo_notes.py`), cờ `HANASU_DEMO` trong `lib/app/bootstrap.dart` + `android/app/build.gradle.kts` |
| chuỗi, văn bản, dịch | `l10n` | `lib/l10n/app_vi.arb` (khoá theo `design/l10n/vi.arb`) |

Đặc tả: `docs/SPEC.md`. SPEC §7 liệt kê thứ cố ý **không** có — yêu cầu chạm vào đó thì hỏi lại trước khi lập kế
hoạch. Thư mục "chưa có" tạo khi làm tính năng đó lần đầu; thêm tính năng mới → thêm một dòng ở đây cùng lúc.
