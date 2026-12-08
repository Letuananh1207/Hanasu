import 'package:flutter/scheduler.dart';

import '../../core/utils/perf_probe.dart';

/// Mốc đo của bản Hanasu Demo: in `HNPERF <khoá> <ms> frames <tổng> <chậm>` ra logcat cho `tool/device_check.py`.
/// Khung chậm = dựng + vẽ quá 16 ms (R-TN-7); số khung cộng dồn từ lúc mở app.
final class LoggingPerfProbe implements PerfProbe {
  LoggingPerfProbe() {
    SchedulerBinding.instance.addTimingsCallback(_count);
  }

  static const _slowFrame = Duration(milliseconds: 16);

  final _running = <String, Stopwatch>{};
  var _frames = 0;
  var _slow = 0;

  void _count(List<FrameTiming> timings) {
    for (final t in timings) {
      _frames++;
      if (t.totalSpan > _slowFrame) _slow++;
    }
  }

  @override
  void start(String key) => _running[key] = Stopwatch()..start();

  @override
  void event(String name, String detail) {
    // ignore: avoid_print — logcat là kênh đọc duy nhất của script thử.
    print('HNEVENT $name $detail');
  }

  @override
  void end(String key, {bool afterFrame = true}) {
    final watch = _running.remove(key);
    if (watch == null) return;
    void log() {
      // ignore: avoid_print — logcat là kênh đọc duy nhất của script đo.
      print('HNPERF $key ${watch.elapsedMilliseconds} frames $_frames $_slow');
    }

    if (!afterFrame) return log();
    final binding = SchedulerBinding.instance;
    binding
      ..addPostFrameCallback((_) => log())
      ..scheduleFrame();
  }
}
