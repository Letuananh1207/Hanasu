# Quy định trải nghiệm (R-TN) và cách giữ

- Yêu cầu: "để không mắc trường hợp như vậy bạn phải có hành động gì đó để đảm bảo các chức năng không chỉ chạy được
  mà về mặt trải nghiệm cũng phải có quy định để trải nghiệm tốt"
- Loại: sửa hành vi + công cụ + quy trình · Cỡ: vừa · Trạng thái: xong
- Người dùng chọn (2026-12-08): mức "Chuẩn"; giữ bằng cả 4 cách: test tự động, đo trên máy bằng script, luật soát
  code, quy trình bắt buộc.

## Phạm vi
**Sẽ sửa**
- `docs/testing/quy_tac.md`: nhóm mới R-TN (7 quy tắc); R-CHAM-13 bỏ "khay hiện trước thẻ đầu" (kiểm không chặn thẻ).
- `tool/rule_trace.dart`: trạng thái `máy` = giữ bằng `tool/device_check.py` (mã phải có trong script).
- `tool/check.dart`: luật `E-BUILDWAIT` — `build()` của notifier màn hình chỉ được chờ kho dữ liệu.
- `tool/device_check.py` (mới): cài Hanasu Demo, tự bấm qua luồng chính, đọc số đo trong app, so ngưỡng.
- `lib/core/utils/perf_probe.dart` (mới) + `lib/app/demo/perf_log.dart` (mới): mốc đo, chỉ ghi ở bản demo.
- `lib/features/practice/logic/practice_notifier*.dart`: kiểm nhận giọng không chặn thẻ đầu; gắn mốc đo.
- `lib/features/home/…`: chưa đọc xong số từ thì không hiện "0 / không có từ" (R-TN-3); gắn mốc mở Luyện.
- Quy trình: `.claude/skills/hanasu-dev/SKILL.md`, `.claude/skills/loi/SKILL.md`, `.claude/skills/lead/SKILL.md`,
  `CLAUDE.md`.

**Cần kiểm tra** test R-CHAM-13, test Trang chủ, `test/features/practice/ui/leave_practice_test.dart`.

## Nhiệm vụ
- [x] 1. Sổ quy tắc R-TN + sửa R-CHAM-13 — `docs/testing/quy_tac.md`
- [x] 2. Test đỏ R-TN — `test/rules/r_trai_nghiem_test.dart`
- [x] 3. Code: Luyện không chặn bởi lần kiểm; Trang chủ không nháy "0" — xong khi test R-TN xanh
- [x] 4. Mốc đo (PerfProbe) + bản demo ghi log `HNPERF`
- [x] 5. `tool/device_check.py` + `rule_trace` trạng thái `máy`
- [x] 6. `check.dart` E-BUILDWAIT
- [x] 7. Quy trình: skill hanasu-dev, /loi, /lead, CLAUDE.md
- [x] 8. Chạy đo trên máy, ghi số đo

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart &&
python tool/device_check.py --build

## Số đo trên máy (2026-12-08, PKG110 Android 17, bản Hanasu Demo release, 5 vòng)

| Mã | Đo | lớn nhất | ngưỡng | kết quả |
|---|---|---|---|---|
| R-TN-1 | giữ mic → "Đang nghe…" | 19 ms | 100 ms | đạt |
| R-TN-2 | bấm Bắt đầu → đề + mic | 22 ms | 300 ms | đạt |
| R-TN-5 | giữ mic → micro mở xong | — | 300 ms | không đo được: máy chưa chọn dịch vụ nhận giọng (lỗi L-3) |
| R-TN-6 | thả mic → kết quả | 10 ms | 1000 ms | đạt |
| R-TN-7 | khung quá 16 ms | 0,2 % | 5 % | đạt |

Sửa kèm theo: Luyện không chờ lần kiểm nhận giọng (R-TN-4, R-CHAM-13 sửa câu chữ); Trang chủ không hiện "0" lúc đang
đọc số (R-TN-3); kết quả không chờ ghi log STT (R-TN-6).
