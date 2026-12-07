import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// ThemeData duy nhất của app, dựng từ [AppColors] và [AppTextStyles].
/// Phong cách (DESIGN.md): nền trắng, chữ gần đen, nút đen bo tròn hoàn toàn, chỉ một màu xanh cho "Đạt".
ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.textPrimary,
    onPrimary: AppColors.onPrimary,
    secondary: AppColors.textSecondary,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.surface,
    outline: AppColors.border,
    outlineVariant: AppColors.track,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    splashFactory: NoSplash.splashFactory,
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.count,
      displaySmall: AppTextStyles.meaning,
      headlineSmall: AppTextStyles.situation,
      titleMedium: AppTextStyles.brand,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.body,
      labelLarge: AppTextStyles.button,
      bodySmall: AppTextStyles.caption,
    ),
  );
}
