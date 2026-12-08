# Hanasu — Đặc tả sản phẩm và quy tắc hệ thống

App luyện nói từ vựng tiếng Nhật. Đứng **sau** Anki, chỉ làm một việc: đưa từ đã thuộc (nhận diện được) sang trạng thái **nói ra được**.

- Tài liệu nghiên cứu đầy đủ: https://claude.ai/artifact/ADNiFumXbvFqts4PryV7tH
- Thiết kế giao diện: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB
- Thử thẻ Anki của deck Hanasu: https://claude.ai/artifact/Lv6WfkZ7sthCoGkSSnYXDN

Ký hiệu cơ sở: **[NC]** = dựa trên nghiên cứu, **[TK]** = lựa chọn thiết kế, cần thử thực tế.

---

## 1. Màn hình

App chỉ có 2 màn hình:

1. **Trang chủ** — số từ cần nói hôm nay + một nút mic "Bắt đầu". Không thống kê, không chuỗi ngày, không thanh tab.
    - **Số từ hôm nay** = thẻ đến hạn (gồm cả thẻ tốt nghiệp đến hạn kiểm tra lại) + từ mới vào app hôm nay (theo ngân sách thời gian, §6a). Thẻ bị chèn lại khi trượt không cộng thêm. Mỗi thẻ được trừ đi sau lần thử đầu tiên.
2. **Luyện** — đề bài, nút mic (giữ để nói), nút "Gợi ý". Kết quả hiện tại chỗ, rồi tự chuyển sang thẻ tiếp theo. Không có nút Bỏ qua / Tiếp.

Màn hình Luyện có các trạng thái:

| Trạng thái | Nội dung |
| --- | --- |
| Chờ nói, tầng 1 | Nghĩa tiếng Việt. Không giới hạn thời gian. |
| Chờ nói, tầng 2–3 | Đề bài + vòng thời gian mảnh quanh nút mic (không hiện số đếm). |
| Đang nghe | Dòng "Đang nghe…". |
| Kết quả đạt | Câu đã nói, từ đích được tô sáng, dấu "Đạt". Tự chuyển thẻ. |
| Kết quả trượt | Phát âm mẫu, người học nhắc lại thành tiếng một lần. Có một nút chữ nhỏ "Tôi đã nói đúng". |
| Chờ nhắc lại (sau trượt) | Hiện từ đích + cách đọc, phát âm mẫu, chờ người học giữ mic nói lại. **Không tự chuyển thẻ, không giới hạn thời gian.** Câu nhắc lại phải chứa từ đích (cùng bộ so khớp). Không khớp lần 1: phát âm mẫu lần nữa, cho nói lại. Không khớp lần 2: chấp nhận và chuyển thẻ. Bấm "Tôi đã nói đúng" cũng kết thúc bước này. Nút X thoát phiên như mọi lúc. Bước này không ảnh hưởng lịch ôn. |

## 2. Dữ liệu một thẻ

### 2a. Người học cung cấp (các trường của ghi chú Anki)

Đây là toàn bộ dữ liệu người học cần nhập. Chỉ cần **Từ** và **Nghĩa** là app chạy được.

| Trường | Bắt buộc | Nội dung | Ví dụ | Dùng ở đâu | Nếu để trống |
| --- | --- | --- | --- | --- | --- |
| **Từ** | Có | Từ hoặc cụm cần nói, viết như khi dùng | `諦める`, `気を配る`, `手間がかかる` | Đáp án; bộ so khớp | Thẻ không vào app |
| **Nghĩa** | Có | Nghĩa ngắn, nên là tiếng Việt | `từ bỏ, bỏ cuộc` | Đề bài tầng 1–2 (và tầng 3 nếu không có Tình huống) | Thẻ không vào app |
| **Cách đọc** | Không | Kana | `あきらめる` | So khớp theo cách đọc; gợi ý âm đầu và số mora; màn hình trượt | App tự lấy cách đọc bằng phân tích hình thái (Sudachi/Kuromoji). Nếu từ có **nhiều cách đọc** (ví dụ 金 かね/きん, 上手 じょうず/うわて, 今日 きょう/こんにち), app hỏi người học chọn **một lần** khi thẻ vào app, rồi lưu lại |
| **Tình huống** | Không | Một hoặc nhiều tình huống tiếng Việt, mỗi dòng một tình huống. Không ghi đáp án trong tình huống | `Bạn khuyên bạn mình đừng bỏ cuộc dù kỳ thi khó.` | Đề bài tầng 3, mỗi ngày đạt dùng một tình huống khác (xoay vòng nếu ít hơn 3) | **Đường lùi tạm thời:** tầng 3 dùng **Nghĩa** làm đề và yêu cầu nói **một câu** chứa từ đích trong 8 giây. Thẻ được đánh dấu "thiếu tình huống" (xem §3) |

