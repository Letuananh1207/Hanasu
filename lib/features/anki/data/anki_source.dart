import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/anki_catalog.dart';

/// Tình trạng đọc được Anki trên máy.
enum AnkiAccess {
  /// Nền tảng chưa hỗ trợ (iOS).
  unsupported,

  /// Android chưa cài AnkiDroid.
  notInstalled,

  /// Có AnkiDroid nhưng chưa cấp quyền đọc.
  needsPermission,
  ready,
}

/// Nguồn thẻ Anki trên máy. Chỉ đọc, không ghi gì vào Anki.
abstract interface class AnkiSource {
  Future<AnkiAccess> access();

  /// Xin quyền đọc AnkiDroid; trả về đã được cấp hay chưa.
  Future<bool> requestPermission();

  Future<List<AnkiDeck>> decks();

  Future<List<AnkiNoteType>> noteTypes();

  /// Note trong các deck [deckNames] (gồm deck con) có ít nhất một thẻ interval ≥ [minIntervalDays] (R-VAO-1).
  Future<List<RawAnkiNote>> matureNotes({
    required List<String> deckNames,
    required int minIntervalDays,
  });

  /// Một note bất kỳ (không lọc interval) cho mỗi note type có trong các deck [deckNames] — để biết note type nào
  /// cần ghép và làm thẻ mẫu.
  Future<List<RawAnkiNote>> noteTypeSamples(List<String> deckNames);

  /// Mở trang AnkiDroid trên cửa hàng ứng dụng.
  Future<void> openStore();

  /// Mở cài đặt ứng dụng Hanasu của hệ thống (bật lại quyền đã từ chối).
  Future<void> openAppSettings();
}

/// Không có Anki — mặc định cho test và cho nền tảng chưa hỗ trợ (iOS).
final class NoAnkiSource implements AnkiSource {
  const NoAnkiSource();

  @override
  Future<AnkiAccess> access() async => AnkiAccess.unsupported;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<List<AnkiDeck>> decks() async => const [];

  @override
  Future<List<AnkiNoteType>> noteTypes() async => const [];

  @override
  Future<List<RawAnkiNote>> matureNotes({
    required List<String> deckNames,
    required int minIntervalDays,
  }) async =>
      const [];

  @override
  Future<List<RawAnkiNote>> noteTypeSamples(List<String> deckNames) async =>
      const [];

  @override
  Future<void> openStore() async {}

  @override
  Future<void> openAppSettings() async {}
}

final ankiSourceProvider = Provider<AnkiSource>((ref) => const NoAnkiSource());

/// Câu tìm kiếm Anki: `(deck:"A" OR deck:"B") prop:ivl>=21`; không có [minIntervalDays] → không lọc interval.
/// `deck:` trong Anki đã gồm deck con; `*`, `_`, `"`, `\` trong tên deck được thoát.
String ankiSearchQuery({
  required List<String> deckNames,
  int? minIntervalDays,
}) {
  String escape(String name) =>
      name.replaceAllMapped(RegExp(r'[\\"*_]'), (m) => '\\${m[0]}');
  final decks = deckNames.map((d) => 'deck:"${escape(d)}"').join(' OR ');
  return minIntervalDays == null
      ? '($decks)'
      : '($decks) prop:ivl>=$minIntervalDays';
}
