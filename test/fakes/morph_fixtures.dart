import 'package:hanasu/core/speech/morph_tokenizer.dart';

/// Kết quả tách từ thật của Kuromoji IPADIC 0.9.0 (chạy trên máy dev 2026-12-08), chép lại để test luật so khớp
/// không cần native. Thêm câu: chạy lại Kuromoji và chép đúng đầu ra.
const kuromojiOutput = <String, List<MorphToken>>{
  '諦める': [
    MorphToken(surface: '諦める', baseForm: '諦める', reading: 'アキラメル', start: 0),
  ],
  '途中で諦めました': [
    MorphToken(surface: '途中', baseForm: '途中', reading: 'トチュウ', start: 0),
    MorphToken(surface: 'で', baseForm: 'で', reading: 'デ', start: 2),
    MorphToken(surface: '諦め', baseForm: '諦める', reading: 'アキラメ', start: 3),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 5),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 7),
  ],
  'あきらめた': [
    MorphToken(surface: 'あきらめ', baseForm: 'あきらめる', reading: 'アキラメ', start: 0),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 4),
  ],
  'やめました': [
    MorphToken(surface: 'やめ', baseForm: 'やめる', reading: 'ヤメ', start: 0),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 2),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 4),
  ],
  '途中で諦めるました': [
    MorphToken(surface: '途中', baseForm: '途中', reading: 'トチュウ', start: 0),
    MorphToken(surface: 'で', baseForm: 'で', reading: 'デ', start: 2),
    MorphToken(surface: '諦める', baseForm: '諦める', reading: 'アキラメル', start: 3),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 6),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 8),
  ],
  '気を配る': [
    MorphToken(surface: '気', baseForm: '気', reading: 'キ', start: 0),
    MorphToken(surface: 'を', baseForm: 'を', reading: 'ヲ', start: 1),
    MorphToken(surface: '配る', baseForm: '配る', reading: 'クバル', start: 2),
  ],
  '気を配りました': [
    MorphToken(surface: '気', baseForm: '気', reading: 'キ', start: 0),
    MorphToken(surface: 'を', baseForm: 'を', reading: 'ヲ', start: 1),
    MorphToken(surface: '配り', baseForm: '配る', reading: 'クバリ', start: 2),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 4),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 6),
  ],
  '気をくばった': [
    MorphToken(surface: '気', baseForm: '気', reading: 'キ', start: 0),
    MorphToken(surface: 'を', baseForm: 'を', reading: 'ヲ', start: 1),
    MorphToken(surface: 'くばっ', baseForm: 'くばる', reading: 'クバッ', start: 2),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 5),
  ],
  '韓国語を勉強しようと思ったけど、途中で諦めました。': [
    MorphToken(surface: '韓国', baseForm: '韓国', reading: 'カンコク', start: 0),
    MorphToken(surface: '語', baseForm: '語', reading: 'ゴ', start: 2),
    MorphToken(surface: 'を', baseForm: 'を', reading: 'ヲ', start: 3),
    MorphToken(surface: '勉強', baseForm: '勉強', reading: 'ベンキョウ', start: 4),
    MorphToken(surface: 'しよ', baseForm: 'する', reading: 'シヨ', start: 6),
    MorphToken(surface: 'う', baseForm: 'う', reading: 'ウ', start: 8),
    MorphToken(surface: 'と', baseForm: 'と', reading: 'ト', start: 9),
    MorphToken(surface: '思っ', baseForm: '思う', reading: 'オモッ', start: 10),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 12),
    MorphToken(surface: 'けど', baseForm: 'けど', reading: 'ケド', start: 13),
    MorphToken(surface: '、', baseForm: '、', reading: '、', start: 15),
    MorphToken(surface: '途中', baseForm: '途中', reading: 'トチュウ', start: 16),
    MorphToken(surface: 'で', baseForm: 'で', reading: 'デ', start: 18),
    MorphToken(surface: '諦め', baseForm: '諦める', reading: 'アキラメ', start: 19),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 21),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 23),
    MorphToken(surface: '。', baseForm: '。', reading: '。', start: 24),
  ],
  '今日': [MorphToken(surface: '今日', baseForm: '今日', reading: 'キョウ', start: 0)],
  'きょうは暑い': [
    MorphToken(surface: 'きょう', baseForm: 'きょう', reading: 'キョウ', start: 0),
    MorphToken(surface: 'は', baseForm: 'は', reading: 'ハ', start: 3),
    MorphToken(surface: '暑い', baseForm: '暑い', reading: 'アツイ', start: 4),
  ],
  '暑い': [MorphToken(surface: '暑い', baseForm: '暑い', reading: 'アツイ', start: 0)],
  'あつかった': [
    MorphToken(surface: 'あつかっ', baseForm: 'あつい', reading: 'アツカッ', start: 0),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 4),
  ],
  '学校': [MorphToken(surface: '学校', baseForm: '学校', reading: 'ガッコウ', start: 0)],
  'がっこうに行った': [
    MorphToken(surface: 'がっ', baseForm: 'がる', reading: 'ガッ', start: 0),
    MorphToken(surface: 'こう', baseForm: 'こう', reading: 'コウ', start: 2),
    MorphToken(surface: 'に', baseForm: 'に', reading: 'ニ', start: 4),
    MorphToken(surface: '行っ', baseForm: '行く', reading: 'イッ', start: 5),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 7),
  ],
  '食べる': [
    MorphToken(surface: '食べる', baseForm: '食べる', reading: 'タベル', start: 0),
  ],
  'たべちゃった': [
    MorphToken(surface: 'たべ', baseForm: 'たべる', reading: 'タベ', start: 0),
    MorphToken(surface: 'ちゃっ', baseForm: 'ちゃう', reading: 'チャッ', start: 2),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 5),
  ],
  '書く': [MorphToken(surface: '書く', baseForm: '書く', reading: 'カク', start: 0)],
  '書いた': [
    MorphToken(surface: '書い', baseForm: '書く', reading: 'カイ', start: 0),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 2),
  ],
  'かいた': [
    MorphToken(surface: 'かい', baseForm: 'かく', reading: 'カイ', start: 0),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 2),
  ],
  '勉強する': [
    MorphToken(surface: '勉強', baseForm: '勉強', reading: 'ベンキョウ', start: 0),
    MorphToken(surface: 'する', baseForm: 'する', reading: 'スル', start: 2),
  ],
  '勉強しました': [
    MorphToken(surface: '勉強', baseForm: '勉強', reading: 'ベンキョウ', start: 0),
    MorphToken(surface: 'し', baseForm: 'する', reading: 'シ', start: 2),
    MorphToken(surface: 'まし', baseForm: 'ます', reading: 'マシ', start: 3),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 5),
  ],
  'べんきょうした': [
    MorphToken(surface: 'べ', baseForm: 'べ', reading: 'ベ', start: 0),
    MorphToken(surface: 'ん', baseForm: 'ん', reading: 'ン', start: 1),
    MorphToken(surface: 'きょう', baseForm: 'きょう', reading: 'キョウ', start: 2),
    MorphToken(surface: 'し', baseForm: 'する', reading: 'シ', start: 5),
    MorphToken(surface: 'た', baseForm: 'た', reading: 'タ', start: 6),
  ],
  'チャンス': [
    MorphToken(
      surface: 'チャンス',
      baseForm: 'チャンス',
      reading: 'チャンス',
      start: 0,
      pos: '名詞,一般',
    ),
  ],
  'チャンスだ': [
    MorphToken(
      surface: 'チャンス',
      baseForm: 'チャンス',
      reading: 'チャンス',
      start: 0,
      pos: '名詞,一般',
    ),
    MorphToken(
      surface: 'だ',
      baseForm: 'だ',
      reading: 'ダ',
      start: 4,
      pos: '助動詞,*',
    ),
  ],
  'チャンスだよね': [
    MorphToken(
      surface: 'チャンス',
      baseForm: 'チャンス',
      reading: 'チャンス',
      start: 0,
      pos: '名詞,一般',
    ),
    MorphToken(
      surface: 'だ',
      baseForm: 'だ',
      reading: 'ダ',
      start: 4,
      pos: '助動詞,*',
    ),
    MorphToken(
      surface: 'よ',
      baseForm: 'よ',
      reading: 'ヨ',
      start: 5,
      pos: '助詞,終助詞',
    ),
    MorphToken(
      surface: 'ね',
      baseForm: 'ね',
      reading: 'ネ',
      start: 6,
      pos: '助詞,終助詞',
    ),
  ],
  'いいチャンスがあった': [
    MorphToken(
      surface: 'いい',
      baseForm: 'いい',
      reading: 'イイ',
      start: 0,
      pos: '形容詞,自立',
    ),
    MorphToken(
      surface: 'チャンス',
      baseForm: 'チャンス',
      reading: 'チャンス',
      start: 2,
      pos: '名詞,一般',
    ),
    MorphToken(
      surface: 'が',
      baseForm: 'が',
      reading: 'ガ',
      start: 6,
      pos: '助詞,格助詞',
    ),
    MorphToken(
      surface: 'あっ',
      baseForm: 'ある',
      reading: 'アッ',
      start: 7,
      pos: '動詞,自立',
    ),
    MorphToken(
      surface: 'た',
      baseForm: 'た',
      reading: 'タ',
      start: 9,
      pos: '助動詞,*',
    ),
  ],
  'キョウ': [MorphToken(surface: 'キョウ', baseForm: '*', reading: '*', start: 0)],
};

/// Cách đọc nguyên từ trong từ điển IPADIC (đã lọc như `MorphChannel.readings`, chạy trên máy dev 2026-12-08).
const kuromojiReadings = <String, List<String>>{
  '今日': ['キョウ', 'コンニチ'],
  '金': ['キン', 'カネ'],
  '上手': ['ジョウズ', 'ウワテ', 'カミテ'],
  '休憩': ['キュウケイ'],
  '諦める': ['アキラメル'],
};

/// Tách từ giả: trả đúng đầu ra Kuromoji đã chép; câu chưa chép → lỗi (để test lộ ra thiếu dữ liệu).
final class FixtureTokenizer implements MorphTokenizer {
  int calls = 0;

  @override
  Future<List<MorphToken>> tokenize(String text) async {
    calls++;
    final tokens = kuromojiOutput[text];
    if (tokens == null) throw StateError('Chưa có đầu ra Kuromoji cho "$text"');
    return tokens;
  }

  @override
  Future<List<String>> readings(String word) async =>
      kuromojiReadings[word] ?? const [];
}