Quy tắc đọc trường:
- Bỏ thẻ HTML, `&nbsp;`, nội dung `[sound:…]` và ảnh. `<br>` và `<div>` tính là xuống dòng (Anki lưu xuống dòng như vậy), nên mỗi dòng của Tình huống là một tình huống.
- Dạng furigana `漢字[かんじ]`: phần ngoài ngoặc là Từ, phần trong ngoặc ghép thành Cách đọc.
- Nghĩa có nhiều dòng: chỉ dùng dòng đầu làm đề bài.
- Một ghi chú Anki = một thẻ trong app, dù ghi chú đó sinh ra nhiều thẻ Anki (thuận/nghịch). Khoảng ôn lấy theo thẻ Anki có khoảng ôn **lớn nhất** của ghi chú. [TK]

**Tình huống là chuẩn của tầng 3.** [NC] Transfer-appropriate processing: luyện càng giống lúc dùng thật thì càng dễ nói ra khi cần; gặp tình huống rồi tự tìm từ là gần hội thoại thật nhất. Đề "nghĩa + đặt câu" chỉ là đường lùi để thẻ không bị chặn. Đường lùi này vẫn an toàn: từ chỉ vào app khi khoảng ôn Anki ≥ 21 ngày, mặt chữ đã vững, nên đặt câu lúc này không vướng tác hại mà Barcroft (2004) thấy ở từ còn mới. Chưa có nghiên cứu đo khoảng chênh giữa hai kiểu đề. [TK]

**Tình huống đầu tiên hiện trong Anki.** Mặt sau thẻ Anki có mục "Dùng khi" với tình huống thứ nhất, để người học biết từ dùng trong hoàn cảnh nào ngay từ lúc học nhận diện. Cơ sở: hiện ở mặt sau, sau khi đã tự nhớ ra từ, nên chỉ thêm việc đọc, không chen vào bước nhớ dạng từ (TOPRA, Barcroft). Chỉ hiện một tình huống để các tình huống còn lại vẫn mới khi gặp ở tầng 3; app dùng tình huống thứ nhất sau cùng (xem `situationIndex`). [TK]

**Cách đọc không bắt buộc** vì app vốn đã phân tích hình thái để so khớp nên tự lấy được; chỉ từ đa âm mới cần người học xác nhận.

### 2b. App tự lấy hoặc tự tạo (người học không nhập)

| Trường | Nguồn | Mô tả |
| --- | --- | --- |
| `ankiNoteId` | Anki | Mã ghi chú, dùng để khớp khi đồng bộ |
| `ankiInterval` | Anki | Khoảng ôn hiện tại, để xét điều kiện ≥ 21 ngày |
| `deck` | Anki | Deck chứa ghi chú |
| `selected` | Người học bấm trong danh sách Từ chờ vào app | Có / không luyện nói từ này |
| `tier` | App | 1, 2, 3 hoặc `graduated` |
| `tier3PassDays` | App | Số ngày đã đạt tầng 3 không gợi ý (0–3) |
| `intervalStep` | App | Vị trí trong dãy khoảng ôn |
| `dueDate` | App | Ngày đến hạn |
| `situationIndex` | App | Tình huống tiếp theo sẽ dùng ở tầng 3. Bắt đầu từ tình huống **thứ 2**; tình huống thứ nhất đã hiện ở mặt sau thẻ Anki nên dùng sau cùng |
| `readingSource` | App | `anki` (từ trường Cách đọc), `auto` (app tự lấy, một cách đọc) hoặc `user` (người học chọn khi từ đa âm) |
| `missingSituation` | App | Đúng khi trường Tình huống trống; tự hết khi người học thêm tình huống trong Anki (đồng bộ lại) |

### 2c. Cài đặt (một lần, theo deck)

| Cài đặt | Giá trị |
| --- | --- |
| Deck | Một hoặc nhiều deck |
| Ánh xạ trường | Trường nào của note type là Từ / Nghĩa / Cách đọc / Tình huống. App tự đoán theo tên trường (ví dụ `Expression`, `Word`, `Từ` → Từ; `Meaning`, `Nghĩa` → Nghĩa; `Reading`, `Kana`, `Cách đọc` → Cách đọc; `Situation`, `Tình huống` → Tình huống), người học sửa được |
| `dailyMinutes` | Xem §6a |

