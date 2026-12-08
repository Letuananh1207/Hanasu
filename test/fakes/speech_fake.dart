import 'dart:async';

import 'package:hanasu/core/speech/speech.dart';
import 'package:hanasu/core/utils/clock.dart';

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

  @override
  Future<void> start() async {
    if (failStart) throw StateError('speech unavailable');
    listening = true;
  }

  @override
  Future<String> stop() async {
    listening = false;
    await gate?.future;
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
  Future<MatchSpan?> find(String transcript, {required String target, required String reading}) async {
    for (final w in [target, target.substring(0, target.length - 1)]) {
      final i = transcript.indexOf(w);
      if (i >= 0) return (start: i, end: i + w.length);
    }
    return null;
  }
}

/// Phát âm mẫu giả: phát xong ngay, đếm số lần phát.
final class FakeVoice implements ModelVoice {
  int plays = 0;

  @override
  Future<void> play({required String target, required String reading}) async => plays++;
}
