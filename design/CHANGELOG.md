# Nhật ký thiết kế

Mỗi mục một mã `<YYYY-MM-DD>.<n>`, mới nhất ở trên. Mỗi mục ghi: màn/widget, loại (token · chuỗi · giao diện ·
luồng/luật · dữ liệu), phiếu đáp (nếu có), file đổi.

## 2026-12-08.11 · Luyện — khay nhận giọng khi máy chưa có / chưa chọn dịch vụ

- Loại: giao diện · chuỗi · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-stt-chua-chon-dich-vu.md` (lỗi L-3). Luật: R-CHAM-13.
- Quyết định (người dùng chốt): tách hai khay riêng, gọi đích danh Google.
  - `SttNotSelected` — có dịch vụ nhưng chưa chọn: bước mở cài đặt → chọn Google (có máy ở mục "Trợ lý kỹ thuật số")
    → quay lại; nút `sttOpenSettings`.
  - `SttNoService` — không có dịch vụ nào: cài ứng dụng Google từ CH Play → quay lại, Thử lại; nút mới `sttOpenStore`.
  - Thứ tự kiểm: không có dịch vụ → chưa chọn → chưa có tiếng Nhật (`SttMissing`); "Thử lại" còn thiếu bước sau thì
    khay giữ nguyên, nội dung đổi (#11); hết thiếu → khay đóng (#8).
- Icon: không mới (`audioLines`). Chuyển động: #8, #11 có sẵn. Bố cục: khung khay như `SttMissing`.
- Chuỗi mới: `sttNotSelectedTitle`, `sttNotSelectedBody`, `sttNotSelectedStep1…3`, `sttNoServiceTitle`,
  `sttNoServiceBody`, `sttNoServiceStep1…2`, `sttOpenStore`.
- File: `source/canvas.json`, `source/SttNotSelected.dc.html`, `source/SttNoService.dc.html`,
  `docs/screen_specs.md` (Lỗi micro, nhận giọng — 3a, 3b, thứ tự kiểm), `docs/components.md`, `docs/navigation.json`,
  `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.10 · Hệ thống — vùng an toàn và lưới bố cục (mọi màn)

- Loại: token · giao diện (bố cục)
- Yêu cầu: người dùng ("chưa tính thanh trạng thái; chưa áp dụng quy luật thị giác để phần quan trọng nằm đúng nơi"),
  không có phiếu. Quyết định: chuẩn chung hai nền (trên 47, dưới 34); áp toàn bộ màn.
- Artboard mới: `Layout` (hàng Hệ thống, x 4080) — sơ đồ mốc + 6 luật.
- Sửa 67 artboard màn:
  - thêm thanh trạng thái + thanh home (khung máy); header từ y 51 (padding trên 20 → 51); khay cao từ y 59 (48 → 59);
  - màn Luyện / trượt / gợi ý / hết phiên: đề bài **neo trên** (padding 80 28 24) thay vì căn giữa — thẻ kết quả mọc
    xuống, đề không nhảy;
  - tâm nút chính y 676 trên mọi màn: footer Luyện padding đáy 60 / 124 / 50 / 110 theo có Gợi ý / vòng thời gian;
  - Trang chủ (`Main`, `Home*`): nút "Bắt đầu" / nút đen tách xuống footer, cùng chỗ với mic màn Luyện.
  Không đổi chữ, màu, icon, chuyển động.
- Token mới: `size.safeTop` 47, `size.safeBottom` 34, `size.headerTop` 4, `size.contentTop` 80, `size.actionCenter`
  168. Đổi: `size.sheetTop` 48 → 59.
- File: `source/canvas.json`, `source/Layout.dc.html`, 67 `source/*.dc.html`, `DESIGN.md` (Bố cục),
  `docs/components.md` (Khung máy, khay cao), `docs/screen_specs.md` (Trang chủ, Luyện chung, trượt, khay cao),
  `tokens/design_tokens.json`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.9 · Luyện — hỏi cách đọc lần đầu khi trượt

