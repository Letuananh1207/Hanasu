# Sổ quy tắc nghiệp vụ Hanasu

Nguồn sự thật cho test, rút từ `docs/SPEC.md` (đặc tả của người dùng). **Đổi hành vi nghiệp vụ: sửa SPEC/sổ này
trước → test → code.**

- Mỗi test theo quy tắc đặt ở `test/rules/`, tên bắt đầu bằng mã: `test('R-TANG-1: tầng 1 đạt không gợi ý → tầng 2', …)`.
- Mã: `R-<NHÓM chữ hoa>-<số>`, không dùng lại mã đã xoá. Ví dụ dùng số cụ thể.
- Cột **App** bắt đầu bằng trạng thái:
  - `ok` — code đã đúng, phải có ít nhất một test.
  - `sửa` — code phải đổi/làm theo quy tắc; test viết trước, đỏ tới khi xong.
  - `tk` — code đúng, thiết kế (`design/`) ghi sai; đã ghi vào danh sách gửi thiết kế.
  - `máy` — chỉ đo được trên máy thật: giữ bằng `python tool/device_check.py` (mã phải có trong script, script báo
    đạt/không đạt theo ngưỡng).
  - Có thể thêm `miễn test (<lý do>)`.
- Kiểm truy vết: `dart tool/rule_trace.dart` (`-v` in số test từng mã).
- Ký hiệu SPEC: **[NC]** dựa trên nghiên cứu · **[TK]** lựa chọn thiết kế, cần thử thực tế.

Mẫu một nhóm:

```markdown
## <Tên nhóm> (R-<NHÓM>)

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-XX-1 | … | … | sửa |
```

Trạng thái lúc lập sổ (2026-12-07): chưa có code nghiệp vụ → mọi quy tắc `sửa`. Logic lõi (2026-12-07,
`docs/tasks/2026-12-07-logic-loi.md`): còn `sửa` là phần cần dịch vụ thật — đồng bộ Anki, bộ so khớp hình thái,
nội dung gợi ý, log speech-to-text.

