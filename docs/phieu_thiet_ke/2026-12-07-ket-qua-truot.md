# Phiếu: Luyện · kết quả trượt

- Ngày: 2026-12-07 · Trạng thái: đã áp (2026-12-07.3)
- Đợi: logic phiên (chưa có kế hoạch)

## Dán vào canvas
- Màn / widget: Luyện — trạng thái **kết quả trượt** (cạnh artboard `Sentence`).
- Cần gì: khi trượt, app phát âm mẫu từ đích, người học nhắc lại thành tiếng **một lần**, rồi thẻ quay lại trong phiên.
- Các trạng thái phải vẽ: trượt vì hết giờ · trượt vì đã mở hết 3 gợi ý · đang phát âm mẫu · chờ người học nhắc lại · đang nghe lần nhắc lại · nhắc xong (chuyển thẻ) · đã bấm "Tôi đã nói đúng".
- Nút **"Tôi đã nói đúng"**: nút **chữ nhỏ**, chỉ có trên màn trượt (không có ở chờ nói / đang nghe / đạt). Không được nổi bật như nút chính — không phải nút bỏ qua.
- Luật phải theo:
  - R-CHAM-9: "Nút chữ nhỏ 'Tôi đã nói đúng' chỉ hiện trên màn trượt. Bấm → tính như đạt nhờ gợi ý: không lên tầng, gặp lại hôm sau. Không bao giờ giúp lên tầng."
  - R-PHIEN-1 / R-PHIEN-5: thẻ trượt chèn lại sau 5 thẻ khác, tối đa 2 lần mỗi phiên.
  - R-CHAM-7: "Trượt khi đã mở hết 3 gợi ý mà chưa nói được, hoặc hết giờ."
  - R-TANG-4: "Trượt → phát âm mẫu, người học nhắc lại thành tiếng một lần, thẻ quay lại trong phiên; lùi một tầng (tầng 1 giữ nguyên)."
  - R-CHAM-8: không nút tự đánh giá, Bỏ qua hay Tiếp.
  - SPEC §7: không điểm số.
- Chuỗi có sẵn: `practicePromptMeaning`, `practicePromptSituation`, `practiceHoldToSpeak` = "Giữ để nói", `practiceListening` = "Đang nghe…", `practiceHint`, `a11yResult` · chuỗi mới cần: "Tôi đã nói đúng", nhãn kết quả trượt, lời nhắc "nhắc lại", nhãn nút/khu nghe lại âm mẫu (nếu có).
- Dùng lại được: thẻ kết quả (`Sentence`: nền `surface`, bo 20, padding 18), nút mic 88, thanh tiến độ, nút Đóng. Màu xanh chỉ dành cho "Đạt" (DESIGN.md) — trượt cần cách thể hiện khác.
- Gợi ý (không bắt buộc): hiện từ đích + cách đọc (`target`, `reading`) trong thẻ kết quả khi phát âm mẫu.
- App đang có: chưa có — code chỉ dựng chờ nói, đang nghe, đạt.
