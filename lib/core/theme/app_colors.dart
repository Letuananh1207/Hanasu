import 'package:flutter/painting.dart';

/// Bảng màu của app. Nguồn: `design/DESIGN.md` → `design/tokens/design_tokens.json`.
/// Chỉ file này được viết `Color(0x…)`. Một màu xanh duy nhất, chỉ cho trạng thái "Đạt".
abstract final class AppColors {
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF7F7F5);
  static const surfaceMuted = Color(0xFFF3F3F1);
  static const border = Color(0xFFE7E7E4);
  static const track = Color(0xFFEFEFEC);
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF5F5F5F);
  static const onPrimary = Color(0xFFFFFFFF);
  static const success = Color(0xFF0B7A52);
  static const successTint = Color(0xFFDCEFE7);
  static const successText = Color(0xFF0B5D3F);

  /// Lớp phủ dưới khay (textPrimary, độ mờ 40%).
  static const scrim = Color(0x661A1A1A);
}