Thẻ là **từ hoặc cụm** (collocation), không chỉ từ đơn. [NC: Strong & Boers; Fang, Elgort & Chen 2024]

## 3. Đầu vào: thẻ từ Anki

App **không có sẵn danh sách từ nào**. Mọi từ đều đến từ Anki của người học: app chỉ đón thẻ đã thuộc từ Anki và cho người học chọn từ nào được luyện nói.

| Quy tắc | Giá trị | Cơ sở |
| --- | --- | --- |
| Nguồn | Một hoặc nhiều deck Anki do người học chọn | [TK] |
| Học nhận diện trước | Từ phải được học trong Anki trước khi vào app. Deck Hanasu đi kèm có cách học riêng, xem §3a. App nhận deck bất kỳ, không bắt buộc dùng deck Hanasu | [NC] Barcroft 2004: đặt câu khi từ còn mới làm hại việc học mặt chữ |
| Điều kiện vào app | Thẻ trong deck đã chọn có khoảng ôn (interval) ≥ 21 ngày | Con số 21 là [TK] |
| Chọn trường | Khi chọn deck, người học chỉ định trường nào là **Từ**, **Nghĩa**, **Cách đọc**, **Tình huống** (xem §2) | [TK] Mỗi deck đặt tên trường khác nhau |
| Chọn từ | Thẻ đủ điều kiện hiện trong danh sách **Từ chờ vào app**, mặc định đều được chọn. Người học bỏ chọn từ không cần luyện nói (ví dụ từ chỉ cần đọc hiểu). Từ đã bỏ chọn không hiện lại, trừ khi người học chọn lại | [TK] |
| Thứ tự vào app | Thẻ đạt điều kiện sớm hơn vào trước | [TK] |
| Từ mới mỗi ngày | Không cố định: app tự tính từ **số phút mỗi ngày** người dùng chọn (xem §6a) | [NC] Nakata & Webb 2016; Kornell 2009 |
| Đơn vị một thẻ | Một từ; khi có cụm thường đi kèm thì đề bài tầng 3 dùng cụm đó | [NC] Strong & Boers; Fang và cộng sự 2024 |
| Đồng bộ | Tự động, chạy ngầm. Khớp thẻ Anki ↔ app bằng note id | [TK] |

**Thiếu tình huống:** trong danh sách Từ chờ vào app có thêm một mục lọc **Thiếu tình huống**, liệt kê từ (cả từ đã vào app) chưa có Tình huống, xếp theo thứ tự sắp lên tầng 3 trước. Người học bổ sung trong Anki; lần đồng bộ sau app dùng tình huống mới ngay từ lượt tầng 3 kế tiếp. Không nhắc ở Trang chủ, không chặn luyện. [TK]

**Chỗ đặt:** chọn deck, chọn trường và danh sách Từ chờ vào app nằm trong menu ba chấm ở Trang chủ, cùng chỗ với cài đặt số phút. Không thêm màn hình chính.

## 3a. Deck Anki Hanasu (giai đoạn nhận diện)

Deck đi kèm: `Hanasu_tu_noi_thuc_te.apkg`, deck `Hanasu::Từ nói thực tế`. Đây là **một nguồn từ gợi ý**, không phải phần của app: app chỉ đọc 4 trường ở §2 và bỏ qua phần còn lại. Bản thử tương tác: https://claude.ai/artifact/Lv6WfkZ7sthCoGkSSnYXDN

### Nội dung deck

| Mục | Giá trị |
| --- | --- |
| Số từ | 1.970 từ nội dung hay dùng nhất trong hội thoại thật (kho CEJC, NINJAL), không gồm N5–N4 |
| Thứ tự thẻ mới | Theo tần suất khi nói, giảm dần (trường `STT`) |
| Note type | `Hanasu (Từ/Cách đọc/Nghĩa/Tình huống)`, 1 note = 1 thẻ |
| Trường | `Từ`, `Cách đọc`, `Nghĩa`, `Nghĩa check`, `Tình huống`, `STT`. App dùng 4 trường đầu theo §2 trừ `Nghĩa check`; `Nghĩa check` và `STT` chỉ dùng trong Anki |
| `Nghĩa check` | Danh sách các nghĩa có khả năng (từ đồng nghĩa, cách nói người Việt hay gõ), ngăn bởi dấu phẩy. Hiện có cho STT 1–100 |
| `Tình huống` | STT 1–700: 3 tình huống; 701–1.000: 2; 1.001–1.970: trống |

