import 'package:flutter/services.dart';

import 'anki_source.dart';
import 'models/anki_catalog.dart';

/// Đọc AnkiDroid qua kênh `hanasu/anki` (Kotlin: `android/app/src/main/kotlin/com/hanasu/hanasu/AnkiDroidChannel.kt`).
final class AndroidAnkiSource implements AnkiSource {
  const AndroidAnkiSource();

  static const _channel = MethodChannel('hanasu/anki');

  @override
  Future<AnkiAccess> access() async =>
      AnkiAccess.values.byName(await _channel.invokeMethod<String>('access') ?? 'notInstalled');

  @override
  Future<bool> requestPermission() async =>
      await _channel.invokeMethod<bool>('requestPermission') ?? false;

  @override
  Future<List<AnkiDeck>> decks() async => [
        for (final m in await _list('decks'))
          AnkiDeck(id: m['id']! as int, name: m['name']! as String),
      ];

  @override
  Future<List<AnkiNoteType>> noteTypes() async => [
        for (final m in await _list('noteTypes'))
          AnkiNoteType(
            id: m['id']! as int,
            name: m['name']! as String,
            fieldNames: (m['fields']! as List).cast<String>(),
          ),
      ];

  @override
  Future<List<RawAnkiNote>> matureNotes({
    required List<String> deckNames,
    required int minIntervalDays,
  }) async {
    if (deckNames.isEmpty) return const [];
    final query = ankiSearchQuery(
      deckNames: deckNames,
      minIntervalDays: minIntervalDays,
    );
    return [
      for (final m in await _list('matureNotes', {'query': query})) _raw(m),
    ];
  }

  @override
  Future<List<RawAnkiNote>> noteTypeSamples(List<String> deckNames) async {
    if (deckNames.isEmpty) return const [];
    return [
      for (final m in await _list(
        'noteTypeSamples',
        {'query': ankiSearchQuery(deckNames: deckNames)},
      ))
        _raw(m),
    ];
  }

  @override
  Future<void> openStore() => _channel.invokeMethod<void>('openStore');

  @override
  Future<void> openAppSettings() =>
      _channel.invokeMethod<void>('openAppSettings');

  static RawAnkiNote _raw(Map<Object?, Object?> m) => RawAnkiNote(
        noteId: m['id']! as int,
        noteTypeId: m['noteTypeId']! as int,
        fields: (m['fields']! as List).cast<String>(),
      );

  /// Lỗi kênh (`PlatformException`) đi tiếp lên để `AnkiSync` bỏ qua lần đồng bộ này.
  Future<List<Map<Object?, Object?>>> _list(String method, [Object? args]) async =>
      ((await _channel.invokeMethod<List<Object?>>(method, args)) ?? const [])
          .cast<Map<Object?, Object?>>();
}
