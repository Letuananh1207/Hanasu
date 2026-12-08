# Hanasu

App luyện nói từ vựng tiếng Nhật cho người Việt. Đứng **sau** Anki, chỉ làm một việc: đưa từ đã thuộc (nhận diện
được) sang trạng thái **nói ra được**. Chỉ 2 màn: Trang chủ và Luyện. Giao diện tiếng Việt, nội dung học tiếng Nhật.
Trả lời người dùng bằng tiếng Việt. Flutter (Android, iOS) · gói Dart `hanasu` · bundle id `com.hanasu.app`.

## Nguồn sự thật — tài liệu của người dùng, không tự bịa thêm

| File | Dùng cho |
|---|---|
| `docs/SPEC.md` | đặc tả sản phẩm: thẻ, đầu vào, chấm điểm, chuyển tầng, lịch ôn, những thứ cố ý **không** có |
| `docs/testing/quy_tac.md` | quy tắc nghiệp vụ rút từ SPEC (mã `R-…`) + các điểm còn mở |
| `design/DESIGN.md`, `design/` (canvas gốc https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB) | giao diện: token, 4 artboard, chuỗi, điều hướng |

`design/` chỉ phiên thiết kế ghi — phiên code **không sửa tay**, sẽ bị ghi đè. Thứ gì SPEC/thiết kế không nói thì
hỏi người dùng, không tự đặt (SPEC §7: không nút bỏ qua, điểm, chuỗi ngày, xếp hạng, thống kê, chấm ngữ pháp/phát âm).

## File sinh tự động — không sửa tay

| File | Tạo lại |
|---|---|
| `lib/l10n/gen/*` | `flutter gen-l10n` (sửa `lib/l10n/app_vi.arb`) |
| `lib/**/*.g.dart` | `dart run build_runner build` (bảng drift, sửa file `.dart` cùng tên) |

## Lệnh thường dùng

```
flutter run
flutter analyze
flutter test -r failures-only test/<phần>
flutter gen-l10n
dart tool/check.dart --changed        # quy tắc bộ chuẩn trên file vừa đổi
dart tool/rule_trace.dart             # quy tắc nghiệp vụ ↔ test
dart tool/guard.dart pre-commit       # chốt chặn (hook Stop và pre-commit cũng gọi)
python tool/device_check.py --build   # đo trải nghiệm R-TN trên máy thật (bản demo); --reset xoá dữ liệu demo
python tool/device_speak.py --build   # thử chấm điểm im lặng: --kind tu|doc|sai|im_lang, --say <câu>
```

**App thử nghiệm "Hanasu Demo"** (dữ liệu giả, cài song song app thật, id `com.hanasu.app.demo`): thêm
`--dart-define=HANASU_DEMO=true` vào `flutter run` / `flutter build apk`. Dữ liệu giả của người dùng `assets/demo/hanasu_mock.json`, mã
`lib/app/demo/`. Làm lại từ đầu: xoá dữ liệu app "Hanasu Demo" trong cài đặt máy.
Thêm `--dart-define=HANASU_FAKE_STT=true` → **giọng nói giả, im lặng** (không micro, không loa): câu "nói" do
`python tool/device_speak.py` đẩy vào qua adb — Claude tự thử chấm điểm mà không cần người nói, không gây ồn
(người dùng ở nơi cần yên lặng). Âm thanh thật để sau: `tool/gen_test_audio.py` + `device_speak.py --loa` (có tiếng).

## Quy tắc khi viết code

Đọc skill **`hanasu-dev`** (`.claude/skills/hanasu-dev/SKILL.md`) trước khi viết/sửa/review code trong `lib/`, `test/`.

- Kiến trúc feature-first: `lib/features/<f>/{data,logic,ui}/`, dùng chung ở `lib/core/`, router ở `lib/app/`.
- State và DI bằng Riverpod; điều hướng bằng go_router (`AppRoutes` trong `lib/app/router.dart`).
- Màu qua `AppColors`, chữ qua `AppTextStyles`, khoảng cách/kích thước qua `AppSpacing`/`AppRadius`/`AppSizes`
  (tên khớp `design/tokens/design_tokens.json`) — không `Color(0x…)`, không `fontSize:` bằng số.
- Chuỗi hiển thị qua l10n (`lib/l10n/app_vi.arb`); chuỗi mới chưa có trong thiết kế → khoá tiền tố `dev`.
- Nội dung học tiếng Nhật là dữ liệu, đọc qua repository — không viết thẳng trong widget hay `.arb`.
- Logic mới kèm unit test; repository có lớp trừu tượng + provider để test ghi đè.

## Quy tắc nghiệp vụ

Sổ `docs/testing/quy_tac.md`. Đổi hành vi nghiệp vụ: sửa sổ trước → test (`test/rules/`, tên bắt đầu `R-…`) → code.

**Trải nghiệm là quy tắc** (nhóm R-TN: phản hồi ≤ 100 ms, màn ≤ 300 ms, không màn trắng / nháy sai, dịch vụ ngoài
không chặn màn, mic ≤ 300 ms, kết quả ≤ 1 s, khung chậm ≤ 5 %). Chạm giao diện / luồng → xong khi
`python tool/device_check.py --build` đạt hết trên máy thật, Claude tự chạy (không chuyển cho người dùng).

## Hai phiên, hai vai

- **Phiên code** (VS Code): sửa `lib/`, `test/`, `docs/`. Không sửa `design/`, canvas.
- **Phiên thiết kế** `/ui-design` (claude.ai/code hoặc tab Code của app máy tính): sửa canvas và `design/`. Không sửa code.

## Thiết kế trước, code sau

Giao diện chưa có thiết kế → không dựng tạm; soạn phiếu `/ui-apply phieu <yêu cầu>`. Phiếu đang mở và tiến độ áp:
`docs/phieu_thiet_ke/`, `docs/thiet_ke_da_ap.md`.

## Khi thiết kế được cập nhật

`/ui-apply` (tiến độ ở `docs/thiet_ke_da_ap.md`).

## Yêu cầu tính năng

`/lead <yêu cầu>` — kế hoạch ở `docs/tasks/`.

## Báo lỗi

`/loi <mô tả>` ghi vào `docs/loi.md`; `/loi sua [L-…]` để sửa. Người dùng báo lỗi trong chat mà không gõ `/loi` thì vẫn
ghi vào sổ.

## Trợ giúp

`/guide` — các lệnh có sẵn và nên dùng lệnh nào.