### Một lượt ôn

1. **Mặt trước** hiện `Vị trí <STT>`, từ, và ô **Nhập phát âm (romaji)**. Góc phải có 2 nhãn bước **Phát âm → Nghĩa** (bước đang làm màu xanh dương, bước đã đúng màu xanh lá).
2. **Gõ cách đọc bằng romaji**, chữ tự đổi sang kana khi gõ. Gõ kana trực tiếp cũng được. Đúng thì ô ẩn đi, cách đọc hiện dưới từ, ô **Nhập nghĩa từ** mở ra. Gõ đủ độ dài mà sai thì viền ô chuyển đỏ nhạt.
3. **Gõ nghĩa**. Khớp một nghĩa thì viền chuyển xanh lá khoảng 0,2 giây rồi thẻ **tự lật**.
4. **Không nhớ**: dùng nút Hiện đáp án sẵn có của Anki. Không có nút phụ nào khác.
5. **Mặt sau** hiện từ, cách đọc, **Nghĩa**, mục **Dùng khi** (tình huống thứ nhất) và 3 link tra từ: Mazii, Kantan, Goo. Người học tự chấm Lại / Khó / Tốt / Dễ như Anki thường.

Từ chỉ viết bằng kana hoặc chữ Latin (657 + 8 từ) **bỏ qua bước 1**, vào thẳng bước nghĩa; nhãn "Phát âm" ẩn đi.

### Quy tắc so đáp án

| Bước | Quy tắc |
| --- | --- |
| Kiểm tra | Ngay khi gõ, mỗi ký tự một lần; không cần Enter (phím Enter của bàn phím tiếng Nhật trên điện thoại thường chỉ dùng để chốt chữ) |
| Cách đọc | Romaji đổi sang hiragana. Nhận cả Hepburn lẫn kiểu kunrei: shi/si, chi/ti, tsu/tu, fu/hu, ja/zya/jya. Âm ngắt: gõ đôi phụ âm (`kekkyoku`). ん: `nn`, `n` trước phụ âm, `n'` trước nguyên âm, hoặc `n` cuối từ. Âm dài gõ như kana (`kyuukei`). Katakana tính như hiragana; ぢ=じ, づ=ず, を=お |
| Nghĩa | Đúng khi khớp **trọn** một nghĩa trong `Nghĩa check` hoặc trong `Nghĩa`. Tách theo `,` `;` `/` `、`; bỏ phần trong ngoặc; không phân biệt hoa thường; gộp khoảng trắng. Gõ thiếu chữ (`cuối` cho `cuối cùng`) không tính |

### Giao diện

Nền xanh nhạt `#DBF1FD → #EEF8FE`, khung trắng bo 16px, font Dengxian / Noto Sans JP, chữ `#12324A`, có chế độ tối theo cài đặt Anki.

| Phần | Cỡ chữ |
| --- | --- |
| Từ (kanji) | 32px |
| Cách đọc | 16px |
| Nghĩa | 17px |
| Ô gõ | 16px (không nhỏ hơn: dưới 16px iPhone tự phóng to khi chạm vào ô) |
| Tình huống | 15px |
| Nhãn (NGHĨA, DÙNG KHI) | 11px |

Mặt sau gồm từ, nghĩa và tình huống phải nằm gọn trong nửa trên màn hình điện thoại, không phải cuộn.

### Cơ sở

| Quyết định | Cơ sở |
| --- | --- |
| Gõ ra thay vì chỉ nghĩ | [NC] Gõ là nhớ lại công khai: với từ đơn hiệu quả ngang nhớ thầm (Smith, Roediger & Karpicke 2013), có lợi hơn với tài liệu khó như cách đọc kanji; lợi ích chính là chấm khách quan, tránh tưởng mình nhớ |
| Cách đọc trước, nghĩa sau, bước sau chỉ mở khi bước trước đúng | [NC] TOPRA (Barcroft; Kida & Barcroft 2018): xử lý hình thức và xử lý nghĩa tranh nhau nguồn lực, làm tuần tự đỡ tranh chấp. Thứ tự này lấy từ kinh nghiệm của người học; chưa có nghiên cứu thử đúng thứ tự này [TK] |
| Luyện cách đọc trong Anki | [NC] TAP: cách đọc là âm sẽ nói trong app |
| Danh sách nghĩa có khả năng | [TK] Gõ nghĩa tiếng Việt có nhiều cách nói đúng; so một chuỗi duy nhất sẽ báo sai oan |
| Tình huống thứ nhất ở mặt sau | [NC] Hiện sau khi đã tự nhớ ra từ, nên không chen vào bước nhớ hình thức (TOPRA). Chỉ một tình huống để các tình huống còn lại vẫn mới ở tầng 3 (xem `situationIndex`) |
| Chữ vừa phải, không to | [NC] Chữ to làm người học **tưởng** mình nhớ tốt hơn nhưng gần như không làm nhớ tốt hơn (Rhodes & Castel 2008; phân tích tổng hợp: hiệu ứng thật nhỏ). Vì người học tự chấm điểm, chữ to dễ dẫn đến chấm Tốt quá tay. Tốc độ đọc giữ tối đa trong một khoảng cỡ chữ rộng; chữ to chỉ làm mỗi màn hình chứa ít hơn (Legge). Kanji nhiều nét cần to hơn chữ thường (Hsu & Huang) nên từ chính vẫn gấp đôi chữ thường |
| Không có nút phụ | [TK] Theo thói quen của người học; nút Hiện đáp án của Anki đã đủ |

