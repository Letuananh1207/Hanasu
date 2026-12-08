import 'anki_note.dart';

/// Một từ trong danh sách **Từ chờ vào app** (SPEC §3, R-VAO-2, R-VAO-8): thẻ Anki đủ điều kiện, chưa vào app.
final class WaitingWord {
  const WaitingWord({
    required this.note,
    required this.firstSeen,
    required this.intervalTier,
    required this.sourceOrder,
    this.selected = true,
    this.readings = const [],
    this.readingChosen = false,
  });

  final AnkiNote note;

  /// Ngày học app thấy thẻ đủ điều kiện lần đầu.
  final DateTime firstSeen;

  /// Nấc khoảng ôn lúc thấy lần đầu (`intervalTiers`).
  final int intervalTier;

  /// Thứ tự Anki trả về trong lần thấy đầu.
  final int sourceOrder;

  /// Mặc định được chọn; bỏ chọn → không vào app (R-VAO-8).
  final bool selected;

  /// Cách đọc app tự lấy khi Anki không có (R-VAO-7), cách đang dùng tạm đứng đầu. Đã chọn → chỉ còn cách đã chọn.
  final List<String> readings;

  /// Người học đã chọn cách đọc (R-VAO-7) → vào app với `readingSource` = `user`.
  final bool readingChosen;

  int get noteId => note.noteId;

  /// Còn phải hỏi cách đọc (nút "Chọn cách đọc"): Anki không có cách đọc, app tìm ra ≥ 2 cách, chưa chọn.
  bool get needsReading =>
      note.reading.isEmpty && !readingChosen && readings.length > 1;

  WaitingWord copyWith({
    AnkiNote? note,
    bool? selected,
    List<String>? readings,
    bool? readingChosen,
  }) => WaitingWord(
    note: note ?? this.note,
    firstSeen: firstSeen,
    intervalTier: intervalTier,
    sourceOrder: sourceOrder,
    selected: selected ?? this.selected,
    readings: readings ?? this.readings,
    readingChosen: readingChosen ?? this.readingChosen,
  );
}
