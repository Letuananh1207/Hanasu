import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Kiểu chữ của app. Giá trị khớp `design/tokens/design_tokens.json`.
/// Chỉ file này được viết `fontSize:` bằng số.
abstract final class AppTextStyles {
  static const display = TextStyle(
    fontSize: 32,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );
  static const title = TextStyle(
    fontSize: 22,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );
  static const label = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );
  static const caption = TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );
}