### File

| File | Nội dung |
| --- | --- |
| `Hanasu_tu_noi_thuc_te.apkg` | Deck, note type và template. Mỗi lần đổi template phải xoá deck cũ trước khi nhập |
| `Tu_vung_noi_thuc_te.xlsx` | Cùng dữ liệu dạng bảng: STT, Từ, Cách đọc, Nghĩa, Nghĩa check, Tình huống, Từ loại, JLPT |

## 4. Chấm điểm

| Quy tắc | Giá trị | Cơ sở |
| --- | --- | --- |
| Đề bài | Tầng 1–2: Nghĩa. Tầng 3: Tình huống; nếu thẻ không có Tình huống thì Nghĩa + yêu cầu nói một câu | [NC] Webb: luyện chiều nghĩa → từ tạo kiến thức sản sinh |
| Phải nói thành tiếng | Có; không có nút tự đánh giá kiểu "Good" | [NC] MacLeod: production effect |
| Đạt | Speech-to-text tìm thấy từ đích trước khi hết giờ (tầng 3 không có Tình huống: câu nói phải có thêm ít nhất một từ nội dung khác ngoài từ đích). So theo **dạng gốc** (phân tích hình thái: Sudachi/Kuromoji) và **cách đọc**, không so mặt chữ | [TK] |
| Không chấm | Ngữ pháp, phát âm | [TK] |
| Giới hạn thời gian | Tầng 1: không có. Tầng 2: 3 giây. Tầng 3: 8 giây. Cố định | [NC] DeKeyser: áp lực thời gian giúp tự động hoá; Boers: thời gian cố định cũng hiệu quả. Con số là [TK] |
| Gợi ý | 3 mức mở lần lượt: âm đầu → bộ kanji → số mora | [NC] Truy xuất thành công có lợi hơn thất bại |
| Trượt | Đã mở hết 3 gợi ý mà chưa nói được, hoặc hết giờ | — |
| Tự báo "Tôi đã nói đúng" | Chỉ hiện trên màn hình trượt. **Thay hẳn kết quả trượt** bằng **đạt nhờ gợi ý**: không lùi tầng, không reset `intervalStep` hay `tier3PassDays`, không chèn lại trong phiên, gặp lại hôm sau. Bấm ở một lần làm lại (không phải lần thử đầu) chỉ huỷ việc chèn lại, không đổi lịch. Ghi log (âm thanh không lưu, chỉ lưu văn bản STT nghe được) để chỉnh bộ so khớp | [TK] Không phạt oan khi STT nghe sai, nhưng cũng không thể dùng để lên tầng, nên không thành nút bỏ qua |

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
3. **Trượt** → phát âm mẫu, người học nhắc lại thành tiếng một lần, thẻ được chèn lại trong phiên (xem §6). Lùi một tầng (tầng 1 giữ nguyên). `intervalStep` về 0 (gặp lại sau 1 ngày). [NC: production effect]
4. **Trượt ở tầng 3** → về tầng 2 và `tier3PassDays` về 0. Khi lên lại tầng 3 phải đạt đủ 3 ngày mới. [TK]
5. **Đạt nhờ gợi ý ở tầng 3** → giữ nguyên `tier3PassDays` (không cộng, không xoá).
6. Mỗi thẻ chỉ được tính **một lần mỗi phiên**: lần thử đầu tiên quyết định kết quả. Các lần làm lại sau khi trượt không đổi tầng, không đổi lịch.
7. **Tốt nghiệp** → đạt tầng 3 không gợi ý ở 3 ngày khác nhau, mỗi lần một tình huống khác.
8. **Kiểm tra lại sau tốt nghiệp** → ở tầng 3, lần đầu sau 30 ngày.
    - Đạt (kể cả nhờ gợi ý): vẫn tốt nghiệp, khoảng kiểm tra lần sau nhân đôi: 30 → 60 → 120 → 240 ngày… [TK]
    - Trượt: về tầng 2, `tier3PassDays` = 0, `intervalStep` = 0. [TK]

