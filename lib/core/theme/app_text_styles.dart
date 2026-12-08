import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Tên font theo `design/DESIGN.md`, đóng gói ở `assets/fonts/` (bản variable).
/// Font variable cần cả `fontWeight` lẫn `fontVariations` (trục `wght`) để ra đúng độ đậm.
abstract final class AppFonts {
  static const latin = 'Inter';
  static const japanese = 'Noto Sans JP';
  static const fallback = [japanese];
}

/// Kiểu chữ của app. Nguồn: `design/tokens/design_tokens.json` → `text`.
/// Chỉ file này được viết `fontSize:` bằng số. letterSpacing = em × cỡ chữ.
abstract final class AppTextStyles {
  /// Số từ hôm nay (Trang chủ).
  static const count = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 64,
    height: 1.0,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -1.92,
    color: AppColors.textPrimary,
  );

  /// Nghĩa tiếng Việt (tầng 1–2).
  static const meaning = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 36,
    height: 1.2,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.72,
    color: AppColors.textPrimary,
  );

  /// Tình huống (tầng 3).
  static const situation = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 24,
    height: 1.4,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.24,
    color: AppColors.textPrimary,
  );

  /// Câu tiếng Nhật đã nói.
  /// Từ đích trong thẻ kết quả trượt.
  static const targetJa = TextStyle(
    fontFamily: AppFonts.japanese,
    fontSize: 32,
    height: 1.3,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Giá trị gợi ý tiếng Nhật (âm đầu, bộ kanji) trong thẻ gợi ý. Chưa có token — số đo theo HTML `Hint*` (20/500).
  static const hintJa = TextStyle(
    fontFamily: AppFonts.japanese,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Từ tiếng Nhật trong dòng danh sách và nút chọn cách đọc. Chưa có token — số đo theo HTML `Words*`,
  /// `PracticeReading*` (Noto Sans JP 17/500).
  static const wordJa = TextStyle(
    fontFamily: AppFonts.japanese,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  static const sentenceJa = TextStyle(
    fontFamily: AppFonts.japanese,
    fontSize: 18,
    height: 1.6,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: AppColors.textPrimary,
  );

  /// Chữ "Hanasu" ở đầu Trang chủ.
  static const brand = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.17,
    color: AppColors.textPrimary,
  );

  /// "từ để nói hôm nay".
  static const bodyLarge = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: AppColors.textSecondary,
  );

  /// "Bắt đầu".
  static const button = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Nhãn đề bài ("Nói bằng tiếng Nhật").
  static const body = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: AppColors.textSecondary,
  );

  /// "Gợi ý", "Đạt".
  static const bodyStrong = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Chữ phụ ("Giữ để nói", "Đang nghe…").
  static const caption = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    color: AppColors.textSecondary,
  );

  /// Nhãn ô chọn trường (Kết nối Anki).
  static const label = TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Chữ 話 trong logo.
  static const logo = TextStyle(
    fontFamily: AppFonts.japanese,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    color: AppColors.onPrimary,
  );
}
