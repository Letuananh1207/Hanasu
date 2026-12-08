# Widget dùng lại

Nguồn: `design/source/*.dc.html`, `design/DESIGN.md`. Cột "Code" điền khi đã áp.

| Widget | Biến thể / trạng thái | Token | Dùng ở | Code |
|---|---|---|---|---|
| Nút mic | lớn 96 (Trang chủ) · 88 (Luyện); có/không vòng ngoài 10 `surfaceMuted`; icon mic 34 / 32, nét 1.8; **tắt**: nền `track`, icon `textSecondary`, không vòng ngoài (Trang chủ: nhãn "Bắt đầu" cũng `textSecondary`); **đang nghe** (tầng 1, nhắc lại): vòng trong 10 `track` + vòng ngoài tới 22 `surfaceMuted`, co giãn theo âm lượng | `textPrimary`, `onPrimary`, `track`, `textSecondary`, `micHome`, `micPractice`, `micRing`, `micRingListening` | Main, HomeEmpty, HomeSyncing, Practice, PracticeListening, PracticeRecognizing, Timed, Sentence, Fail*, Hint*, Session* | — |
| Vòng thời gian | đường kính 116, nét 4, nền `track`, phần còn lại `textPrimary`, đầu nét tròn, từ đỉnh theo chiều kim đồng hồ, không số | `timerRing`, `timerStroke` | Timed | — |
| Thanh tiến độ | cao 4, bo `pill`, nền `track`, phần đã làm `textPrimary` | `progressHeight` | header Luyện | — |
| Nút icon header | 44 × 44, bo 12, icon 22 | `touchMin`, `iconButton`, `iconHeader` | Đóng (X), Cài đặt (ba chấm) | — |
| Nút Gợi ý | cao 44, padding ngang 20, bo `pill`, icon bóng đèn 18 nét 1.7 + chữ `bodyStrong`, nền trong suốt; chữ "Gợi ý" / "Gợi ý tiếp" / "Hết gợi ý"; **tắt**: `textSecondary` | `iconHint` | Luyện | — |
| Thẻ gợi ý | nền `surface`, bo 20, padding 4 18; 3 hàng cao ≥ 48 (nhãn `caption` · giá trị), viền giữa `border`; mức chưa mở: nhãn mờ 60% + vạch 32 × 8 `track` | `card`, `track` | Hint* | — |
| Thẻ kết quả | nền `surface`, bo 20, padding 18; câu `sentenceJa` + tô sáng từ đích; dấu Đạt | `card`, `mark`, `success*` | Sentence | — |
| Dấu Đạt | vòng 22 `success`, dấu tích trắng 14 nét 2.5 + "Đạt" | `badge`, `success` | Sentence | — |
| Thẻ kết quả trượt | nền `surface`, bo 20, padding 18, gap 12; từ đích `targetJa` + cách đọc + nút loa; dấu Chưa đạt / Đã ghi nhận + (tuỳ) nút "Tôi đã nói đúng"; (tuỳ) dòng "gặp lại trong phiên" / "gặp lại vào ngày mai" | `card`, `targetJa`, `badge` | FailTimeout … FailDone | — |
| Dấu Chưa đạt | vòng 22 `textPrimary`, gạch ngang trắng 14 nét 2.5 + "Chưa đạt" (`bodyStrong`); không màu. Biến thể **Đã ghi nhận**: dấu tích trắng thay gạch ngang | `badge`, `textPrimary`, `onPrimary` | Fail*, FailClaimed | — |
| Nút chữ "Tôi đã nói đúng" | chữ `caption` (14, `textSecondary`), gạch chân cách 3, không nền/viền, cao 44; chỉ trên màn trượt (R-CHAM-9) | `touchMin`, `textSecondary` | FailTimeout, FailHints, FailModel, FailRepeat, FailRepeatMismatch | — |
| Nút loa (nghe lại âm mẫu) | 44 × 44 bo `pill`, icon loa 22 nét 1.8; đang phát: nền `textPrimary`, icon `onPrimary`; nghỉ: nền `background`, viền 1 `border`; **không có giọng đọc**: nền `track`, icon loa gạch `textSecondary`, tắt | `touchMin`, `iconHeader`, `border` | Fail* | — |
| Khay đáy (sheet) | phủ trên Trang chủ hoặc màn Luyện + `scrim`; nền `background`, bo trên `card` 20; tay kéo 36 × 4 `border`; header tiêu đề `brand` + (tuỳ) dòng phụ `caption` + nút Đóng 44; **thấp** (Cài đặt, cao theo nội dung) · **cao** (từ y = 59 tới đáy) · **con** (từ y = 120, phủ trên khay cao) | `scrim`, `card`, `sheetHandle`, `sheetTop` | Settings, SettingsMinutes*, SettingsWords, Words*, Anki*, MicDenied, MicBlocked, SttMissing, SttNotSelected, SttNoService, VoiceMissing | — |
| Nút chính | cao 52, rộng hết khay (trong khay) hoặc **vừa chữ** padding ngang 28 (Trang chủ), bo `pill`, nền `textPrimary`, chữ `onPrimary` (`button`); tắt: nền `track`, chữ `textSecondary` | `buttonHeight`, `button` | Anki*, HomeNotConnected, HomeReadError, SessionDone | — |
| Nút chữ | `caption` gạch chân cách 3, không nền/viền, cao 44 (cùng kiểu "Tôi đã nói đúng"); biến thể đậm 15/500 `textPrimary` ("Đổi deck") | `touchMin` | Fail*, Anki* | — |
| Khối thông báo | căn giữa, gap 16: vòng icon 64 `surfaceMuted` + icon 28 · tiêu đề `situation` · mô tả `body` | `messageIcon` | AnkiNotInstalled, AnkiIos, AnkiPermission*, AnkiError, HomeNotConnected, HomeReadError, SessionDone (biến thể nền `textPrimary`, dấu tích trắng), Mic*, SttMissing, SttNotSelected, SttNoService, VoiceMissing | — |
| Dòng chọn (checkbox tròn) | cao ≥ 52, gap 12, viền dưới `border`; ô tích tròn 22: chưa chọn (viền 1.5 `border`) · đã chọn (nền `textPrimary`, tích trắng) · gồm theo cha (nền `track`, tích `textSecondary`, tắt); thụt 34 cho deck con | `badge`, `listRow`, `s34` | AnkiDecks*, AnkiFieldPicker | — |
| Ô chọn trường | nhãn `label` + nút cao ≥ 48 bo `field` 12 nền `surface` + chevron 18; trống / có giá trị / chip (chọn nhiều) / lỗi (viền 1.5 `textPrimary` + dòng lỗi) | `field`, `label` | AnkiMapping* | — |
| Tab note type | cao 44 bo `pill`; chọn: nền `textPrimary`; chưa: viền `border` | `touchMin` | AnkiMappingMulti, AnkiMappingMissing | — |
| Tab trong khay | nền `track` bo `pill` padding 4; tab cao 36 co theo chữ, padding 0 12, 14/500; chọn: nền `textPrimary` chữ `onPrimary`; chưa: trong suốt, chữ `textSecondary` | `pill` | Words* | — |
| Dòng từ | cao ≥ 60, gap 12, viền dưới `border`: ô tích tròn 22 (như Dòng chọn; bỏ chọn → chữ từ `textSecondary`) · từ Noto 17/500 + nghĩa `caption` · (tuỳ) nút chữ "Chọn cách đọc"; biến thể không ô tích (Thiếu tình huống) | `badge`, `listRow` | Words* | — |
| Nút chọn cách đọc | cùng kiểu Nút chọn phút nhưng co theo chữ (padding 0 18), chữ Noto Sans JP 17/500 | `touchMin`, `pill` | PracticeReading* | — |
| Nút chọn phút (chọn một) | cùng kiểu Tab note type, xếp lưới 3 cột gap 8; chọn: nền `textPrimary` chữ `onPrimary`; chưa: nền `background` viền 1 `border`; chữ `button` | `touchMin`, `pill` | SettingsMinutes* | — |
| Thẻ mẫu | nền `surface`, bo 20, padding 18, gap 8: từ đích 24 + cách đọc · nghĩa · tình huống đánh số | `card` | AnkiMapping, AnkiMappingMulti | — |
| Khối cảnh báo | nền `surface`, bo 12, padding 12 14, icon cảnh báo 18 + chữ 14 | `field` | AnkiMappingMissing | — |
| Vòng xoay tải | 32, nền `track` nét 3 + cung 1/4 `textPrimary` | `track` | AnkiLoading, HomeSyncing | — |
| Dải báo lỗi đồng bộ | dưới đáy Trang chủ, cao ≥ 44, bo `field`, nền `surface`: icon cảnh báo 18 + chữ 14 + chevron 18; bấm được | `field`, `touchMin` | HomeSyncFailed | — |
| Danh sách bước | `ol` đánh số, chữ 15 lh 1.5 `textPrimary`, gap 6, căn trái; tên mục cài đặt in 500 | — | MicBlocked, SttMissing, SttNotSelected, SttNoService, VoiceMissing | — |
| Báo nhẹ trên mic | thay dòng `caption` trên mic trong 3 giây: icon sóng 16 + chữ 14/500 `textPrimary`, `role="status"` | — | PracticeNotHeard, TimedNotHeard, (FailRepeat) | — |
| Logo | 32 × 32 bo 9, nền `textPrimary`, chữ 話 | `logo` | Main | — |

