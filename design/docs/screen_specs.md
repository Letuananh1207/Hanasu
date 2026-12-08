# Đặc tả màn

Nguồn: `docs/SPEC.md` §1, `design/DESIGN.md`, `design/source/*.dc.html`. Khung 390 × 844. App chỉ có 2 màn.

## Trang chủ (`Main`) · route `/`

- Mục đích: số từ cần nói hôm nay + nút mic "Bắt đầu". **Không** thống kê, chuỗi ngày, thanh tab (SPEC §1, §7).
- Bố cục theo `Layout` (2026-12-08.10): thanh trạng thái 47, header y 51–95, nút chính tâm y 676.
- Header (padding 51/20/8 — gồm `safeTop` 47 + 4): logo 32 × 32 bo 9, nền `textPrimary`, chữ 話 (`logo`) · "Hanasu" (`brand`) · nút ba chấm
  44 × 44 bo 12, icon 22 `textSecondary`, nhãn trợ năng "Cài đặt".
- Giữa (căn giữa vùng giữa header và footer, padding ngang 32, dưới 40, gap 40): số từ (`count`, 64) + "từ để nói hôm
  nay" (`bodyLarge`), gap 8.
- Footer (2026-12-08.10, tách khỏi phần giữa): nút mic 96, nền `textPrimary`, vòng ngoài 10 `surfaceMuted`, icon mic 34 →
  nhãn "Bắt đầu" (`button`), gap 14; padding đáy 86 → **tâm mic y 676, trùng mic màn Luyện**. Bấm → Luyện. Các trạng
  thái Trang chủ khác: nút chính (mic tắt, hoặc nút đen cao 52 với padding đáy 142) cũng ở footer, tâm y 676.
- Chuỗi: `appTitle`, `homeCountLabel`, `homeStart`, `a11ySettings`.
- Bấm ba chấm → khay **Cài đặt** (`Settings`, xem mục Cài đặt).
### Trạng thái trống / đồng bộ / chưa kết nối (2026-12-08.2)

Phiếu: `docs/phieu_thiet_ke/2026-12-07-trang-chu-trong.md`. Luật: R-PHIEN-4 (chỉ số từ + Bắt đầu), R-VAO-1, R-VAO-3
(không nút Đồng bộ), SPEC §7. Header giữ nguyên ở mọi trạng thái (ba chấm → `Settings`). `main` giữ bố cục `Main`
(padding 0 32 80, gap 40, căn giữa).

| Trạng thái | Artboard | Nội dung |
|---|---|---|
| Có từ (bình thường) | `Main` | như trên. |
| 0 từ hôm nay | `HomeEmpty` | số `0` + `homeCountLabel` · câu `homeEmptyNote` (`caption` 14, lh 1.5, căn giữa, rộng tối đa 300, kéo lên 16 so với gap) · mic 96 **tắt**: nền `track`, icon `textSecondary`, không vòng ngoài, nhãn `homeStart` màu `textSecondary`, `disabled` (giữ chỗ, bố cục không nhảy). |
| Đang đồng bộ lần đầu | `HomeSyncing` | thay khối số bằng `role="status"` (gap 16): vòng xoay 32 (nền `track` nét 3, cung 1/4 `textPrimary`) trong khung cao 64 + `homeSyncing` (`bodyLarge`) · mic tắt như trên. Chỉ khi chưa từng đồng bộ xong lần nào; các lần sau đồng bộ ngầm, **không hiện gì**. |
| Chưa kết nối Anki | `HomeNotConnected` | khối thông báo (như luồng Anki: vòng icon 64 `surfaceMuted` + icon thẻ 28 · `homeConnectTitle` (`situation`) · `homeConnectBody` (`body`, lh 1.5)) · nút chính **vừa chữ**: cao 52 (`buttonHeight`), padding ngang 28, bo `pill`, nền `textPrimary`, chữ `onPrimary` (`button`) = `ankiTitle` → mở luồng Kết nối Anki (`AnkiPermission` / `AnkiNotInstalled` / `AnkiIos` tuỳ máy). Không số, không mic. |
| Không đọc được Anki, đã có từ | `HomeSyncFailed` | như `Main` (số + mic bật, vẫn luyện được từ đã lưu) + dải dưới đáy: margin 0 20 34, cao ≥ 44, padding 10 12 10 14, bo `field` 12, nền `surface`, gap 10: icon cảnh báo 18 · `homeSyncFailed` (14, lh 1.4, `textPrimary`) · chevron 18 `textSecondary`. Bấm → khay `AnkiError`. Dải là trạng thái, không phải thống kê; mất khi lần đồng bộ sau thành công. |
| Không đọc được Anki, chưa có từ nào | `HomeReadError` | khối thông báo (icon cảnh báo): `ankiErrorTitle` · `homeReadErrorBody` · nút chính vừa chữ `ankiRetry` → đồng bộ lại (thành công → `HomeSyncing` / `Main`). |

Thứ tự ưu tiên: chưa kết nối → `HomeNotConnected`; đang đồng bộ lần đầu → `HomeSyncing`; lỗi đọc mà chưa có thẻ nào →
`HomeReadError`; còn lại theo số từ hôm nay (`Main` / `HomeEmpty`), thêm dải `HomeSyncFailed` nếu lần đồng bộ gần nhất lỗi.

Chuỗi: `homeEmptyNote`, `homeSyncing`, `homeConnectTitle`, `homeConnectBody`, `homeSyncFailed`, `homeReadErrorBody`,
dùng lại `homeCountLabel`, `homeStart`, `ankiTitle`, `ankiErrorTitle`, `ankiRetry`.

## Luyện (`Practice`, `Timed`, `Sentence`) · route `/practice`

Chung: header (padding 51/20/8, gap 12): nút Đóng (X) 44 × 44 về Trang chủ · thanh tiến độ cao 4, nền `track`,
phần đã làm `textPrimary`, bo `pill`, lề phải 16. Nội dung giữa (2026-12-08.10): **neo trên**, không căn giữa —
padding 80 28 24 (đề bắt đầu y 183), gap 12 (28 khi có thẻ kết quả); thẻ kết quả / gợi ý mọc xuống dưới đề. Footer căn
giữa, tâm mic luôn ở y 676: padding đáy 60 (mic + nút Gợi ý), 124 (mic, không Gợi ý), 50 (vòng thời gian + Gợi ý), 110
(vòng thời gian, không Gợi ý); gap 20 (16 khi có vòng thời gian). Hết phiên: nút đen, padding đáy 142. **Không** có nút Bỏ qua / Tiếp (SPEC §1).