## Đầu vào (R-VAO) — SPEC §3

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-VAO-1 | Thẻ Anki được vào app khi interval ≥ 21 ngày [TK] | interval 21 → vào; interval 20 → không vào | ok |
| R-VAO-2 | Số từ mới mỗi ngày **không cố định**: lấy theo ngân sách phút của ngày (R-NGAN-2); số còn lại chờ sang hôm sau. **Thẻ đủ điều kiện sớm hơn vào trước** (SPEC §3): theo ngày app thấy thẻ đủ điều kiện lần đầu; cùng ngày → nấc khoảng ôn lớn hơn trước (nấc 21 · 30 · 45 · 60 · 90 · 120 · 180 · 365 ngày — AnkiDroid không cho đọc khoảng ôn, chỉ tìm được `prop:ivl>=N`); cùng nấc → thứ tự Anki trả về | ngày 1 ngân sách cho 3 từ, có 8 thẻ đủ điều kiện → 3 thẻ vào ngày 1; ngày 2 cho 15 → 5 thẻ còn lại vào ngày 2. Cùng thấy ngày 1: thẻ ivl 90 vào trước thẻ ivl 25; thẻ thấy ngày 2 (ivl 400) vào sau mọi thẻ thấy ngày 1 | ok |
| R-VAO-3 | Đồng bộ với Anki tự động, chạy ngầm, không cần người dùng bấm | không có nút "Đồng bộ"; thẻ mature mới tự xuất hiện ở lần mở app sau | ok (logic; cần thử máy với AnkiDroid) |
| R-VAO-4 | Thẻ là từ hoặc cụm; từ đích là cả cụm | thẻ `気を配る` → từ đích `気を配る`, không phải `配る` | ok |
| R-VAO-5 | Nội dung thẻ lấy từ các trường Anki theo cách ghép người dùng chọn cho từng note type (từ đích, cách đọc, nghĩa, tình huống); chỉ đọc thẻ trong các deck người dùng chọn; chưa chọn deck → không đồng bộ. Đọc trường (SPEC §2a): bỏ thẻ HTML, `&nbsp;`, `[sound:…]`, ảnh; `<br>`, `<div>` là xuống dòng; furigana `漢字[かんじ]` → ngoài ngoặc là từ, trong ngoặc ghép thành cách đọc; **Nghĩa nhiều dòng → chỉ dòng đầu**; mỗi dòng Tình huống là một tình huống (một hoặc nhiều trường). **Thiếu Từ hoặc Nghĩa → thẻ không vào app**; Cách đọc, Tình huống không bắt buộc | `<b>諦[あきら]める</b>` → từ `諦める`, cách đọc `あきらめる`; Nghĩa `từ bỏ, bỏ cuộc<br>(諦めない: …)` → `từ bỏ, bỏ cuộc`; `気を配る` Nghĩa trống → không vào app | ok |
| R-VAO-6 | Đồng bộ cập nhật nội dung thẻ đã có (từ, cách đọc, nghĩa, tình huống) theo Anki, **giữ nguyên** tiến độ (tầng, `intervalStep`, `tier3PassDays`, ngày đến hạn, ngày vào) | thẻ tầng 2 có 1 tình huống, người dùng thêm 2 tình huống trong Anki → lần mở app sau có 3 tình huống, vẫn tầng 2, ngày đến hạn không đổi | ok (logic; cần thử máy với AnkiDroid) |
| R-VAO-7 | Cách đọc trống → app tự lấy bằng phân tích hình thái (`readingSource` = `auto`). Từ có **nhiều cách đọc** → hỏi người học chọn **một lần** khi thẻ vào app, lưu lại (`user`); tới lúc chọn, thẻ dùng cách đọc bộ phân tích ưu tiên. Trường Cách đọc có chữ → dùng luôn (`anki`), không hỏi | `今日` không có cách đọc → hai cách `きょう` / `こんにち` → hỏi; tạm dùng `きょう`; chọn `こんにち` → lưu, không hỏi lại. `休憩` trống → `きゅうけい`, không hỏi | ok |
| R-VAO-8 | **Từ chờ vào app** (SPEC §3): thẻ đủ điều kiện chưa vào app, mặc định đều được chọn. Bỏ chọn → không vào app; thẻ đã vào app bị bỏ chọn → không hiện trong phiên và không tính vào số từ hôm nay, tiến độ giữ nguyên. Lựa chọn giữ qua các lần đồng bộ; chọn lại → vào lại hàng chờ / luyện tiếp | 3 thẻ chờ, bỏ chọn `たまたま` → ngân sách 3 từ chỉ đưa 2 thẻ kia vào; `たまたま` đã vào app mà bỏ chọn → không ra trong phiên dù đến hạn | ok |
| R-VAO-9 | Mục lọc **Thiếu tình huống**: thẻ (cả đang chờ lẫn đã vào app) có trường Tình huống trống (`missingSituation`), xếp theo thứ tự sắp lên tầng 3: tầng 3 / tốt nghiệp → tầng 2 → tầng 1 → đang chờ; cùng tầng → ngày đến hạn sớm hơn trước. Tự hết khi Anki có tình huống (R-VAO-6). Không nhắc ở Trang chủ, không chặn luyện | `チャンス` tầng 3, `蕎麦屋` tầng 1, `祝日` đang chờ → `チャンス`, `蕎麦屋`, `祝日` | ok |

