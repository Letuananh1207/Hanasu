import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rung máy (design 2026-12-08.6) — chỉ 3 lúc: bắt đầu nghe, thả mic ([light]), Đạt ([success]).
/// Không rung khi trượt, chuyển thẻ, bấm nút khác. Lớp trừu tượng để test đếm được.
abstract interface class Haptics {
  /// Rung nhẹ: bắt đầu nghe, thả mic.
  Future<void> light();

  /// Rung báo thành công: Đạt. Flutter không có kiểu "success" riêng → rung vừa.
  Future<void> success();
}

final class SystemHaptics implements Haptics {
  const SystemHaptics();

  @override
  Future<void> light() => HapticFeedback.lightImpact();

  @override
  Future<void> success() => HapticFeedback.mediumImpact();
}

final hapticsProvider = Provider<Haptics>((ref) => const SystemHaptics());
