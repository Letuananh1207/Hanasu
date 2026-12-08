---
name: loi
description: Sổ lỗi Hanasu (docs/loi.md) — ghi lỗi, tái hiện bằng test đỏ, sửa, chờ thử máy. Dùng khi người dùng gõ /loi, và cả khi họ báo lỗi bằng lời thường như "bị lỗi", "không chạy", "sai", "kẹt", "văng app", "không thu âm" mà không gõ /loi.
argument-hint: "[<mô tả lỗi> | sua [L-…] | xong L-… | mo L-…]"
---

# /loi — báo lỗi → test đỏ → sửa → thử máy

Tham số: $ARGUMENTS

Sổ: `docs/loi.md` (mục `## Đang mở`, `## Đã xong`). Mức độ và trạng thái định nghĩa ở đầu sổ.

| Lệnh | Làm gì |
|---|---|
| `/loi` | Liệt kê lỗi chưa `xong`, xếp theo mức độ (chặn dùng → khó chịu → nhỏ) rồi theo mã. Không sửa gì. |
| `/loi <mô tả>` | Chỉ ghi, không sửa. |
| `/loi sua [L-…]` | Sửa lỗi đó; không có mã → lỗi đứng đầu danh sách mở. |
| `/loi xong L-…` | Thử máy đạt → `xong`, chuyển xuống **Đã xong**. |
| `/loi mo L-…` | Thử máy vẫn lỗi → về `mới`, chuyển lên **Đang mở**, ghi lần thử vào **Lịch sử**. |

Người dùng báo lỗi mà không gõ `/loi` → hỏi một câu "ghi rồi sửa luôn, hay chỉ ghi?", rồi làm tiếp.

## Ghi lỗi

1. **Kiểm trùng** trong sổ: đang mở → thêm vào **Lịch sử**; đã `xong` → mở lại (tái phát). Không tạo mã mới.
2. Cần đủ 4 thứ; thiếu thì hỏi **một lần** (tối đa 3 câu, không đoán):
   hiện tượng (giữ nguyên văn) · các bước · mong đợi / thực tế · bằng chứng (ảnh, log, máy; không có → "chưa có").
   Câu hỏi riêng của Hanasu khi liên quan:
   - Lỗi thu âm / chấm phát âm → máy gì (Android/iOS, đời máy), đã cấp quyền micro chưa, có tai nghe không.
   - Lỗi dính ngày (thẻ đến hạn, lên/lùi tầng, từ mới mỗi ngày) → giờ trên máy lúc xảy ra, thẻ nào (từ đích), tầng trước/sau.
   - Lỗi chấm (nói đúng mà trượt, hoặc ngược lại) → câu đã nói, từ đích, chữ app nghe được (nếu thấy).
   - Lỗi đồng bộ Anki → app Anki gì (AnkiDroid / AnkiMobile / AnkiWeb), interval của thẻ.
   - Lỗi hiển thị chữ Nhật (ô vuông, sai chữ) → ảnh chụp màn hình.
3. **Tự điền**, không hỏi: **Phần** (theo Bản đồ tính năng trong `.claude/skills/lead/SKILL.md`), **Quy tắc** `R-…`
   liên quan (tra `docs/testing/quy_tac.md`), **Mức độ** kèm lý do một dòng.
4. Ghi theo mẫu dưới, trạng thái `mới`, vào `## Đang mở`. Mã = số lớn nhất trong sổ + 1. Không đọc code sâu, không
   sửa. Báo mã, tóm tắt, mức độ.

## Sửa lỗi (trạng thái `đang sửa`; ghi kết quả từng bước vào mục **Sửa**)

