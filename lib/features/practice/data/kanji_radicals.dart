import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bộ thủ Khang Hy của từng chữ kanji — gợi ý mức 2 (R-CHAM-6).
abstract interface class KanjiRadicals {
  /// Bộ thủ của [kanji] (một ký tự); không có trong dữ liệu → null.
  String? radicalOf(String kanji);
}

final class MapKanjiRadicals implements KanjiRadicals {
  const MapKanjiRadicals(this._table);

  final Map<String, String> _table;

  @override
  String? radicalOf(String kanji) => _table[kanji];
}

/// Tệp dữ liệu đóng gói trong app, rút từ KANJIDIC2 (EDRDG, CC BY-SA 4.0) bằng `tool/gen_kanji_radicals.py`.
const kanjiRadicalsAsset = 'assets/data/kanji_radicals.json';

/// Đọc [kanjiRadicalsAsset]. Đọc lỗi → bảng rỗng (gợi ý mức 2 hiện "—", không chặn phiên luyện).
Future<KanjiRadicals> loadKanjiRadicals(AssetBundle bundle) async {
  try {
    final json = jsonDecode(await bundle.loadString(kanjiRadicalsAsset)) as Map;
    return MapKanjiRadicals((json['radicals'] as Map).cast<String, String>());
  } on Exception {
    return const MapKanjiRadicals({});
  } on Error {
    return const MapKanjiRadicals({});
  }
}

final kanjiRadicalsProvider = FutureProvider<KanjiRadicals>(
  (ref) => loadKanjiRadicals(rootBundle),
);
