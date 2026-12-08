import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'morph_target_matcher.dart';
import 'morph_tokenizer.dart';

/// Lỗi cố định của nhận giọng (design 2026-12-08.4) — mỗi loại một khay trên màn Luyện.
enum SpeechFault {
  /// Vừa từ chối quyền micro, còn hỏi lại được (MicDenied).
  micDenied,

  /// Từ chối hẳn quyền micro, máy không hỏi lại (MicBlocked).
  micBlocked,

  /// Máy không có dịch vụ nhận giọng / gói tiếng Nhật, hoặc dịch vụ lỗi (SttMissing).
  sttMissing,
}

/// Nhận giọng không dùng được vì [fault].
final class SpeechFaultException implements Exception {
  const SpeechFaultException(this.fault);

  final SpeechFault fault;

  @override
  String toString() => 'SpeechFaultException($fault)';
}

/// Nhận giọng nói tiếng Nhật (speech-to-text). Bản thật: `SttSpeechRecognizer`. Chỉ giữ văn bản, không lưu âm thanh (R-CHAM-10).
abstract interface class SpeechRecognizer {
  /// Kiểm trước khi vào Luyện: máy nhận được tiếng Nhật chưa. null = được, hoặc chưa biết (chưa có quyền micro —
  /// không hỏi quyền lúc kiểm). Chỉ trả [SpeechFault.sttMissing].
  Future<SpeechFault?> check();

  /// Bắt đầu nghe (giữ mic). Lỗi cố định → [SpeechFaultException].
  Future<void> start();

  /// Dừng nghe (thả mic), trả về văn bản nghe được ('' = không nghe được gì). Dịch vụ thiếu gói tiếng Nhật →
  /// [SpeechFaultException].
  Future<String> stop();

  /// Huỷ lần nghe đang chạy (hết giờ giữa chừng), bỏ kết quả.
  Future<void> cancel();

  /// Âm lượng thật lúc đang nghe, 0 (im lặng) … 1 (to) — vòng ngoài nút mic co giãn theo (design Motion #4).
  /// Về 0 khi thả / huỷ.
  Stream<double> get soundLevel;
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

  /// Câu có thêm ít nhất một từ nội dung ngoài đoạn từ đích [span] (R-CHAM-14: tầng 3 không có tình huống).
  Future<bool> hasOtherContentWord(String transcript, MatchSpan span);
}

/// Phát âm mẫu từ đích (R-TANG-4). Bản thật: `TtsModelVoice`.
abstract interface class ModelVoice {
  /// Máy có giọng đọc tiếng Nhật không (không có → FailNoVoice, R-CHAM-12).
  Future<bool> available();

  /// Phát xong thì hoàn thành.
  Future<void> play({required String target, required String reading});
}

/// Quyền micro.
enum MicPermission {
  granted,

  /// Bị từ chối, còn hỏi lại được.
  denied,

  /// Từ chối hẳn — chỉ bật lại được trong cài đặt ứng dụng.
  blocked,
}

/// Phần hệ thống quanh giọng nói: quyền micro và các trang cài đặt của máy. Bản thật: `DeviceSpeechSystem`.
abstract interface class SpeechSystem {
  Future<MicPermission> micPermission();

  /// Gọi lại hộp thoại quyền micro của hệ điều hành.
  Future<MicPermission> requestMic();

  /// Cài đặt ứng dụng Hanasu (MicBlocked).
  Future<void> openAppSettings();

  /// Cài đặt nhận giọng nói của máy (SttMissing).
  Future<void> openRecognizerSettings();

  /// Máy đã chọn một dịch vụ nhận giọng nói dùng được (L-3). Không chọn → mọi lần nghe đều lỗi (SttMissing).
  /// Không biết chắc (máy không trả lời) → `true`, để lúc nghe mới kết luận.
  Future<bool> recognizerSelected();

  /// Cài đặt chuyển văn bản thành giọng nói (VoiceMissing).
  Future<void> openVoiceSettings();
}

/// Bản thật dùng kênh nền tảng → chỉ có khi `app/bootstrap.dart` ghi đè; test ghi đè bằng bản giả.
final speechSystemProvider = Provider<SpeechSystem>(
  (ref) =>
      throw UnimplementedError('SpeechSystem: override in bootstrap or tests'),
);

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
