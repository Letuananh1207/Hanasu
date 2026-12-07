# Hanasu — Đặc tả sản phẩm và quy tắc hệ thống

App luyện nói từ vựng tiếng Nhật. Đứng **sau** Anki, chỉ làm một việc: đưa từ đã thuộc (nhận diện được) sang trạng thái **nói ra được**.

- Tài liệu nghiên cứu đầy đủ: https://claude.ai/artifact/ADNiFumXbvFqts4PryV7tH
- Thiết kế giao diện: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB

Ký hiệu cơ sở: **[NC]** = dựa trên nghiên cứu, **[TK]** = lựa chọn thiết kế, cần thử thực tế.

---

## 1. Màn hình

App chỉ có 2 màn hình:

1. **Trang chủ** — số từ cần nói hôm nay + một nút mic "Bắt đầu". Không thống kê, không chuỗi ngày, không thanh tab.
2. **Luyện** — đề bài, nút mic (giữ để nói), nút "Gợi ý". Kết quả hiện tại chỗ, rồi tự chuyển sang thẻ tiếp theo. Không có nút Bỏ qua / Tiếp.

Màn hình Luyện có các trạng thái:

| Trạng thái | Nội dung |
| --- | --- |
| Chờ nói, tầng 1 | Nghĩa tiếng Việt. Không giới hạn thời gian. |
| Chờ nói, tầng 2–3 | Đề bài + vòng thời gian mảnh quanh nút mic (không hiện số đếm). |
| Đang nghe | Dòng "Đang nghe…". |
| Kết quả đạt | Câu đã nói, từ đích được tô sáng, dấu "Đạt". Tự chuyển thẻ. |
| Kết quả trượt | Phát âm mẫu, người học nhắc lại thành tiếng một lần. |

## 2. Thẻ (Card)

| Trường | Mô tả |
| --- | --- |
| `target` | Từ hoặc cụm đích, ví dụ `諦める`, `気を配る`, `手間がかかる` |
| `reading` | Cách đọc kana, ví dụ `あきらめる` |
| `meaningVi` | Nghĩa tiếng Việt (đề bài tầng 1–2) |
| `situationsVi` | Danh sách ≥ 3 tình huống tiếng Việt (đề bài tầng 3, mỗi ngày đạt dùng một tình huống khác) |
| `tier` | 1, 2, 3 hoặc `graduated` |
| `tier3PassDays` | Số ngày đã đạt tầng 3 không gợi ý (0–3) |
| `intervalStep` | Vị trí trong dãy khoảng ôn |
| `dueDate` | Ngày đến hạn |
| `ankiNoteId` | Liên kết về thẻ Anki gốc |

Thẻ là **từ hoặc cụm** (collocation), không chỉ từ đơn. [NC: Strong & Boers; Fang, Elgort & Chen 2024]

## 3. Đầu vào

| Quy tắc | Giá trị | Cơ sở |
| --- | --- | --- |
| Từ được vào app | Thẻ Anki có interval ≥ 21 ngày (ngưỡng "mature" của Anki) | [NC] Barcroft 2004: đặt câu khi từ còn mới làm hại việc học mặt chữ. Con số 21 là [TK] |
| Từ mới mỗi ngày | Tối đa 5; số còn lại chờ sang hôm sau | [TK] |
| Đồng bộ | Tự động, chạy ngầm, không cần người dùng bấm | [TK] |

## 4. Chấm điểm

| Quy tắc | Giá trị | Cơ sở |
| --- | --- | --- |
| Đề bài | Tầng 1–2: nghĩa tiếng Việt. Tầng 3: tình huống tiếng Việt | [NC] Webb: luyện chiều nghĩa → từ tạo kiến thức sản sinh |
| Phải nói thành tiếng | Có; không có nút tự đánh giá kiểu "Good" | [NC] MacLeod: production effect |
| Đạt | Speech-to-text tìm thấy từ đích trước khi hết giờ. So theo **dạng gốc** (phân tích hình thái: Sudachi/Kuromoji) và **cách đọc**, không so mặt chữ | [TK] |
| Không chấm | Ngữ pháp, phát âm | [TK] |
| Giới hạn thời gian | Tầng 1: không có. Tầng 2: 3 giây. Tầng 3: 8 giây. Cố định | [NC] DeKeyser: áp lực thời gian giúp tự động hoá; Boers: thời gian cố định cũng hiệu quả. Con số là [TK] |
| Gợi ý | 3 mức mở lần lượt: âm đầu → bộ kanji → số mora | [NC] Truy xuất thành công có lợi hơn thất bại |
| Trượt | Đã mở hết 3 gợi ý mà chưa nói được, hoặc hết giờ | — |

