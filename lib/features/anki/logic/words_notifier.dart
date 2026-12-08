import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cards/data/card_repository.dart';
import '../data/anki_config_repository.dart';
import '../data/waiting_repository.dart';
import 'word_queue.dart';

/// Tab của khay Từ chờ vào app (thiết kế 2026-12-08.8, `Words*`).
enum WordsTab { queue, inApp, missing }

/// Dữ liệu khay Từ chờ vào app.
final class WordsView {
  const WordsView({
    required this.connected,
    this.queue = const [],
    this.inApp = const [],
    this.missing = const [],
  });

  /// Chưa kết nối Anki → `WordsNotConnected`.
  final bool connected;

  /// Đang chờ, theo thứ tự sẽ vào app (R-VAO-2).
  final List<QueueWord> queue;

  /// Đã vào app (R-VAO-8).
  final List<QueueWord> inApp;

  /// Thiếu tình huống (R-VAO-9).
  final List<QueueWord> missing;

  List<QueueWord> of(WordsTab tab) => switch (tab) {
    WordsTab.queue => queue,
    WordsTab.inApp => inApp,
    WordsTab.missing => missing,
  };

  WordsView _mapWords(QueueWord Function(QueueWord) f) => WordsView(
    connected: connected,
    queue: queue.map(f).toList(),
    inApp: inApp.map(f).toList(),
    missing: missing.map(f).toList(),
  );
}

final wordsProvider =
    AsyncNotifierProvider.autoDispose<WordsNotifier, WordsView>(
      WordsNotifier.new,
    );

class WordsNotifier extends AsyncNotifier<WordsView> {
  @override
  Future<WordsView> build() async {
    // Đồng bộ chạy nền có thể đổi danh sách chờ lúc khay đang mở → đọc lại.
    final sub = ref
        .read(waitingRepositoryProvider)
        .changes
        .listen((_) => _reload());
    ref.onDispose(sub.cancel);
    return _read();
  }

  /// Bấm một dòng: đổi chọn, lưu ngay (R-VAO-8). Giao diện đổi trước, ghi sau (R-TN-1).
  Future<void> toggle(QueueWord word) async {
    final selected = !word.selected;
    _patch(word.noteId, (w) => _with(w, selected: selected));
    await setWordSelected(
      noteId: word.noteId,
      selected: selected,
      waiting: ref.read(waitingRepositoryProvider),
      cards: ref.read(cardRepositoryProvider),
    );
  }

  /// Chọn cách đọc (WordsReadingPick, R-VAO-7): lưu `user`, dòng bỏ nút "Chọn cách đọc".
  Future<void> chooseReading(QueueWord word, String reading) async {
    _patch(word.noteId, (w) => _with(w, reading: reading, choices: const []));
    await setWordReading(
      noteId: word.noteId,
      reading: reading,
      waiting: ref.read(waitingRepositoryProvider),
      cards: ref.read(cardRepositoryProvider),
    );
  }

  void _patch(int noteId, QueueWord Function(QueueWord) f) {
    final view = state.value;
    if (view == null) return;
    state = AsyncData(view._mapWords((w) => w.noteId == noteId ? f(w) : w));
  }

  Future<void> _reload() async {
    final view = await _read();
    if (ref.mounted) state = AsyncData(view);
  }

  Future<WordsView> _read() async {
    final config = await ref.read(ankiConfigRepositoryProvider).load();
    if (!config.isConfigured) return const WordsView(connected: false);
    final waiting = await ref.read(waitingRepositoryProvider).all();
    final cards = await ref.read(cardRepositoryProvider).all();
    return WordsView(
      connected: true,
      queue: waitingList(waiting),
      inApp: inAppList(cards),
      missing: missingSituationList(cards, waiting),
    );
  }
}

QueueWord _with(
  QueueWord w, {
  bool? selected,
  String? reading,
  List<String>? choices,
}) => QueueWord(
  noteId: w.noteId,
  target: w.target,
  meaningVi: w.meaningVi,
  selected: selected ?? w.selected,
  reading: reading ?? w.reading,
  readingChoices: choices ?? w.readingChoices,
  card: w.card,
);