| Trạng thái | Artboard | Nội dung |
|---|---|---|
| Chờ nói, tầng 1 | `Practice` | nhãn "Nói bằng tiếng Nhật" (`body`) + nghĩa tiếng Việt (`meaning`, 36). Footer gap 20: "Giữ để nói" (`caption`) · mic 88 + vòng ngoài 10 · nút "Gợi ý" (icon bóng đèn 18, `bodyStrong`, cao 44, bo `pill`). Không giới hạn thời gian. |
| Chờ nói / đang nghe, tầng 2–3 | `Timed` | nhãn "Nói một câu" (tầng 3) + tình huống (`situation`, 24). Footer gap 16: "Đang nghe…" · vòng thời gian 116, nét 4, nền `track`, phần còn lại `textPrimary`, chạy theo chiều kim đồng hồ từ đỉnh, **không hiện số** · mic 88 (không vòng ngoài) · "Gợi ý". Tầng 2: đề bài là nghĩa tiếng Việt (`meaning`) — chưa có artboard riêng. |
| Kết quả đạt | `Sentence` | đề bài giữ nguyên + thẻ kết quả (nền `surface`, bo 20, padding 18, gap 12): câu tiếng Nhật đã nói (`sentenceJa`), từ đích tô sáng (`successTint` / `successText`, bo 4) · vòng 22 `success` có dấu tích + "Đạt" (`bodyStrong`). Footer: "Đang chuyển sang từ tiếp theo…" · mic · Gợi ý. Tự chuyển thẻ. |
| Kết quả trượt | `FailTimeout` … `FailDone` | xem mục **Kết quả trượt** bên dưới (2026-12-07.2). |
| Đang nghe / đang nhận dạng, tầng 1 | `PracticeListening`, `PracticeRecognizing` | xem mục **Đang nghe tầng 1** (2026-12-08.3). |
| Gợi ý đã mở (1–3 mức) | `HintOne`, `HintTwo`, `HintAll`, `HintTimed` | xem mục **Gợi ý** (2026-12-08.3). |
| Hết thẻ (kết thúc phiên) | `SessionLastCard`, `SessionDone` | xem mục **Hết phiên** (2026-12-08.3). |
| Lỗi micro / nhận giọng / giọng đọc | `MicDenied`, `MicBlocked`, `SttMissing`, `PracticeNotHeard`, `TimedNotHeard`, `FailNoVoice`, `VoiceMissing` | xem mục **Lỗi micro, nhận giọng, giọng đọc** (2026-12-08.4). |

- Luật: `R-CHAM-*`, `R-TANG-*`, `R-PHIEN-*` (`docs/testing/quy_tac.md`).
- Chuỗi: `a11yClose`, `practicePromptMeaning`, `practicePromptSituation`, `practiceHoldToSpeak`, `practiceListening`,
  `practiceHint`, `practicePassed`, `practiceNextCard`, `a11yResult`, `a11yTimeLeft`, `practiceFailed`,
  `practiceTimeUp`, `practiceHintsUsedUp`, `practicePlayingModel`, `practiceHoldToRepeat`, `practiceCardReturns`,
  `a11yReplayModel`, `practiceClaimCorrect`, `practiceClaimed`, `practiceCardTomorrow`, `practiceRepeatMismatch`.

### Đang nghe tầng 1 (2026-12-08.3)

Phiếu `2026-12-07-dang-nghe-tang-1.md`. Luật: R-CHAM-5 (tầng 1 **không** giới hạn thời gian → không vòng thời gian).
Bố cục giữ nguyên `Practice` (đề bài, footer gap 20).

| Trạng thái | Artboard | Footer |
|---|---|---|
| Đang giữ mic | `PracticeListening` | `practiceListening` · **mic đang nghe**: 88, nền `textPrimary`, vòng trong 10 `track` + vòng ngoài tới 22 (`micRingListening`) `surfaceMuted`, `aria-pressed="true"`. Code: vòng ngoài co giãn 10 → 22 theo âm lượng (tắt khi giảm chuyển động: giữ 22). · nút Gợi ý **tắt** (chữ/icon `textSecondary`). |
| Vừa thả, đang nhận dạng | `PracticeRecognizing` | `practiceRecognizing` · mic tắt (nền `track`) · Gợi ý tắt. Có kết quả → `Sentence` / chấm tiếp. |

Mic đang nghe dùng chung cho `FailRepeatListening`. Tầng 2–3 (`Timed`) giữ nguyên: vòng thời gian thay cho vòng ngoài.

### Gợi ý (2026-12-08.3)

Phiếu `2026-12-07-goi-y-da-mo.md`. Luật: R-CHAM-6 (3 mức lần lượt: âm đầu → bộ kanji → số mora), R-CHAM-7 (mở hết 3 mà
chưa nói được → trượt `FailHints`), R-TANG-3 (đạt nhờ gợi ý → giữ tầng; kết quả vẫn hiện như `Sentence`, không nhãn riêng).

- **Thẻ gợi ý** (`aria-label` = `practiceHint`): nằm trong `main` ngay dưới khối đề bài (gap 28, padding 0 28 24 như
  `Sentence`). Nền `surface`, bo `card` 20, padding 4 18. Luôn hiện **đủ 3 hàng** từ khi mở mức 1. Mỗi hàng: cao tối thiểu
  48, space-between, gap 12, viền dưới 1 `border` (trừ hàng cuối): nhãn (`caption`) · giá trị.
  - `hintFirstSound` → âm đầu + "…" (Noto Sans JP 20/500, `lang="ja"`), vd. `あ…`.
  - `hintRadical` → bộ kanji (Noto Sans JP 20/500, `lang="ja"`), vd. `言`. Từ không có kanji: hàng này hiện bộ của chữ
    đầu nếu có, không thì `—` (code quyết theo dữ liệu, giữ 3 mức).
  - `hintMora` → `hintMoraCount` (15/500), vd. "5 mora".
  - Mức **chưa mở**: nhãn mờ 60%, giá trị là vạch 32 × 8 bo `pill` nền `track` (`aria-label` = `hintLocked`).
- Nút Gợi ý: trước khi mở → `practiceHint`; đã mở 1–2 mức → `practiceHintNext`; đã mở 3 → `practiceHintNone`, **tắt**
  (`textSecondary`).
- Dòng trên mic: tầng 1 `practiceHoldToSpeak`; đã mở hết 3 → `practiceLastTry`. Tầng 2–3: `practiceListening`, vòng thời
  gian **vẫn chạy** khi mở gợi ý (không dừng giờ).

| Trạng thái | Artboard |
|---|---|
| Mở 1 mức (âm đầu), tầng 1 | `HintOne` |
| Mở 2 mức (+ bộ kanji) | `HintTwo` |
| Mở hết 3 mức (+ số mora), nút tắt | `HintAll` |
| Mở gợi ý khi vòng thời gian đang chạy (tầng 3) | `HintTimed` |

### Hết phiên (2026-12-08.3)

Phiếu `2026-12-07-het-phien.md`. Luật: R-PHIEN-2 (hết thẻ đến hạn → kết thúc), R-PHIEN-3, SPEC §1 (không màn thứ ba),
SPEC §7 (**không** số liệu, điểm, chuỗi ngày, thống kê).

| Trạng thái | Artboard | Nội dung |
|---|---|---|
| Vừa xong thẻ cuối | `SessionLastCard` | như `Sentence` (hoặc `FailDone`/`FailClaimed`…), thanh tiến độ đầy; footer `practiceLastCardDone` · mic tắt; **không** nút Gợi ý. Tự chuyển → `SessionDone`. |
| Kết thúc phiên | `SessionDone` | header giữ (X, tiến độ đầy). `main` căn giữa, `role="status"`, gap 16: vòng 64 (`messageIcon`) nền `textPrimary`, dấu tích `onPrimary` 28 nét 2.5 (**không** `success`) · `sessionDoneTitle` (`meaning`, 36/600) · `sessionDoneBody` (`bodyLarge`). Footer padding 0 20 48: nút chính vừa chữ (cao 52, padding ngang 28, `textPrimary`) `sessionBackHome` → Trang chủ (`HomeEmpty` nếu không còn từ). Không tự về. X cũng về Trang chủ. |