## Đề bài và chấm điểm (R-CHAM) — SPEC §1, §4

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-CHAM-1 | Đề bài: tầng 1–2 là nghĩa tiếng Việt; tầng 3 (và kiểm tra lại sau tốt nghiệp) là một tình huống tiếng Việt; thẻ **không có tình huống** → tầng 3 dùng nghĩa + yêu cầu nói **một câu** (đường lùi, SPEC §2a) | `諦める` tầng 2 → "từ bỏ, bỏ cuộc"; tầng 3 → một tình huống; `チャンス` không có tình huống, tầng 3 → "cơ hội" + nói một câu | ok |
| R-CHAM-2 | Tầng 3: mỗi ngày đạt dùng một tình huống khác, **bắt đầu từ tình huống thứ 2**, tình huống thứ nhất (đã hiện trong Anki) dùng sau cùng; ít hơn 3 thì xoay vòng. Kiểm tra lại sau tốt nghiệp xoay tiếp | 3 tình huống A, B, C: ngày đạt 1 dùng B, ngày 2 dùng C, ngày 3 dùng A, kiểm tra lại lần đầu dùng B; 1 tình huống → luôn A | ok |
| R-CHAM-3 | Đạt khi speech-to-text tìm thấy từ đích trước khi hết giờ, so theo **dạng gốc** (phân tích hình thái) và **cách đọc**, không so mặt chữ. Cụ thể: tách câu thành từ (Kuromoji); khớp khi một dãy từ liền nhau có mặt chữ các từ trước + **dạng gốc** từ cuối bằng từ đích, hoặc bằng `reading` khi so theo cách đọc (hiragana = katakana). Không khớp theo cách đó → dự phòng: câu chứa từ đích / `reading`, hoặc phần gốc của chúng (bỏ đuôi chia: る, う-hàng, い của tính từ). Từ đích tô sáng = đoạn khớp | đích `諦める`: nói "途中で諦めました" → đạt (tô `諦め`); nói "あきらめた" → đạt; nói "やめました" → chưa đạt; đích `気を配る`: "気を配りました" → đạt | ok |
| R-CHAM-4 | Không chấm ngữ pháp, không chấm phát âm | "途中で諦めるました" (chia sai) vẫn đạt vì có `諦める` | ok |
| R-CHAM-5 | Giới hạn thời gian cố định: tầng 1 không có · tầng 2: 3 giây · tầng 3: 8 giây [TK] | tầng 2 nói đúng ở giây 3,5 → trượt; tầng 1 nói đúng ở giây 30 → đạt | ok |
| R-CHAM-6 | Gợi ý có 3 mức, mở lần lượt: âm đầu → bộ kanji → số mora. **Âm đầu** = mora đầu của cách đọc + "…" (âm ghép `きょ` là một mora). **Bộ kanji** = bộ thủ Khang Hy của chữ kanji đầu tiên trong từ đích (dữ liệu KANJIDIC2); từ không có kanji → "—". **Số mora** = số mora của cách đọc: kana nhỏ `ゃゅょぁぃぅぇぉゎ` (cả katakana) không tính riêng; `っ`, `ん`, `ー` tính một. Thẻ gợi ý luôn hiện đủ 3 hàng, mức chưa mở là vạch xám (thiết kế 2026-12-08.3) | `諦める` (あきらめる): mức 1 "あ…" · mức 2 bộ `言` · mức 3 "5 mora"; `今日` (きょう): "きょ…" · `人` · "2 mora"; `がっこう`: "が…" · "—" · "4 mora" | ok |
| R-CHAM-7 | Trượt khi đã mở hết 3 gợi ý mà chưa nói được, hoặc hết giờ | tầng 3, hết 8 giây chưa có từ đích → trượt | ok |
| R-CHAM-8 | Phải nói thành tiếng; không có nút tự đánh giá ("Good"), nút Bỏ qua hay Tiếp. Ngoại lệ duy nhất: nút "Tôi đã nói đúng" ở màn trượt (R-CHAM-9) | màn Luyện lúc chờ nói / đang nghe / đạt chỉ có Đóng, mic, Gợi ý | ok |
| R-CHAM-9 | Nút chữ nhỏ "Tôi đã nói đúng" **chỉ** hiện trên màn trượt. Bấm → kết quả trượt được **thay hẳn** bằng đạt nhờ gợi ý (R-TANG-3, R-LICH-4): không lùi tầng, không reset `intervalStep` / `tier3PassDays`, không chèn lại trong phiên, gặp lại hôm sau. Không bao giờ giúp lên tầng. Bấm ở **lần làm lại** trong phiên (thẻ đã trượt lần đầu) → chỉ cho thẻ rời phiên, kết quả trượt lần đầu giữ nguyên (R-TANG-5) | tầng 3, `intervalStep` 2, `tier3PassDays` 1, trượt vì STT nghe sai, bấm "Tôi đã nói đúng" ngày 11 → vẫn tầng 3, `intervalStep` 2, `tier3PassDays` 1, không quay lại trong phiên, đến hạn ngày 12 | ok |
| R-CHAM-10 | Chỉ ghi log **văn bản** speech-to-text nghe được (để chỉnh bộ so khớp sau này); không lưu âm thanh. Mỗi lần nói (cả lần nhắc lại) một dòng: thời điểm, từ đích, văn bản, khớp hay không. Giữ 500 dòng mới nhất; không có màn xem | nói "途中で諦めました" → log có chuỗi đó, khớp; dòng thứ 501 → dòng cũ nhất bị xoá; không có file âm thanh nào được lưu | ok |
| R-CHAM-11 | Không nghe được gì (văn bản speech-to-text rỗng, hoặc dịch vụ nhận giọng lỗi / bị từ chối quyền micro) → **không tính là một lần nói**: không chấm, không trượt, không ghi log; quay lại chờ nói, văn bản rỗng thì dòng trên mic đổi thành báo nhẹ "Chưa nghe rõ…" 3 giây (hoặc tới lần giữ mic kế; thiết kế 2026-12-08.4) (bước nhắc lại: chờ nhắc lại, không tính lần không khớp). Đồng hồ tầng 2–3: **văn bản rỗng** → chạy tiếp; **bị từ chối quyền micro / dịch vụ nhận giọng thiếu hoặc lỗi** (khay lỗi cố định `MicDenied`, `MicBlocked`, `SttMissing` đang mở) → **tạm dừng** suốt lúc khay mở (không chạy, không về đầy), đóng khay / sửa xong → chạy tiếp từ chỗ dừng (thiết kế 2026-12-08.5) | tầng 1 đã mở 3 gợi ý, thả mic khi chưa nói gì → báo nhẹ 3 giây rồi vẫn "Lần nói này là lần cuối", chưa trượt; nhắc lại mà không nghe được gì → vẫn chờ nhắc lại; tầng 2 còn 1,5 giây, thả mic không nói gì → đồng hồ vẫn chạy; tầng 2 còn 1,5 giây, giữ mic bị từ chối quyền → khay hiện, đồng hồ đứng ở 1,5 giây; đóng khay → chạy tiếp từ 1,5 giây | ok |
| R-CHAM-12 | Máy không có giọng đọc tiếng Nhật → khi trượt **bỏ bước phát âm mẫu**, vào thẳng chờ nhắc lại (nhắc lại chưa khớp lần 1 cũng không phát mẫu); nút loa tắt; dòng trên mic "Đọc theo cách đọc rồi giữ để nhắc lại". Hàng "Máy chưa có giọng đọc tiếng Nhật. Cách thêm" chỉ hiện ở **lần trượt đầu tiên trong phiên** (thiết kế 2026-12-08.4) | máy không có giọng ja-JP, A trượt (lần trượt đầu phiên) → chờ nhắc lại ngay, có hàng "Cách thêm"; B trượt sau đó → chỉ có nút loa tắt | ok |
| R-CHAM-13 | Lỗi cố định (từ chối quyền micro, từ chối hẳn, máy chưa nhận được tiếng Nhật) → khay lỗi trên màn Luyện; "Để sau" / Đóng **chỉ đóng khay**, quay lại chờ nói, không bỏ qua thẻ (R-CHAM-8). Giữ mic lần sau mà lỗi còn → khay hiện lại. Thiếu nhận giọng tiếng Nhật được **kiểm ngay khi vào Luyện**, không chặn thẻ đầu (R-TN-4): có kết quả thì khay hiện đè lên thẻ, đồng hồ tầng 2–3 dừng như R-CHAM-11. Lỗi hết (cho phép micro, quay lại app đã có quyền / đã tải gói) → khay tự đóng. Từ chối lần nữa và máy không hỏi lại → khay đổi sang "từ chối hẳn" | giữ mic, bị từ chối → khay "Hanasu cần micro"; "Để sau" → vẫn thẻ đó, chờ nói; giữ mic lại, vẫn bị từ chối → khay hiện lại; "Cho phép micro" → cho phép → khay đóng | ok |
| R-CHAM-14 | Tầng 3 **không có tình huống**: đạt khi câu có từ đích **và ít nhất một từ nội dung khác** (danh từ, động từ, tính từ, phó từ, liên thể từ — không tính trợ từ, trợ động từ, từ phụ thuộc, dấu câu), trong 8 giây | `チャンス`: "チャンスだ" → chưa đạt (nói tiếp được tới hết giờ); "いいチャンスがあった" → đạt | ok |

