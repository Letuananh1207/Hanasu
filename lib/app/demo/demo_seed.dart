import 'dart:math' as math;

import '../../core/utils/clock.dart';
import '../../features/anki/data/anki_config_repository.dart';
import '../../features/anki/data/models/anki_config.dart';
import '../../features/budget/data/budget_repository.dart';
import '../../features/budget/data/models/budget.dart';
import '../../features/cards/data/card_repository.dart';
import '../../features/cards/data/models/card.dart';
import '../../features/practice/logic/grading.dart';
import 'demo_anki_source.dart';

/// Lần mở đầu của app Hanasu Demo: gieo dữ liệu giả của người dùng (`hanasu_mock.json`) — cấu hình Anki đã kết nối
/// (deck + cách ghép trường), thẻ đã vào app (`appCards`, đủ các trường hợp), lịch sử luyện (`reviewLog`), số phút.
/// Ngày trong file dời theo ngày học thật của máy ("hôm nay" của file = hôm nay). Các note còn lại vào qua đồng bộ thật.
/// Đã có cấu hình → không làm gì (giữ tiến độ). Trả về đã gieo hay chưa.
Future<bool> seedDemo({
  required AnkiConfigRepository config,
  required CardRepository cards,
  required BudgetRepository budget,
  required DemoAnkiSource source,
  required Clock clock,
}) async {
  if ((await config.load()).isConfigured) return false;
  final d = await source.data();
  final today = studyDay(clock.now());
  final shift = today.difference(d.today).inDays;
  DateTime date(Object? iso) => addDays(DateTime.parse(iso! as String), shift);

  for (final c in d.appCards) {
    final graduated = c['tier'] == 'graduated';
    final recheck = c['recheckIntervalDays'] as int?;
    await cards.save(
      Card(
        ankiNoteId: c['ankiNoteId']! as int,
        target: c['target']! as String,
        reading: c['reading']! as String,
        meaningVi: c['meaningVi']! as String,
        situationsVi: (c['situationsVi']! as List).cast<String>(),
        tier: graduated
            ? CardTier.graduated
            : CardTier.values[(c['tier']! as int) - 1],
        tier3PassDays: c['tier3PassDays']! as int,
        // Sau tốt nghiệp app đếm số lần kiểm tra lại đã đạt (30 → 60 → 120…), không phải bước 1–3–7–14.
        intervalStep: graduated && recheck != null
            ? (math.log(recheck / graduatedFirstInterval) / math.ln2).round()
            : c['intervalStep']! as int,
        dueDate: date(c['dueDate']),
        addedOn: date(c['enteredAppOn']),
        selected: c['selected'] as bool? ?? true,
        readingSource: ReadingSource.values.byName(
          c['readingSource'] as String? ?? 'anki',
        ),
      ),
    );
  }

  final entered = {
    for (final c in d.appCards)
      c['ankiNoteId']! as int: date(c['enteredAppOn']),
  };
  for (final r in d.reviewLog) {
    final id = r['ankiNoteId']! as int;
    final day = date(r['date']);
    await budget.addLap(
      LapRecord(
        day: day,
        cardId: id,
        took: Duration(milliseconds: r['durationMs']! as int),
        first: r['firstAttempt']! as bool,
        failed: r['result'] == 'fail',
        review: entered[id]?.isBefore(day) ?? true,
      ),
    );
  }
  await budget.saveMinutes(DailyMinutes(current: d.dailyMinutes));

  final types = {for (final t in d.noteTypes) t.name: t.id};
  await config.save(
    AnkiConfig(
      deckNames: d.decks,
      mappings: {
        for (final e in d.fieldMap.entries)
          types[e.key]!: FieldMapping(
            target: e.value['target']!,
            reading: e.value['reading'],
            meaningVi: e.value['meaning']!,
            situations: [?e.value['situations']],
          ),
      },
      syncedOnce: true,
    ),
  );
  return true;
}
