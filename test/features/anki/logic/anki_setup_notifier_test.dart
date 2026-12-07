import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/logic/anki_setup_notifier.dart';
import 'package:hanasu/features/anki/logic/anki_setup_state.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';

import '../../../fakes/anki_fake.dart';

const vocabType = AnkiNoteType(id: 200, name: 'Vocab', fieldNames: ['Front', 'Back']);
const oneField = AnkiNoteType(id: 300, name: 'Một mặt', fieldNames: ['Text']);

({ProviderContainer c, FakeAnkiSource source, InMemoryAnkiConfigRepository repo, InMemoryCardRepository cards})
    setup({
  FakeAnkiSource? source,
  AnkiConfig config = AnkiConfig.empty,
}) {
  final s = source ??
      FakeAnkiSource(
        notes: [
          fakeNote(1, deck: 'N2'),
          fakeNote(2, deck: 'N2::Động từ', noteTypeId: 200),
          fakeNote(3, deck: 'N3'),
        ],
        types: const [coreType, vocabType],
      );
  final repo = InMemoryAnkiConfigRepository(config);
  final cards = InMemoryCardRepository();
  final c = ProviderContainer.test(overrides: [
    ankiSourceProvider.overrideWithValue(s),
    ankiConfigRepositoryProvider.overrideWithValue(repo),
    cardRepositoryProvider.overrideWithValue(cards),
  ]);
  c.listen(ankiSetupProvider, (_, _) {});
  return (c: c, source: s, repo: repo, cards: cards);
}

Future<AnkiSetupState> settle(ProviderContainer c) async {
  await pumpEventQueue();
  return c.read(ankiSetupProvider);
}

