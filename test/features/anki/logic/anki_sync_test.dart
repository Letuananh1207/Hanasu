import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/anki_sync_status.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/logic/anki_sync.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';

import '../../../fakes/anki_fake.dart';
import '../../../fakes/cards.dart';

final class _Clock implements Clock {
  @override
  DateTime now() => day(0).add(const Duration(hours: 10));
}

const _cfg = AnkiConfig(
  deckNames: ['N2'],
  mappings: {100: FieldMapping(target: 'Expression', meaningVi: 'Meaning')},
);

AnkiSync sync(
  FakeAnkiSource source,
  InMemoryCardRepository cards, {
  AnkiConfigRepository? config,
  List<AnkiSyncStatus>? statuses,
}) => AnkiSync(
  source: source,
  config: config ?? InMemoryAnkiConfigRepository(_cfg),
  cards: cards,
  clock: _Clock(),
  onStatus: statuses?.add,
);

void main() {
  test('chưa cài / chưa cấp quyền AnkiDroid → không đọc, không lỗi', () async {
    for (final a in [
      AnkiAccess.unsupported,
      AnkiAccess.notInstalled,
      AnkiAccess.needsPermission,
    ]) {
      final cards = InMemoryCardRepository();
      final source = FakeAnkiSource(notes: [fakeNote(1)], accessState: a);
      expect(await sync(source, cards).run(), SyncOutcome.unavailable);
      expect(await cards.all(), isEmpty);
    }
  });

  test('đọc Anki lỗi → bỏ qua lần này, thẻ cũ giữ nguyên', () async {
    final cards = InMemoryCardRepository([card(id: 9)]);
    final source = FakeAnkiSource(notes: [fakeNote(1)], throwOnRead: true);
    expect(await sync(source, cards).run(), SyncOutcome.unavailable);
    expect((await cards.all()).map((c) => c.ankiNoteId), [9]);
  });

  test('thẻ vào theo thứ tự tạo note trong Anki', () async {
    final cards = InMemoryCardRepository();
    final source = FakeAnkiSource(
      notes: [
        for (final id in [
          7,
          3,
          5,
          1,
          6,
          2,
          4,
          9,
          8,
          10,
          12,
          11,
          13,
          15,
          14,
          17,
          16,
        ])
          fakeNote(id),
      ],
    );
    await sync(source, cards).run();
    // Ngân sách mặc định cho 15 từ mới (R-NGAN-2): lấy 15 note tạo sớm nhất.
    expect((await cards.all()).map((c) => c.ankiNoteId), [
      for (var i = 1; i <= 15; i++) i,
    ]);
  });

  test(
    'trạng thái cho Trang chủ: lần đầu "đang đồng bộ lần đầu" → xong, lưu đã đồng bộ; lần sau không còn là lần đầu',
    () async {
      final repo = InMemoryAnkiConfigRepository(_cfg);
      final statuses = <AnkiSyncStatus>[];
      final source = FakeAnkiSource(notes: [fakeNote(1)]);
      await sync(
        source,
        InMemoryCardRepository(),
        config: repo,
        statuses: statuses,
      ).run();
      expect(statuses, const [
        AnkiSyncStatus(SyncPhase.syncing, firstSync: true),
        AnkiSyncStatus(SyncPhase.done),
      ]);
      expect((await repo.load()).syncedOnce, isTrue);

      statuses.clear();
      source.throwOnRead = true;
      await sync(
        source,
        InMemoryCardRepository(),
        config: repo,
        statuses: statuses,
      ).run();
      expect(statuses, const [
        AnkiSyncStatus(SyncPhase.syncing),
        AnkiSyncStatus(SyncPhase.failed),
      ]);
    },
  );

  test('chưa chọn deck → trạng thái chưa kết nối', () async {
    final statuses = <AnkiSyncStatus>[];
    await sync(
      FakeAnkiSource(),
      InMemoryCardRepository(),
      config: InMemoryAnkiConfigRepository(),
      statuses: statuses,
    ).run();
    expect(statuses, const [AnkiSyncStatus(SyncPhase.notConfigured)]);
  });
}
