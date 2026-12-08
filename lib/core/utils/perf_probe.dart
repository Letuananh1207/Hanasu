import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mốc đo trải nghiệm (R-TN): app đánh dấu lúc bắt đầu / xong một thao tác. Bản thật không làm gì; bản Hanasu Demo
/// ghi log để `tool/device_check.py` đọc và so ngưỡng.
///
/// Khoá đang dùng: `open` (bấm Bắt đầu → thẻ hiện, R-TN-2) · `hold` (giữ mic → "Đang nghe…", R-TN-1) · `mic`
/// (giữ mic → micro mở xong, R-TN-5) · `result` (thả mic → kết quả, R-TN-6).
abstract interface class PerfProbe {
  /// Bắt đầu đo [key]; đo lại từ đầu nếu đang đo.
  void start(String key);

  /// Xong [key]. [afterFrame]: tính tới khi khung hình kế tiếp vẽ xong (thứ người dùng thấy), không thì tính ngay.
  void end(String key, {bool afterFrame = true});

  /// Sự kiện cho script thử trên máy: `card <id>` / `card done` (thẻ đang hiện), `result <kết quả>` (thả mic xong), `fault <lỗi>` (khay lỗi mở).
  void event(String name, String detail);
}

final class NoPerfProbe implements PerfProbe {
  const NoPerfProbe();

  @override
  void start(String key) {}

  @override
  void end(String key, {bool afterFrame = true}) {}

  @override
  void event(String name, String detail) {}
}

final perfProbeProvider = Provider<PerfProbe>((ref) => const NoPerfProbe());