Chuỗi mới: `practiceRecognizing`, `practiceHintNext`, `practiceHintNone`, `practiceLastTry`, `hintFirstSound`,
`hintRadical`, `hintMora`, `hintMoraCount`, `hintLocked`, `practiceLastCardDone`, `sessionDoneTitle`, `sessionDoneBody`,
`sessionBackHome`.

### Lỗi micro, nhận giọng, giọng đọc (2026-12-08.4)

Phiếu `2026-12-08-loi-micro.md`. Luật: R-CHAM-11 (không nghe được gì / dịch vụ lỗi / bị từ chối quyền → **không tính**
lần nói, quay lại chờ nói; đồng hồ tầng 2–3 **chạy tiếp**), R-CHAM-8 (không thêm Bỏ qua / Tiếp), R-CHAM-10 (không lưu âm thanh).

Hai loại:
- **Lỗi cố định** (1–3) → **khay đáy** phủ trên màn Luyện (lớp `scrim`). Khay: nền `background`, bo trên `card` 20, tay
  kéo 36 × 4; hàng nút Đóng 44 (căn phải, padding 4 8 0); thân căn giữa (padding 0 28 24, gap 16): **khối thông báo**
  (vòng 64 `surfaceMuted` + icon 28 · tiêu đề `situation` · mô tả `body` lh 1.5) + (tuỳ) **danh sách bước** đánh số
  (15, lh 1.5, `textPrimary`, căn trái, gap 6; tên mục trong cài đặt máy in 500). Footer như khay Anki (viền trên
  `border`, padding 12 20 34, gap 8): nút chính 52 rộng hết · nút chữ `caption` gạch chân.
  Đóng / nút chữ "Để sau" → đóng khay, quay lại chờ nói (không phải bỏ qua thẻ). Giữ mic lần sau mà lỗi vẫn còn → khay hiện lại.
- **Lỗi thoáng qua** (4–5) → báo ngay trên màn, không chặn.

| # | Trạng thái | Artboard | Nội dung |
|---|---|---|---|
| 1 | Vừa từ chối quyền micro (còn hỏi lại được) | `MicDenied` | icon mic gạch · `micDeniedTitle` · `micDeniedBody` · nút `micAllow` (gọi lại hộp thoại quyền của hệ điều hành) · `micLater`. Hiện khi giữ mic lần đầu bị từ chối. |
| 2 | Từ chối hẳn ("không hỏi lại") | `MicBlocked` | icon mic gạch · `micBlockedTitle` · `micBlockedBody` · bước `micBlockedStep1…3` · nút `ankiOpenAppSettings` (mở cài đặt ứng dụng) · `micLater`. Quay lại app có quyền → khay tự đóng. |
| 3 | Máy chưa có nhận giọng / gói tiếng Nhật | `SttMissing` | icon sóng âm · `sttMissingTitle` · `sttMissingBody` · bước `sttMissingStep1…3` · nút `sttOpenSettings` (mở cài đặt nhận giọng nói của máy) · `ankiRetry` (kiểm lại). **Kiểm khi bấm Bắt đầu** ở Trang chủ (khay hiện ngay khi vào Luyện, trước thẻ đầu); gặp giữa chừng cũng hiện khay này. |
| 3a | Máy có dịch vụ nhận giọng nói nhưng **chưa chọn** cái nào (Android `voice_recognition_service` rỗng) | `SttNotSelected` (2026-12-08.11) | như `SttMissing`, chữ: `sttNotSelectedTitle` · `sttNotSelectedBody` · bước `sttNotSelectedStep1…3` (bước 2: "Google", "Trợ lý kỹ thuật số" in 500) · nút `sttOpenSettings` (mở trang chọn dịch vụ nhập giọng nói / trợ lý của máy) · `ankiRetry`. |
| 3b | Máy **không có** dịch vụ nhận giọng nói nào | `SttNoService` (2026-12-08.11) | như `SttMissing`, chữ: `sttNoServiceTitle` · `sttNoServiceBody` · bước `sttNoServiceStep1…2` ("Google" in 500) · nút `sttOpenStore` (mở trang ứng dụng Google trên CH Play) · `ankiRetry`. |

