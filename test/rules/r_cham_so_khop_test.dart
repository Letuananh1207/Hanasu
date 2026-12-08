import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/morph_target_matcher.dart';
import 'package:hanasu/core/speech/morph_tokenizer.dart';
import 'package:hanasu/core/speech/speech.dart';

import '../fakes/morph_fixtures.dart';

/// Tách từ hỏng (máy không có Kuromoji / kênh lỗi) → chỉ còn bộ dự phòng.
final class _BrokenTokenizer implements MorphTokenizer {
  @override
  Future<List<MorphToken>> tokenize(String text) async =>
      throw StateError('no tokenizer');

  @override
  Future<List<String>> readings(String word) async =>
      throw StateError('no tokenizer');
}

void main() {
  final matcher = MorphTargetMatcher(FixtureTokenizer());

  Future<String?> hit(
    String transcript,
    String target,
    String reading, {
    TargetMatcher? m,
  }) async {
    final span = await (m ?? matcher).find(
      transcript,
      target: target,
      reading: reading,
    );
    return span == null ? null : transcript.substring(span.start, span.end);
  }

  group('R-CHAM-3: so theo dạng gốc và cách đọc', () {
    test('ví dụ trong sổ: 諦める', () async {
      expect(await hit('途中で諦めました', '諦める', 'あきらめる'), '諦め');
      expect(await hit('あきらめた', '諦める', 'あきらめる'), 'あきらめ');
      expect(await hit('やめました', '諦める', 'あきらめる'), isNull);
    });

    test('từ nhiều phần: 気を配る', () async {
      expect(await hit('気を配りました', '気を配る', 'きをくばる'), '気を配り');
      expect(await hit('気をくばった', '気を配る', 'きをくばる'), '気をくばっ');
    });

    test('câu dài: tô đúng chỗ từ đích', () async {
      final span = await matcher.find(
        '韓国語を勉強しようと思ったけど、途中で諦めました。',
        target: '諦める',
        reading: 'あきらめる',
      );
      expect(span, (start: 19, end: 21));
    });

    test('tính từ, danh từ, động từ chia âm tiện', () async {
      expect(await hit('あつかった', '暑い', 'あつい'), 'あつかっ');
      expect(await hit('きょうは暑い', '今日', 'きょう'), 'きょう');
      expect(await hit('かいた', '書く', 'かく'), 'かい');
      expect(await hit('勉強しました', '勉強する', 'べんきょうする'), '勉強し');
    });

    test('Kuromoji tách sai câu toàn kana → dự phòng theo cách đọc', () async {
      expect(await hit('がっこうに行った', '学校', 'がっこう'), 'がっこう');
      expect(await hit('べんきょうした', '勉強する', 'べんきょうする'), 'べんきょう');
    });

    test('không có bộ tách từ → dự phòng theo mặt chữ / cách đọc', () async {
      final fallback = MorphTargetMatcher(_BrokenTokenizer());
      expect(await hit('途中で諦めました', '諦める', 'あきらめる', m: fallback), '諦め');
      expect(await hit('アキラメタ', '諦める', 'あきらめる', m: fallback), 'アキラメ');
      expect(await hit('やめました', '諦める', 'あきらめる', m: fallback), isNull);
      // Gốc kana quá ngắn (か) không dùng để dò — tránh khớp bừa.
      expect(await hit('かばん', '書く', 'かく', m: fallback), isNull);
    });
  });

  test('R-CHAM-4: không chấm ngữ pháp — chia sai vẫn đạt', () async {
    expect(await hit('途中で諦めるました', '諦める', 'あきらめる'), '諦める');
  });
}
