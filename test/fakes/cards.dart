import 'package:hanasu/features/cards/data/models/card.dart';

/// Ngày học thứ [n] (ngày 0 = 2026-12-01) — khớp cách đếm "ngày 0, 1, 4…" trong sổ quy tắc.
DateTime day(int n) => DateTime(2026, 12, 1 + n);

const situationA = 'Kể rằng bạn từng định học tiếng Hàn, nhưng giữa chừng thì bỏ.';
const situationB = 'Tình huống B';
const situationC = 'Tình huống C';

/// Thẻ `諦める` (ví dụ trong thiết kế / sổ quy tắc).
Card card({
  int id = 1,
  String target = '諦める',
  String reading = 'あきらめる',
  CardTier tier = CardTier.tier1,
  int tier3PassDays = 0,
  int intervalStep = 0,
  DateTime? due,
  DateTime? addedOn,
  List<String> situations = const [situationA, situationB, situationC],
}) =>
    Card(
      ankiNoteId: id,
      target: target,
      reading: reading,
      meaningVi: 'từ bỏ, bỏ cuộc',
      situationsVi: situations,
      tier: tier,
      tier3PassDays: tier3PassDays,
      intervalStep: intervalStep,
      dueDate: due ?? day(0),
      addedOn: addedOn ?? day(0),
    );