### Bảng trạng thái (để code)

| Tầng hiện tại | Kết quả lần thử đầu | Tầng mới | `tier3PassDays` | Lần gặp sau |
| --- | --- | --- | --- | --- |
| 1 | Đạt, không gợi ý | 2 | — | khoảng của `intervalStep`, rồi `intervalStep` + 1 |
| 1 | Đạt nhờ gợi ý / tự báo đúng | 1 | — | +1 ngày, giữ `intervalStep` |
| 1 | Trượt | 1 | — | +1 ngày, `intervalStep` = 0 |
| 2 | Đạt, không gợi ý | 3 | 0 | khoảng của `intervalStep`, rồi `intervalStep` + 1 |
| 2 | Đạt nhờ gợi ý / tự báo đúng | 2 | — | +1 ngày, giữ `intervalStep` |
| 2 | Trượt | 1 | — | +1 ngày, `intervalStep` = 0 |
| 3 | Đạt, không gợi ý, `tier3PassDays` < 2 | 3 | +1 | khoảng của `intervalStep`, rồi `intervalStep` + 1 |
| 3 | Đạt, không gợi ý, `tier3PassDays` = 2 | Tốt nghiệp | 3 | kiểm tra sau 30 ngày |
| 3 | Đạt nhờ gợi ý / tự báo đúng | 3 | giữ nguyên | +1 ngày, giữ `intervalStep` |
| 3 | Trượt | 2 | 0 | +1 ngày, `intervalStep` = 0 |
| Tốt nghiệp | Đạt (mọi kiểu) | Tốt nghiệp | 3 | khoảng kiểm tra × 2 |
| Tốt nghiệp | Trượt | 2 | 0 | +1 ngày, `intervalStep` = 0 |

## 6. Lịch ôn

- Sau mỗi lần đạt không gợi ý, khoảng cách đến lần gặp sau: **1 → 3 → 7 → 14 ngày**. [NC] Nakata 2015: giãn cách tăng dần có lợi thế nhỏ nhưng có ý nghĩa. Con số là [TK]
- Đạt nhờ gợi ý hoặc trượt: gặp lại sau **1 ngày**.
- Đường đi suôn sẻ: tầng 1 → tốt nghiệp ≈ 25 ngày, 5 lần gặp.
- `intervalStep` 0, 1, 2, 3 tương ứng 1, 3, 7, 14 ngày; từ bước 3 trở đi giữ 14 ngày. Đạt không gợi ý: lần gặp sau = khoảng của `intervalStep` hiện tại, rồi `intervalStep` tăng 1. Thẻ mới vào app có `intervalStep` = 0.
- Trong một phiên, thẻ trượt được chèn lại **sau 5 thẻ khác**. Nếu phía sau còn ít hơn 5 thẻ thì đặt ở cuối phiên. [NC] Nakata và cộng sự: giãn cách dài hơn trong cùng phiên giúp học tốt hơn. Con số 5 là [TK]
- Một thẻ được chèn lại **tối đa 2 lần** mỗi phiên. Trượt lần thứ 3 thì để sang ngày hôm sau. [TK]
- Phiên kết thúc khi hết thẻ đến hạn. Không giới hạn số phút.
- **Ngày mới bắt đầu lúc 4:00 sáng** theo giờ máy, giống Anki. Học lúc 0:30 vẫn tính là ngày hôm trước. [TK]


## 6a. Ngân sách thời gian mỗi ngày (thay cho giới hạn số từ cố định)

**Cơ sở.** Không tìm thấy nghiên cứu cho thấy học nhiều từ mỗi ngày làm giảm chất lượng học từng từ, miễn là giãn cách được giữ: Nakata & Webb (2016) thấy chia nhỏ hay học cả khối hầu như không ảnh hưởng khi giãn cách như nhau, còn giãn cách thì có; Kornell (2009) thấy một chồng thẻ lớn tốt hơn bốn chồng nhỏ. Vì vậy giới hạn thật là thời gian người học **duy trì được mỗi ngày**: bỏ ngày làm thẻ dồn lại và lệch lịch giãn cách. Chưa có nghiên cứu đo riêng độ mệt khi luyện *nói* nhiều thẻ mỗi ngày → theo dõi tỉ lệ trượt (bên dưới).