## Chuyển tầng (R-TANG) — SPEC §5

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-TANG-1 | Đạt, không dùng gợi ý → lên một tầng | tầng 1 đạt không gợi ý → tầng 2; tầng 2 đạt trong 3 giây không gợi ý → tầng 3 | ok |
| R-TANG-2 | Ở tầng 3, đạt không gợi ý → tính thêm một ngày đạt (`tier3PassDays` + 1) | tầng 3, `tier3PassDays` 1 → đạt → 2 | ok |
| R-TANG-3 | Đạt nhờ gợi ý → giữ nguyên tầng, gặp lại ngày hôm sau | tầng 2, mở 1 gợi ý rồi đạt ngày 5 → vẫn tầng 2, đến hạn ngày 6 | ok |
| R-TANG-4 | Trượt → phát âm mẫu, người học nhắc lại thành tiếng một lần, thẻ được chèn lại trong phiên (R-PHIEN-1); lùi một tầng (tầng 1 giữ nguyên). Trượt ở tầng 3 → về tầng 2 và `tier3PassDays` = 0 (lên lại tầng 3 phải đạt đủ 3 ngày mới) | tầng 3, `tier3PassDays` 2, trượt → tầng 2, `tier3PassDays` 0; tầng 1 trượt → tầng 1 | ok |
| R-TANG-5 | Mỗi thẻ chỉ được tính một lần mỗi phiên; làm lại sau khi trượt không giúp lên tầng | tầng 2 trượt (→ tầng 1), làm lại trong phiên đạt không gợi ý → vẫn tầng 1 | ok |
| R-TANG-6 | Tốt nghiệp khi đạt tầng 3 không gợi ý ở 3 ngày khác nhau, mỗi lần một tình huống khác | đạt tầng 3 ngày 4 (A), 11 (B), 25 (C) → `graduated` | ok |
| R-TANG-7 | Sau tốt nghiệp: kiểm tra lại sau 30 ngày, đề tầng 3. Đạt (kể cả nhờ gợi ý) → vẫn `graduated`, khoảng tới lần kiểm tra sau nhân đôi 30 → 60 → 120 → 240 ngày… Trượt → về tầng 2 [TK] | tốt nghiệp ngày 25 → kiểm tra ngày 55; đạt → ngày 115; đạt nhờ gợi ý → ngày 235; trượt ở lần nào → tầng 2 | ok |
| R-TANG-8 | Thẻ thiếu tình huống **vẫn lên tầng 3** như thẻ khác: ít hơn 3 tình huống → xoay vòng (R-CHAM-2); không có tình huống → đường lùi (R-CHAM-1, R-CHAM-14). Thẻ đang dừng ở tầng 2 theo luật cũ: lần đạt không gợi ý sau lên tầng 3 bình thường, không sửa dữ liệu | tầng 2, 0 tình huống, đạt không gợi ý → tầng 3; tầng 3 dùng nghĩa + nói một câu | ok |

