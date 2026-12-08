import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'morph_target_matcher.dart';
import 'morph_tokenizer.dart';

/// Tự lấy cách đọc khi trường Cách đọc trống (R-VAO-7).
abstract interface class ReadingLookup {
  /// Các cách đọc (hiragana) của [word], cách bộ phân tích ưu tiên đứng đầu. Nhiều hơn một → hỏi người học chọn.
  /// Rỗng = không lấy được.
  Future<List<String>> readingsOf(String word);
}

/// Bản thật: tra nguyên từ trong từ điển Kuromoji; không có (cụm, từ chia) → ghép cách đọc các từ đã tách.
final class MorphReadingLookup implements ReadingLookup {
  const MorphReadingLookup(this._tokenizer);

  final MorphTokenizer? _tokenizer;

  @override
  Future<List<String>> readingsOf(String word) async {
    final w = word.trim();
    if (w.isEmpty) return const [];
    if (isAllKana(w)) return [toHiragana(w)];
    final tokenizer = _tokenizer;
    if (tokenizer == null) return const [];
    try {
      final whole = await tokenizer.readings(w);
      if (whole.isNotEmpty) return [for (final r in whole) toHiragana(r)];
      final tokens = await tokenizer.tokenize(w);
      if (tokens.isEmpty ||
          tokens.any((t) => t.reading.isEmpty || t.reading == '*')) {
        return const [];
      }
      return [toHiragana(tokens.map((t) => t.reading).join())];
    } on Object {
      return const [];
    }
  }
}

final readingLookupProvider = Provider<ReadingLookup>(
  (ref) => MorphReadingLookup(ref.watch(morphTokenizerProvider)),
);
