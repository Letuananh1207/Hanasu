import '../../cards/data/models/card.dart';
import '../data/models/anki_note.dart';

/// Ngưỡng interval để thẻ Anki vào app (R-VAO-1) [TK] — ngưỡng "mature" của Anki.
const matureIntervalDays = 21;

/// Tối đa từ mới mỗi ngày (R-VAO-2) [TK].
const maxNewPerDay = 5;

/// Thẻ mới vào app ở ngày học [today] từ các note Anki [notes] (R-VAO-2, 4). [notes] đã là note mature
/// (R-VAO-1: nguồn lọc bằng `prop:ivl>=`[matureIntervalDays]), theo thứ tự vào app.
///
/// [existing]: thẻ đã có trong app. Thẻ vào ở tầng 1, đến hạn ngay hôm nay; từ đích là nguyên trường của Anki (cả cụm).
List<Card> intake({
  required Iterable<AnkiNote> notes,
  required Iterable<Card> existing,
  required DateTime today,
}) {
  final known = {for (final c in existing) c.ankiNoteId};
  final addedToday = existing.where((c) => c.addedOn == today).length;
  final room = maxNewPerDay - addedToday;
  if (room <= 0) return const [];
  return notes
      .where((n) => !known.contains(n.noteId))
      .take(room)
      .map(
        (n) => Card(
          ankiNoteId: n.noteId,
          target: n.target,
          reading: n.reading,
          meaningVi: n.meaningVi,
          situationsVi: n.situationsVi,
          tier: CardTier.tier1,
          tier3PassDays: 0,
          intervalStep: 0,
          dueDate: today,
          addedOn: today,
        ),
      )
      .toList();
}
