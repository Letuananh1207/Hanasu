import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Nhận giọng nói tiếng Nhật (speech-to-text). Bản thật: đợt 2. Chỉ giữ văn bản, không lưu âm thanh (R-CHAM-10).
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

/// So từ đích trong câu (R-CHAM-3): theo dạng gốc và cách đọc, không so mặt chữ. Bản thật: đợt 2.
abstract interface class TargetMatcher {
  /// Vị trí từ đích trong [transcript]; null = không có.
  MatchSpan? find(String transcript, {required String target, required String reading});
}

/// Phát âm mẫu từ đích (R-TANG-4). Bản thật: đợt 2.
abstract interface class ModelVoice {
  /// Phát xong thì hoàn thành.
  Future<void> play({required String target, required String reading});
}

final speechRecognizerProvider = Provider<SpeechRecognizer>(
  (ref) => throw UnimplementedError('SpeechRecognizer: not implemented yet'),
);

final targetMatcherProvider = Provider<TargetMatcher>(
  (ref) => throw UnimplementedError('TargetMatcher: not implemented yet'),
);

final modelVoiceProvider = Provider<ModelVoice>(
  (ref) => throw UnimplementedError('ModelVoice: not implemented yet'),
);
