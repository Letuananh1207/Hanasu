import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/anki_source.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/ui/anki_sheet.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';

import '../../../fakes/anki_fake.dart';
import '../../../helpers/pump_app.dart';

const oneField = AnkiNoteType(id: 300, name: 'Basic', fieldNames: ['Front']);

Future<InMemoryAnkiConfigRepository> pumpSheet(
  WidgetTester tester,
  FakeAnkiSource source, {
  AnkiConfig config = AnkiConfig.empty,
}) async {
  final repo = InMemoryAnkiConfigRepository(config);
  await tester.pumpApp(
    const Scaffold(body: AnkiSheet()),
    overrides: [
      ankiSourceProvider.overrideWithValue(source),
      ankiConfigRepositoryProvider.overrideWithValue(repo),
      cardRepositoryProvider.overrideWithValue(InMemoryCardRepository()),
    ],
  );
  await tester.pump();
  return repo;
}

FakeAnkiSource twoDecks() => FakeAnkiSource(
      notes: [
        fakeNote(1, deck: 'Tiếng Nhật', target: '気[き]を 配[くば]る', reading: 'きをくばる', meaning: 'để ý', situations: 'A<br>B<br>C'),
        fakeNote(2, deck: 'Tiếng Nhật::N2'),
        fakeNote(3, deck: 'Kanji'),
      ],
    );

void main() {
  testWidgets('iOS: chưa hỗ trợ, nút Đã hiểu', (tester) async {
    await pumpSheet(tester, FakeAnkiSource(accessState: AnkiAccess.unsupported));
    expect(find.text('Chưa hỗ trợ iPhone'), findsOneWidget);
    expect(find.text('Đã hiểu'), findsOneWidget);
  });

  testWidgets('chưa cài AnkiDroid: Mở Google Play · kiểm tra lại', (tester) async {
    final source = FakeAnkiSource(accessState: AnkiAccess.notInstalled);
    await pumpSheet(tester, source);
    expect(find.text('Cần cài AnkiDroid'), findsOneWidget);
    await tester.tap(find.text('Mở Google Play'));
    expect(source.storeOpened, 1);
    expect(find.text('Tôi đã cài, kiểm tra lại'), findsOneWidget);
  });

  testWidgets('quyền: Cho phép → từ chối → màn đã từ chối', (tester) async {
    final source = twoDecks()
      ..accessState = AnkiAccess.needsPermission
      ..grantOnRequest = false;
    await pumpSheet(tester, source);
    expect(find.text('Cho phép đọc thẻ AnkiDroid'), findsOneWidget);
    await tester.tap(find.text('Cho phép'));
    await tester.pump();
    expect(find.text('Chưa có quyền đọc AnkiDroid'), findsOneWidget);
    await tester.tap(find.text('Mở cài đặt ứng dụng'));
    expect(source.settingsOpened, 1);
  });

  testWidgets('đọc lỗi → Không đọc được AnkiDroid · Thử lại', (tester) async {
    final source = twoDecks()..throwOnRead = true;
    await pumpSheet(tester, source);
    expect(find.text('Không đọc được AnkiDroid'), findsOneWidget);
    source.throwOnRead = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    expect(find.text('Bước 1/2 · Chọn deck'), findsOneWidget);
  });

  testWidgets('chọn deck → ghép đoán sẵn, thẻ mẫu → Lưu → đã kết nối', (tester) async {
    final repo = await pumpSheet(tester, twoDecks());
    expect(find.text('Bước 1/2 · Chọn deck'), findsOneWidget);
    // Chưa chọn → Tiếp tục tắt.
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();
    expect(find.text('Bước 1/2 · Chọn deck'), findsOneWidget);

    await tester.tap(find.text('Tiếng Nhật'));
    await tester.pump();
    expect(find.text('Gồm 1 deck con'), findsOneWidget);
    expect(find.text('N2'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();
    expect(find.text('Bước 2/2 · Ghép trường'), findsOneWidget);
    expect(find.text('Hanasu đã đoán sẵn theo tên trường. Sửa nếu chưa đúng.'), findsOneWidget);
    expect(find.text('Expression'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('気を配る'), 100);
    expect(find.text('きをくばる'), findsOneWidget);
    expect(find.text('1. A'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(find.text('Đã kết nối AnkiDroid'), findsOneWidget);
    expect(find.textContaining('(gồm deck con)', findRichText: true), findsOneWidget);
    expect(find.textContaining('Core · Expression, Meaning, Reading, Situations', findRichText: true), findsOneWidget);
    expect(find.text('Đồng bộ'), findsNothing);
    expect((await repo.load()).deckNames, ['Tiếng Nhật']);
  });

  testWidgets('note type thiếu ô bắt buộc: cảnh báo, ô báo lỗi, Lưu vẫn bật', (tester) async {
    final source = FakeAnkiSource(
      notes: [fakeNote(1), fakeNote(5, noteTypeId: 300)],
      types: const [coreType, oneField],
    );
    final repo = await pumpSheet(tester, source);
    await tester.tap(find.text('N2'));
    await tester.pump();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();
    expect(find.textContaining('chưa ghép', findRichText: true), findsOneWidget);

    await tester.tap(find.textContaining('Basic', findRichText: true));
    await tester.pump();
    expect(find.textContaining('Chưa ghép đủ.'), findsOneWidget);
    expect(find.text('Cần chọn trường cho mục này'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect((await repo.load()).mappings.keys, [100]);
  });

  testWidgets('chọn trường: khay con, chọn nhiều tình huống, Xong', (tester) async {
    await pumpSheet(tester, twoDecks());
    await tester.tap(find.text('Kanji'));
    await tester.pump();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();

    await tester.tap(find.text('Situations'));
    await tester.pumpAndSettle();
    expect(find.text('Trường cho Tình huống'), findsOneWidget);
    expect(find.text('Chọn một hoặc nhiều trường. Mỗi dòng trong một trường là một tình huống.'), findsOneWidget);
    await tester.tap(find.text('Reading').last);
    await tester.pump();
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.text('Trường cho Tình huống'), findsNothing);
    expect(find.text('Reading'), findsNWidgets(2));
  });
}