## 5. Chuyển tầng

```
Anki ──interval ≥ 21 ngày──▶ Tầng 1 ──đạt, không gợi ý──▶ Tầng 2 ──đạt ≤3s, không gợi ý──▶ Tầng 3 ──đạt ở 3 ngày khác nhau──▶ Tốt nghiệp
                               ▲                            │   ▲                              │                                     │
                               └──────────trượt─────────────┘   └────────────trượt─────────────┘                                     │
                                                                ▲                                                                    │
                                                                └──────────── kiểm tra lại sau 30 ngày, trượt ───────────────────────┘
```

1. **Đạt, không dùng gợi ý** → lên một tầng. Ở tầng 3: tính một ngày đạt.
2. **Đạt nhờ gợi ý** → giữ nguyên tầng, gặp lại ngày hôm sau.
3. **Trượt** → phát âm mẫu, người học nhắc lại thành tiếng một lần, thẻ quay lại cuối phiên. Lùi một tầng (tầng 1 giữ nguyên). [NC: production effect]
4. Mỗi thẻ chỉ được tính **một lần mỗi phiên**. Các lần làm lại sau khi trượt không giúp lên tầng.
5. **Tốt nghiệp** → đạt tầng 3 không gợi ý ở 3 ngày khác nhau, mỗi lần một tình huống khác.
6. **Sau tốt nghiệp** → kiểm tra lại một lần sau 30 ngày, ở tầng 3. Trượt thì về tầng 2. [TK]

## 6. Lịch ôn

- Sau mỗi lần đạt không gợi ý, khoảng cách đến lần gặp sau: **1 → 3 → 7 → 14 ngày**. [NC] Nakata 2015: giãn cách tăng dần có lợi thế nhỏ nhưng có ý nghĩa. Con số là [TK]
- Đạt nhờ gợi ý hoặc trượt: gặp lại sau **1 ngày**.
- Đường đi suôn sẻ: tầng 1 → tốt nghiệp ≈ 25 ngày, 5 lần gặp.
- Trong một phiên, thẻ trượt được chèn lại **sau vài thẻ khác**, không lặp ngay. [NC] Nakata và cộng sự: giãn cách dài hơn trong phiên giúp học tốt hơn.
- Phiên kết thúc khi hết thẻ đến hạn. Không giới hạn số phút.

## 7. Cố ý không có

Nút bỏ qua, điểm, chuỗi ngày, bảng xếp hạng, màn hình thống kê, chấm ngữ pháp hay phát âm.

## 8. Điểm còn mở

- Các con số 21 ngày, 5 từ/ngày, 3 và 8 giây, 1–3–7–14 ngày, 30 ngày: cần thử với người dùng thật.
- Speech-to-text có thể nghe sai dù người học nói đúng. Có cho người học tự báo "tôi đã nói đúng" hay không: chưa quyết.

## 9. Tài liệu tham khảo

