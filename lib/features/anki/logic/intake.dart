import '../../cards/data/models/card.dart';
import '../data/models/anki_note.dart';
import '../data/models/waiting_word.dart';

/// Ngưỡng interval để thẻ Anki vào app (R-VAO-1) [TK] — ngưỡng "mature" của Anki.
const matureIntervalDays = 21;

/// Nấc khoảng ôn để xếp thẻ thấy cùng ngày (R-VAO-2). AnkiDroid không cho đọc khoảng ôn, chỉ tìm được `prop:ivl>=N`.
const intervalTiers = [21, 30, 45, 60, 90, 120, 180, 365];

/// Thứ tự vào app (R-VAO-2): thấy đủ điều kiện sớm hơn trước; cùng ngày → nấc khoảng ôn lớn hơn trước; cùng nấc →
/// thứ tự Anki trả về.
int compareWaiting(WaitingWord a, WaitingWord b) {
  final byDay = a.firstSeen.compareTo(b.firstSeen);
  if (byDay != 0) return byDay;
  final byTier = b.intervalTier.compareTo(a.intervalTier);
  if (byTier != 0) return byTier;
  return a.sourceOrder.compareTo(b.sourceOrder);
}

/// Thay đổi danh sách chờ sau một lần đọc Anki.
typedef WaitingChanges = ({List<WaitingWord> save, List<int> remove});

/// Cập nhật danh sách chờ từ các note đủ điều kiện [eligible] (theo thứ tự Anki trả về): note mới → thêm (thấy lần
/// đầu hôm nay, nấc theo [tierOf]); note đã chờ → cập nhật nội dung, giữ ngày thấy và lựa chọn (R-VAO-8); note không
/// còn đủ điều kiện hoặc đã vào app → bỏ khỏi danh sách.
WaitingChanges refreshWaiting({
  required List<AnkiNote> eligible,
  required Iterable<WaitingWord> waiting,
  required Set<int> inApp,
  required DateTime today,
  required int Function(int noteId) tierOf,
}) {
  final old = {for (final w in waiting) w.noteId: w};
  final save = <WaitingWord>[];
  final keep = <int>{};
  for (final (i, n) in eligible.indexed) {
    if (inApp.contains(n.noteId)) continue;
    keep.add(n.noteId);
    final w = old[n.noteId];
    save.add(
      w?.copyWith(note: n) ??
          WaitingWord(
            note: n,
            firstSeen: today,
            intervalTier: tierOf(n.noteId),
            sourceOrder: i,
          ),
    );
  }
  return (
    save: save,
    remove: [
      for (final id in old.keys)
        if (!keep.contains(id)) id,
    ],
  );
}

/// Từ vào app ở ngày học [today] (R-VAO-2, R-VAO-8): từ đang chờ **được chọn**, theo [compareWaiting], tối đa
/// [newToday] (R-NGAN-2) trừ số đã vào hôm nay.
List<WaitingWord> pickToEnter({
  required Iterable<WaitingWord> waiting,
  required Iterable<Card> existing,
  required DateTime today,
  required int newToday,
}) {
  final room = newToday - existing.where((c) => c.addedOn == today).length;
  if (room <= 0) return const [];
  return (waiting.where((w) => w.selected).toList()..sort(compareWaiting))
      .take(room)
      .toList();
}

/// Thẻ mới vào app: tầng 1, đến hạn ngay hôm nay; từ đích là nguyên trường của Anki (cả cụm, R-VAO-4).
/// [readings]: cách đọc app tự lấy khi Anki không có (R-VAO-7) — nhiều hơn một → chờ người học chọn; [chosen]: người
/// học đã chọn trong danh sách Từ chờ vào app (cách đầu của [readings]).
Card enterCard(
  AnkiNote n,
  DateTime today, {
  List<String> readings = const [],
  bool chosen = false,
}) {
  final fromAnki = n.reading.isNotEmpty;
  final byUser = !fromAnki && chosen && readings.isNotEmpty;
  return Card(
    ankiNoteId: n.noteId,
    target: n.target,
    reading: fromAnki ? n.reading : (readings.isEmpty ? '' : readings.first),
    meaningVi: n.meaningVi,
    situationsVi: n.situationsVi,
    tier: CardTier.tier1,
    tier3PassDays: 0,
    intervalStep: 0,
    dueDate: today,
    addedOn: today,
    readingSource: fromAnki
        ? ReadingSource.anki
        : (byUser ? ReadingSource.user : ReadingSource.auto),
    readingChoices: !fromAnki && !byUser && readings.length > 1
        ? readings
        : const [],
  );
}