## Khung máy (2026-12-08.10) · artboard `Layout`

Mọi artboard màn có thanh trạng thái (cao 47: giờ 9:41 15/600 · 4 vạch sóng · pin) và thanh home (134 × 5 bo `pill`,
cách đáy 8) — `aria-hidden`, `data-device`, **không** phải widget / icon của app (Flutter: không vẽ, dùng `SafeArea`).
Mốc bố cục: `design/DESIGN.md` → Bố cục.

## Icon (2026-12-08.6) · artboard `Icons`

Một kiểu duy nhất: lưới 24, nét **1.8**, đầu và góc nét tròn, không tô, màu = màu chữ (`currentColor`). Cỡ: 16 (trong
dòng chữ, báo nhẹ) · 18 (nút Gợi ý, chevron, khối cảnh báo) · 22 (header, nút loa) · 28 (khối thông báo) · 32–34 (mic).
Ngoại lệ: dấu tích / gạch ngang 14 trong vòng 22 (`badge`) dùng nét 2.5.

| `AppIcons.` | Hình | Gần với Lucide | Dùng ở |
|---|---|---|---|
| `mic` | mic | `Mic` | nút mic |
| `micOff` | mic gạch | `MicOff` | MicDenied, MicBlocked |
| `audioLines` | 5 vạch sóng | `AudioLines` | báo nhẹ "chưa nghe rõ", SttMissing, SttNotSelected, SttNoService |
| `volume` | loa + 2 sóng | `Volume2` | nút loa nghe lại |
| `volumeOff` | loa + × | `VolumeX` | không có giọng đọc |
| `hint` | bóng đèn | `Lightbulb` | nút Gợi ý |
| `close` | X | `X` | Đóng màn / khay |
| `more` | ba chấm ngang | `Ellipsis` | Cài đặt |
| `check` | dấu tích `M5 12l5 5L19 7` | `Check` | Đạt, đã chọn, Đã ghi nhận |
| `minus` | gạch ngang | `Minus` | Chưa đạt |
| `chevronRight` | › | `ChevronRight` | dòng mở tiếp |
| `chevronDown` | ⌄ | `ChevronDown` | ô chọn trường |
| `cards` | hai thẻ chồng | `Copy` | Anki, deck |
| `sync` | hai mũi tên vòng | `RefreshCw` | đồng bộ lại |
| `alert` | vòng tròn + chấm than | `CircleAlert` | lỗi, thiếu ô |
| `lock` | khoá | `Lock` | quyền AnkiDroid |
| `phone` | điện thoại | `Smartphone` | iOS chưa hỗ trợ |
| `list` | 3 dòng có chấm đầu dòng | `List` | dòng "Từ chờ vào app" trong Cài đặt (2026-12-08.8) |