1. **Nguyên nhân**: khoanh file bằng `dart .claude/skills/lead/scripts/impact.dart <từ khoá>`, đọc đúng đoạn cần,
   ghi bằng lời thường. Nguyên nhân ở file sinh tự động (`lib/l10n/gen/`) → sửa `app_vi.arb` rồi `flutter gen-l10n`.
   Nguyên nhân là thiết kế mới chưa áp vào code → chuyển `/ui-apply`. Cách sửa phải đổi giao diện chưa có thiết kế →
   soạn phiếu bằng `/ui-apply phieu`, trạng thái `chờ thiết kế (<phiếu>)`.
2. **Hành vi đúng** theo quy tắc `R-…`. Quy tắc thiếu / sai, hoặc phải chọn giữa nhiều cách → dừng, trình lựa chọn
   (đề xuất một), chờ người dùng. Đổi hành vi nghiệp vụ → sửa sổ quy tắc trước.
3. **Tái hiện bằng test đỏ**, tầng rẻ nhất mà đúng với lỗi:

   | Tầng | Khi nào | Có sẵn |
   |---|---|---|
   | Unit test thuần | lỗi tính toán trong logic/model | `flutter_test` |
   | Provider test | lỗi state / notifier, cần repository giả | `ProviderContainer.test(overrides: [...])`; bản giả ở `test/fakes/` (tạo khi cần) |
   | Widget test | lỗi hiển thị / thao tác trên một màn | `test/helpers/pump_app.dart` → `tester.pumpApp(màn, overrides: [...])` |
   | Không dựng được | micro thật, nhận dạng giọng nói thật, âm thanh, font trên máy | ghi lý do, báo rõ "chưa khoá được bằng test" |

   Tên test: `'R-HOC-5 (L-3): …'`; chưa có quy tắc thì `'(L-3): …'`. Test phải đỏ đúng như hiện tượng.
4. **Sửa code** theo skill `hanasu-dev`, nhỏ nhất đủ làm test xanh. Việc lớn (≥ 3 file ngoài phần lỗi, đổi giao diện,
   đổi dữ liệu đã lưu, đổi giao tiếp với server) → chuyển `/lead`, ghi tên kế hoạch vào mục lỗi.
5. **Kiểm**: `dart tool/check.dart --changed` · `flutter analyze` · `flutter test -r failures-only test/<phần>` ·
   `dart tool/rule_trace.dart` · **`python tool/device_check.py --build`** (máy cắm sẵn; đo trải nghiệm R-TN trên
   bản Hanasu Demo). Ngoài số đo của script, **tự thử đúng các bước của lỗi** trên máy (adb: chạm, giữ mic bằng
   `input motionevent DOWN/UP`, chụp màn hình) — không chuyển việc thử cho người dùng.
6. Trạng thái `xong` khi test xanh **và** Claude đã thử máy đạt (ghi số đo + cách thử vào **Thử máy**). Phần chỉ người
   dùng làm được (nói tiếng Nhật thật, máy khác) → `chờ thử máy`, ghi các bước ngắn nhất + thứ cần gửi nếu còn lỗi.
   Lỗi thuộc loại "chạy được nhưng chậm / nháy / treo" → thêm hoặc siết quy tắc R-TN, không chỉ sửa chỗ đó.
7. Báo: nguyên nhân, đã sửa gì, test nào khoá, các bước thử máy. Không commit khi chưa được bảo; được bảo thì commit
   `fix: … (L-…)` và ghi mã commit vào mục lỗi.

## Mẫu một mục lỗi

```markdown
### L-<số> · <tóm tắt một dòng>

- Trạng thái: mới · Mức độ: <mức> (<lý do>) · Phần: <phần> · Quy tắc: <R-… | chưa có>
- Báo: <ngày> — "<nguyên văn người dùng>"
- Các bước: 1. … 2. …
- Mong đợi / thực tế: … / …
- Bằng chứng: <ảnh / log / máy / chưa có>

**Sửa**
- Nguyên nhân: …
- Test: `test/…` — `'R-… (L-<số>): …'`
- Code: `lib/…`
- Thử máy: …
- Commit: …

**Lịch sử**
- <ngày>: …
```