## Lịch ôn (R-LICH) — SPEC §6

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-LICH-1 | Sau mỗi lần đạt không gợi ý, khoảng cách đến lần gặp sau theo dãy 1 → 3 → 7 → 14 ngày [TK] | đạt ngày 0 → hạn ngày 1; đạt ngày 1 → hạn ngày 4; đạt ngày 4 → hạn ngày 11; đạt ngày 11 → hạn ngày 25 | ok |
| R-LICH-2 | Trượt → gặp lại sau 1 ngày và **reset** khoảng ôn: `intervalStep` = 0 | `intervalStep` 2 (đang 7 ngày), trượt ngày 7 → đến hạn ngày 8, `intervalStep` 0 → lần đạt sau hẹn 1 ngày | ok |
| R-LICH-3 | Đường suôn sẻ: tầng 1 → tốt nghiệp sau 5 lần gặp, khoảng 25 ngày | gặp ngày 0 (t1), 1 (t2), 4 (t3), 11 (t3), 25 (t3) → tốt nghiệp ngày 25 | ok |
| R-LICH-4 | Đạt nhờ gợi ý → gặp lại sau 1 ngày, **giữ nguyên** `intervalStep` và `tier3PassDays` | tầng 3, `intervalStep` 2, `tier3PassDays` 1, đạt nhờ gợi ý ngày 11 → đến hạn ngày 12, vẫn `intervalStep` 2, `tier3PassDays` 1 | ok |
| R-LICH-5 | Ngày mới bắt đầu lúc **4:00 sáng** theo giờ máy (giống Anki) — áp cho đến hạn, từ mới mỗi ngày, ngày đạt tầng 3 | học lúc 0:30 ngày 8 → tính là ngày 7; học lúc 4:00 ngày 8 → ngày 8 | ok |

## Ngân sách thời gian mỗi ngày (R-NGAN) — SPEC §6a

