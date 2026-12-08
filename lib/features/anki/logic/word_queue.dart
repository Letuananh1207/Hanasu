import '../../cards/data/card_repository.dart';
import '../../cards/data/models/card.dart';
import '../data/models/waiting_word.dart';
import '../data/waiting_repository.dart';
import 'intake.dart';

/// Một dòng trong danh sách Từ chờ vào app / mục lọc Thiếu tình huống (SPEC §3).
final class QueueWord {
  const QueueWord({
    required this.noteId,
    required this.target,
    required this.meaningVi,
    required this.selected,
    this.reading = '',
    this.readingChoices = const [],
    this.card,
  });

  final int noteId;
  final String target;
  final String meaningVi;
  final bool selected;

  /// Cách đọc đang dùng (tạm, khi còn [readingChoices]).
  final String reading;

  /// Còn phải chọn cách đọc (R-VAO-7): các cách đọc để chọn; rỗng = không hỏi.
  final List<String> readingChoices;

  /// Thẻ đã vào app; null = đang chờ.
  final Card? card;

  bool get needsReading => readingChoices.length > 1;
}

QueueWord _fromWaiting(WaitingWord w) => QueueWord(
  noteId: w.noteId,
  target: w.note.target,
  meaningVi: w.note.meaningVi,
  selected: w.selected,
  reading: w.note.reading.isNotEmpty
      ? w.note.reading
      : (w.readings.isEmpty ? '' : w.readings.first),
  readingChoices: w.needsReading ? w.readings : const [],
);

QueueWord _fromCard(Card c) => QueueWord(
  noteId: c.ankiNoteId,
  target: c.target,
  meaningVi: c.meaningVi,
  selected: c.selected,
  reading: c.reading,
  readingChoices: c.needsReading ? c.readingChoices : const [],
  card: c,
);

/// Từ chờ vào app theo thứ tự sẽ vào (R-VAO-2).
List<QueueWord> waitingList(Iterable<WaitingWord> waiting) => [
  for (final w in waiting.toList()..sort(compareWaiting)) _fromWaiting(w),
];

/// Từ đã vào app, theo thứ tự đã vào (ngày vào, rồi mã note).
List<QueueWord> inAppList(Iterable<Card> cards) => [
  for (final c
      in cards.toList()..sort((a, b) {
        final d = a.addedOn.compareTo(b.addedOn);
        return d != 0 ? d : a.ankiNoteId.compareTo(b.ankiNoteId);
      }))
    _fromCard(c),
];

/// Mục lọc **Thiếu tình huống** (R-VAO-9): cả từ đang chờ lẫn đã vào app, sắp lên tầng 3 trước — tầng 3 / tốt nghiệp →
/// tầng 2 → tầng 1 → đang chờ; cùng tầng → đến hạn sớm hơn trước; đang chờ theo thứ tự vào app.
List<QueueWord> missingSituationList(
  Iterable<Card> cards,
  Iterable<WaitingWord> waiting,
) {
  int rank(Card c) => switch (c.tier) {
    CardTier.tier3 || CardTier.graduated => 0,
    CardTier.tier2 => 1,
    CardTier.tier1 => 2,
  };
  final inApp = cards.where((c) => c.missingSituation).toList()
    ..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.dueDate.compareTo(b.dueDate);
    });
  return [
    for (final c in inApp) _fromCard(c),
    for (final w in waiting.toList()..sort(compareWaiting))
      if (w.note.situationsVi.isEmpty) _fromWaiting(w),
  ];
}

/// Chọn / bỏ chọn một từ (R-VAO-8): từ đang chờ → đổi lựa chọn trong danh sách chờ; thẻ đã vào app → đổi `selected`,
/// tiến độ giữ nguyên.
Future<void> setWordSelected({
  required int noteId,
  required bool selected,
  required WaitingRepository waiting,
  required CardRepository cards,
}) async {
  for (final w in await waiting.all()) {
    if (w.noteId == noteId) {
      await waiting.save(w.copyWith(selected: selected));
      return;
    }
  }
  for (final c in await cards.all()) {
    if (c.ankiNoteId == noteId) {
      await cards.save(c.copyWith(selected: selected));
      return;
    }
  }
}

/// Người học chọn cách đọc cho từ đa âm (R-VAO-7): lưu lại, không hỏi nữa.
Card chooseReading(Card card, String reading) =>
    card.withChosenReading(reading);

/// Chọn cách đọc trong danh sách Từ chờ vào app (WordsReadingPick, R-VAO-7): từ đang chờ → vào app với cách đã chọn;
/// thẻ đã vào app → [chooseReading]. Chọn ở đây hay trên màn Luyện đều lưu như nhau.
Future<void> setWordReading({
  required int noteId,
  required String reading,
  required WaitingRepository waiting,
  required CardRepository cards,
}) async {
  for (final w in await waiting.all()) {
    if (w.noteId == noteId) {
      await waiting.save(w.copyWith(readings: [reading], readingChosen: true));
      return;
    }
  }
  for (final c in await cards.all()) {
    if (c.ankiNoteId == noteId) {
      await cards.save(chooseReading(c, reading));
      return;
    }
  }
}
