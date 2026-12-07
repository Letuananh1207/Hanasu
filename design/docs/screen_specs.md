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
| Kết quả trượt | — | **chưa có thiết kế**: phát âm mẫu, người học nhắc lại thành tiếng một lần (SPEC §1, §5.3). |
| Đang nghe, tầng 1 | — | **chưa có thiết kế** (SPEC: dòng "Đang nghe…"). |
| Gợi ý đã mở (1–3 mức) | — | **chưa có thiết kế**: âm đầu → bộ kanji → số mora (SPEC §4). |
| Hết thẻ (kết thúc phiên) | — | **chưa có thiết kế** (SPEC §6: phiên kết thúc khi hết thẻ đến hạn). |

- Luật: `R-CHAM-*`, `R-TANG-*`, `R-PHIEN-*` (`docs/testing/quy_tac.md`).
- Chuỗi: `a11yClose`, `practicePromptMeaning`, `practicePromptSituation`, `practiceHoldToSpeak`, `practiceListening`,
  `practiceHint`, `practicePassed`, `practiceNextCard`, `a11yResult`, `a11yTimeLeft`.

## Cài đặt

Nút ba chấm ở Trang chủ — **chưa có thiết kế**, SPEC chưa nói có gì.
