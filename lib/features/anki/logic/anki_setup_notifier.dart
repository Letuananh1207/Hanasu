import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/anki_config_repository.dart';
import '../data/anki_source.dart';
import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import 'anki_setup_state.dart';
import 'anki_sync.dart';
import 'deck_tree.dart' as tree;
import 'field_mapper.dart';
import 'mapping_draft.dart';

/// Đã lưu cấu hình Anki chưa — trạng thái dòng "Kết nối Anki" trong khay Cài đặt.
final ankiConnectedProvider = FutureProvider.autoDispose<bool>(
  (ref) async => (await ref.watch(ankiConfigRepositoryProvider).load()).isConfigured,
);

/// Luồng Kết nối Anki trên khay (thiết kế 2026-12-08.1). Đóng khay giữa chừng → provider bị huỷ, không lưu gì.
final ankiSetupProvider =
    NotifierProvider.autoDispose<AnkiSetupNotifier, AnkiSetupState>(
  AnkiSetupNotifier.new,
);

class AnkiSetupNotifier extends Notifier<AnkiSetupState> {
  AnkiConfig _config = AnkiConfig.empty;

  /// Bước chạy lại khi bấm "Thử lại" trên `AnkiError`.
  Future<void> Function()? _retry;

  AnkiSource get _source => ref.read(ankiSourceProvider);
  AnkiConfigRepository get _repo => ref.read(ankiConfigRepositoryProvider);

  @override
  AnkiSetupState build() {
    Future.microtask(start);
    return const SetupLoading();
  }

  // ---- kiểm tra / quyền ----

  /// Kiểm tra AnkiDroid và quyền; cũng là "Tôi đã cài, kiểm tra lại" và "Thử lại" sau khi từ chối quyền.
  Future<void> start() => _guard(null, () async {
        _set(const SetupLoading());
        switch (await _source.access()) {
          case AnkiAccess.unsupported:
            _set(const SetupUnsupported());
          case AnkiAccess.notInstalled:
            _set(const SetupNotInstalled());
          case AnkiAccess.needsPermission:
            _set(const SetupNeedsPermission());
          case AnkiAccess.ready:
            await _afterAccess();
        }
      });

  /// "Cho phép" → hộp thoại quyền hệ thống.
  Future<void> allow() => _guard(null, () async {
        if (await _source.requestPermission()) {
          await _afterAccess();
        } else {
          _set(const SetupPermissionDenied());
        }
      });

  Future<void> openStore() => _source.openStore();

  Future<void> openAppSettings() => _source.openAppSettings();

  Future<void> retry() => (_retry ?? start)();

  Future<void> _afterAccess() async {
    _config = await _repo.load();
    if (_config.isConfigured) {
      await _loadConnected();
    } else {
      await _loadDecks(const {});
    }
  }

  // ---- bước 1: chọn deck ----

  Future<void> _loadDecks(Set<String> selected) =>
      _guard(SetupStep.decks, () async {
        _set(const SetupLoading(SetupStep.decks));
        final decks = tree.deckTree(await _source.decks());
        _set(SetupDecks(decks: decks, selected: selected));
      });

  void toggleDeck(String name) {
    final s = state;
    if (s is! SetupDecks) return;
    _set(SetupDecks(decks: s.decks, selected: tree.toggleDeck(s.selected, name)));
  }

  /// "Tiếp tục" → bước 2.
  Future<void> continueToFields() async {
    final s = state;
    if (s is! SetupDecks || !s.canContinue) return;
    await _loadFields(s.selected.toList()..sort());
  }

  // ---- bước 2: ghép trường ----

  Future<void> _loadFields(List<String> deckNames) =>
      _guard(SetupStep.fields, () async {
        _set(const SetupLoading(SetupStep.fields));
        final (types, samples) = await _present(deckNames);
        _set(SetupMapping(
          deckNames: deckNames,
          noteTypes: types,
          samples: samples,
          drafts: {
            for (final t in types)
              t.id: switch (_config.mappings[t.id]) {
                final m? => MappingDraft.of(m),
                null => guessMapping(t),
              },
          },
          currentTypeId: types.firstOrNull?.id,
        ));
      });

