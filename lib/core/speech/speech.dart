import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'morph_target_matcher.dart';
import 'morph_tokenizer.dart';

/// Nhận giọng nói tiếng Nhật (speech-to-text). Bản thật: `SttSpeechRecognizer`. Chỉ giữ văn bản, không lưu âm thanh (R-CHAM-10).
abstract interface class SpeechRecognizer {
  /// Bắt đầu nghe (giữ mic).
  Future<void> start();

  /// Dừng nghe (thả mic), trả về văn bản nghe được.
  Future<String> stop();

  /// Huỷ lần nghe đang chạy (hết giờ giữa chừng), bỏ kết quả.
  Future<void> cancel();
}

/// Vị trí từ đích trong câu nghe được (chỉ số ký tự, [end] không tính).
typedef MatchSpan = ({int start, int end});

/// So từ đích trong câu (R-CHAM-3): theo dạng gốc và cách đọc, không so mặt chữ. Bản thật: `MorphTargetMatcher`.
abstract interface class TargetMatcher {
  /// Vị trí từ đích trong [transcript]; null = không có.
  Future<MatchSpan?> find(
    String transcript, {
    required String target,
    required String reading,
  });
}

/// Phát âm mẫu từ đích (R-TANG-4). Bản thật: `TtsModelVoice`.
abstract interface class ModelVoice {
  /// Phát xong thì hoàn thành.
  Future<void> play({required String target, required String reading});
}

/// Bản thật dùng kênh nền tảng → chỉ có khi `app/bootstrap.dart` ghi đè; test ghi đè bằng bản giả.
final speechRecognizerProvider = Provider<SpeechRecognizer>(
  (ref) => throw UnimplementedError(
    'SpeechRecognizer: override in bootstrap or tests',
  ),
);

/// So khớp chạy bằng Dart; dùng Kuromoji nếu máy có ([morphTokenizerProvider]), không thì bộ dự phòng.
final targetMatcherProvider = Provider<TargetMatcher>(
  (ref) => MorphTargetMatcher(ref.watch(morphTokenizerProvider)),
);

/// Bản thật dùng kênh nền tảng → chỉ có khi `app/bootstrap.dart` ghi đè; test ghi đè bằng bản giả.
final modelVoiceProvider = Provider<ModelVoice>(
  (ref) =>
      throw UnimplementedError('ModelVoice: override in bootstrap or tests'),
);
