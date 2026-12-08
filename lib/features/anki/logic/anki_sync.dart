import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/speech/reading_lookup.dart';
import '../../../core/utils/clock.dart';
import '../../budget/data/budget_repository.dart';
import '../../cards/data/card_repository.dart';
import '../../cards/data/models/card.dart';
import '../data/anki_config_repository.dart';
import '../data/anki_source.dart';
import '../data/anki_sync_status.dart';
import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import '../data/models/anki_note.dart';
import '../data/waiting_repository.dart';
import 'daily_plan.dart';
import 'field_mapper.dart';
import 'intake.dart';

/// Kết quả một lần đồng bộ.
enum SyncOutcome {
  /// Chưa chọn deck (R-VAO-5).
  notConfigured,

  /// Không đọc được Anki (chưa cài / chưa cấp quyền / lỗi đọc).
  unavailable,
  done,
}

/// Đồng bộ ngầm từ Anki, không cần người dùng bấm (R-VAO-3): thẻ đủ điều kiện vào danh sách chờ (R-VAO-1, 8), từ chờ
/// được chọn vào app theo ngân sách và thứ tự (R-VAO-2), cập nhật nội dung thẻ đã có mà giữ tiến độ (R-VAO-6), cách
/// đọc trống → tự lấy (R-VAO-7).
final class AnkiSync {
  AnkiSync({
    required this.source,
    required this.config,
    required this.cards,
    required this.clock,
    BudgetRepository? budget,
    WaitingRepository? waiting,
    ReadingLookup? readings,
    this.onStatus,
  }) : budget = budget ?? InMemoryBudgetRepository(),
       waiting = waiting ?? InMemoryWaitingRepository(),
       readings = readings ?? const MorphReadingLookup(null);

  final AnkiSource source;
  final AnkiConfigRepository config;
  final CardRepository cards;
  final Clock clock;

  /// Ngân sách thời gian: số từ mới mỗi ngày (R-VAO-2, R-NGAN-2).
  final BudgetRepository budget;

  /// Từ chờ vào app (R-VAO-2, R-VAO-8).
  final WaitingRepository waiting;

  /// Tự lấy cách đọc (R-VAO-7).
  final ReadingLookup readings;

  /// Báo trạng thái cho Trang chủ (`ankiSyncStatusProvider`).
  final void Function(AnkiSyncStatus status)? onStatus;

  Future<SyncOutcome> run() async {
    final cfg = await config.load();
    if (!cfg.isConfigured) {
      onStatus?.call(const AnkiSyncStatus(SyncPhase.notConfigured));
      return SyncOutcome.notConfigured;
    }
    onStatus?.call(
      AnkiSyncStatus(SyncPhase.syncing, firstSync: !cfg.syncedOnce),
    );
    try {
      final outcome = await _sync(cfg);
      onStatus?.call(
        AnkiSyncStatus(
          outcome == SyncOutcome.done ? SyncPhase.done : SyncPhase.failed,
        ),
      );
      return outcome;
    } catch (_) {
      onStatus?.call(const AnkiSyncStatus(SyncPhase.failed));
      rethrow;
    }
  }

