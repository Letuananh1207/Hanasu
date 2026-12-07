# Widget dùng lại

Nguồn: `design/source/*.dc.html`, `design/DESIGN.md`. Cột "Code" điền khi đã áp.

| Widget | Biến thể / trạng thái | Token | Dùng ở | Code |
|---|---|---|---|---|
| Nút mic | lớn 96 (Trang chủ) · 88 (Luyện); có/không vòng ngoài 10 `surfaceMuted`; icon mic 34 / 32, nét 1.8 | `textPrimary`, `onPrimary`, `micHome`, `micPractice`, `micRing` | Main, Practice, Timed, Sentence | — |
| Vòng thời gian | đường kính 116, nét 4, nền `track`, phần còn lại `textPrimary`, đầu nét tròn, từ đỉnh theo chiều kim đồng hồ, không số | `timerRing`, `timerStroke` | Timed | — |
| Thanh tiến độ | cao 4, bo `pill`, nền `track`, phần đã làm `textPrimary` | `progressHeight` | header Luyện | — |
| Nút icon header | 44 × 44, bo 12, icon 22 | `touchMin`, `iconButton`, `iconHeader` | Đóng (X), Cài đặt (ba chấm) | — |
| Nút Gợi ý | cao 44, padding ngang 20, bo `pill`, icon bóng đèn 18 nét 1.7 + chữ `bodyStrong`, nền trong suốt | `iconHint` | Luyện | — |
| Thẻ kết quả | nền `surface`, bo 20, padding 18; câu `sentenceJa` + tô sáng từ đích; dấu Đạt | `card`, `mark`, `success*` | Sentence | — |
| Dấu Đạt | vòng 22 `success`, dấu tích trắng 14 nét 2.5 + "Đạt" | `badge`, `success` | Sentence | — |
| Logo | 32 × 32 bo 9, nền `textPrimary`, chữ 話 | `logo` | Main | — |

Icon: nét mảnh 1.7–1.8, đầu nét tròn — mic, đóng (X), bóng đèn, dấu tích, ba chấm. Gợi ý cho Flutter: `lucide_icons`
hoặc tự vẽ (DESIGN.md).
