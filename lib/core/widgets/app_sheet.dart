import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';
import 'header_icon_button.dart';

/// Độ cao của khay đáy (design `components.md` · Khay đáy).
enum AppSheetHeight {
  /// Cao theo nội dung (Cài đặt).
  low,

  /// Từ `AppSizes.sheetTop` tới đáy (Kết nối Anki).
  tall,

  /// Khay con phủ trên khay cao, từ y = 120 (chọn trường).
  child,
}

/// Khay con bắt đầu từ y = 120 trên khung 390 × 844 (design `AnkiFieldPicker`; khung gồm thanh trạng thái từ
/// 2026-12-08.10).
const _childSheetTop = 120.0;

/// Khay đóng: trượt xuống trong ngần này (design Motion #8).
const _sheetClose = Duration(milliseconds: 200);

/// Mở khay đáy phủ trên màn hiện tại: lớp phủ `scrim`, bấm lớp phủ / kéo xuống / X → đóng.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required AppSheetHeight height,
  required WidgetBuilder builder,
}) {
  // Trong khay `padding.top` là 0 → đo vùng an toàn thật (thanh trạng thái) ở màn gọi khay.
  final safeTop = MediaQuery.paddingOf(context).top;
  return showModalBottomSheet<T>(
    context: context,
    // Khay thấp cũng tự quyết chiều cao (cao theo nội dung, tối đa tới `sheetTop`) — không bị giới hạn 9/16 màn hình.
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: AppColors.background,
    barrierColor: AppColors.scrim,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
    ),
    clipBehavior: Clip.antiAlias,
    // Mở: trượt lên `slow` `easeOut`; đóng: trượt xuống 200 ms `easeIn` (design Motion #8). Giảm chuyển động: `fast`.
    sheetAnimationStyle: AppMotion.reduced(context)
        ? const AnimationStyle(
            duration: AppMotion.fast,
            reverseDuration: AppMotion.fast,
          )
        : const AnimationStyle(
            duration: AppMotion.slow,
            reverseDuration: _sheetClose,
            curve: AppMotion.easeOut,
            reverseCurve: AppMotion.easeIn,
          ),
    builder: (context) {
      // Mốc thiết kế tính từ đỉnh khung (gồm thanh trạng thái 47) → đổi thành khoảng dưới thanh trạng thái thật.
      final designTop = switch (height) {
        AppSheetHeight.low || AppSheetHeight.tall => AppSizes.sheetTop,
        AppSheetHeight.child => _childSheetTop,
      };
      final maxHeight =
          MediaQuery.sizeOf(context).height -
          safeTop -
          (designTop - AppSizes.safeTop);
      final child = builder(context);
      if (height == AppSheetHeight.low) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: child,
        );
      }
      return SizedBox(height: maxHeight, child: child);
    },
  );
}

/// Khung khay: tay kéo · header (tiêu đề `brand`, dòng phụ `caption` tuỳ chọn, nút Đóng) · thân · footer tuỳ chọn.
/// Không có [title] (khay lỗi trên màn Luyện): header chỉ còn nút Đóng căn phải, padding 4 8 0.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    this.title,
    required this.closeLabel,
    required this.body,
    this.subtitle,
    this.footer,
    this.expand = true,
  });

  final String? title;
  final String? subtitle;
  final String closeLabel;
  final Widget body;

  /// Các nút ở footer (nút chính, nút chữ); có footer thì có viền trên.
  final List<Widget>? footer;

  /// Khay cao: thân giãn hết chỗ. Khay thấp: cao theo nội dung.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Column(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s8),
        Center(
          child: Container(
            width: AppSizes.sheetHandleWidth,
            height: AppSizes.sheetHandleHeight,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        ),
        if (title == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s8,
              AppSpacing.s4,
              AppSpacing.s8,
              0,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: HeaderIconButton(
                icon: AppIcons.close,
                semanticLabel: closeLabel,
                color: AppColors.textPrimary,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s4,
              AppSpacing.s8,
              AppSpacing.s8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title!, style: AppTextStyles.brand),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(subtitle!, style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                HeaderIconButton(
                  icon: AppIcons.close,
                  semanticLabel: closeLabel,
                  color: AppColors.textPrimary,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        if (expand)
          Expanded(child: body)
        else
          Flexible(child: SingleChildScrollView(child: body)),
        if (footer != null)
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s12,
                AppSpacing.s20,
                AppSpacing.s34 + bottomInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, w) in footer.indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.s8),
                    w,
                  ],
                ],
              ),
            ),
          )
        else if (!expand)
          SizedBox(height: AppSpacing.s34 + bottomInset),
      ],
    );
  }
}

/// Thân khay cao: padding 8 20 24, các khối cách nhau 16, cuộn dọc.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s24,
      ),
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s16),
          w,
        ],
      ],
    );
  }
}