- Loại: giao diện · chuỗi
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-hoi-cach-doc-khi-truot.md`. Luật: R-VAO-7, R-NHAC-1, R-CHAM-9.
- Đề xuất thiết kế (người dùng chốt): hỏi ngay khi hiện trượt, trước khi phát âm mẫu; lúc hỏi không có nút loa, mic tắt,
  "Tôi đã nói đúng" vẫn bấm được; chọn xong → phát mẫu → nhắc lại như cũ.
- Artboard mới: `FailReadingAsk`, `FailReadingAskTimed`, `FailReadingChosen`.
- Chuỗi mới: `practiceReadingNeededFail`. Icon mới: không. Chuyển động: không ô mới (#11, #9).
- File: `source/canvas.json`, `source/FailReading*.dc.html`, `docs/screen_specs.md`, `docs/navigation.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.8 · Từ chờ vào app · chọn cách đọc · tầng 3 không tình huống

- Loại: giao diện · chuỗi · token (icon)
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-tu-cho-vao-app.md`. Luật: R-VAO-2, R-VAO-7, R-VAO-8, R-VAO-9, R-CHAM-1,
  R-CHAM-14, R-TANG-8.
- Quyết định (người dùng): khay Từ chờ vào app có 3 tab (Đang chờ · Đã vào app · Thiếu tình huống); hỏi cách đọc ở cả hai
  chỗ — trong danh sách (khay con) và trên thẻ kết quả màn Luyện lần đầu gặp (chỉ sau khi hiện kết quả).
- Artboard mới: `SettingsWords`, `WordsQueue`, `WordsQueueUnchecked`, `WordsQueueEmpty`, `WordsInApp`, `WordsMissing`,
  `WordsMissingEmpty`, `WordsNotConnected`, `WordsReadingPick`, `PracticeReadingAsk`, `PracticeReadingChosen`,
  `TimedNoSituation`, `TimedNoSituationShort`.
- Sửa: `AnkiMapping`, `AnkiMappingMulti`, `AnkiMappingMissing` — câu `ankiSituationsNote` theo R-TANG-8 (thiếu tình huống
  vẫn lên tầng 3).
- Đề xuất thiết kế: thẻ chờ chọn cách đọc không tự chuyển sau kết quả cho tới khi chọn; tầng 3 không tình huống đổi nhãn
  thành "Nói một câu có từ" + báo nhẹ "Nói thành câu, thêm vài từ nữa" khi mới nói mỗi từ.
- Icon mới: `AppIcons.list` (ô mới trong `Icons`; `icon.set` 18 icon). Chuyển động: không ô mới — #11 mở rộng phạm vi
  (tab, ô tích, nút chọn cách đọc); khay #8, chuyển thẻ #2, báo nhẹ #10.
- Chuỗi mới: `wordsTitle`, `wordsTabQueue`, `wordsTabInApp`, `wordsTabMissing`, `wordsQueueIntro`, `wordsInAppIntro`,
  `wordsMissingIntro`, `wordsQueueEmptyTitle`, `wordsQueueEmptyBody`, `wordsInAppEmptyTitle`, `wordsMissingEmptyTitle`,
  `wordsNotConnectedTitle`, `wordsNotConnectedBody`, `wordsPickReading`, `readingPickTitle`, `readingPickBody`,
  `readingPickCurrent`, `practiceReadingAsk`, `practiceReadingNeeded`, `practiceReadingSaved`,
  `practicePromptNoSituation`, `practiceNeedSentence`. Đổi: `ankiSituationsNote`.
- File: `source/canvas.json`, 13 `source/*.dc.html` mới, `source/{Icons,AnkiMapping,AnkiMappingMulti,AnkiMappingMissing}.dc.html`,
  `docs/screen_specs.md`, `docs/components.md`, `docs/navigation.json`, `tokens/design_tokens.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.7 · Cài đặt — phút luyện mỗi ngày

- Loại: giao diện · chuỗi
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-phut-moi-ngay.md`. Luật: R-NGAN-1, R-NGAN-2, R-NGAN-3.
- Artboard mới: `SettingsMinutes`, `SettingsMinutesChanged`, `SettingsMinutesNoNew`, `SettingsMinutesNoAnki` (nhóm
  "Cài đặt · phút luyện mỗi ngày"). Khay Cài đặt thêm câu hỏi + 6 nút chọn phút + dòng ước lượng.
- Quyết định (người dùng): dòng ước lượng chỉ "≈ N từ mới mỗi ngày", bỏ "Đợt 1 xong khoảng <ngày>" — SPEC §6a còn ghi
  nửa sau, phiên code cần sửa SPEC cho khớp.
- Đề xuất thiết kế: vừa đổi → thêm "Áp dụng từ ngày mai"; N = 0 → "Chỉ đủ thời gian ôn từ đến hạn"; chưa kết nối Anki →
  ẩn dòng ước lượng.
- Chuyển động mới: #11 (mờ chéo `fast` khi đổi lựa chọn trong khay). Icon mới: không. Token mới: không.
- Chuỗi mới: `dailyMinutesQuestion`, `dailyMinutesOption`, `dailyMinutesEstimate`, `dailyMinutesNoNew`,
  `dailyMinutesNextDay`.
- File: `source/canvas.json`, `source/SettingsMinutes*.dc.html`, `source/Motion.dc.html` (ô 11), `docs/screen_specs.md`, `docs/components.md`,
  `docs/navigation.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.6 · Hệ thống — icon ứng dụng, bộ icon, chuyển động

- Loại: token · giao diện · luồng
- Yêu cầu: người dùng ("icon và hiệu ứng, chuyên nghiệp và đơn giản"), không có phiếu.
- Artboard mới (hàng "Hệ thống", y = 1224): `AppIcon` (icon ứng dụng theo nền tảng, cỡ nhỏ, màn khởi động), `Icons`
  (17 icon `AppIcons.*`), `Motion` (10 chuyển động, rung máy, giảm chuyển động, những thứ không dùng).
- Thống nhất icon trên 34 artboard cũ: nét 1.7 → 1.8 (ba chấm, bóng đèn); dấu tích `M5 12.5l4.5 4.5L19 7.5` →
  `M5 12l5 5L19 7` (AnkiConnected, AnkiDecks, AnkiFieldPicker); icon cảnh báo 16 nét 2 → 1.8 (AnkiMappingMissing).
  Không đổi bố cục, chữ, màu.
- Token mới: `motion.fast`, `motion.base`, `motion.slow`, `motion.easeOut`, `motion.easeIn`, `motion.shift`,
  `motion.shiftCard`; `icon.*`; `appIcon.*`. `size.iconStroke` = 1.8.
- Chuỗi mới: không.
- File: `source/canvas.json`, `source/{AppIcon,Icons,Motion}.dc.html`, 34 `source/*.dc.html` (nét icon),
  `docs/components.md` (mục Icon, Chuyển động), `docs/screen_specs.md` (Icon ứng dụng và màn khởi động),
  `docs/navigation.json`, `tokens/design_tokens.json`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.5 · Luyện — tạm dừng đồng hồ khi khay lỗi cố định đang mở

- Loại: luồng/luật
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-loi-micro.md` (mục "Còn mở" của 2026-12-08.4)
- Luật: R-CHAM-11 — **cần sửa sổ luật trước khi áp** (hiện ghi đồng hồ chạy tiếp cả khi bị từ chối quyền / dịch vụ lỗi)
- Quyết định (người dùng): tầng 2–3, khay `MicDenied` / `MicBlocked` / `SttMissing` đang mở → vòng thời gian tạm dừng,
  đóng khay thì chạy tiếp từ chỗ dừng. Văn bản rỗng (`PracticeNotHeard` / `TimedNotHeard`) vẫn chạy tiếp.
- File: `docs/screen_specs.md`. Không đổi artboard, chuỗi, token.

## 2026-12-08.4 · Luyện — lỗi micro, nhận giọng, giọng đọc

- Loại: giao diện · chuỗi · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-08-loi-micro.md`
- Luật: R-CHAM-8, R-CHAM-10, R-CHAM-11
- Màn: Luyện —
  - lỗi cố định → khay: `MicDenied` (cho phép lại), `MicBlocked` (mở cài đặt ứng dụng), `SttMissing` (tải gói tiếng Nhật;
    kiểm khi bấm Bắt đầu);
  - lỗi thoáng qua → báo trên màn: `PracticeNotHeard`, `TimedNotHeard` (báo nhẹ 3 giây, không tính lần nói, đồng hồ chạy
    tiếp), `FailNoVoice` (loa tắt + hàng "Cách thêm" ở lần trượt đầu trong phiên), khay `VoiceMissing`.
- Quyết định: "Để sau" chỉ đóng khay (không bỏ qua thẻ); đồng hồ tầng 2–3 theo R-CHAM-11 (chạy tiếp).
- Còn mở: đề xuất tạm dừng đồng hồ khi khay lỗi cố định đang mở — cần người dùng chốt và sửa R-CHAM-11 trước.
- Widget: danh sách bước, báo nhẹ trên mic (mới); khay đáy dùng trên màn Luyện; nút loa thêm trạng thái không có giọng đọc;
  icon mới: mic gạch, sóng âm, loa gạch.
- Token mới: không.
- Chuỗi mới: 27 khoá `mic…`, `stt…`, `voice…`, `noVoice…`, `practiceNotHeard*`, `practiceReadThenRepeat`, `a11yNoVoice`
  (xem `docs/screen_specs.md`).
- File: `source/canvas.json`, `source/{MicDenied,MicBlocked,SttMissing,PracticeNotHeard,TimedNotHeard,FailNoVoice,VoiceMissing}.dc.html`,
  `docs/screen_specs.md`, `docs/components.md`, `docs/navigation.json`, `l10n/vi.arb`.
- Ảnh màn: chưa có ảnh.

## 2026-12-08.3 · Luyện — đang nghe tầng 1, gợi ý đã mở, hết phiên

- Loại: giao diện · chuỗi · token · luồng
- Phiếu đáp: `docs/phieu_thiet_ke/2026-12-07-dang-nghe-tang-1.md`, `2026-12-07-goi-y-da-mo.md`, `2026-12-07-het-phien.md`
- Luật: R-CHAM-5, R-CHAM-6, R-CHAM-7, R-TANG-3, R-PHIEN-2, R-PHIEN-3, SPEC §1, §7
- Màn: Luyện —
  - đang nghe tầng 1: `PracticeListening` (mic đang nghe: vòng trong `track` + vòng ngoài tới 22), `PracticeRecognizing`;
    `FailRepeatListening` đổi sang cùng kiểu mic đang nghe;
  - gợi ý: `HintOne`, `HintTwo`, `HintAll` (nút tắt, "Lần nói này là lần cuối"), `HintTimed` (vòng thời gian vẫn chạy);
  - hết phiên: `SessionLastCard` (tự chuyển), `SessionDone` (nút "Về Trang chủ", không tự về, không số liệu).
- Quyết định: thẻ gợi ý luôn hiện đủ 3 hàng (mức chưa mở là vạch xám); đạt nhờ gợi ý không có nhãn riêng; hết phiên về
  Trang chủ bằng nút.
- Widget: thẻ gợi ý (mới); nút mic thêm trạng thái đang nghe; nút Gợi ý thêm biến thể "Gợi ý tiếp" / "Hết gợi ý" (tắt).
- Token mới: `size.micRingListening` (22).
- Chuỗi mới: `practiceRecognizing`, `practiceHintNext`, `practiceHintNone`, `practiceLastTry`, `hintFirstSound`,
  `hintRadical`, `hintMora`, `hintMoraCount`, `hintLocked`, `practiceLastCardDone`, `sessionDoneTitle`,
  `sessionDoneBody`, `sessionBackHome`.
- File: `source/canvas.json`, `source/PracticeListening.dc.html`, `source/PracticeRecognizing.dc.html`,
  `source/Hint*.dc.html` (4), `source/Session*.dc.html` (2), `source/FailRepeatListening.dc.html`, `docs/screen_specs.md`,
  `docs/components.md`, `docs/navigation.json`, `l10n/vi.arb`, `tokens/design_tokens.json`.
- Ảnh màn: chưa có ảnh.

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
