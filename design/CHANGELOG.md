# Nhật ký thiết kế

Mỗi mục một mã `<YYYY-MM-DD>.<n>`, mới nhất ở trên. Mỗi mục ghi: màn/widget, loại (token · chuỗi · giao diện ·
luồng/luật · dữ liệu), phiếu đáp (nếu có), file đổi.

## 2026-12-08.2 · Trang chủ — 0 từ, đang đồng bộ, chưa kết nối, không đọc được Anki

- Loại: giao diện · chuỗi · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-07-trang-chu-trong.md`
- Luật: R-PHIEN-4, R-VAO-1, R-VAO-3, SPEC §7
- Màn: Trang chủ — `HomeEmpty` (0 từ, mic tắt giữ chỗ), `HomeSyncing` (đồng bộ lần đầu), `HomeNotConnected` (nút
  "Kết nối Anki" mở luồng 2026-12-08.1), `HomeSyncFailed` (lỗi đọc nhưng đã có từ: dải báo dưới đáy, vẫn luyện được),
  `HomeReadError` (lỗi đọc, chưa có từ: "Thử lại").
- Quyết định: mic tắt thay vì ẩn khi 0 từ; đồng bộ các lần sau không hiện gì; nút chính ở Trang chủ rộng vừa chữ.
- Widget: dải báo lỗi đồng bộ (mới); nút mic tắt, nút chính, khối thông báo, vòng xoay dùng lại.
- Token mới: không.
- Chuỗi mới: `homeEmptyNote`, `homeSyncing`, `homeConnectTitle`, `homeConnectBody`, `homeSyncFailed`, `homeReadErrorBody`.
- File: `source/canvas.json`, `source/Home*.dc.html` (5 file mới), `docs/screen_specs.md`, `docs/components.md`,
  `docs/navigation.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.1 · Cài đặt (khay) · Kết nối Anki — chọn deck, ghép trường

- Loại: giao diện · chuỗi · token · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-07-ket-noi-anki.md` · `docs/phieu_thiet_ke/2026-12-07-cai-dat.md` (nội dung
  Cài đặt chốt: chỉ một mục "Kết nối Anki")
- Luật: R-VAO-1, R-VAO-3, R-VAO-5, R-VAO-6, R-TANG-8, SPEC §1, §7
- Màn: Trang chủ — khay đáy, không thêm màn thứ ba:
  - `Settings`: khay Cài đặt từ nút ba chấm, một dòng "Kết nối Anki" + trạng thái;
  - luồng Kết nối Anki (khay cao, 2 bước): `AnkiNotInstalled`, `AnkiIos`, `AnkiPermission`, `AnkiPermissionDenied`,
    `AnkiLoading`, `AnkiDecksEmpty`, `AnkiDecks`, `AnkiMapping`, `AnkiMappingMulti`, `AnkiMappingMissing`,
    `AnkiFieldPicker`, `AnkiConnected`, `AnkiError`.
- Quyết định: không nút Đồng bộ; không số thẻ; "Lưu" vẫn bật khi còn note type chưa ghép đủ (thẻ của nó không vào app);
  ô không bắt buộc ghi "(không bắt buộc)"; không dùng màu `success*`.
- Widget mới: khay đáy (thấp / cao / con), nút chính 52, nút chữ, khối thông báo, dòng chọn (ô tích tròn), ô chọn trường,
  tab note type, thẻ mẫu, khối cảnh báo, vòng xoay tải.
- Token mới: `color.scrim`, `text.label`, `size.buttonHeight`, `size.listRow`, `size.sheetTop`, `size.sheetHandle`,
  `size.messageIcon`, `spacing.s2`, `spacing.s6`, `spacing.s34`, `radius.field`.
- Chuỗi mới: `settingsTitle`, `ankiTitle`, `ankiStatus*`, `ankiStep*` và các khoá `anki…` khác (xem `docs/screen_specs.md`).
- File: `source/canvas.json`, `source/Settings.dc.html`, `source/Anki*.dc.html` (13 file), `docs/screen_specs.md`,
  `docs/components.md`, `docs/navigation.json`, `l10n/vi.arb`, `tokens/design_tokens.json`.
- Ảnh màn: chưa có ảnh.
- Lối vào luồng từ Trang chủ khi chưa kết nối: 2026-12-08.2.

## 2026-12-07.3 · Luyện · kết quả trượt — "Tôi đã nói đúng", nhắc lại chưa khớp, trượt lần 3

- Loại: giao diện · chuỗi · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-07-ket-qua-truot.md` (bổ sung) · `docs/testing/gui_thiet_ke_2026-12-07.md` mục 1–3
- Luật: R-CHAM-8, R-CHAM-9, R-NHAC-1…5, R-PHIEN-1, R-PHIEN-5
- Màn: Luyện —
  - nút chữ nhỏ "Tôi đã nói đúng" trong thẻ kết quả, cùng hàng "Chưa đạt", ở `FailTimeout`, `FailHints`, `FailModel`,
    `FailRepeat`, `FailRepeatMismatch` (không ở `FailRepeatListening`, `FailDone`, `FailDoneLast`);
  - mới: `FailRepeatMismatch` (nhắc lại chưa khớp lần 1, phát mẫu lại), `FailDoneLast` (trượt lần 3 → gặp lại ngày mai),
    `FailClaimed` (đã bấm "Tôi đã nói đúng" → "Đã ghi nhận", dấu tích đen, không xanh).
