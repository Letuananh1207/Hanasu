# Widget dùng lại

Nguồn: `design/source/*.dc.html`, `design/DESIGN.md`. Cột "Code" điền khi đã áp.

| Widget | Biến thể / trạng thái | Token | Dùng ở | Code |
|---|---|---|---|---|
| Nút mic | lớn 96 (Trang chủ) · 88 (Luyện); có/không vòng ngoài 10 `surfaceMuted`; icon mic 34 / 32, nét 1.8; **tắt**: nền `track`, icon `textSecondary`, không vòng ngoài | `textPrimary`, `onPrimary`, `track`, `textSecondary`, `micHome`, `micPractice`, `micRing` | Main, Practice, Timed, Sentence, Fail* | — |
| Vòng thời gian | đường kính 116, nét 4, nền `track`, phần còn lại `textPrimary`, đầu nét tròn, từ đỉnh theo chiều kim đồng hồ, không số | `timerRing`, `timerStroke` | Timed | — |
| Thanh tiến độ | cao 4, bo `pill`, nền `track`, phần đã làm `textPrimary` | `progressHeight` | header Luyện | — |
| Nút icon header | 44 × 44, bo 12, icon 22 | `touchMin`, `iconButton`, `iconHeader` | Đóng (X), Cài đặt (ba chấm) | — |
| Nút Gợi ý | cao 44, padding ngang 20, bo `pill`, icon bóng đèn 18 nét 1.7 + chữ `bodyStrong`, nền trong suốt | `iconHint` | Luyện | — |
| Thẻ kết quả | nền `surface`, bo 20, padding 18; câu `sentenceJa` + tô sáng từ đích; dấu Đạt | `card`, `mark`, `success*` | Sentence | — |
| Dấu Đạt | vòng 22 `success`, dấu tích trắng 14 nét 2.5 + "Đạt" | `badge`, `success` | Sentence | — |
| Thẻ kết quả trượt | nền `surface`, bo 20, padding 18, gap 12; từ đích `targetJa` + cách đọc + nút loa; dấu Chưa đạt / Đã ghi nhận + (tuỳ) nút "Tôi đã nói đúng"; (tuỳ) dòng "gặp lại trong phiên" / "gặp lại vào ngày mai" | `card`, `targetJa`, `badge` | FailTimeout … FailDone | — |
| Dấu Chưa đạt | vòng 22 `textPrimary`, gạch ngang trắng 14 nét 2.5 + "Chưa đạt" (`bodyStrong`); không màu. Biến thể **Đã ghi nhận**: dấu tích trắng thay gạch ngang | `badge`, `textPrimary`, `onPrimary` | Fail*, FailClaimed | — |
| Nút chữ "Tôi đã nói đúng" | chữ `caption` (14, `textSecondary`), gạch chân cách 3, không nền/viền, cao 44; chỉ trên màn trượt (R-CHAM-9) | `touchMin`, `textSecondary` | FailTimeout, FailHints, FailModel, FailRepeat, FailRepeatMismatch | — |
| Nút loa (nghe lại âm mẫu) | 44 × 44 bo `pill`, icon loa 22 nét 1.8; đang phát: nền `textPrimary`, icon `onPrimary`; nghỉ: nền `background`, viền 1 `border` | `touchMin`, `iconHeader`, `border` | Fail* | — |
| Logo | 32 × 32 bo 9, nền `textPrimary`, chữ 話 | `logo` | Main | — |

Icon: nét mảnh 1.7–1.8, đầu nét tròn — mic, đóng (X), bóng đèn, dấu tích, gạch ngang, loa, ba chấm. Gợi ý cho Flutter: `lucide_icons`
hoặc tự vẽ (DESIGN.md).
