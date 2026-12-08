# Áp thiết kế 2026-12-08.4–.5 — Luyện: lỗi micro, nhận giọng, giọng đọc

- Yêu cầu: "/ui-apply" (mục 2026-12-08.4, 2026-12-08.5)
- Loại: giao diện + luồng/luật + chuỗi · Cỡ: lớn · Trạng thái: xong (còn thử máy)

## Mục thiết kế

| Mã | Loại | Nội dung |
|---|---|---|
| 2026-12-08.4 | giao diện · chuỗi · luồng | khay `MicDenied`, `MicBlocked`, `SttMissing`, `VoiceMissing`; báo nhẹ `PracticeNotHeard` / `TimedNotHeard`; `FailNoVoice` (loa tắt + hàng "Cách thêm"); 27 chuỗi; 3 icon mới |
| 2026-12-08.5 | luồng/luật | tầng 2–3: khay lỗi cố định đang mở → **tạm dừng** đồng hồ, đóng khay chạy tiếp (người dùng chốt) — **đổi R-CHAM-11** |

## Phạm vi
**Sẽ sửa**
- `docs/testing/quy_tac.md` — R-CHAM-11 (tạm dừng khi khay lỗi cố định; báo nhẹ 3 giây), quy tắc mới cho "Cách thêm"
  chỉ ở lần trượt đầu trong phiên.
- `lib/core/speech/` — phân loại lỗi: `SpeechUnavailable` → `MicDenied` · `MicBlocked` · `SttMissing`; kiểm trước
  (`checkReady`) khi vào Luyện; `ModelVoice.available()` (có giọng ja-JP không).
- `lib/core/system/` hoặc kênh Android mới — mở cài đặt nhận giọng nói (`ACTION_VOICE_INPUT_SETTINGS`), cài đặt
  chuyển văn bản thành giọng nói (`com.android.settings.TTS_SETTINGS`), cài đặt ứng dụng; xin lại quyền micro.
- `pubspec.yaml` — `permission_handler` (phân biệt "từ chối" và "từ chối hẳn").
- `lib/features/practice/logic/` — trạng thái lỗi trong `PracticeViewState` (khay đang mở, báo nhẹ, không có giọng đọc,
  đã hiện "Cách thêm" chưa), tạm dừng / chạy tiếp đồng hồ, báo nhẹ tự tắt sau 3 giây.
- `lib/features/practice/ui/` — 4 khay (dùng `showAppSheet` có sẵn), báo nhẹ trên mic, danh sách bước.
- `lib/core/widgets/` — `fail_result_card.dart` (nút loa tắt + hàng "Cách thêm"), `app_icon.dart` (mic gạch, sóng âm,
  loa gạch), widget danh sách bước, báo nhẹ.
- `lib/l10n/app_vi.arb` — 27 chuỗi.
- Android: kênh mở cài đặt (Kotlin), manifest nếu cần.

**Cần kiểm tra** `test/rules/r_luong_phien_test.dart` (R-CHAM-11 đổi), `test/features/practice/ui/*`,
`lib/features/anki/ui/` (dùng chung khay, `MessageBlock`).

**Không đụng** Trang chủ: thiết kế nói "kiểm khi bấm Bắt đầu" nhưng khay hiện **trên màn Luyện** trước thẻ đầu → kiểm
lúc mở màn Luyện, Trang chủ không đổi.

## Giả định / cần quyết định
- Phân biệt lỗi trên Android:
  - quyền: `permission_handler` (`denied` → `MicDenied`, `permanentlyDenied` → `MicBlocked`);
  - thiếu nhận giọng tiếng Nhật: `speech_to_text` khởi tạo thất bại, danh sách ngôn ngữ không có `ja`, hoặc lỗi
    `error_language_not_supported` / `error_language_unavailable` khi nghe → `SttMissing`;
  - thiếu giọng đọc: `flutter_tts.isLanguageInstalled('ja-JP')` = false hoặc phát lỗi → `FailNoVoice`.
  Các tín hiệu này khác nhau theo hãng máy — **cần thử máy**.
- Lỗi mạng / máy bận khi nghe → coi như "không nghe được gì" (báo nhẹ), không phải khay.
- Quay lại app sau khi cấp quyền trong cài đặt → khay `MicBlocked` tự đóng (kiểm lại khi app trở lại foreground).

## Nhiệm vụ
- [x] 1. Sổ quy tắc: sửa R-CHAM-11, thêm quy tắc hàng "Cách thêm" — test đỏ trong `test/rules/`.
- [x] 2. Lớp lỗi + kiểm trước ở `core/speech` (quyền, gói tiếng Nhật, giọng đọc) + kênh mở cài đặt — test với nền giả.
- [x] 3. Notifier: khay lỗi / báo nhẹ / không có giọng đọc / tạm dừng đồng hồ — test `test/rules/`.
- [x] 4. Chuỗi + icon + widget (danh sách bước, báo nhẹ, nút loa tắt, hàng "Cách thêm").
- [x] 5. Màn Luyện: 4 khay, báo nhẹ, `FailNoVoice` — test widget từng artboard.
- [x] 6. `appliedVersion` 2026-12-08.5, phiếu `2026-12-08-loi-micro.md` → đã áp, bản đồ `lead`.

## Ghi chú khi làm
- R-CHAM-11 (tạm dừng đồng hồ khi khay lỗi mở) đã có sẵn từ trước trong sổ + code; lần này thêm báo nhẹ 3 giây vào
  R-CHAM-11, thêm **R-CHAM-12** (không có giọng đọc, hàng "Cách thêm" chỉ lần trượt đầu phiên) và **R-CHAM-13** (khay
  lỗi cố định: "Để sau" chỉ đóng khay, kiểm khi vào Luyện, tự đóng khi lỗi hết).
- Notifier tách 2 `part`: `practice_notifier_faults.dart` (lỗi giọng nói), `practice_notifier_view.dart` (dựng trạng
  thái màn) — giữ dưới 400 dòng.
- Khay thấp (`showAppSheet` low) nay cao theo nội dung tới `sheetTop`, thân cuộn được (khay MicBlocked ~540 cao hơn
  9/16 màn hình). Khay Cài đặt cũng đi qua đây — xem trên máy.
- Lệch thiết kế: danh sách bước không in đậm tên mục cài đặt ("Quyền", "Micro"…) — chuỗi trong `vi.arb` không đánh dấu
  phần nào in đậm. Cần phiên thiết kế thêm đánh dấu nếu muốn giữ.
- Quyết định gói: `.claude/skills/hanasu-dev/decisions/0004-quyen-micro.md`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart && flutter build apk --debug
