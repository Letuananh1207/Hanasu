import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../cards/data/card_repository.dart';
import '../../cards/data/models/card.dart';
import '../data/anki_config_repository.dart';
import '../data/anki_source.dart';
import '../data/anki_sync_status.dart';
import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import '../data/models/anki_note.dart';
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

/// Đồng bộ ngầm từ Anki, không cần người dùng bấm (R-VAO-3): thêm thẻ mature mới (R-VAO-1, 2), cập nhật nội dung thẻ
/// đã có mà giữ tiến độ (R-VAO-6).
final class AnkiSync {
  AnkiSync({
    required this.source,
    required this.config,
    required this.cards,
    required this.clock,
    this.onStatus,
  });

  final AnkiSource source;
  final AnkiConfigRepository config;
  final CardRepository cards;
  final Clock clock;

  /// Báo trạng thái cho Trang chủ (`ankiSyncStatusProvider`).
  final void Function(AnkiSyncStatus status)? onStatus;

  Future<SyncOutcome> run() async {
    final cfg = await config.load();
    if (!cfg.isConfigured) {
      onStatus?.call(const AnkiSyncStatus(SyncPhase.notConfigured));
      return SyncOutcome.notConfigured;
    }
    onStatus?.call(AnkiSyncStatus(SyncPhase.syncing, firstSync: !cfg.syncedOnce));
    try {
      final outcome = await _sync(cfg);
      onStatus?.call(AnkiSyncStatus(
        outcome == SyncOutcome.done ? SyncPhase.done : SyncPhase.failed,
      ));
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
        if ((types[r.noteTypeId], cfg.mappings[r.noteTypeId])
            case (final type?, final mapping?))
          ?mapNote(r, type, mapping),
    ];

    final existing = await cards.all();
    final byId = {for (final c in existing) c.ankiNoteId: c};
    for (final n in notes) {
      final card = byId[n.noteId];
      if (card != null && !_sameContent(card, n)) {
        await cards.save(card.copyWith(
          target: n.target,
          reading: n.reading,
          meaningVi: n.meaningVi,
          situationsVi: n.situationsVi,
        ));
      }
    }

    final today = studyDay(clock.now());
    for (final c in intake(notes: notes, existing: existing, today: today)) {
      await cards.save(c);
    }
    if (!cfg.syncedOnce) {
      // Đọc lại: khay Kết nối Anki có thể vừa lưu cấu hình mới trong lúc đồng bộ.
      await config.save((await config.load()).copyWith(syncedOnce: true));
    }
    return SyncOutcome.done;
  }

  static bool _sameContent(Card c, AnkiNote n) =>
      c.target == n.target &&
      c.reading == n.reading &&
      c.meaningVi == n.meaningVi &&
      c.situationsVi.length == n.situationsVi.length &&
      Iterable<int>.generate(c.situationsVi.length)
          .every((i) => c.situationsVi[i] == n.situationsVi[i]);
}

final ankiSyncProvider = Provider<AnkiSync>(
  (ref) => AnkiSync(
    source: ref.watch(ankiSourceProvider),
    config: ref.watch(ankiConfigRepositoryProvider),
    cards: ref.watch(cardRepositoryProvider),
    clock: ref.watch(clockProvider),
    onStatus: ref.read(ankiSyncStatusProvider.notifier).set,
  ),
);
