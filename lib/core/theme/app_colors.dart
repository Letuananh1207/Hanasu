import 'package:flutter/painting.dart';

/// Bảng màu của app. Giá trị khớp `design/tokens/design_tokens.json`.
/// Chỉ file này được viết `Color(0x…)`.
abstract final class AppColors {
  static const primary = Color(0xFFD94F45);
  static const onPrimary = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFBF7);
  static const onSurface = Color(0xFF1F1B1A);
  static const muted = Color(0xFF6F6763);
  static const outline = Color(0xFFE5DDD8);
  static const success = Color(0xFF2E8B57);
  static const error = Color(0xFFB3261E);
}