**Cài đặt duy nhất:** `dailyMinutes` ∈ {10, 15, 20, 30, 45, 60}, mặc định **20**. Đổi được bất cứ lúc nào; có hiệu lực từ ngày hôm sau.

**Thông số:**

| Tên | Mặc định | Ý nghĩa |
| --- | --- | --- |
| `secPerCard` | 12 giây | Thời gian trung bình một thẻ (đọc đề + nói + xem kết quả). Thay bằng số đo thật sau 7 ngày |
| `cardsPerWord` | 6,5 | Số lượt gặp trung bình của một từ (5 lượt đến tốt nghiệp + 1 kiểm tra lại + trượt). Thay bằng số đo thật sau 30 ngày |

**Tính số từ mới mỗi ngày (chạy lúc bắt đầu ngày, 4:00):**

```
budget      = dailyMinutes × 60
dueTime     = (số thẻ đến hạn hôm nay) × secPerCard
remaining   = budget − dueTime
newToday    = max(0, floor(remaining / (secPerCard × cardsPerWord)))
newToday    = min(newToday, floor(budget / (secPerCard × cardsPerWord)))   # trần = mức ổn định
```

- Chia cho `cardsPerWord` (không chỉ `secPerCard`) để từ mới hôm nay chừa chỗ cho các lượt ôn của chính nó trong những ngày sau. Nhờ vậy số thẻ đến hạn không vượt ngân sách khi lịch đã ổn định.
- Khi `remaining ≤ 0` (thẻ đến hạn đã chiếm hết thời gian, ví dụ sau mấy ngày nghỉ): **0 từ mới** cho đến khi hết dồn. Thẻ đến hạn vẫn luôn được hiện đủ, không cắt.

**Bảng tham khảo** (với mặc định 12 giây và 6,5 lượt, tức ≈ 1,3 phút cho mỗi từ mới/ngày khi đã ổn định):

| `dailyMinutes` | Từ mới/ngày (ổn định) | 1.000 từ |
| --- | --- | --- |
| 10 | ~7 | ~4,8 tháng |
| 15 | ~11 | ~3 tháng |
| 20 | ~15 | ~67 ngày |
| 30 | ~23 | ~44 ngày |
| 45 | ~35 | ~29 ngày |
| 60 | ~46 | ~22 ngày |

**Tự hiệu chỉnh:**
1. Sau 7 ngày có dữ liệu: `secPerCard` = trung vị thời gian thật mỗi thẻ (từ lúc hiện đề đến lúc có kết quả), bỏ các thẻ > 60 giây (người dùng bỏ máy giữa chừng).
2. Sau 30 ngày: `cardsPerWord` = số lượt thật trung bình của các từ đã vào app ≥ 30 ngày (ước lượng đến tốt nghiệp).
3. Cập nhật lại hằng tuần sau đó; không hiện con số này cho người dùng.

**Chốt chất lượng:** nếu tỉ lệ trượt ở lần thử đầu của thẻ đến hạn trong 7 ngày gần nhất > 30%, giảm `newToday` một nửa cho đến khi tỉ lệ về ≤ 20%. [TK] Đây là chỗ thay cho bằng chứng còn thiếu về độ mệt khi nói nhiều.

**Màn hình:** cài đặt nằm trong menu ba chấm ở Trang chủ: "Mỗi ngày bạn luyện được bao lâu?" + các nút 10/15/20/30/45/60 phút + một dòng: "≈ N từ mới mỗi ngày ". Trang chủ không thêm gì khác.

Tài liệu: Nakata & Webb (2016), SSLA 38(3) — https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/does-studying-vocabulary-in-smaller-sets-increase-learning/E17B75ABAE1300734AF014C363D59FBC · Kornell (2009), Applied Cognitive Psychology 23(9) — https://doi.org/10.1002/acp.1537 · Nakata (2017), SSLA — https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/does-repeated-practice-make-perfect-the-effects-of-withinsession-repeated-retrieval-on-second-language-vocabulary-learning/F14BA8A576CD2563D14CEA46E35D842E

## 7. Cố ý không có

Nút bỏ qua, điểm, chuỗi ngày, bảng xếp hạng, màn hình thống kê, chấm ngữ pháp hay phát âm.

## 8. Điểm còn mở