Thay cho "tối đa 5 từ mới mỗi ngày". Không hiện con số nội bộ (`secPerCard`, `cardsPerWord`) cho người dùng.

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-NGAN-1 | Cài đặt duy nhất `dailyMinutes` ∈ {10, 15, 20, 30, 45, 60}, mặc định **20**. Đổi lúc nào cũng được; **có hiệu lực từ ngày học hôm sau** | ngày 5 đổi 20 → 45: ngày 5 vẫn tính 20, ngày 6 tính 45 | ok |
| R-NGAN-2 | Số từ mới hôm nay tính **một lần lúc bắt đầu ngày học** (4:00, R-LICH-5), không đổi trong ngày: `budget = dailyMinutes × 60`; `remaining = budget − (thẻ đến hạn hôm nay) × secPerCard`; `newToday = max(0, ⌊remaining / (secPerCard × cardsPerWord)⌋)`, trần `⌊budget / (secPerCard × cardsPerWord)⌋`. Mặc định `secPerCard` 12 giây, `cardsPerWord` 6,5 | 20 phút, 30 thẻ đến hạn → 1200 − 360 = 840 → ⌊840 / 78⌋ = 10 từ mới; 0 thẻ đến hạn → ⌊1200 / 78⌋ = 15 (trần); 100 thẻ đến hạn → 0 | ok |
| R-NGAN-3 | Thẻ đến hạn **luôn hiện đủ**, không bị cắt theo ngân sách; hết ngân sách chỉ làm số từ mới về 0 cho tới khi hết dồn | 20 phút, 150 thẻ đến hạn (sau mấy ngày nghỉ) → phiên có đủ 150 thẻ, 0 từ mới | ok |
| R-NGAN-4 | Tự hiệu chỉnh `secPerCard`: khi đã có dữ liệu ở **≥ 7 ngày học** khác nhau → trung vị thời gian thật mỗi lượt thẻ (từ lúc hiện đề đến lúc có kết quả), bỏ lượt > 60 giây. Tính lại **mỗi 7 ngày** | lượt 8, 10, 11, 14, 90 giây trong 7 ngày → bỏ 90 → `secPerCard` = 10,5 | ok |
| R-NGAN-5 | Tự hiệu chỉnh `cardsPerWord`: khi app đã có dữ liệu **≥ 30 ngày** → trung bình số lượt thật của các từ đã vào app ≥ 30 ngày. Tính lại mỗi 7 ngày | 3 từ vào app ≥ 30 ngày, đã gặp 5, 7, 9 lượt → `cardsPerWord` = 7 | ok |
| R-NGAN-6 | Chốt chất lượng: tỉ lệ **trượt ở lần thử đầu** của thẻ đến hạn trong 7 ngày học gần nhất > 30 % → `newToday` giảm một nửa (làm tròn xuống); giữ giảm cho tới khi tỉ lệ ≤ 20 % | tỉ lệ 35 % → newToday 10 → 5; hôm sau 25 % → vẫn giảm (5); tỉ lệ 18 % → hết giảm (10) | ok |

## Nhắc lại sau khi trượt (R-NHAC) — SPEC §5.3, quyết định 2026-12-07

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-NHAC-1 | Bước nhắc lại **chờ** người học: không tự chuyển thẻ, không giới hạn thời gian. Thoát bằng nút X như mọi lúc; thẻ đã tính trượt từ trước nên thoát lúc này không đổi gì [NC: production effect; tự chuyển = nút bỏ qua ẩn] | ngồi im 2 phút ở "Giữ để nhắc lại" → vẫn ở đó; bấm X → về Trang chủ, thẻ vẫn là trượt (đã lùi tầng, đến hạn mai) | ok |
| R-NHAC-2 | Câu nhắc lại phải **chứa từ đích**, kiểm bằng cùng bộ so khớp lúc chấm (R-CHAM-3) | đích `諦める`: nhắc "諦めます" → khớp; nhắc "はい" → không khớp | ok |
| R-NHAC-3 | Không khớp lần 1 → phát âm mẫu lần nữa và cho nói lại. Không khớp lần 2 → chấp nhận, chuyển thẻ | nhắc "はい" → phát mẫu lại → nhắc "はい" → chuyển thẻ | ok |
| R-NHAC-4 | Bấm "Tôi đã nói đúng" cũng kết thúc bước nhắc lại (kết quả theo R-CHAM-9) | đang "Giữ để nhắc lại", bấm "Tôi đã nói đúng" → không cần nhắc, chuyển thẻ, thẻ thành đạt nhờ gợi ý | ok |
| R-NHAC-5 | Bước nhắc lại không ảnh hưởng lịch ôn hay tầng (khớp hay không, mấy lần) | trượt tầng 2 → tầng 1, đến hạn mai; nhắc khớp ngay hay sau 2 lần → vẫn tầng 1, đến hạn mai | ok |

## Phiên luyện (R-PHIEN) — SPEC §1, §6

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-PHIEN-1 | Thẻ trượt được chèn lại **sau 5 thẻ khác**; phía sau còn ít hơn 5 thẻ thì đặt ở cuối phiên [TK — Nakata: giãn cách trong phiên dài hơn giúp nhớ tốt hơn] | hàng đợi A B C D E F G, A trượt → B C D E F A G; hàng đợi A B C, A trượt → B C A | ok |
| R-PHIEN-5 | Mỗi phiên một thẻ được chèn lại **tối đa 2 lần**; trượt lần thứ 3 thì không chèn nữa, để sang ngày hôm sau | A trượt lần 1 → chèn lại; lần 2 → chèn lại; lần 3 → rời phiên, đến hạn ngày mai | ok |
| R-PHIEN-2 | Phiên kết thúc khi hết thẻ đến hạn; không giới hạn số phút | còn 0 thẻ đến hạn → kết thúc phiên | ok |
| R-PHIEN-3 | Kết quả hiện tại chỗ rồi tự chuyển sang thẻ tiếp theo | đạt → hiện thẻ kết quả + "Đang chuyển sang từ tiếp theo…" → thẻ kế | ok |
| R-PHIEN-4 | Trang chủ chỉ hiện số từ cần nói hôm nay (R-PHIEN-6) và nút Bắt đầu; không thống kê, chuỗi ngày, điểm, bảng xếp hạng | số 12 → "12 · từ để nói hôm nay" + Bắt đầu, không gì khác | ok |
| R-PHIEN-6 | Số từ hôm nay = thẻ đến hạn (kể cả thẻ đã tốt nghiệp đến lịch kiểm tra lại) + từ mới vào app hôm nay (theo ngân sách, R-NGAN-2). Thẻ chèn lại sau khi trượt **không** làm tăng số. Mỗi thẻ được trừ ngay sau lần thử đầu tiên → số giảm dần trong lúc học | 6 thẻ đến hạn + 1 thẻ tốt nghiệp đến kiểm tra + 5 từ mới hôm nay → 12; thử thẻ đầu (đạt hay trượt) → 11; thẻ trượt quay lại trong phiên → vẫn 11 | ok |