void main() {
  test('iOS / chưa cài AnkiDroid / chưa cấp quyền', () async {
    for (final (access, type) in [
      (AnkiAccess.unsupported, SetupUnsupported),
      (AnkiAccess.notInstalled, SetupNotInstalled),
      (AnkiAccess.needsPermission, SetupNeedsPermission),
    ]) {
      final s = setup(source: FakeAnkiSource(accessState: access));
      expect((await settle(s.c)).runtimeType, type);
    }
  });

  test('Cho phép → chọn deck; từ chối → đã từ chối; bật lại rồi Thử lại → chọn deck', () async {
    final denied = setup(
      source: FakeAnkiSource(
        notes: [fakeNote(1)],
        accessState: AnkiAccess.needsPermission,
        grantOnRequest: false,
      ),
    );
    await settle(denied.c);
    await denied.c.read(ankiSetupProvider.notifier).allow();
    expect(denied.c.read(ankiSetupProvider), isA<SetupPermissionDenied>());
    await denied.c.read(ankiSetupProvider.notifier).openAppSettings();
    expect(denied.source.settingsOpened, 1);

    denied.source.accessState = AnkiAccess.ready;
    await denied.c.read(ankiSetupProvider.notifier).start();
    expect(denied.c.read(ankiSetupProvider), isA<SetupDecks>());

    final granted = setup(
      source: FakeAnkiSource(notes: [fakeNote(1)], accessState: AnkiAccess.needsPermission),
    );
    await settle(granted.c);
    await granted.c.read(ankiSetupProvider.notifier).allow();
    expect(granted.c.read(ankiSetupProvider), isA<SetupDecks>());
  });

  test('lần đầu: chọn deck → ghép đoán sẵn → Lưu → đã kết nối, lưu cấu hình, đồng bộ ngầm', () async {
    final s = setup();
    final decks = await settle(s.c) as SetupDecks;
    expect(decks.selected, isEmpty);
    expect(decks.canContinue, isFalse);
    expect(decks.decks.map((d) => d.name), ['N2', 'N2::Động từ', 'N3']);

    final n = s.c.read(ankiSetupProvider.notifier)..toggleDeck('N2');
    final picked = s.c.read(ankiSetupProvider) as SetupDecks;
    expect(picked.isIncluded('N2::Động từ'), isTrue);

    await n.continueToFields();
    final m = s.c.read(ankiSetupProvider) as SetupMapping;
    expect(m.deckNames, ['N2']);
    expect(m.noteTypes.map((t) => t.name), ['Core', 'Vocab']);
    expect(m.current!.name, 'Core');
    expect(m.currentDraft!.target, 'Expression');
    expect(m.currentDraft!.situations, ['Situations']);

    await n.save();
    final done = s.c.read(ankiSetupProvider) as SetupConnected;
    expect(done.config.deckNames, ['N2']);
    expect(done.parentDecks, {'N2'});
    expect(done.config.mappings.keys, unorderedEquals([100, 200]));
    expect(await s.repo.load(), done.config);
    await pumpEventQueue();
    expect((await s.cards.all()).map((c) => c.ankiNoteId), unorderedEquals([1, 2]));
    expect(await s.c.read(ankiConnectedProvider.future), isTrue);
  });

  test('note type thiếu ô bắt buộc vẫn Lưu được; thẻ của nó không vào app', () async {
    final s = setup(
      source: FakeAnkiSource(
        notes: [fakeNote(1), fakeNote(5, noteTypeId: 300)],
        types: const [coreType, oneField],
      ),
    );
    await settle(s.c);
    final n = s.c.read(ankiSetupProvider.notifier)..toggleDeck('N2');
    await n.continueToFields();
    n.selectNoteType(300);
    final m = s.c.read(ankiSetupProvider) as SetupMapping;
    expect(m.isComplete(300), isFalse);
    expect(m.currentDraft!.meaningVi, isNull);

    await n.save();
    final done = s.c.read(ankiSetupProvider) as SetupConnected;
    expect(done.config.mappings.keys, [100]);
  });

  test('sửa ô: đổi nghĩa, bỏ cách đọc, chọn nhiều trường tình huống', () async {
    final s = setup();
    await settle(s.c);
    final n = s.c.read(ankiSetupProvider.notifier)..toggleDeck('N2');
    await n.continueToFields();
    n
      ..setMeaning('Situations')
      ..setReading(null)
      ..setSituations(['Reading', 'Meaning']);
    final d = (s.c.read(ankiSetupProvider) as SetupMapping).currentDraft!;
    expect(d.meaningVi, 'Situations');
    expect(d.reading, isNull);
    expect(d.situations, ['Reading', 'Meaning']);
  });

  test('đã kết nối: mở lại khay → đã kết nối; Đổi deck / Đổi cách ghép giữ lựa chọn hiện tại', () async {
    const cfg = AnkiConfig(
      deckNames: ['N2'],
      mappings: {100: FieldMapping(target: 'Expression', meaningVi: 'Meaning')},
    );
    final s = setup(config: cfg);
    final c = await settle(s.c) as SetupConnected;
    expect(c.noteTypes.map((t) => t.id), [100, 200]);

    final n = s.c.read(ankiSetupProvider.notifier);
    await n.changeDecks();
    expect((s.c.read(ankiSetupProvider) as SetupDecks).selected, {'N2'});

    await n.changeMapping();
    final m = s.c.read(ankiSetupProvider) as SetupMapping;
    expect(m.drafts[100]!.reading, isNull);
    expect(m.drafts[100]!.situations, isEmpty);
  });

  test('đọc AnkiDroid lỗi → lỗi; Thử lại chạy lại bước đó', () async {
    final source = FakeAnkiSource(notes: [fakeNote(1)], throwOnRead: true);
    final s = setup(source: source);
    expect(await settle(s.c), isA<SetupError>());
    source.throwOnRead = false;
    await s.c.read(ankiSetupProvider.notifier).retry();
    expect(s.c.read(ankiSetupProvider), isA<SetupDecks>());
  });

  test('đóng khay giữa chừng → không lưu gì', () async {
    final s = setup();
    await settle(s.c);
    s.c.read(ankiSetupProvider.notifier).toggleDeck('N2');
    s.c.dispose();
    expect(await s.repo.load(), AnkiConfig.empty);
  });

  test('Mở Google Play', () async {
    final s = setup(source: FakeAnkiSource(accessState: AnkiAccess.notInstalled));
    await settle(s.c);
    await s.c.read(ankiSetupProvider.notifier).openStore();
    expect(s.source.storeOpened, 1);
  });
}
