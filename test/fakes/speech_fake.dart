import 'dart:async';

import 'package:hanasu/core/speech/morph_target_matcher.dart';
import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/utils/clock.dart';
import 'package:hanasu/core/utils/haptics.dart';

/// Đồng hồ đứng yên.
final class FakeClock implements Clock {
  FakeClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

/// Speech-to-text giả: mỗi lần thả mic trả câu tiếp theo trong [say].
final class FakeRecognizer implements SpeechRecognizer {
  final say = <String>[];
  bool listening = false;
  int cancels = 0;

  /// Đặt vào để giữ kết quả nhận dạng lại (trạng thái "Đang nhận dạng…") đến khi hoàn thành.
  Completer<void>? gate;

  /// Bắt đầu nghe lỗi (bị từ chối quyền micro, máy không có dịch vụ nhận giọng).
  bool failStart = false;

  /// Lỗi cố định khi giữ mic (khay MicDenied / MicBlocked / SttMissing); null = nghe được.
  SpeechFault? startFault;

  /// Kết quả kiểm trước khi vào Luyện.
  SpeechFault? checkFault;

  /// Âm lượng giả: test đẩy giá trị 0…1 vào đây.
  final levels = StreamController<double>.broadcast();

  @override
  Stream<double> get soundLevel => levels.stream;
  int checks = 0;

  /// Đặt vào để giữ lần kiểm lại (dịch vụ không trả lời).
  Completer<void>? checkGate;

  @override
  Future<SpeechFault?> check() async {
    checks++;
    await checkGate?.future;
    return checkFault;
  }

  /// Đặt vào để giữ lần mở micro lại (dịch vụ nhận giọng mở chậm).
  Completer<void>? startGate;

  @override
  Future<void> start() async {
    await startGate?.future;
    if (failStart) throw StateError('speech unavailable');
    final fault = startFault;
    if (fault != null) throw SpeechFaultException(fault);
    listening = true;
  }

  /// Lỗi cố định báo lúc thả mic (dịch vụ báo thiếu gói tiếng Nhật).
  SpeechFault? stopFault;

  @override
  Future<String> stop() async {
    listening = false;
    await gate?.future;
    final fault = stopFault;
    if (fault != null) throw SpeechFaultException(fault);
    return say.removeAt(0);
  }

  @override
  Future<void> cancel() async {
    listening = false;
    cancels++;
  }
}

/// So khớp giả: có mặt chữ hoặc gốc đầu của từ đích (bỏ đuôi る) trong câu. Bộ thật so theo hình thái (đợt 2).
final class FakeMatcher implements TargetMatcher {
  @override
  Future<MatchSpan?> find(
    String transcript, {
    required String target,
    required String reading,
  }) async {
    for (final w in [target, target.substring(0, target.length - 1)]) {
      final i = transcript.indexOf(w);
      if (i >= 0) return (start: i, end: i + w.length);
    }
    return null;
  }

  @override
  Future<bool> hasOtherContentWord(String transcript, MatchSpan span) async =>
      hasOtherTextOutside(transcript, span);
}

/// Phát âm mẫu giả: phát xong ngay, đếm số lần phát.
final class FakeVoice implements ModelVoice {
  int plays = 0;

  /// Cách đọc của lần phát gần nhất.
  String? lastReading;

  /// Máy có giọng đọc tiếng Nhật.
  bool hasVoice = true;

  @override
  Future<bool> available() async => hasVoice;

  @override
  Future<void> play({required String target, required String reading}) async {
    plays++;
    lastReading = reading;
  }
}

/// Quyền micro + trang cài đặt giả: ghi lại trang nào được mở.
final class FakeSpeechSystem implements SpeechSystem {
  MicPermission permission = MicPermission.granted;

  /// Máy đã chọn dịch vụ nhận giọng nói (L-3).
  bool recognizer = true;
  int recognizerChecks = 0;

  @override
  Future<bool> recognizerSelected() async {
    recognizerChecks++;
    return recognizer;
  }

  /// Kết quả khi gọi lại hộp thoại quyền; null = giữ nguyên [permission].
  MicPermission? onRequest;
  final opened = <String>[];

  @override
  Future<MicPermission> micPermission() async => permission;

  @override
  Future<MicPermission> requestMic() async {
    opened.add('request');
    return permission = onRequest ?? permission;
  }

  @override
  Future<void> openAppSettings() async => opened.add('app');

  @override
  Future<void> openRecognizerSettings() async => opened.add('recognizer');

  @override
  Future<void> openVoiceSettings() async => opened.add('voice');
}

/// Rung máy giả: ghi lại thứ tự các lần rung.
final class FakeHaptics implements Haptics {
  final calls = <String>[];

  @override
  Future<void> light() async => calls.add('light');

  @override
  Future<void> success() async => calls.add('success');
}