## Trải nghiệm (R-TN) — người dùng chốt 2026-12-08 (mức "Chuẩn")

Không chỉ chạy đúng mà phải nhanh và không gây cảm giác treo. Đo trên máy thật bằng bản Hanasu Demo
(`python tool/device_check.py`); con số là ngưỡng **tối đa**, tính từ lúc chạm tới khung hình hiện kết quả.

| Mã | Quy tắc | Ví dụ | App |
|---|---|---|---|
| R-TN-1 | Chạm có phản hồi thấy được trong **≤ 100 ms**; không đợi dịch vụ ngoài mới đổi giao diện | giữ mic → mic và dòng "Đang nghe…" đổi ngay, kể cả khi dịch vụ nhận giọng chưa mở xong | ok |
| R-TN-2 | Mở màn mới: nội dung chính hiện trong **≤ 300 ms** | bấm Bắt đầu → đề + mic hiện ≤ 300 ms, mọi lần vào (L-2) | máy |
| R-TN-3 | Không bao giờ màn trắng/trống quá R-TN-2, và không nháy trạng thái sai trong lúc đang đọc dữ liệu | Trang chủ chưa đọc xong số từ → không hiện "0" / "không có từ", nút Bắt đầu chưa bật; Luyện chưa đọc xong thẻ → không hiện "hết phiên" | ok |
| R-TN-4 | Chờ dịch vụ ngoài (nhận giọng, giọng đọc, Anki, phân tích hình thái) **không chặn màn**: màn hiện bằng dữ liệu đã có, kết quả đến sau thì cập nhật; chờ ngay trước mắt người dùng quá **1 s** thì phải có trạng thái chờ hoặc bỏ qua; mọi lần chờ dịch vụ đều có giới hạn | kiểm "máy nhận được tiếng Nhật" không trả lời → thẻ đầu vẫn hiện ngay; 2 s sau báo thiếu gói → khay hiện đè lên thẻ, đồng hồ dừng | ok |
| R-TN-5 | Giữ mic → micro bắt đầu nghe trong **≤ 300 ms** | giữ mic rồi nói ngay → không mất âm đầu | máy |
| R-TN-6 | Thả mic → kết quả (đạt / trượt / "Chưa nghe rõ") trong **≤ 1 s**; chưa có thì hiện "Đang nhận dạng…" | thả mic sau khi nói → thẻ kết quả ≤ 1 s | máy |
| R-TN-7 | Chuyển động mượt: trong luồng chính, khung hình dựng quá **16 ms** không vượt **5 %** | vào Luyện, giữ/thả mic, quay về 5 lần → khung chậm ≤ 5 % | máy |

## Điểm còn mở — cần người dùng quyết định trước khi code phần liên quan

1. (SPEC §8) Các con số 21 ngày, 12 giây/thẻ, 6,5 lượt/từ, 3 và 8 giây, 1–3–7–14 ngày, 30 ngày, chèn sau 5 thẻ, tối đa 2 lần: cần
   thử với người dùng thật.
2. (R-TN) Thời gian mở app (khởi động lạnh tới Trang chủ có số từ) chưa có ngưỡng.

## Đã quyết (2026-12-07, người dùng trả lời)

