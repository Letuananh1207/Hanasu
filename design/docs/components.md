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
| Khay đáy (sheet) | phủ trên Trang chủ hoặc màn Luyện + `scrim`; nền `background`, bo trên `card` 20; tay kéo 36 × 4 `border`; header tiêu đề `brand` + (tuỳ) dòng phụ `caption` + nút Đóng 44; **thấp** (Cài đặt, cao theo nội dung) · **cao** (từ y = 48 tới đáy) · **con** (từ y = 120, phủ trên khay cao) | `scrim`, `card`, `sheetHandle`, `sheetTop` | Settings, Anki*, MicDenied, MicBlocked, SttMissing, VoiceMissing | — |
| Nút chính | cao 52, rộng hết khay (trong khay) hoặc **vừa chữ** padding ngang 28 (Trang chủ), bo `pill`, nền `textPrimary`, chữ `onPrimary` (`button`); tắt: nền `track`, chữ `textSecondary` | `buttonHeight`, `button` | Anki*, HomeNotConnected, HomeReadError, SessionDone | — |
| Nút chữ | `caption` gạch chân cách 3, không nền/viền, cao 44 (cùng kiểu "Tôi đã nói đúng"); biến thể đậm 15/500 `textPrimary` ("Đổi deck") | `touchMin` | Fail*, Anki* | — |
| Khối thông báo | căn giữa, gap 16: vòng icon 64 `surfaceMuted` + icon 28 · tiêu đề `situation` · mô tả `body` | `messageIcon` | AnkiNotInstalled, AnkiIos, AnkiPermission*, AnkiError, HomeNotConnected, HomeReadError, SessionDone (biến thể nền `textPrimary`, dấu tích trắng), Mic*, SttMissing, VoiceMissing | — |
| Dòng chọn (checkbox tròn) | cao ≥ 52, gap 12, viền dưới `border`; ô tích tròn 22: chưa chọn (viền 1.5 `border`) · đã chọn (nền `textPrimary`, tích trắng) · gồm theo cha (nền `track`, tích `textSecondary`, tắt); thụt 34 cho deck con | `badge`, `listRow`, `s34` | AnkiDecks*, AnkiFieldPicker | — |
| Ô chọn trường | nhãn `label` + nút cao ≥ 48 bo `field` 12 nền `surface` + chevron 18; trống / có giá trị / chip (chọn nhiều) / lỗi (viền 1.5 `textPrimary` + dòng lỗi) | `field`, `label` | AnkiMapping* | — |
| Tab note type | cao 44 bo `pill`; chọn: nền `textPrimary`; chưa: viền `border` | `touchMin` | AnkiMappingMulti, AnkiMappingMissing | — |
| Thẻ mẫu | nền `surface`, bo 20, padding 18, gap 8: từ đích 24 + cách đọc · nghĩa · tình huống đánh số | `card` | AnkiMapping, AnkiMappingMulti | — |
| Khối cảnh báo | nền `surface`, bo 12, padding 12 14, icon cảnh báo 18 + chữ 14 | `field` | AnkiMappingMissing | — |
| Vòng xoay tải | 32, nền `track` nét 3 + cung 1/4 `textPrimary` | `track` | AnkiLoading, HomeSyncing | — |
| Dải báo lỗi đồng bộ | dưới đáy Trang chủ, cao ≥ 44, bo `field`, nền `surface`: icon cảnh báo 18 + chữ 14 + chevron 18; bấm được | `field`, `touchMin` | HomeSyncFailed | — |
| Danh sách bước | `ol` đánh số, chữ 15 lh 1.5 `textPrimary`, gap 6, căn trái; tên mục cài đặt in 500 | — | MicBlocked, SttMissing, VoiceMissing | — |
| Báo nhẹ trên mic | thay dòng `caption` trên mic trong 3 giây: icon sóng 16 + chữ 14/500 `textPrimary`, `role="status"` | — | PracticeNotHeard, TimedNotHeard, (FailRepeat) | — |
| Logo | 32 × 32 bo 9, nền `textPrimary`, chữ 話 | `logo` | Main | — |

Icon: nét mảnh 1.7–1.8, đầu nét tròn — mic, đóng (X), bóng đèn, dấu tích, gạch ngang, loa, ba chấm, thẻ (hai thẻ chồng),
khoá, điện thoại, cảnh báo (vòng tròn + chấm than), đồng bộ (hai mũi tên vòng), chevron phải / xuống, mic gạch, sóng âm (5 vạch), loa gạch (loa + dấu ×). Gợi ý cho Flutter: `lucide_icons`
hoặc tự vẽ (DESIGN.md).
