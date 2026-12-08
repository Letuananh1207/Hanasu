import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/app/demo/demo_anki_source.dart';
import 'package:hanasu/app/demo/demo_seed.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/waiting_repository.dart';
import 'package:hanasu/features/anki/logic/anki_sync.dart';
import 'package:hanasu/features/anki/logic/intake.dart';
import 'package:hanasu/features/budget/data/budget_repository.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../fakes/speech_fake.dart';

DemoData dataFromDisk() =>
    DemoData.parse(File(DemoAnkiSource.assetPath).readAsStringSync());

/// Bản Hanasu Demo chạy trên dữ liệu giả của người dùng (`assets/demo/hanasu_mock.json`).
void main() {
  // "Hôm nay" của file là 2026-12-08; chạy ngày 2026-12-01 → mọi ngày dời −7.
  final clock = FakeClock(DateTime(2026, 12, 1, 10));
  final today = DateTime(2026, 12, 1);
  DemoAnkiSource source() => DemoAnkiSource(() async => dataFromDisk());

  test(
    'nguồn giả: deck (kèm deck cha), 2 note type, lọc khoảng ôn lớn nhất của note như prop:ivl>=',
    () async {
      final s = source();
      expect((await s.decks()).map((d) => d.name), [
        'Hanasu',
        'Hanasu::Từ nói thực tế',
        'Core 2k',
      ]);
      expect((await s.noteTypes()).map((t) => t.name), [
        'Hanasu (Từ/Cách đọc/Nghĩa/Tình huống)',
        'Japanese (recognition)',
      ]);
      final mature = await s.matureNotes(
        deckNames: ['Hanasu', 'Core 2k'],
        minIntervalDays: matureIntervalDays,
      );
      final ids = mature.map((n) => n.noteId % 100).toSet();
      // 20 ngày, đang học, thẻ mới: chưa đủ điều kiện; ghi chú 2 thẻ 19 + 24 ngày → lấy 24 → đủ.
      expect(ids.containsAll([1, 17, 23, 24, 25]), isTrue);
      expect(ids.intersection({20, 21, 22}), isEmpty);
      expect(
        await s.matureNotes(deckNames: ['Core 2k'], minIntervalDays: 0),
        hasLength(2),
      );
    },
  );

  test(
    'lần mở đầu: gieo thẻ, lịch sử, cấu hình từ file; đồng bộ thật đưa từ chờ vào app; lần sau không gieo lại',
    () async {
      final config = InMemoryAnkiConfigRepository();
      final cards = InMemoryCardRepository();
      final budget = InMemoryBudgetRepository();
      final waiting = InMemoryWaitingRepository();
      final s = source();
      expect(
        await seedDemo(
          config: config,
          cards: cards,
          budget: budget,
          source: s,
          clock: clock,
        ),
        isTrue,
      );
      final seeded = {for (final c in await cards.all()) c.ankiNoteId % 100: c};
      expect(seeded, hasLength(16));
      expect(seeded.values.map((c) => c.tier).toSet(), CardTier.values.toSet());
      expect(seeded[1]!.addedOn, today);
      expect(seeded[1]!.dueDate, today);
      expect(seeded[13]!.dueDate, DateTime(2026, 12, 2));
      expect(seeded[14]!.selected, isFalse);
      expect(seeded[12]!.missingSituation, isTrue);
      expect(seeded[16]!.readingSource, ReadingSource.user);
      // Tốt nghiệp, khoảng kiểm tra 60 ngày → đã đạt 1 lần kiểm tra lại.
      expect(seeded[9]!.intervalStep, 1);
      expect(await budget.laps(), hasLength(8));
      expect((await config.load()).mappings, hasLength(2));

      final sync = AnkiSync(
        source: s,
        config: config,
        cards: cards,
        clock: clock,
        budget: budget,
        waiting: waiting,
      );
      expect(await sync.run(), SyncOutcome.done);
      final all = {for (final c in await cards.all()) c.ankiNoteId % 100: c};
      // 20 phút, 10 thẻ ôn đến hạn → ⌊(1200 − 120) / 78⌋ = 13, đã vào hôm nay 2 → còn 11: cả 5 từ chờ vào app.
      expect(all.keys.toSet().difference(seeded.keys.toSet()), {
        17,
        18,
        19,
        23,
        24,
      });
      expect(await waiting.all(), isEmpty);
      // Thiếu Nghĩa → không vào app (R-VAO-5); furigana trong trường Từ → cách đọc (R-VAO-5).
      expect(all.containsKey(25), isFalse);
      expect(all[24]!.target, '諦める');
      expect(all[24]!.reading, 'あきらめる');
      expect(all[24]!.meaningVi, 'từ bỏ, bỏ cuộc');
      // Đồng bộ không đè tiến độ thẻ đã gieo (R-VAO-6).
      expect(all[7]!.tier3PassDays, 2);
      // Trang chủ: thẻ đến hạn (bỏ thẻ đã bỏ chọn) + từ mới hôm nay.
      expect(await cards.dueCards(today), hasLength(17));

      expect(
        await seedDemo(
          config: config,
          cards: cards,
          budget: budget,
          source: s,
          clock: clock,
        ),
        isFalse,
      );
    },
  );
}