| Câu hỏi | Quyết định | Quy tắc |
|---|---|---|
| Thẻ trượt quay lại đâu (SPEC §5 "cuối phiên" vs §6 "sau vài thẻ") | sau 5 thẻ khác; còn < 5 thì cuối phiên; tối đa 2 lần/phiên, lần 3 sang hôm sau | R-PHIEN-1, R-PHIEN-5, R-TANG-4 |
| Kiểm tra lại sau tốt nghiệp mà đạt | giữ `graduated`, khoảng nhân đôi 30 → 60 → 120 → 240…; đạt nhờ gợi ý cũng tính đạt | R-TANG-7 |
| Trượt có reset không | có: `intervalStep` = 0; trượt tầng 3 → tầng 2 và `tier3PassDays` = 0 | R-LICH-2, R-TANG-4 |
| Đạt nhờ gợi ý | giữ nguyên `intervalStep` và `tier3PassDays` | R-LICH-4 |
| Mốc đổi ngày | 4:00 sáng giờ máy, giống Anki | R-LICH-5 |
| Dữ liệu bộ kanji (gợi ý mức 2) | đóng gói bảng bộ thủ Khang Hy rút từ KANJIDIC2 (EDRDG, CC BY-SA 4.0) vào app — `assets/data/kanji_radicals.json`, sinh bằng `tool/gen_kanji_radicals.py` | R-CHAM-6 |
| "Tôi đã nói đúng" ở lần làm lại trong phiên | chỉ cho thẻ rời phiên; kết quả trượt lần đầu giữ nguyên | R-CHAM-9, R-TANG-5 |
| STT nghe sai (SPEC §8) | nút chữ nhỏ "Tôi đã nói đúng" chỉ ở màn trượt, tính như đạt nhờ gợi ý; chỉ log văn bản STT, không lưu âm thanh | R-CHAM-8, R-CHAM-9, R-CHAM-10 |
| "Số từ hôm nay" gồm gì | thẻ đến hạn (kể cả tốt nghiệp đến kiểm tra) + từ mới hôm nay (≤ 5); thẻ chèn lại không cộng; trừ sau lần thử đầu tiên | R-PHIEN-6 |
| Bấm "Tôi đã nói đúng" | thay hẳn kết quả trượt bằng đạt nhờ gợi ý: không lùi tầng, không reset, không chèn lại, gặp lại hôm sau | R-CHAM-9 |
| Người học không nhắc lại | app chờ, không tự chuyển, không giới hạn giờ; thoát bằng X | R-NHAC-1 |
| Câu nhắc lại cần chứa từ đích? | có, cùng bộ so khớp; không khớp lần 1 → phát mẫu lại, lần 2 → chấp nhận; "Tôi đã nói đúng" kết thúc bước này; không ảnh hưởng lịch ôn | R-NHAC-2…5 |
| Thẻ Anki thiếu tình huống | SPEC 2026-12-08 bản 2: không chặn — xoay vòng / đường lùi nghĩa + câu; thẻ đang dừng tầng 2 lên tầng 3 ở lần đạt sau (người dùng 2026-12-08) | R-TANG-8, R-CHAM-1, R-CHAM-14 |
| Thứ tự thẻ cùng ngày đủ điều kiện | nấc khoảng ôn lớn hơn trước (người dùng 2026-12-08, quyết định A) | R-VAO-2 |
| Nguồn từ (SPEC 2026-12-08, bản 2) | deck Anki người học chọn + ghép trường, khoá `ankiNoteId` — SPEC đã bỏ deck cố định / `GUID` / danh sách N5–N4 đóng gói; app không có sẵn từ nào, dữ liệu trong bản demo chỉ là dữ liệu giả | R-VAO-1, R-VAO-5 |
| Số từ mới mỗi ngày (SPEC 2026-12-08 §6a) | ngân sách phút thay cho tối đa 5 | R-VAO-2, R-NGAN |
| Chọn thẻ Anki nào, trường nào | người dùng tự chọn deck và ghép trường cho từng note type (app đoán sẵn theo tên trường) | R-VAO-5 |
| Nhận giọng nói (2026-12-08) | dịch vụ của hệ điều hành (`speech_to_text`, ja-JP) | R-CHAM-3 |
| So từ đích (2026-12-08) | phân tích hình thái native: Kuromoji IPADIC trên Android; luật so bằng Dart; nơi chưa có Kuromoji dùng bộ dự phòng | R-CHAM-3, R-CHAM-4, R-NHAC-2 |
| Phát âm mẫu (2026-12-08) | giọng đọc của máy (`flutter_tts`, ja-JP), đọc `reading` | R-TANG-4 |
| Log STT (2026-12-08) | bảng trong DB, 500 dòng mới nhất, không màn xem; cách xuất để sau | R-CHAM-10 |
| Sau 14 ngày `intervalStep` giữ 14? | không cần quyết: tốt nghiệp xảy ra trước khi vượt 14 ngày (tối đa 1 → 3 → 7 → 14), sau đó theo R-TANG-7 | — |