- Chuỗi mới: `practiceClaimCorrect`, `practiceClaimed`, `practiceCardTomorrow`, `practiceRepeatMismatch`.
- File: `source/canvas.json`, `source/Fail*.dc.html` (9 file, 3 mới), `docs/screen_specs.md`, `docs/components.md`,
  `docs/navigation.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.
- Mục "Còn mở" của 2026-12-07.2 đã giải quyết bằng R-NHAC-1…3.

## 2026-12-07.2 · Luyện · kết quả trượt

- Loại: giao diện · chuỗi · token · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-07-ket-qua-truot.md`
- Màn: Luyện — 6 trạng thái trượt: `FailTimeout` (hết giờ), `FailHints` (hết gợi ý), `FailModel` (đang phát âm mẫu),
  `FailRepeat` (chờ nhắc lại), `FailRepeatListening` (đang nghe lần nhắc lại), `FailDone` (nhắc xong, chuyển thẻ).
- Widget mới: thẻ kết quả trượt, dấu Chưa đạt (đen, không dùng màu `success`), nút loa nghe lại; nút mic thêm trạng thái tắt.
- Token mới: `text.targetJa` (32 / 500, Noto Sans JP, lh 1.3).
- Chuỗi mới: `practiceFailed`, `practiceTimeUp`, `practiceHintsUsedUp`, `practicePlayingModel`, `practiceHoldToRepeat`,
  `practiceCardReturns`, `a11yReplayModel`.
- File: `source/canvas.json`, `source/Fail*.dc.html`, `docs/screen_specs.md`, `docs/components.md`,
  `docs/navigation.json`, `l10n/vi.arb`, `tokens/design_tokens.json`.
- Ảnh màn: chưa có ảnh.
- Còn mở: người học không nhắc lại thì sao; "đang nghe" khi không có vòng thời gian (phiếu Đang nghe tầng 1).

## 2026-12-07.1 · Nhập thiết kế gốc

- Loại: token · chuỗi · giao diện
- Nguồn: canvas https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB + `DESIGN.md` của người dùng.
- Màn: Trang chủ (`Main`), Luyện tầng 1 (`Practice`), Luyện tầng 2–3 (`Timed`), Luyện kết quả đạt (`Sentence`).
- File: `DESIGN.md`, `tokens/design_tokens.json`, `source/*`, `docs/*`, `l10n/vi.arb`.
- Chưa có thiết kế: kết quả trượt, Đang nghe ở tầng 1, Cài đặt (xem `docs/screen_specs.md`).
