# Đặc tả màn

Nguồn: `docs/SPEC.md` §1, `design/DESIGN.md`, `design/source/*.dc.html`. Khung 390 × 844. App chỉ có 2 màn.

## Trang chủ (`Main`) · route `/`

- Mục đích: số từ cần nói hôm nay + nút mic "Bắt đầu". **Không** thống kê, chuỗi ngày, thanh tab (SPEC §1, §7).
- Header (padding 20/20/8): logo 32 × 32 bo 9, nền `textPrimary`, chữ 話 (`logo`) · "Hanasu" (`brand`) · nút ba chấm
  44 × 44 bo 12, icon 22 `textSecondary`, nhãn trợ năng "Cài đặt".
- Giữa (padding ngang 32, dưới 80, gap 40): số từ (`count`, 64) + "từ để nói hôm nay" (`bodyLarge`), gap 8.
- Nút mic 96, nền `textPrimary`, vòng ngoài 10 `surfaceMuted`, icon mic 34 → nhãn "Bắt đầu" (`button`), gap 14.
  Bấm → Luyện.
- Chuỗi: `appTitle`, `homeCountLabel`, `homeStart`, `a11ySettings`.
- Trạng thái chưa có thiết kế: **0 từ hôm nay**, **đang đồng bộ Anki**, **chưa kết nối Anki**.

## Luyện (`Practice`, `Timed`, `Sentence`) · route `/practice`

Chung: header (padding 20/20/8, gap 12): nút Đóng (X) 44 × 44 về Trang chủ · thanh tiến độ cao 4, nền `track`,
phần đã làm `textPrimary`, bo `pill`, lề phải 16. Nội dung giữa: padding ngang 28, gap 12. Footer: padding 0 20 48,
căn giữa. **Không** có nút Bỏ qua / Tiếp (SPEC §1).

| Trạng thái | Artboard | Nội dung |
|---|---|---|
| Chờ nói, tầng 1 | `Practice` | nhãn "Nói bằng tiếng Nhật" (`body`) + nghĩa tiếng Việt (`meaning`, 36). Footer gap 20: "Giữ để nói" (`caption`) · mic 88 + vòng ngoài 10 · nút "Gợi ý" (icon bóng đèn 18, `bodyStrong`, cao 44, bo `pill`). Không giới hạn thời gian. |
| Chờ nói / đang nghe, tầng 2–3 | `Timed` | nhãn "Nói một câu" (tầng 3) + tình huống (`situation`, 24). Footer gap 16: "Đang nghe…" · vòng thời gian 116, nét 4, nền `track`, phần còn lại `textPrimary`, chạy theo chiều kim đồng hồ từ đỉnh, **không hiện số** · mic 88 (không vòng ngoài) · "Gợi ý". Tầng 2: đề bài là nghĩa tiếng Việt (`meaning`) — chưa có artboard riêng. |
| Kết quả đạt | `Sentence` | đề bài giữ nguyên + thẻ kết quả (nền `surface`, bo 20, padding 18, gap 12): câu tiếng Nhật đã nói (`sentenceJa`), từ đích tô sáng (`successTint` / `successText`, bo 4) · vòng 22 `success` có dấu tích + "Đạt" (`bodyStrong`). Footer: "Đang chuyển sang từ tiếp theo…" · mic · Gợi ý. Tự chuyển thẻ. |
| Kết quả trượt | `FailTimeout` … `FailDone` | xem mục **Kết quả trượt** bên dưới (2026-12-07.2). |
| Đang nghe, tầng 1 | — | **chưa có thiết kế** (SPEC: dòng "Đang nghe…"). |
| Gợi ý đã mở (1–3 mức) | — | **chưa có thiết kế**: âm đầu → bộ kanji → số mora (SPEC §4). |
| Hết thẻ (kết thúc phiên) | — | **chưa có thiết kế** (SPEC §6: phiên kết thúc khi hết thẻ đến hạn). |

