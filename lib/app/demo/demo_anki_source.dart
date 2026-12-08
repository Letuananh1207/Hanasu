import 'dart:convert';

import 'package:flutter/services.dart';

import '../../features/anki/data/anki_source.dart';
import '../../features/anki/data/models/anki_catalog.dart';

/// Một note thử trong `assets/demo/hanasu_mock.json` (`ankiNotes`): như AnkiDroid trả về.
typedef DemoNote = ({
  int id,
  String deck,
  String model,
  Map<String, String> fields,

  /// Khoảng ôn lớn nhất của các thẻ trong note (SPEC §2a).
  int interval,
});

/// Dữ liệu giả của app Hanasu Demo (người dùng soạn, `hanasu_mock.json`). Không phải nội dung học chính thức.
final class DemoData {
  DemoData(this.json);

  factory DemoData.parse(String text) =>
      DemoData((jsonDecode(text) as Map).cast<String, Object?>());

  final Map<String, Object?> json;

  /// "Hôm nay" của bộ dữ liệu — mọi ngày trong file dời theo ngày học thật của máy.
  DateTime get today => DateTime.parse(json['today']! as String);

  Map<String, Object?> get settings =>
      (json['settings']! as Map).cast<String, Object?>();

  List<String> get decks => (settings['decks']! as List).cast<String>();

  /// Tên note type → (vai trò → tên trường): `target`, `meaning`, `reading`, `situations`.
  Map<String, Map<String, String>> get fieldMap => {
    for (final e in (settings['fieldMap']! as Map).entries)
      e.key as String: (e.value as Map).cast<String, String>(),
  };

  int get dailyMinutes => settings['dailyMinutes']! as int;

  List<DemoNote> get notes => [
    for (final n in (json['ankiNotes']! as List).cast<Map>())
      (
        id: n['noteId'] as int,
        deck: n['deck'] as String,
        model: n['model'] as String,
        fields: (n['fields'] as Map).cast<String, String>(),
        interval: [
          for (final c in (n['cards'] as List).cast<Map>())
            c['interval'] as int,
        ].reduce((a, b) => a > b ? a : b),
      ),
  ];

  List<Map<String, Object?>> get appCards => [
    for (final c in (json['appCards']! as List).cast<Map>())
      c.cast<String, Object?>(),
  ];

  List<Map<String, Object?>> get reviewLog => [
    for (final r in (json['reviewLog']! as List).cast<Map>())
      r.cast<String, Object?>(),
  ];

  /// Note type: tên trường theo thứ tự trong note đầu tiên của nó; id theo thứ tự xuất hiện.
  List<AnkiNoteType> get noteTypes {
    final seen = <String, List<String>>{};
    for (final n in notes) {
      seen.putIfAbsent(n.model, () => n.fields.keys.toList());
    }
    return [
      for (final (i, e) in seen.entries.indexed)
        AnkiNoteType(id: 7001 + i, name: e.key, fieldNames: e.value),
    ];
  }
}

/// Nguồn Anki giả cho app Hanasu Demo: luôn đọc được, có deck, note type, note như một bộ Anki thật — đồng bộ, khay
/// Kết nối Anki, ghép trường chạy đúng luồng thật trên dữ liệu giả. Lọc khoảng ôn như câu tìm kiếm `prop:ivl>=N`.
final class DemoAnkiSource implements AnkiSource {
  DemoAnkiSource(this._load);

  /// Đọc từ asset đóng gói trong app.
  factory DemoAnkiSource.bundled() => DemoAnkiSource(
    () async => DemoData.parse(await rootBundle.loadString(assetPath)),
  );

  static const assetPath = 'assets/demo/hanasu_mock.json';

  final Future<DemoData> Function() _load;
  DemoData? _data;

  Future<DemoData> data() async => _data ??= await _load();

  RawAnkiNote _raw(DemoNote n, List<AnkiNoteType> types) {
    final type = types.firstWhere((t) => t.name == n.model);
    return RawAnkiNote(
      noteId: n.id,
      noteTypeId: type.id,
      fields: [for (final f in type.fieldNames) n.fields[f] ?? ''],
    );
  }

  static bool _inDecks(String deck, List<String> names) =>
      names.any((d) => d == deck || deck.startsWith('$d::'));

  @override
  Future<AnkiAccess> access() async => AnkiAccess.ready;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<List<AnkiDeck>> decks() async {
    final names = <String>{};
    for (final n in (await data()).notes) {
      final parts = n.deck.split('::');
      for (var i = 1; i <= parts.length; i++) {
        names.add(parts.take(i).join('::'));
      }
    }
    return [
      for (final (i, name) in names.indexed) AnkiDeck(id: i + 1, name: name),
    ];
  }

  @override
  Future<List<AnkiNoteType>> noteTypes() async => (await data()).noteTypes;

  @override
  Future<List<RawAnkiNote>> matureNotes({
    required List<String> deckNames,
    required int minIntervalDays,
  }) async {
    final d = await data();
    final types = d.noteTypes;
    return [
      for (final n in d.notes)
        if (_inDecks(n.deck, deckNames) && n.interval >= minIntervalDays)
          _raw(n, types),
    ];
  }

  @override
  Future<List<RawAnkiNote>> noteTypeSamples(List<String> deckNames) async {
    final d = await data();
    final types = d.noteTypes;
    final seen = <String>{};
    return [
      for (final n in d.notes)
        if (_inDecks(n.deck, deckNames) && seen.add(n.model)) _raw(n, types),
    ];
  }

  @override
  Future<void> openStore() async {}

  @override
  Future<void> openAppSettings() async {}
}