- Các con số 21 ngày, 3 và 8 giây, hệ số 6,5 lượt/từ, 12 giây/thẻ mặc định, 1–3–7–14 ngày, 30 ngày: cần thử với người dùng thật.
- Số 5 thẻ khi chèn lại, tối đa 2 lần chèn, nhân đôi khoảng kiểm tra sau tốt nghiệp: cần thử thực tế.
- Nếu tỉ lệ "Tôi đã nói đúng" cao với một từ, có thể bộ so khớp hoặc STT đang sai với từ đó: cần theo dõi log.
- Deck Hanasu: template mới thử trên trình duyệt, **chưa thử trên Anki thật** (AnkiDroid, Anki máy tính, AnkiMobile). Cần kiểm tra việc tự lật thẻ và gõ romaji trên từng nền tảng.
- Deck Hanasu: `Nghĩa check` mới có 100 từ; cần người học duyệt độ rộng danh sách trước khi làm 1.870 từ còn lại.
- Deck Hanasu: khoảng 3/4 tình huống của 1.000 từ đầu còn ngắn, gần như chỉ là nghĩa đặt trong câu; tình huống thứ nhất (hiện trong Anki) cần chọn tay, ví dụ 面倒 đang hiện nghĩa 面倒を見る thay vì "phiền phức". 970 từ còn lại chưa có tình huống.

## 9. Tài liệu tham khảo

- Webb, S. (2008). Receptive and productive vocabulary sizes of L2 learners. SSLA — https://cambridge.org/core/journals/studies-in-second-language-acquisition/article/receptive-and-productive-vocabulary-sizes-of-l2-learners/603A8FD24DBAA2874163DD36D8BAACA3
- Webb, S. Investigating the effects of learning tasks on vocabulary knowledge (luận án) — https://ir.wgtn.ac.nz/handle/123456789/23701?show=full
- Testing the reminding account of the lag effect in L2 vocabulary learning. Applied Psycholinguistics — https://resolve-he.cambridge.org/core/journals/applied-psycholinguistics/article/testing-the-reminding-account-of-the-lag-effect-in-l2-vocabulary-learning/4D03D1F5169B719D90F14BBE474015F5
- MacLeod, C. M., & Bodner, G. E. (2017). The production effect in memory — https://journals.sagepub.com/doi/10.1177/0963721417691356
- DeKeyser, R. (2010). Practice for second language learning — https://revistas.um.es/ijes/article/download/114021/108011/452651
- Fang, N., Elgort, I., & Chen, Z. (2024). Effects of retrieval schedules on L2 collocations. SSLA — https://www.cambridge.org/core/product/201FABD72088A7F590598A5973E5B499
- Barcroft, J. (2004). Effects of sentence writing in second language lexical acquisition — https://profiles.wustl.edu/en/publications/effects-of-sentence-writing-in-second-language-lexical-acquisitio/
- Nakata, T. (2015). Effects of expanding and equal spacing on L2 vocabulary learning. SSLA — https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/effects-of-expanding-and-equal-spacing-on-second-language-vocabulary-learning/D1D796306985C52F9BE7A1200AC50DB9
- Smith, M. A., Roediger, H. L., & Karpicke, J. D. (2013). Covert retrieval practice benefits retention as much as overt retrieval practice. JEP:LMC — https://pcllab.github.io/downloads/2013/2013_Smith_Roediger_Karpicke_JEPLMC.pdf
- Kida, S., & Barcroft, J. (2018). Semantic and structural tasks for the mapping component of L2 vocabulary learning: Testing the TOPRA model from a new angle. SSLA 40 — https://www.cambridge.org/core/product/E785E9225B1D21D5C5B0B2B7C1D0655C
- Rhodes, M. G., & Castel, A. D. (2008). Memory predictions are influenced by perceptual information: Evidence for metacognitive illusions. JEP: General — https://castel.psych.ucla.edu/wp-content/uploads/sites/111/2016/11/RhodesCastelJEPG2008.pdf
- Font size effects on judgments of learning and memory: a meta-analysis — https://pmc.ncbi.nlm.nih.gov/articles/PMC8883023/
- Print size, display size and reading speed (Legge) — https://pmc.ncbi.nlm.nih.gov/articles/PMC7720185
- Hsu, S.-H., & Huang, K.-C. Effects of minimal legible size characters on Chinese word recognition. Visible Language — https://journals.uc.edu/index.php/vl/article/view/5717
- Fluency activities: 4/3/2 and repeated reading. English Teaching Forum 63/3 — https://americanenglish.state.gov/files/ae/resource_files/63_3_p02-08.pdf