Đường nét SVG chuẩn nằm trong `design/source/Icons.dc.html`. Flutter: dùng đúng SVG này (vd. `flutter_svg`, tô theo
màu chữ) thay vì gói icon có sẵn — Lucide trong Flutter nét 2, dày hơn thiết kế. Vòng xoay tải (32, nét 3) là widget
riêng, không thuộc bộ icon.

## Chuyển động (2026-12-08.6) · artboard `Motion`

Token `motion.*` (`design/tokens/design_tokens.json`): `fast` 150 ms · `base` 250 ms · `slow` 300 ms · vào `easeOut`
cubic-bezier(0.2, 0, 0, 1) · ra `easeIn` cubic-bezier(0.3, 0, 1, 1) · trượt `shift` 8 / `shiftCard` 16.

| # | Chỗ | Chuyển động |
|---|---|---|
| 1 | Chuyển màn Trang chủ ↔ Luyện, màn khởi động → Trang chủ | mờ qua: màn cũ mờ 100 ms; màn mới mờ vào + trượt lên `shift` 200 ms `easeOut` |
| 2 | Chuyển thẻ | đề cũ mờ + lùi trái `shiftCard` `fast` `easeIn`; đề mới vào từ phải `shiftCard` `base` `easeOut`; thanh tiến độ dài ra `base` |
| 3 | Nhấn giữ mic | nhấn: scale 0.94 trong 100 ms; thả: về 1.0 `fast` |
| 4 | Đang nghe | vòng ngoài co giãn tới `micRingListening` theo âm lượng thật, làm mượt 80 ms; im lặng = mức nhỏ nhất, không "thở" giả |
| 5 | Vòng thời gian | tuyến tính theo giờ thật (3 s / 8 s), không easing, không đổi màu / nhấp nháy ở giây cuối |
| 6 | Hiện kết quả | thẻ kết quả mờ vào + lên `shift`, `base` `easeOut`. Đạt: vòng `success` scale 0.6 → 1 trong 200 ms rồi vẽ dấu tích `fast`. Chưa đạt / Đã ghi nhận: chỉ mờ vào, không rung lắc |
| 7 | Mở gợi ý | vạch xám mờ đi, chữ mờ vào tại chỗ 200 ms; thẻ gợi ý không đổi chiều cao |
| 8 | Khay đáy | mở: trượt lên `slow` `easeOut`, `scrim` mờ vào 200 ms; đóng: trượt xuống 200 ms `easeIn`; kéo xuống quá 1/3 thì đóng |
| 9 | Loa đang phát · đang tải | loa: hai sóng sáng lần lượt, chu kỳ 900 ms, chỉ khi đang phát; vòng xoay tải: 900 ms tuyến tính, chỉ hiện nếu chờ quá 400 ms |
| 10 | Báo nhẹ trên mic | mờ chéo `fast`, giữ 3 s, mờ về 200 ms |
| 11 | Đổi lựa chọn (nút chọn phút, dòng ước lượng, tab và ô tích Từ chờ vào app, nút chọn cách đọc) | nền / chữ nút và chữ dòng ước lượng mờ chéo `fast`; không trượt, không đổi chiều cao khay đột ngột (dòng giữ chỗ 20) |

**Giảm chuyển động** (cài đặt máy): bỏ mọi trượt / scale / vẽ dấu tích, chỉ mờ `fast`; vòng mic đang nghe giữ ở 22;
vòng thời gian vẫn chạy (là thông tin).

**Rung máy (haptic)** chỉ 3 lúc: bắt đầu nghe (nhẹ) · thả mic (nhẹ) · Đạt (thành công). Không rung khi trượt, chuyển
thẻ, bấm nút khác.

**Không dùng**: pháo hoa / sao / điểm bay / âm thanh mừng khi đạt (SPEC §7); rung lắc hay chữ đỏ khi trượt; nảy (spring
vượt đích), xoay, lật thẻ 3D, parallax; mic "thở" khi im lặng; đổi màu vòng thời gian ở giây cuối.