  Future<SyncOutcome> _sync(AnkiConfig cfg) async {
    final Map<int, AnkiNoteType> types;
    final List<RawAnkiNote> raw;
    try {
      if (await source.access() != AnkiAccess.ready) {
        return SyncOutcome.unavailable;
      }
      types = {for (final t in await source.noteTypes()) t.id: t};
      raw = await source.matureNotes(
        deckNames: cfg.deckNames,
        minIntervalDays: matureIntervalDays,
      );
    } on Exception {
      // Đọc Anki lỗi (AnkiDroid bị gỡ, thu quyền…) → bỏ qua lần này, lần mở app sau thử lại.
      return SyncOutcome.unavailable;
    }
    final notes = <AnkiNote>[
      for (final r in raw..sort((a, b) => a.noteId.compareTo(b.noteId)))
        if ((types[r.noteTypeId], cfg.mappings[r.noteTypeId]) case (
          final type?,
          final mapping?,
        ))
          ?mapNote(r, type, mapping),
    ];

    final existing = await cards.all();
    final byId = {for (final c in existing) c.ankiNoteId: c};
    for (final n in notes) {
      final card = byId[n.noteId];
      if (card != null && !_sameContent(card, n)) {
        await cards.save(_updated(card, n));
      }
    }

    final today = studyDay(clock.now());
    final queued = await waiting.all();
    final queuedIds = {for (final w in queued) w.noteId};
    final fresh = [
      for (final n in notes)
        if (!byId.containsKey(n.noteId) && !queuedIds.contains(n.noteId))
          n.noteId,
    ];
    final tiers = fresh.isEmpty
        ? const <int, int>{}
        : await _intervalTiers(cfg.deckNames, fresh.toSet());
    final changes = refreshWaiting(
      eligible: notes,
      waiting: queued,
      inApp: byId.keys.toSet(),
      today: today,
      tierOf: (id) => tiers[id] ?? matureIntervalDays,
    );
    for (final id in changes.remove) {
      await waiting.remove(id);
    }
    for (final (i, w) in changes.save.indexed) {
      // Anki không có cách đọc → app tự tìm một lần để danh sách hỏi được trước khi vào app (R-VAO-7).
      if (w.note.reading.isEmpty && w.readings.isEmpty && !w.readingChosen) {
        changes.save[i] = w.copyWith(
          readings: await readings.readingsOf(w.note.target),
        );
      }
      await waiting.save(changes.save[i]);
    }

    final newToday = await planNewWords(
      budget: budget,
      cards: cards,
      today: today,
    );
    for (final w in pickToEnter(
      waiting: changes.save,
      existing: existing,
      today: today,
      newToday: newToday,
    )) {
      final n = w.note;
      await cards.save(
        enterCard(n, today, readings: w.readings, chosen: w.readingChosen),
      );
      await waiting.remove(n.noteId);
    }
    if (!cfg.syncedOnce) {
      // Đọc lại: khay Kết nối Anki có thể vừa lưu cấu hình mới trong lúc đồng bộ.
      await config.save((await config.load()).copyWith(syncedOnce: true));
    }
    return SyncOutcome.done;
  }

  /// Nấc khoảng ôn của các note [ids] (R-VAO-2): nấc cao nhất mà note còn có trong `prop:ivl>=N`.
  Future<Map<int, int>> _intervalTiers(List<String> decks, Set<int> ids) async {
    final out = {for (final id in ids) id: matureIntervalDays};
    try {
      for (final tier in intervalTiers.skip(1)) {
        final hits = (await source.matureNotes(
          deckNames: decks,
          minIntervalDays: tier,
        )).map((r) => r.noteId).where(ids.contains).toList();
        if (hits.isEmpty) break;
        for (final id in hits) {
          out[id] = tier;
        }
      }
    } on Exception {
      // Không xếp được theo nấc → giữ thứ tự Anki trả về.
    }
    return out;
  }

  /// R-VAO-6: nội dung theo Anki, giữ tiến độ. Anki không có cách đọc → giữ cách đọc app đã lấy / người học đã chọn.
  static Card _updated(Card card, AnkiNote n) {
    final fromAnki = n.reading.isNotEmpty;
    return card.copyWith(
      target: n.target,
      reading: fromAnki ? n.reading : card.reading,
      readingSource: fromAnki ? ReadingSource.anki : null,
      readingChoices: fromAnki ? const [] : null,
      meaningVi: n.meaningVi,
      situationsVi: n.situationsVi,
    );
  }

  static bool _sameContent(Card c, AnkiNote n) =>
      c.target == n.target &&
      (n.reading.isEmpty || c.reading == n.reading) &&
      c.meaningVi == n.meaningVi &&
      c.situationsVi.length == n.situationsVi.length &&
      Iterable<int>.generate(
        c.situationsVi.length,
      ).every((i) => c.situationsVi[i] == n.situationsVi[i]);
}

final ankiSyncProvider = Provider<AnkiSync>(
  (ref) => AnkiSync(
    source: ref.watch(ankiSourceProvider),
    config: ref.watch(ankiConfigRepositoryProvider),
    cards: ref.watch(cardRepositoryProvider),
    clock: ref.watch(clockProvider),
    budget: ref.watch(budgetRepositoryProvider),
    waiting: ref.watch(waitingRepositoryProvider),
    readings: ref.watch(readingLookupProvider),
    onStatus: ref.read(ankiSyncStatusProvider.notifier).set,
  ),
);