- Luật: `R-CHAM-*`, `R-TANG-*`, `R-PHIEN-*` (`docs/testing/quy_tac.md`).
- Chuỗi: `a11yClose`, `practicePromptMeaning`, `practicePromptSituation`, `practiceHoldToSpeak`, `practiceListening`,
  `practiceHint`, `practicePassed`, `practiceNextCard`, `a11yResult`, `a11yTimeLeft`, `practiceFailed`,
  `practiceTimeUp`, `practiceHintsUsedUp`, `practicePlayingModel`, `practiceHoldToRepeat`, `practiceCardReturns`,
  `a11yReplayModel`.

### Kết quả trượt (2026-12-07.2)

Luật: R-CHAM-7 (trượt khi hết giờ / đã mở hết 3 gợi ý), R-TANG-4 (phát âm mẫu, nhắc lại thành tiếng **một lần**,
thẻ quay lại trong phiên), R-CHAM-8 (không Bỏ qua / Tiếp / tự đánh giá), SPEC §7 (không điểm). Tự chạy hết chuỗi
trạng thái, người học chỉ thao tác ở bước nhắc lại.

Bố cục chung như `Sentence`: header giữ nguyên; `main` căn giữa, gap 28, padding 0 28 24 — khối đề bài giữ nguyên
(gap 12) + **thẻ kết quả trượt**. Footer padding 0 20 48, căn giữa, gap 20 (16 khi có vòng thời gian). **Không** có
nút "Gợi ý" sau khi trượt.

Thẻ kết quả trượt (nền `surface`, bo `card` 20, padding 18, gap 12, nhãn trợ năng `a11yResult`):
- Hàng trên (space-between, gap 12): cột (gap 4) từ đích `target` (`targetJa`, `lang="ja"`) + cách đọc `reading`
  (`body`, Noto Sans JP, `textSecondary`) · nút loa 44 × 44 bo `pill` (icon loa 22, nét 1.8), nhãn trợ năng
  `a11yReplayModel`. Nút loa **đang phát**: nền `textPrimary`, icon `onPrimary`; **nghỉ**: nền `background`, viền 1
  `border`, icon `textPrimary`. Bấm → phát lại âm mẫu.
- Hàng dưới (gap 8): dấu Chưa đạt — vòng 22 (`badge`) nền `textPrimary`, gạch ngang trắng 14 nét 2.5 + `practiceFailed`
  (`bodyStrong`). **Không** dùng màu `success*`.
- `FailDone` thêm dòng `practiceCardReturns` (`caption`).

Mic tắt (đang chờ / đang phát mẫu / đã xong): 88, nền `track`, icon `textSecondary`, không vòng ngoài, `disabled`.
Mic bật: như `Practice` (nền `textPrimary`, vòng ngoài 10 `surfaceMuted`).

| Trạng thái | Artboard | Footer (chữ · mic) |
|---|---|---|
| Trượt vì hết giờ (tầng 2–3) | `FailTimeout` | `practiceTimeUp` · vòng thời gian 116 chỉ còn nền `track` + mic tắt bên trong. Loa nghỉ. |
| Trượt vì đã mở hết 3 gợi ý | `FailHints` | `practiceHintsUsedUp` · mic tắt. Loa nghỉ. (Ví dụ tầng 1.) |
| Đang phát âm mẫu | `FailModel` | `practicePlayingModel` · mic tắt. Loa **đang phát**. |
| Chờ nhắc lại | `FailRepeat` | `practiceHoldToRepeat` · mic bật. Loa nghỉ (bấm để nghe lại). |
| Đang nghe lần nhắc lại | `FailRepeatListening` | `practiceListening` · mic bật (đang giữ). Cách thể hiện "đang nghe" ngoài dòng chữ: theo phiếu "Đang nghe tầng 1". |
| Nhắc xong, chuyển thẻ | `FailDone` | `practiceNextCard` · mic tắt. Tự chuyển thẻ (R-PHIEN-3). |

Chuyển: trượt → (ngay) phát âm mẫu → chờ nhắc lại → giữ mic → thả → nhắc xong → thẻ tiếp theo.
Còn mở (chưa có trong SPEC): người học **không** nhắc lại thì sao; lần nhắc lại có cần chứa từ đích không.

## Cài đặt

Nút ba chấm ở Trang chủ — **chưa có thiết kế**, SPEC chưa nói có gì.