**Thứ tự kiểm nhận giọng (3b → 3a → 3)** — mỗi lần chỉ hiện khay của bước còn thiếu đầu tiên: không có dịch vụ nào →
`SttNoService`; có nhưng chưa chọn → `SttNotSelected`; đã chọn mà chưa nhận được tiếng Nhật → `SttMissing`. Bấm
`ankiRetry` / quay lại app → kiểm lại: còn thiếu bước sau thì **khay giữ nguyên, nội dung đổi** (chuyển động #11, mờ
chéo `fast`); hết thiếu → khay đóng (#8). Mở / đóng khay: #8. Không icon mới (`audioLines`). Luật R-CHAM-13.
| 4 | Không nghe được gì (văn bản rỗng, ồn, thả sớm) | `PracticeNotHeard` (tầng 1), `TimedNotHeard` (tầng 3) | dòng trên mic đổi thành **báo nhẹ** (`role="status"`): icon sóng 16 + chữ 14/500 `textPrimary`, gap 6 — tầng 1 `practiceNotHeard`, tầng 2–3 `practiceNotHeardShort`. Giữ 3 giây (hoặc tới lần giữ mic kế) rồi về dòng thường. Mic bật như chờ nói. Tầng 2–3: vòng thời gian **chạy tiếp** (chỉ lỗi thoáng qua; khay lỗi cố định thì tạm dừng, xem dưới bảng). Bước nhắc lại (`FailRepeat`) dùng cùng cách, chữ `practiceNotHeard`. |
| 5 | Không có giọng đọc tiếng Nhật (âm mẫu khi trượt) | `FailNoVoice` | như `FailRepeat` (bỏ bước phát mẫu, vào thẳng chờ nhắc lại) nhưng nút loa **tắt**: nền `track`, icon loa gạch `textSecondary`, `aria-label` = `a11yNoVoice`. Cuối thẻ một hàng (viền trên `border`, cao ≥ 44, gap 8, chữ 14 `textSecondary`): icon loa gạch 16 + `noVoiceNote` + liên kết `noVoiceHowTo` (500, `textPrimary`, gạch chân) → khay `VoiceMissing`. Hàng này chỉ hiện ở **lần trượt đầu tiên trong phiên**; các lần sau chỉ có nút loa tắt. Dòng trên mic: `practiceReadThenRepeat`. |
| 5b | Cách thêm giọng đọc | `VoiceMissing` | khay: icon loa · `voiceMissingTitle` · `voiceMissingBody` · bước `voiceMissingStep1…3` · nút `voiceOpenSettings` (mở cài đặt chuyển văn bản thành giọng nói) · `micLater`. |

**Đồng hồ tầng 2–3 khi khay lỗi cố định (1–3) đang mở: TẠM DỪNG** (người dùng chốt 2026-12-08.5). Khay mở → vòng thời
gian đứng yên (giữ nguyên phần còn lại, không chạy, không về đầy); đóng khay / sửa xong → chạy tiếp từ chỗ dừng. Lỗi
thoáng qua (4, văn bản rỗng) **vẫn chạy tiếp** như cũ. **Chờ sổ luật**: R-CHAM-11 hiện ghi "đồng hồ chạy tiếp" cho cả
trường hợp bị từ chối quyền micro / dịch vụ lỗi — phiên code sửa R-CHAM-11 (và test) trước khi áp phần tạm dừng.

Chuỗi mới: `micDeniedTitle`, `micDeniedBody`, `micAllow`, `micLater`, `micBlockedTitle`, `micBlockedBody`,
`micBlockedStep1`, `micBlockedStep2`, `micBlockedStep3`, `sttMissingTitle`, `sttMissingBody`, `sttMissingStep1`,
`sttMissingStep2`, `sttMissingStep3`, `sttOpenSettings`, (2026-12-08.11) `sttNotSelectedTitle`, `sttNotSelectedBody`,
`sttNotSelectedStep1`, `sttNotSelectedStep2`, `sttNotSelectedStep3`, `sttNoServiceTitle`, `sttNoServiceBody`,
`sttNoServiceStep1`, `sttNoServiceStep2`, `sttOpenStore`, `practiceNotHeard`, `practiceNotHeardShort`, `a11yNoVoice`,
`noVoiceNote`, `noVoiceHowTo`, `practiceReadThenRepeat`, `voiceMissingTitle`, `voiceMissingBody`, `voiceMissingStep1`,
`voiceMissingStep2`, `voiceMissingStep3`, `voiceOpenSettings`; dùng lại `ankiOpenAppSettings`, `ankiRetry`.

### Kết quả trượt (2026-12-07.2, bổ sung 2026-12-07.3)

Luật: R-CHAM-7 (trượt khi hết giờ / đã mở hết 3 gợi ý), R-TANG-4 (phát âm mẫu, nhắc lại thành tiếng **một lần**,
thẻ quay lại trong phiên), R-CHAM-8 (không Bỏ qua / Tiếp / tự đánh giá — ngoại lệ duy nhất R-CHAM-9), R-CHAM-9
("Tôi đã nói đúng"), R-NHAC-1…5 (bước nhắc lại), R-PHIEN-1, R-PHIEN-5 (chèn lại tối đa 2 lần), SPEC §7 (không điểm).
Tự chạy hết chuỗi trạng thái, người học chỉ thao tác ở bước nhắc lại (hoặc bấm "Tôi đã nói đúng").

Bố cục chung như `Sentence`: header giữ nguyên; `main` neo trên, gap 28, padding 80 28 24 — khối đề bài giữ nguyên
(gap 12) + **thẻ kết quả trượt**. Footer căn giữa, tâm mic y 676 (xem Chung), gap 20 (16 khi có vòng thời gian). **Không** có
nút "Gợi ý" sau khi trượt.

Thẻ kết quả trượt (nền `surface`, bo `card` 20, padding 18, gap 12, nhãn trợ năng `a11yResult`):
- Hàng trên (space-between, gap 12): cột (gap 4) từ đích `target` (`targetJa`, `lang="ja"`) + cách đọc `reading`
  (`body`, Noto Sans JP, `textSecondary`) · nút loa 44 × 44 bo `pill` (icon loa 22, nét 1.8), nhãn trợ năng
  `a11yReplayModel`. Nút loa **đang phát**: nền `textPrimary`, icon `onPrimary`; **nghỉ**: nền `background`, viền 1
  `border`, icon `textPrimary`. Bấm → phát lại âm mẫu.
- Hàng dưới (space-between, gap 12, cao tối thiểu 44): bên trái (gap 8) dấu Chưa đạt — vòng 22 (`badge`) nền
  `textPrimary`, gạch ngang trắng 14 nét 2.5 + `practiceFailed` (`bodyStrong`). **Không** dùng màu `success*`.
  Bên phải: **nút chữ "Tôi đã nói đúng"** (`practiceClaimCorrect`) — `caption` (14, `textSecondary`), gạch chân
  (cách chữ 3), không nền, không viền, cao 44 (`touchMin`). Không đặt ở khu mic, không nổi bật như nút chính.
  Có ở: `FailTimeout`, `FailHints`, `FailModel`, `FailRepeat`, `FailRepeatMismatch`. **Không** có ở
  `FailRepeatListening` (đang giữ mic), `FailDone`, `FailDoneLast` (đang tự chuyển), và mọi trạng thái ngoài màn trượt.
- Dòng cuối thẻ (`caption`, tuỳ trạng thái): `FailDone` → `practiceCardReturns`; `FailDoneLast`, `FailClaimed` →
  `practiceCardTomorrow`.
- `FailClaimed`: dấu đổi thành vòng 22 `textPrimary` có dấu tích trắng + `practiceClaimed` (**không** xanh — chỉ đạt
  thật mới dùng `success`); không có nút "Tôi đã nói đúng".

Mic tắt (đang chờ / đang phát mẫu / đã xong): 88, nền `track`, icon `textSecondary`, không vòng ngoài, `disabled`.
Mic bật: như `Practice` (nền `textPrimary`, vòng ngoài 10 `surfaceMuted`).

| Trạng thái | Artboard | Footer (chữ · mic) |
|---|---|---|
| Trượt vì hết giờ (tầng 2–3) | `FailTimeout` | `practiceTimeUp` · vòng thời gian 116 chỉ còn nền `track` + mic tắt bên trong. Loa nghỉ. |
| Trượt vì đã mở hết 3 gợi ý | `FailHints` | `practiceHintsUsedUp` · mic tắt. Loa nghỉ. (Ví dụ tầng 1.) |
| Đang phát âm mẫu | `FailModel` | `practicePlayingModel` · mic tắt. Loa **đang phát**. |
| Chờ nhắc lại | `FailRepeat` | `practiceHoldToRepeat` · mic bật. Loa nghỉ (bấm để nghe lại). **Chờ mãi**, không vòng thời gian, không tự chuyển; thoát bằng X (R-NHAC-1). |
| Đang nghe lần nhắc lại | `FailRepeatListening` | `practiceListening` · mic **đang nghe** (như `PracticeListening`, 2026-12-08.3). |
| Nhắc xong, chuyển thẻ (lần trượt 1–2 trong phiên) | `FailDone` | `practiceNextCard` · mic tắt. Tự chuyển thẻ (R-PHIEN-3). |
| Nhắc lại chưa khớp lần 1 | `FailRepeatMismatch` | `practiceRepeatMismatch` · mic tắt. Loa **đang phát** (phát mẫu lại), xong → `FailRepeat` (R-NHAC-3). |
| Nhắc xong, trượt lần 3 trong phiên | `FailDoneLast` | `practiceNextCard` · mic tắt. Thẻ rời phiên, sang ngày mai (R-PHIEN-5). |
| Đã bấm "Tôi đã nói đúng" | `FailClaimed` | `practiceNextCard` · mic tắt. Loa nghỉ. Tự chuyển thẻ; thẻ thành đạt nhờ gợi ý (R-CHAM-9, R-NHAC-4). |

Chuyển: trượt → (ngay) phát âm mẫu → chờ nhắc lại → giữ mic → thả →
- khớp (chứa từ đích, R-NHAC-2) → `FailDone` (hoặc `FailDoneLast` nếu là lần trượt thứ 3) → thẻ tiếp theo;
- không khớp lần 1 → `FailRepeatMismatch` → `FailRepeat`; không khớp lần 2 → chấp nhận → `FailDone` / `FailDoneLast`.
Bấm "Tôi đã nói đúng" ở bất kỳ trạng thái có nút → `FailClaimed` → thẻ tiếp theo.

### Hỏi cách đọc lần đầu (`PracticeReading*`) · 2026-12-08.8

Phiếu: `docs/phieu_thiet_ke/2026-12-08-tu-cho-vao-app.md` (mục 2). Luật: R-VAO-7.

- Chỉ với thẻ có nhiều cách đọc mà người học **chưa chọn** (`readingSource` ≠ `user`, có ≥ 2 cách đọc). Chỉ hỏi **sau khi
  đã hiện kết quả** (đạt hoặc trượt) — hỏi trước sẽ lộ đáp án. Hỏi một lần; chọn ở đây hay trong danh sách Từ chờ vào app
  đều lưu như nhau.
- Thẻ kết quả: thay dòng cách đọc dưới từ đích bằng khối (gap 8): `practiceReadingAsk` "Từ này đọc là" (`caption`) ·
  hàng nút chọn một (wrap, gap 8): mỗi cách đọc một nút cao 44, padding ngang 18, bo `pill`, chữ Noto Sans JP 17/500 —
  chưa chọn: nền `background`, viền 1 `border`; đã chọn: nền `textPrimary`, chữ `onPrimary`. Không có nút loa cho tới khi
  chọn xong (âm mẫu phụ thuộc cách đọc).
- Chưa chọn: **không tự chuyển thẻ**; dòng trên mic đổi thành `practiceReadingNeeded` "Chọn cách đọc để sang từ tiếp
  theo" (`caption` 500 `textPrimary`); mic tắt (nền `track`).
- Chọn xong: hiện `practiceReadingSaved` "Đã lưu, lần sau không hỏi nữa" (`caption`) dưới hàng nút, dòng trên mic về
  `practiceNextCard` "Đang chuyển sang từ tiếp theo…" rồi chuyển thẻ như thường.
- Chuyển động: đổi nút chọn #11; chuyển thẻ #2.
- **Khi trượt** (`FailReading*`, 2026-12-08.9; phiếu `docs/phieu_thiet_ke/2026-12-08-hoi-cach-doc-khi-truot.md`): hỏi
  **ngay khi hiện kết quả trượt, trước khi phát âm mẫu** (âm mẫu và câu nhắc lại phụ thuộc cách đọc). Thẻ trượt: từ đích
  (không dòng cách đọc) · khối hỏi như trên · dòng "Chưa đạt" + "Tôi đã nói đúng".
  - Đang hỏi: **không** có nút loa, chưa phát mẫu; mic tắt; dòng trên mic `practiceReadingNeededFail` "Chọn cách đọc để
    nghe âm mẫu" (`caption` 500 `textPrimary`); "Tôi đã nói đúng" vẫn bấm được (R-CHAM-9) — bấm thì cách đọc chưa chọn,
    hỏi lại ở lần sau. Không tự chuyển, không giới hạn giờ (R-NHAC-1).
  - Chọn xong: `practiceReadingSaved` dưới hàng nút, nút loa hiện ở trạng thái đang phát, dòng trên mic
    `practicePlayingModel` "Đang phát âm mẫu…" → tiếp luồng Kết quả trượt như cũ (`FailRepeat` → `FailDone`).
  - Artboard: `FailReadingAsk` (tầng 1, 2 cách đọc), `FailReadingAskTimed` (tầng 2 hết giờ, 3 cách đọc), `FailReadingChosen`.
  - Chuyển động: đổi nút chọn #11; nút loa hiện #11 rồi #9 (đang phát).

### Tầng 3, thẻ không có tình huống (`TimedNoSituation*`) · 2026-12-08.8

Phiếu: `docs/phieu_thiet_ke/2026-12-08-tu-cho-vao-app.md` (mục 3). Luật: R-CHAM-1, R-CHAM-14, R-TANG-8.

- Khung như `Timed` (vòng thời gian 8 s). Nhãn `practicePromptNoSituation` "Nói một câu có từ" (thay
  `practicePromptSituation`), dưới là **nghĩa** ở cỡ chữ tình huống (24/600).
- Nói đúng từ đích mà chưa có từ nội dung khác, còn giờ (`TimedNoSituationShort`): dòng trên mic báo nhẹ
  `practiceNeedSentence` "Nói thành câu, thêm vài từ nữa" (`caption` 500 `textPrimary`, Motion #10); vòng thời gian chạy
  tiếp, giữ mic nói tiếp được. Hết giờ mà vẫn thiếu → như nói chưa đúng (Kết quả trượt).

## Icon ứng dụng và màn khởi động (`AppIcon`) · 2026-12-08.6

- Icon: chữ 話 (Noto Sans JP 700, `onPrimary`, cao 55 % cạnh, căn giữa quang học) trên nền `textPrimary` — cùng logo ở
  header Trang chủ. Không chữ Latin, không viền, không bóng. Bản gốc 1024 × 1024 trong `AppIcon`.
- iOS: hình vuông, hệ thống tự bo góc. Android adaptive: lớp nền `#1A1A1A` kín 108 dp, lớp trước chữ 話 trong vùng an toàn
  66 dp; **đơn sắc** (Android 13): chỉ hình chữ, hệ thống tô màu. Icon thông báo: hình chữ 話 trắng trong suốt nền.
- Kiểm cỡ nhỏ 60 / 40 / 29 / 20 — chữ vẫn đọc được.
- Màn khởi động: nền `background`, icon ~56 ở giữa, không chữ, không vòng xoay. Android 12+: API splash hệ thống với
  cùng nền và icon. Xong → Trang chủ bằng chuyển động #1 (`docs/components.md` → Chuyển động).
- Xuất file (phiên code): `flutter_launcher_icons` + `flutter_native_splash` từ một ảnh gốc 1024 dựng theo `AppIcon`.

## Cài đặt (`Settings`) · khay trên Trang chủ (2026-12-08.1)

SPEC §1 (chỉ 2 màn) → Cài đặt **không** là màn thứ ba mà là khay đáy phủ trên Trang chủ.

- Lớp phủ: Trang chủ giữ nguyên phía sau + phủ `scrim` toàn màn. Bấm lớp phủ / kéo xuống / X → đóng.
- Khay: nền `background`, bo trên `card` 20, đáy padding 34 (`s34`). Tay kéo 36 × 4 (`sheetHandle`), nền `border`, bo `pill`,
  cách đỉnh 8. Header (padding 4 8 8 20): tiêu đề `settingsTitle` (`brand`, 17/600) · nút Đóng 44 × 44 (icon X 22).
- Nội dung (đã chốt): **một dòng duy nhất** "Kết nối Anki" — cao tối thiểu 64, padding 0 16 0 20, gap 14: ô icon 40 × 40
  bo 12 nền `surfaceMuted` (icon thẻ 22) · cột (gap 2) `ankiTitle` (`button`, 16/500) + trạng thái (`caption`):
  `ankiStatusNotConnected` / `ankiStatusConnected` · chevron phải 20 `textSecondary`. Bấm → luồng **Kết nối Anki**.
- Chuỗi: `settingsTitle`, `ankiTitle`, `ankiStatusNotConnected`, `ankiStatusConnected`, `a11yClose`.
- Dòng thứ hai (2026-12-08.8) **"Từ chờ vào app"** ngay dưới "Kết nối Anki": cùng kiểu dòng (ô icon 40 với `AppIcons.list`)
  nhưng chỉ một dòng chữ `wordsTitle`, không có trạng thái, không có số đếm · chevron. Bấm → khay **Từ chờ vào app**.
- Không thêm mục nào khác ngoài phần **Phút luyện mỗi ngày** bên dưới (không thống kê, mục tiêu ngày… — SPEC §7).

### Phút luyện mỗi ngày (`SettingsMinutes*`) · 2026-12-08.7

Phiếu: `docs/phieu_thiet_ke/2026-12-08-phut-moi-ngay.md`. Luật: R-NGAN-1, R-NGAN-2, R-NGAN-3, SPEC §6a, §7.

- Vị trí: dưới dòng "Kết nối Anki", cách bằng đường kẻ 1 `border` (lề ngang 20, trên 8). Khối padding 20 20 4.
- Câu hỏi `dailyMinutesQuestion` (`button`, 16/500).
- Nhóm chọn một (radiogroup), cách câu hỏi 14: lưới 3 cột gap 8, sáu nút `dailyMinutesOption` cho 10 / 15 / 20 / 30 /
  45 / 60. Nút cao 44 (`touchMin`), bo `pill`, chữ `button`; **đang chọn**: nền `textPrimary`, chữ `onPrimary`;
  **chưa chọn**: nền `background`, viền 1 `border`, chữ `textPrimary`. Mặc định 20 (R-NGAN-1). Bấm là lưu ngay, không có
  nút Lưu.
- Dòng ước lượng (cách lưới 14, `caption`, lh 20, aria-live polite) — chỉ "≈ N từ mới mỗi ngày", **không** có
  "Đợt 1 xong khoảng <ngày>" (người dùng bỏ nửa sau, 2026-12-08). N tính theo R-NGAN-2 với giá trị đang chọn:
  - N ≥ 1 → `dailyMinutesEstimate`.
  - N = 0 (thẻ đến hạn dùng hết ngân sách) → `dailyMinutesNoNew` "Chỉ đủ thời gian ôn từ đến hạn". Thẻ đến hạn vẫn hiện
    đủ (R-NGAN-3) — không báo lỗi, không gợi ý tăng phút.
  - Vừa đổi khác giá trị đang có hiệu lực hôm nay → thêm sau dòng ước lượng " · " + `dailyMinutesNextDay` "Áp dụng từ
    ngày mai" (màu `textPrimary`). Chọn lại đúng giá trị đang có hiệu lực → bỏ phần này.
  - Chưa kết nối Anki → **ẩn** dòng ước lượng (chưa có thẻ để tính); vẫn chọn phút được.
- Artboard: `SettingsMinutes` (mặc định 20), `SettingsMinutesChanged` (vừa đổi sang 30), `SettingsMinutesNoNew`
  (N = 0), `SettingsMinutesNoAnki` (chưa kết nối). Số N trên artboard là ví dụ.
- Chuyển động: khay #8; đổi nút chọn và đổi chữ dòng ước lượng #11 (mờ chéo `fast`). Giảm chuyển động: giữ nguyên (đã
  chỉ là mờ).
- Chuỗi: `dailyMinutesQuestion`, `dailyMinutesOption`, `dailyMinutesEstimate`, `dailyMinutesNoNew`,
  `dailyMinutesNextDay`.

## Từ chờ vào app (`Words*`) · khay cao trên Trang chủ (2026-12-08.8)

Phiếu: `docs/phieu_thiet_ke/2026-12-08-tu-cho-vao-app.md` (mục 1, 2). Luật: R-VAO-2, R-VAO-7, R-VAO-8, R-VAO-9, SPEC §3, §7.
Mở từ dòng "Từ chờ vào app" trong khay Cài đặt (`SettingsWords`).

- Khung: khay cao như Kết nối Anki (từ y = 59, `scrim`, tay kéo, header tiêu đề `wordsTitle` + nút Đóng). Thân padding
  8 20 0, cuộn dọc.
- **Tab** (`role=tablist`): nền `track`, bo `pill`, padding 4; 3 tab co theo chữ, cao 36, padding ngang 12, chữ 14/500:
  đang chọn nền `textPrimary` chữ `onPrimary`; chưa chọn nền trong suốt chữ `textSecondary`. Tab: `wordsTabQueue` "Đang
  chờ" · `wordsTabInApp` "Đã vào app" · `wordsTabMissing` "Thiếu tình huống". Không có số đếm trên tab.
- Dòng hướng dẫn dưới tab (`caption`, lh 1.5, cách trên 12): `wordsQueueIntro` · `wordsInAppIntro` · `wordsMissingIntro`.
- **Dòng từ** (cao ≥ 60, gap 12, viền dưới `border`): ô tích tròn 22 (như danh sách deck) · cột (gap 2): từ (Noto Sans
  JP 17/500, `lang="ja"`) + nghĩa (`caption`) · (tuỳ) nút chữ `wordsPickReading` "Chọn cách đọc" (14/500 gạch chân, cao
  44). Bỏ chọn: ô tích rỗng, chữ từ `textSecondary`; dòng **giữ nguyên chỗ** để chọn lại. Bấm cả dòng = đổi chọn, lưu
  ngay. Không hiện tầng, số lượt, tỉ lệ (SPEC §7).
- Tab **Đang chờ**: thẻ đủ điều kiện chưa vào app, theo thứ tự sẽ vào app (R-VAO-2), mặc định đều chọn (R-VAO-8).
- Tab **Đã vào app**: thẻ đã vào app, bỏ chọn → không ra khi luyện, tiến độ giữ; chọn lại → luyện tiếp (R-VAO-8).
- Tab **Thiếu tình huống**: thẻ (đang chờ lẫn đã vào app) chưa có tình huống, theo thứ tự R-VAO-9; dòng **không có ô
  tích**, không có nút sửa — chỉ để biết.
- Trống: khối thông báo (vòng 64 `surfaceMuted`) — Đang chờ: icon `cards`, `wordsQueueEmptyTitle` + `wordsQueueEmptyBody`;
  Thiếu tình huống: icon `check`, `wordsMissingEmptyTitle`. Đã vào app (không vẽ riêng): như Đang chờ trống, icon `cards`,
  chỉ tiêu đề `wordsInAppEmptyTitle`.
- Chưa kết nối Anki (`WordsNotConnected`): không có tab; khối thông báo icon `cards`, `wordsNotConnectedTitle` +
  `wordsNotConnectedBody`; nút chính `ankiTitle` "Kết nối Anki" (cao 52, đáy padding 34) → luồng Kết nối Anki.
- **Chọn cách đọc** (`WordsReadingPick`): bấm "Chọn cách đọc" → khay con (từ y = 120, `scrim` thứ hai): tiêu đề
  `readingPickTitle` · từ (Noto 32/500) + nghĩa (15 `textSecondary`) · `readingPickBody` (`caption`) · danh sách chọn một:
  mỗi cách đọc một dòng cao ≥ 56 (vòng 22 · kana Noto 20/500 · cách đang dùng tạm ghi `readingPickCurrent` "đang dùng
  tạm" `caption`). Bấm một dòng → lưu (`readingSource` = `user`), đóng khay con, dòng từ bỏ nút "Chọn cách đọc".
- Chuyển động: khay #8 (khay con cũng vậy); đổi tab, bật/tắt ô tích #11 (mờ chéo `fast`, nội dung tab mới mờ vào, không
  trượt ngang).

## Kết nối Anki (`Anki*`) · khay cao trên Trang chủ (2026-12-08.1)

Phiếu: `docs/phieu_thiet_ke/2026-12-07-ket-noi-anki.md`. Luật: R-VAO-1, R-VAO-3, R-VAO-5, R-VAO-6, R-TANG-8, SPEC §1, §7.
Mở từ khay Cài đặt (và sau này từ Trang chủ khi chưa kết nối — phiếu Trang chủ trống).

### Khung chung

- Lớp phủ như Cài đặt (Trang chủ + `scrim`). Khay từ y = 59 (`sheetTop`, 2026-12-08.10; trước là 48) tới đáy, nền `background`, bo trên `card` 20.
- Tay kéo 36 × 4 như Cài đặt. Header (padding 4 8 8 20, space-between): cột (gap 2) tiêu đề `ankiTitle` (`brand`) +
  (tuỳ) dòng bước (`caption`): `ankiStepDecks` "Bước 1/2 · Chọn deck" / `ankiStepFields` "Bước 2/2 · Ghép trường" ·
  nút Đóng 44 × 44. Đóng giữa chừng → không lưu gì.
- Thân: padding 8 20 24, gap 16, cuộn dọc.
- Footer (khi có nút): viền trên 1 `border`, padding 12 20 34, cột gap 8: **nút chính** cao 52 (`button`), bo `pill`, nền
  `textPrimary`, chữ `onPrimary` (`button`, 16/500); **tắt**: nền `track`, chữ `textSecondary`. Dưới nút chính có thể có
  **nút chữ** (như "Tôi đã nói đúng": `caption`, gạch chân cách 3, cao 44).
- **Khối thông báo** (các trạng thái chặn): căn giữa, gap 16, padding 0 8 40: vòng icon 64 (`messageIcon`) nền `surfaceMuted`,
  icon 28 nét 1.8 · tiêu đề (`situation`, 24/600) · mô tả (`body`, 15, lh 1.5, `textSecondary`).
- **Không** có nút "Đồng bộ" ở bất kỳ đâu (R-VAO-3). **Không** hiện số thẻ đã nhập / số thẻ mỗi deck (SPEC §7).
- Không dùng `success*`: dấu "đã kết nối", lỗi, cảnh báo đều đen/xám.

### Trạng thái

| Trạng thái | Artboard | Thân | Footer |
|---|---|---|---|
| Khay Cài đặt | `Settings` | dòng Kết nối Anki (xem mục Cài đặt) | — |
| Chưa cài AnkiDroid (Android) | `AnkiNotInstalled` | thông báo, icon thẻ: `ankiNotInstalledTitle`, `ankiNotInstalledBody` | `ankiOpenPlayStore` (mở trang AnkiDroid trên Google Play) · nút chữ `ankiCheckAgain` (kiểm tra lại) |
| iOS | `AnkiIos` | thông báo, icon điện thoại: `ankiIosTitle`, `ankiIosBody` | `ankiGotIt` (đóng khay) |
| Chưa cấp quyền | `AnkiPermission` | thông báo, icon khoá: `ankiPermissionTitle`, `ankiPermissionBody` | `ankiAllow` → hộp thoại quyền hệ thống |
| Đã từ chối quyền | `AnkiPermissionDenied` | thông báo, icon khoá: `ankiDeniedTitle`, `ankiDeniedBody` | `ankiOpenAppSettings` (mở cài đặt ứng dụng của hệ thống) · nút chữ `ankiRetry` |
| Đang tải deck / note type | `AnkiLoading` | vòng xoay 32 (nền `track` nét 3, cung 1/4 `textPrimary`) + `ankiLoading` (`caption`), căn giữa, `role="status"`. Header có dòng bước 1/2 | — |
| Đọc AnkiDroid lỗi | `AnkiError` | thông báo, icon cảnh báo: `ankiErrorTitle`, `ankiErrorBody` | `ankiRetry` |
| Chọn deck — chưa chọn | `AnkiDecksEmpty` | `ankiDecksIntro` (`body`) + danh sách deck | `ankiContinue` **tắt** |
| Chọn deck — đã chọn vài deck | `AnkiDecks` | như trên, có deck đã tích | `ankiContinue` bật → bước 2 |
| Ghép trường — một note type, đoán sẵn | `AnkiMapping` | `ankiGuessed` · dòng `ankiNoteType` (`caption`, tên note type `label`) · 4 ô chọn trường · `ankiSituationsNote` · thẻ mẫu | `ankiSave` → lưu, chuyển `AnkiConnected` |
| Ghép trường — nhiều note type | `AnkiMappingMulti` | tab note type · `ankiGuessed` · 4 ô · ghi chú · thẻ mẫu. Ví dụ tình huống lấy từ 3 trường | `ankiSave` |
| Ghép trường — thiếu ô bắt buộc | `AnkiMappingMissing` | tab (note type đang xem: "· chưa ghép") · khối cảnh báo `ankiUnmappedWarning` · ô `ankiFieldMeaning` báo lỗi | `ankiSave` **vẫn bật** (đã chốt): lưu được, thẻ của note type chưa ghép đủ không vào app (R-VAO-5) |
| Chọn trường cho Tình huống | `AnkiFieldPicker` | khay con (từ y = 120) phủ trên bước ghép + `scrim`: tiêu đề `ankiPickerTitle` + dòng note type (`ankiNoteType`) · `ankiPickerSituationsHint` · danh sách trường **chọn nhiều** | `ankiDone` |
| Đã kết nối | `AnkiConnected` | dấu đã kết nối · khối Deck · khối Cách ghép · 2 dòng thông tin | — (đóng bằng X) |

### Phần tử

- **Danh sách deck** (`role="group"`): mỗi dòng `role="checkbox"`, cao tối thiểu 52 (`listRow`), gap 12, viền dưới 1 `border`:
  ô tích tròn 22 (`badge`) · tên deck (`body` cỡ 15, màu `textPrimary`) + (tuỳ) dòng phụ (`caption`).
  - Tên `Cha::Con` hiện dạng cây: deck con thụt 34 (`s34`), chỉ hiện phần tên con. Thứ tự như AnkiDroid.
  - Ô tích: **chưa chọn** — viền 1.5 `border`, nền trong; **đã chọn** — nền `textPrimary`, dấu tích `onPrimary` 14 nét 2.5;
    **gồm theo cha** — nền `track`, dấu tích `textSecondary`, tên `textSecondary`, `aria-disabled` (không bỏ chọn riêng được).
  - Deck cha đã chọn có dòng phụ `ankiDeckChildren` ("Gồm 3 deck con" — đếm deck, không phải số thẻ).
- **Tab note type** (`role="tablist"`, chỉ khi ≥ 2 note type trong các deck đã chọn): nút cao 44, padding 0 16, bo `pill`, chữ
  15/500; chọn: nền `textPrimary`, chữ `onPrimary`; chưa chọn: nền `background`, viền 1 `border`. Note type chưa ghép đủ:
  thêm " · `ankiNoteTypeUnmapped`" (chữ 400, mờ 75%). Cuộn ngang nếu tràn.
- **Ô chọn trường** (gap 6): nhãn (`label`, 14/500) — ô không bắt buộc thêm ` ankiOptional` (`textSecondary`, 400) ·
  nút chọn cao tối thiểu 48, padding 8 12 8 14, bo `field` 12, nền `surface`, chevron xuống 18 `textSecondary`.
  - Có giá trị: tên trường Anki (15, `textPrimary`). Trống: `ankiChooseField` (`textSecondary`).
  - **Lỗi** (ô bắt buộc trống khi note type đang ghép dở): viền 1.5 `textPrimary` + dòng dưới (icon cảnh báo 16 + `ankiFieldRequired`, 14/500).
  - 4 ô theo thứ tự: `ankiFieldTarget` (bắt buộc) · `ankiFieldMeaning` (bắt buộc) · `ankiFieldReading` (không bắt buộc) ·
    `ankiFieldSituations` (không bắt buộc, **chọn nhiều**: giá trị là các chip cao 28, padding 0 10, bo `pill`, nền
    `background`, viền 1 `border`, chữ 14, gap 6, xuống dòng khi tràn).
  - Bấm ô 1 trường → khay con chọn **một** trường (như `AnkiFieldPicker` nhưng ô tích là chọn một, chọn xong tự đóng).
    Bấm ô Tình huống → `AnkiFieldPicker` (chọn nhiều, nút `ankiDone`).
- **Ghi chú tình huống** (`ankiSituationsNote`, `caption` 14, lh 1.5) ngay dưới ô Tình huống; cụm "lên tầng 3" in
  `textPrimary` 500 (R-TANG-8, R-VAO-6; câu sửa 2026-12-08.8 theo luật mới: thiếu tình huống vẫn lên tầng 3).
- **Thẻ mẫu** (`aria-label` = `ankiPreviewLabel`): nền `surface`, bo `card` 20, padding 18, gap 8: `ankiPreviewLabel` (`caption`) ·
  từ đích (Noto Sans JP 24/500, lh 1.3) + cách đọc (Noto Sans JP 15 `textSecondary`) cùng hàng, canh baseline, gap 10 ·
  nghĩa (15/500) · danh sách tình huống đánh số (14, lh 1.5, `textSecondary`). Lấy **một thẻ thật** trong deck đã chọn của note
  type đang xem, theo cách ghép hiện tại; đổi ô → thẻ mẫu đổi ngay. Đã bỏ thẻ HTML (R-VAO-5).
- **Khối cảnh báo** (`role="note"`): nền `surface`, bo 12, padding 12 14, gap 10: icon cảnh báo 18 + chữ 14 lh 1.5 `textPrimary`.
- **Dòng trường trong `AnkiFieldPicker`**: như dòng deck, cao tối thiểu 56: ô tích · tên trường (15) + giá trị mẫu của thẻ mẫu
  (`caption`, một dòng, cắt "…"; trường trống hiện `ankiFieldEmptySample`).
- **`AnkiConnected`**: dòng đầu (gap 8): vòng 22 `textPrimary` dấu tích trắng + `ankiConnected` (`bodyStrong`). Hai khối
  (gap 8, viền dưới 1 `border`, đệm dưới 16): hàng tiêu đề (`ankiDecksHeading` / `ankiMappingHeading`, 14/500 `textSecondary`)
  + nút chữ bên phải `ankiChangeDecks` / `ankiChangeMapping` (15/500 `textPrimary`, gạch chân, cao 44) → về bước 1 / bước 2
  với lựa chọn hiện tại · các dòng (15, lh 1.5): tên deck (+ ` ankiIncludesChildren` xám) / "`<note type>` · `<các trường>`"
  (phần trường `textSecondary`; chưa ghép → `ankiNoteTypeUnmapped`). Cuối: 2 dòng thông tin (icon 18 + `caption`):
  `ankiAutoSync` (icon đồng bộ), `ankiMatureOnly` (icon thẻ, R-VAO-1).

### Chuyển

`Settings` → (kiểm tra) → `AnkiIos` (iOS) · `AnkiNotInstalled` · `AnkiPermission` · `AnkiLoading` → `AnkiDecksEmpty` (lần đầu)
hoặc `AnkiConnected` (đã kết nối). `AnkiPermission` → hộp thoại hệ thống → cho phép: `AnkiLoading`; từ chối: `AnkiPermissionDenied`.
`AnkiDecks` → `ankiContinue` → `AnkiLoading` (đọc note type) → `AnkiMapping` / `AnkiMappingMulti` → `ankiSave` → `AnkiConnected`.
Đọc lỗi ở bất kỳ bước → `AnkiError` → `ankiRetry` → bước đó. Sau khi lưu, đồng bộ chạy ngầm (R-VAO-3); khay không chờ.

Chuỗi: `ankiTitle`, `ankiStepDecks`, `ankiStepFields`, `ankiNotInstalledTitle`, `ankiNotInstalledBody`, `ankiOpenPlayStore`,
`ankiCheckAgain`, `ankiIosTitle`, `ankiIosBody`, `ankiGotIt`, `ankiPermissionTitle`, `ankiPermissionBody`, `ankiAllow`,
`ankiDeniedTitle`, `ankiDeniedBody`, `ankiOpenAppSettings`, `ankiRetry`, `ankiLoading`, `ankiErrorTitle`, `ankiErrorBody`,
`ankiDecksIntro`, `ankiDeckChildren`, `ankiContinue`, `ankiGuessed`, `ankiNoteType`, `ankiFieldTarget`, `ankiFieldMeaning`,
`ankiFieldReading`, `ankiFieldSituations`, `ankiOptional`, `ankiChooseField`, `ankiFieldRequired`, `ankiSituationsNote`,
`ankiPreviewLabel`, `ankiSave`, `ankiNoteTypeUnmapped`, `ankiUnmappedWarning`, `ankiPickerTitle`, `ankiPickerSituationsHint`,
`ankiDone`, `ankiFieldEmptySample`, `ankiConnected`, `ankiDecksHeading`, `ankiMappingHeading`, `ankiChangeDecks`,
`ankiChangeMapping`, `ankiIncludesChildren`, `ankiAutoSync`, `ankiMatureOnly`, `a11yClose`.
