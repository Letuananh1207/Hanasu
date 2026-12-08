import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Một từ sau khi tách câu (phân tích hình thái). Chỉ số theo đơn vị UTF-16 như `String` của Dart.
final class MorphToken {
  const MorphToken({
    required this.surface,
    required this.baseForm,
    required this.reading,
    required this.start,
    this.pos = '',
  });

  /// Mặt chữ trong câu, vd. `諦め`.
  final String surface;

  /// Dạng gốc, vd. `諦める`. Kuromoji trả `*` khi không biết.
  final String baseForm;

  /// Cách đọc của mặt chữ (katakana), vd. `アキラメ`. Kuromoji trả `*` khi không biết.
  final String reading;

  /// Vị trí đầu trong câu.
  final int start;

  /// Từ loại 2 mức của IPADIC, vd. `名詞,一般`, `助詞,格助詞`; rỗng = không biết.
  final String pos;

  int get end => start + surface.length;
}

/// Tách câu tiếng Nhật thành từ (R-CHAM-3). Bản Android: Kuromoji IPADIC qua kênh `hanasu/morph`.
abstract interface class MorphTokenizer {
  Future<List<MorphToken>> tokenize(String text);

  /// Các cách đọc (katakana) của **nguyên** [word] trong từ điển, hay dùng trước; không có → rỗng (R-VAO-7).
  Future<List<String>> readings(String word);
}

/// Kuromoji chạy trong app Android (`MorphChannel.kt`). Lần gọi đầu nạp từ điển (1–3 giây) — gọi [warmUp] sớm.
final class ChannelMorphTokenizer implements MorphTokenizer {
  ChannelMorphTokenizer([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('hanasu/morph');

  final MethodChannel _channel;

  /// Nạp từ điển trước, không đợi kết quả.
  Future<void> warmUp() => _channel.invokeMethod<void>('warmUp');

  @override
  Future<List<MorphToken>> tokenize(String text) async {
    final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'tokenize',
      {'text': text},
    );
    return [
      for (final t in raw ?? const <Map<Object?, Object?>>[])
        MorphToken(
          surface: t['surface']! as String,
          baseForm: t['baseForm']! as String,
          reading: t['reading']! as String,
          start: t['start']! as int,
          pos: t['pos'] as String? ?? '',
        ),
    ];
  }

  @override
  Future<List<String>> readings(String word) async =>
      await _channel.invokeListMethod<String>('readings', {'word': word}) ??
      const [];
}

/// Bộ tách từ của máy; null = không có (iOS, desktop) → so khớp chỉ dùng bộ dự phòng.
final morphTokenizerProvider = Provider<MorphTokenizer?>((ref) => null);