  void selectNoteType(int id) {
    final s = state;
    if (s is SetupMapping) _set(s.copyWith(currentTypeId: id));
  }

  void setTarget(String? field) => _edit((d) => d.withTarget(field));
  void setMeaning(String? field) => _edit((d) => d.withMeaning(field));
  void setReading(String? field) => _edit((d) => d.withReading(field));
  void setSituations(List<String> fields) => _edit((d) => d.withSituations(fields));

  void _edit(MappingDraft Function(MappingDraft) change) {
    final s = state;
    if (s is! SetupMapping || s.currentTypeId == null) return;
    final id = s.currentTypeId!;
    _set(s.copyWith(drafts: {...s.drafts, id: change(s.drafts[id]!)}));
  }

  /// "Lưu" — luôn được, kể cả khi còn note type chưa ghép đủ (thẻ của nó không vào app, R-VAO-5). Lưu xong chạy
  /// đồng bộ ngầm, khay không chờ (R-VAO-3).
  Future<void> save() async {
    final s = state;
    if (s is! SetupMapping) return;
    final mappings = {..._config.mappings};
    for (final e in s.drafts.entries) {
      final m = e.value.toMapping();
      if (m == null) {
        mappings.remove(e.key);
      } else {
        mappings[e.key] = m;
      }
    }
    _config = _config.copyWith(deckNames: s.deckNames, mappings: mappings);
    await _repo.save(_config);
    ref.invalidate(ankiConnectedProvider);
    unawaited(ref.read(ankiSyncProvider).run().then<void>((_) {}, onError: (_) {}));
    _set(SetupConnected(
      config: _config,
      noteTypes: s.noteTypes,
      parentDecks: await _parentDecks(),
    ));
  }

  // ---- đã kết nối ----

  Future<void> _loadConnected() => _guard(null, () async {
        _set(const SetupLoading());
        final (types, _) = await _present(_config.deckNames);
        _set(SetupConnected(
          config: _config,
          noteTypes: types,
          parentDecks: await _parentDecks(),
        ));
      });

  /// "Đổi deck" → bước 1 với lựa chọn hiện tại.
  Future<void> changeDecks() => _loadDecks(_config.deckNames.toSet());

  /// "Đổi cách ghép" → bước 2 với cách ghép hiện tại.
  Future<void> changeMapping() => _loadFields(_config.deckNames);

  // ---- chung ----

  /// Note type có trong [deckNames] (theo thứ tự note mẫu) và note mẫu của từng loại.
  Future<(List<AnkiNoteType>, Map<int, RawAnkiNote>)> _present(
    List<String> deckNames,
  ) async {
    final all = {for (final t in await _source.noteTypes()) t.id: t};
    final samples = {
      for (final n in await _source.noteTypeSamples(deckNames))
        if (all.containsKey(n.noteTypeId)) n.noteTypeId: n,
    };
    return ([for (final id in samples.keys) all[id]!], samples);
  }

  /// Deck đã chọn có deck con. Đọc lỗi → không ghi chú (không chặn màn đã kết nối).
  Future<Set<String>> _parentDecks() async {
    try {
      final names = (await _source.decks()).map((d) => d.name).toList();
      return {
        for (final d in _config.deckNames)
          if (names.any((n) => tree.isDescendant(n, of: d))) d,
      };
    } on Exception {
      return const {};
    }
  }

  /// Đọc AnkiDroid lỗi ở bất kỳ bước → `AnkiError`; "Thử lại" chạy lại đúng bước đó.
  Future<void> _guard(SetupStep? step, Future<void> Function() body) async {
    try {
      await body();
    } on Exception {
      _retry = () => _guard(step, body);
      _set(SetupError(step));
    }
  }

  void _set(AnkiSetupState s) {
    if (ref.mounted) state = s;
  }
}
