import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/card.dart';

/// Kho thẻ trên máy. Bản lưu thật chưa chọn (đợt 2, `docs/tasks/2026-12-07-logic-loi.md`).
abstract interface class CardRepository {
  /// Thẻ đến hạn tính đến ngày học [day] (kể cả thẻ tốt nghiệp đến lịch kiểm tra lại).
  Future<List<Card>> dueCards(DateTime day);

  /// Số thẻ đến hạn ở [day], phát lại mỗi khi kho đổi (Trang chủ, R-PHIEN-6).
  Stream<int> watchDueCount(DateTime day);

  /// Mọi thẻ (lọc thẻ vào app, R-VAO).
  Future<List<Card>> all();

  /// Thêm hoặc ghi đè theo `ankiNoteId`.
  Future<void> save(Card card);
}

/// Kho trong bộ nhớ — mặc định tới khi chọn cách lưu thật; app mới cài không có thẻ nào.
final class InMemoryCardRepository implements CardRepository {
  InMemoryCardRepository([Iterable<Card> cards = const []]) {
    for (final c in cards) {
      _cards[c.ankiNoteId] = c;
    }
  }

  final _cards = <int, Card>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<Card>> dueCards(DateTime day) async =>
      _cards.values.where((c) => !c.dueDate.isAfter(day)).toList();

  @override
  Stream<int> watchDueCount(DateTime day) async* {
    yield (await dueCards(day)).length;
    await for (final _ in _changes.stream) {
      yield (await dueCards(day)).length;
    }
  }

  @override
  Future<List<Card>> all() async => _cards.values.toList();

  @override
  Future<void> save(Card card) async {
    _cards[card.ankiNoteId] = card;
    _changes.add(null);
  }
}

final cardRepositoryProvider =
    Provider<CardRepository>((ref) => InMemoryCardRepository());
