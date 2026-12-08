import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';

/// Note giả: deck + interval lớn nhất của các thẻ, để bản giả lọc như câu tìm kiếm Anki.
final class FakeAnkiNote {
  const FakeAnkiNote(this.raw, {this.deck = 'N2', this.intervalDays = 30});

  final RawAnkiNote raw;
  final String deck;
  final int intervalDays;
}

/// Note type `Core` của bản giả: Expression · Reading · Meaning · Situations.
const coreType = AnkiNoteType(
  id: 100,
  name: 'Core',
  fieldNames: ['Expression', 'Reading', 'Meaning', 'Situations'],
);

FakeAnkiNote fakeNote(
  int id, {
  String target = '諦める',
  String reading = 'あきらめる',
  String meaning = 'từ bỏ, bỏ cuộc',
  String situations = 'A<br>B<br>C',
  String deck = 'N2',
  int intervalDays = 30,
  int noteTypeId = 100,
}) => FakeAnkiNote(
  RawAnkiNote(
    noteId: id,
    noteTypeId: noteTypeId,
    fields: [target, reading, meaning, situations],
  ),
  deck: deck,
  intervalDays: intervalDays,
);

final class FakeAnkiSource implements AnkiSource {
  FakeAnkiSource({
    this.notes = const [],
    this.types = const [coreType],
    List<AnkiDeck>? decks,
    this.accessState = AnkiAccess.ready,
    this.grantOnRequest = true,
    this.throwOnRead = false,
  }) : deckList = decks;

  List<FakeAnkiNote> notes;
  List<AnkiNoteType> types;

  /// Deck của AnkiDroid; `null` → suy từ [notes].
  List<AnkiDeck>? deckList;
  AnkiAccess accessState;

  /// Hộp thoại quyền: cho phép hay từ chối.
  bool grantOnRequest;
  bool throwOnRead;
  int storeOpened = 0;
  int settingsOpened = 0;

  /// Ngưỡng interval của các lần gọi [matureNotes] (lần đầu: điều kiện vào app; sau: xếp nấc khoảng ôn).
  final minIntervals = <int>[];

  @override
  Future<AnkiAccess> access() async => accessState;

  @override
  Future<bool> requestPermission() async {
    if (grantOnRequest) accessState = AnkiAccess.ready;
    return grantOnRequest;
  }

  @override
  Future<List<AnkiDeck>> decks() async {
    if (throwOnRead) throw Exception('AnkiDroid lỗi');
    return deckList ??
        [
          for (final (i, name) in notes.map((n) => n.deck).toSet().indexed)
            AnkiDeck(id: i, name: name),
        ];
  }

  @override
  Future<List<AnkiNoteType>> noteTypes() async {
    if (throwOnRead) throw Exception('AnkiDroid lỗi');
    return types;
  }

  @override
  Future<List<RawAnkiNote>> matureNotes({
    required List<String> deckNames,
    required int minIntervalDays,
  }) async {
    if (throwOnRead) throw Exception('AnkiDroid lỗi');
    minIntervals.add(minIntervalDays);
    return [
      for (final n in notes)
        if (_inDecks(n.deck, deckNames) && n.intervalDays >= minIntervalDays)
          n.raw,
    ];
  }

  @override
  Future<List<RawAnkiNote>> noteTypeSamples(List<String> deckNames) async {
    if (throwOnRead) throw Exception('AnkiDroid lỗi');
    final seen = <int>{};
    return [
      for (final n in notes)
        if (_inDecks(n.deck, deckNames) && seen.add(n.raw.noteTypeId)) n.raw,
    ];
  }

  @override
  Future<void> openStore() async => storeOpened++;

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  static bool _inDecks(String deck, List<String> deckNames) =>
      deckNames.any((d) => deck == d || deck.startsWith('$d::'));
}