- Webb, S. (2008). Receptive and productive vocabulary sizes of L2 learners. SSLA — https://cambridge.org/core/journals/studies-in-second-language-acquisition/article/receptive-and-productive-vocabulary-sizes-of-l2-learners/603A8FD24DBAA2874163DD36D8BAACA3
- Webb, S. Investigating the effects of learning tasks on vocabulary knowledge (luận án) — https://ir.wgtn.ac.nz/handle/123456789/23701?show=full
- Testing the reminding account of the lag effect in L2 vocabulary learning. Applied Psycholinguistics — https://resolve-he.cambridge.org/core/journals/applied-psycholinguistics/article/testing-the-reminding-account-of-the-lag-effect-in-l2-vocabulary-learning/4D03D1F5169B719D90F14BBE474015F5
- MacLeod, C. M., & Bodner, G. E. (2017). The production effect in memory — https://journals.sagepub.com/doi/10.1177/0963721417691356
- DeKeyser, R. (2010). Practice for second language learning — https://revistas.um.es/ijes/article/download/114021/108011/452651
- Fang, N., Elgort, I., & Chen, Z. (2024). Effects of retrieval schedules on L2 collocations. SSLA — https://www.cambridge.org/core/product/201FABD72088A7F590598A5973E5B499
- Barcroft, J. (2004). Effects of sentence writing in second language lexical acquisition — https://profiles.wustl.edu/en/publications/effects-of-sentence-writing-in-second-language-lexical-acquisitio/
- Nakata, T. (2015). Effects of expanding and equal spacing on L2 vocabulary learning. SSLA — https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/effects-of-expanding-and-equal-spacing-on-second-language-vocabulary-learning/D1D796306985C52F9BE7A1200AC50DB9
- Fluency activities: 4/3/2 and repeated reading. English Teaching Forum 63/3 — https://americanenglish.state.gov/files/ae/resource_files/63_3_p02-08.pdf

---

## Quyết định bổ sung (2026-12-07)

Người dùng trả lời các điểm còn mở; chi tiết và ví dụ ở `docs/testing/quy_tac.md` → "Đã quyết". Khi mâu thuẫn với
phần trên, theo mục này.

- **Thẻ trượt trong phiên** (thay "quay lại cuối phiên" ở §5.3): chèn lại sau 5 thẻ khác; phía sau còn ít hơn 5 thẻ
  thì đặt cuối phiên. Mỗi phiên một thẻ được chèn lại tối đa 2 lần; trượt lần 3 thì sang ngày hôm sau. [TK]
- **Sau tốt nghiệp** (bổ sung §5.6): kiểm tra lại đạt (kể cả nhờ gợi ý) → vẫn tốt nghiệp, khoảng nhân đôi
  30 → 60 → 120 → 240 ngày…
- **Trượt reset**: khoảng ôn về 1 ngày (`intervalStep` = 0); trượt ở tầng 3 → tầng 2, `tier3PassDays` = 0.
  **Đạt nhờ gợi ý** giữ nguyên `intervalStep` và `tier3PassDays`.
- **Ngày mới** bắt đầu lúc 4:00 sáng theo giờ máy, giống Anki.
- **STT nghe sai** (§8): nút chữ nhỏ "Tôi đã nói đúng" chỉ trên màn trượt, tính như đạt nhờ gợi ý (không lên tầng,
  gặp lại hôm sau). Chỉ ghi log văn bản STT, không lưu âm thanh.
- **Số từ hôm nay** (Trang chủ) = thẻ đến hạn (kể cả thẻ đã tốt nghiệp đến lịch kiểm tra lại) + từ mới vào app hôm
  nay (tối đa 5). Thẻ chèn lại sau khi trượt không làm tăng số; mỗi thẻ được trừ ngay sau lần thử đầu tiên.
- **"Tôi đã nói đúng"** thay hẳn kết quả trượt bằng đạt nhờ gợi ý: không lùi tầng, không reset `intervalStep` /
  `tier3PassDays`, không chèn lại trong phiên, gặp lại hôm sau.
- **Bước nhắc lại sau khi trượt**: app chờ, không tự chuyển thẻ, không giới hạn thời gian (tự chuyển = nút bỏ qua ẩn);
  thoát bằng X. Câu nhắc lại phải chứa từ đích (cùng bộ so khớp lúc chấm). Không khớp lần 1 → phát âm mẫu lại, nói
  lại; không khớp lần 2 → chấp nhận, chuyển thẻ. "Tôi đã nói đúng" cũng kết thúc bước này. Bước nhắc lại không ảnh
  hưởng lịch ôn.
