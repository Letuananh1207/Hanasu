import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/select_row.dart';
import 'package:hanasu/features/anki/data/anki_config_repository.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/data/models/anki_note.dart';
import 'package:hanasu/features/anki/data/models/waiting_word.dart';
import 'package:hanasu/features/anki/data/waiting_repository.dart';
import 'package:hanasu/features/anki/ui/words_sheet.dart';
import 'package:hanasu/features/cards/data/card_repository.dart';
import 'package:hanasu/features/cards/data/models/card.dart';

import '../../../fakes/cards.dart';
import '../../../helpers/pump_app.dart';

const _config = AnkiConfig(
  deckNames: ['N2'],
  mappings: {
    100: FieldMapping(
      target: 'Expression',
      reading: 'Reading',
      meaningVi: 'Meaning',
      situations: ['Situations'],
    ),
  },
);

WaitingWord _waiting(
  int id,
  String target,
  String meaning, {
  int order = 0,
  List<String> readings = const [],
  List<String> situations = const ['s'],
}) => WaitingWord(
  note: AnkiNote(
    noteId: id,
    target: target,
    reading: readings.isEmpty ? 'よみ' : '',
    meaningVi: meaning,
    situationsVi: situations,
  ),
  firstSeen: day(0),
  intervalTier: 21,
  sourceOrder: order,
  readings: readings,
);

/// Khay Từ chờ vào app (thiết kế 2026-12-08.8, `Words*`).
void main() {
  late InMemoryWaitingRepository waiting;
  late InMemoryCardRepository cards;

  Future<void> open(
    WidgetTester tester, {
    bool connected = true,
    List<WaitingWord> queued = const [],
    List<Card> inApp = const [],
  }) async {
    waiting = InMemoryWaitingRepository();
    for (final w in queued) {
      await waiting.save(w);
    }
    cards = InMemoryCardRepository(inApp);
    await tester.pumpApp(
      const Scaffold(body: WordsSheet()),
      overrides: [
        ankiConfigRepositoryProvider.overrideWithValue(
          InMemoryAnkiConfigRepository(connected ? _config : AnkiConfig.empty),
        ),
        waitingRepositoryProvider.overrideWithValue(waiting),
        cardRepositoryProvider.overrideWithValue(cards),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'WordsNotConnected: chưa kết nối → thông báo + nút Kết nối Anki, không tab',
    (tester) async {
      await open(tester, connected: false);
      expect(find.text('Chưa kết nối Anki'), findsOneWidget);
      expect(find.text('Kết nối Anki'), findsOneWidget);
      expect(find.text('Đang chờ'), findsNothing);
    },
  );

  testWidgets(
    'R-VAO-2, R-VAO-8: tab Đang chờ theo thứ tự vào app, mặc định chọn; bấm dòng → bỏ chọn, lưu ngay, giữ chỗ',
    (tester) async {
      await open(
        tester,
        queued: [
          _waiting(2, '約束', 'lời hứa', order: 1),
          _waiting(1, '諦める', 'từ bỏ, bỏ cuộc'),
        ],
      );
      expect(find.text('Đang chờ'), findsOneWidget);
      expect(find.text('Đã vào app'), findsOneWidget);
      expect(find.text('Thiếu tình huống'), findsOneWidget);
      expect(
        find.text(
          'Theo thứ tự sẽ vào app. Bỏ chọn từ bạn không cần luyện nói.',
        ),
        findsOneWidget,
      );
      final first = tester.getTopLeft(find.text('諦める')).dy;
      final second = tester.getTopLeft(find.text('約束')).dy;
      expect(first, lessThan(second));
      expect(
        tester.widgetList<CheckDot>(find.byType(CheckDot)).map((d) => d.state),
        [CheckState.on, CheckState.on],
      );

      await tester.tap(find.text('約束'));
      await tester.pumpAndSettle();
      expect(
        (await waiting.all()).firstWhere((w) => w.noteId == 2).selected,
        isFalse,
      );
      expect(tester.getTopLeft(find.text('約束')).dy, second);
      expect(
        tester.widgetList<CheckDot>(find.byType(CheckDot)).last.state,
        CheckState.off,
      );
    },
  );

  testWidgets(
    'R-VAO-7: "Chọn cách đọc" → khay con, cách tạm ghi "đang dùng tạm"; chọn → lưu, dòng bỏ nút',
    (tester) async {
      await open(
        tester,
        queued: [
          _waiting(5, '上手', 'giỏi', readings: const ['じょうず', 'うわて', 'かみて']),
        ],
      );
      await tester.tap(find.text('Chọn cách đọc'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Từ này có nhiều cách đọc. Chọn cách bạn học trong Anki — chỉ hỏi một lần.',
        ),
        findsOneWidget,
      );
      expect(find.text('đang dùng tạm'), findsOneWidget);
      await tester.tap(find.text('うわて'));
      await tester.pumpAndSettle();
      final w = (await waiting.all()).single;
      expect(w.readingChosen, isTrue);
      expect(w.readings, ['うわて']);
      expect(find.text('Chọn cách đọc'), findsNothing);
    },
  );

  testWidgets(
    'R-VAO-8, R-VAO-9: tab Đã vào app có ô tích; Thiếu tình huống không ô tích, sắp lên tầng 3 trước',
    (tester) async {
      await open(
        tester,
        queued: [_waiting(22, '祝日', 'ngày lễ', situations: const [])],
        inApp: [
          card(id: 13, target: '蕎麦屋', situations: const []),
          card(
            id: 12,
            target: 'チャンス',
            tier: CardTier.tier3,
            situations: const [],
          ),
          card(id: 1),
        ],
      );
      await tester.tap(find.text('Đã vào app'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckDot), findsNWidgets(3));
      await tester.tap(find.text('諦める'));
      await tester.pumpAndSettle();
      expect(
        (await cards.all()).firstWhere((c) => c.ankiNoteId == 1).selected,
        isFalse,
      );

      await tester.tap(find.text('Thiếu tình huống'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckDot), findsNothing);
      final ys = [
        for (final t in ['チャンス', '蕎麦屋', '祝日'])
          tester.getTopLeft(find.text(t)).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()));
    },
  );

  testWidgets('Trống: Đang chờ có mô tả; Thiếu tình huống chỉ tiêu đề', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Chưa có từ nào chờ'), findsOneWidget);
    await tester.tap(find.text('Thiếu tình huống'));
    await tester.pumpAndSettle();
    expect(find.text('Từ nào cũng có tình huống'), findsOneWidget);
    await tester.tap(find.text('Đã vào app'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có từ nào vào app'), findsOneWidget);
  });
}
