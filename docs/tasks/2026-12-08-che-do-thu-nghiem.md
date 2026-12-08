# Chế độ thử nghiệm — app riêng "Hanasu Demo" có dữ liệu giả đầy đủ

- Yêu cầu: "tôi đề nghị phải tạo 1 chế độ thử nghiệm, có dữ liệu giả đầy đủ để trải nghiệm"
- Đã chốt: app riêng cài song song (`com.hanasu.app.demo`, tên "Hanasu Demo"); micro, nhận giọng, âm mẫu **thật** —
  chỉ thay dữ liệu (thẻ, Anki).
- Loại: thêm (công cụ trải nghiệm, không phải tính năng cho người học) · Cỡ: vừa · Trạng thái: xong

## Cách dùng (khi xong)

```
flutter run --dart-define=HANASU_DEMO=true            # chạy thử
flutter build apk --release --dart-define=HANASU_DEMO=true
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Không có cờ → app thật như cũ (`com.hanasu.app`). Muốn làm lại từ đầu: xoá dữ liệu "Hanasu Demo" trong cài đặt máy.

## Phạm vi
**Sẽ sửa**
- `lib/app/demo/demo_anki_source.dart` (mới) — `DemoAnkiSource implements AnkiSource`: luôn `ready`, 2 deck giả
  (một deck có thẻ, một deck rỗng — để thử `AnkiDecksEmpty`; tên deck nằm trong file dữ liệu), 1 note type với trường `Expression`, `Reading`,
  `Meaning`, `Situations`; note đọc từ asset.
- `lib/app/demo/demo_seed.dart` (mới) — lần mở đầu của app demo: lưu sẵn cấu hình Anki đã kết nối + ghép trường, và
  gieo thẻ ở **đủ tầng** đến hạn hôm nay (tầng 1, tầng 2, tầng 3, thẻ thiếu tình huống) để vào Luyện là gặp cả màn
  thường lẫn màn có vòng thời gian. Phần còn lại vào dần qua đồng bộ thật (5 từ mới/ngày, R-VAO-2).
- `assets/demo/demo_notes.json` (mới) — khoảng 30 từ/cụm N4–N3: từ đích, cách đọc, nghĩa tiếng Việt, 3 tình huống
  tiếng Việt (vài từ chỉ 1–2 tình huống để thử R-TANG-8). Là dữ liệu thử, không phải nội dung học chính thức.
- `lib/app/bootstrap.dart` — `isDemo = bool.fromEnvironment('HANASU_DEMO')`: thay `AndroidAnkiSource` bằng
  `DemoAnkiSource`, chạy gieo dữ liệu trước đồng bộ; CSDL drift riêng của app demo (khác id ứng dụng nên tự tách).
- `android/app/build.gradle.kts` — đọc `dart-defines` Flutter truyền sang: có `HANASU_DEMO=true` →
  `applicationIdSuffix ".demo"`, tên app "Hanasu Demo"; `AndroidManifest.xml` dùng `@string/app_name`
  (tiện sửa luôn tên app thật "hanasu" → "Hanasu").
- `docs/` — mục "Chế độ thử nghiệm" ngắn trong `CLAUDE.md` (lệnh), dòng bản đồ `/lead`.

**Cần kiểm tra** đồng bộ Anki (`anki_sync.dart`) chạy đúng với nguồn giả; test hiện có không đổi.
**Không đụng** logic chấm / phiên / lịch ôn; giao diện (không thêm nhãn "Demo" trong app — chưa có thiết kế; phân biệt
bằng tên app trên màn hình chính).

## Cần quyết định
- Không còn điểm mở (đã chốt 2 câu). Ghi chú: muốn có công tắc trong app hoặc nhãn "Demo" trên màn → phiếu thiết kế sau.

## Nhiệm vụ
- [x] 1. Dữ liệu giả `assets/demo/demo_notes.json` + đọc vào model — test: đọc đủ, mỗi note có từ đích/cách đọc/nghĩa.
- [x] 2. `DemoAnkiSource` — test: deck, note type, `matureNotes` lọc theo deck, đồng bộ thật (`AnkiSync`) với nguồn giả
      đưa 5 thẻ mới vào ngày đầu (R-VAO-2).
- [x] 3. `demo_seed.dart` — test: lần đầu gieo cấu hình + thẻ đủ tầng; lần sau không gieo lại, không đè tiến độ.
- [x] 4. Nối vào `bootstrap.dart` theo cờ `HANASU_DEMO`.
- [x] 5. Gradle: id `.demo` + tên "Hanasu Demo" theo cờ; build cả hai bản, cài bản demo lên máy song song bản thật.
- [x] 6. Tài liệu: `CLAUDE.md` (lệnh), bản đồ `/lead`.

## Kiểm tra cuối
dart tool/check.dart --changed && flutter analyze && flutter test -r failures-only && dart tool/rule_trace.dart &&
flutter build apk --release && flutter build apk --release --dart-define=HANASU_DEMO=true
