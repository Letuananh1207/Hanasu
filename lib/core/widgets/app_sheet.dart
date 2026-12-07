import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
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

/// Khay con bắt đầu từ y = 120 trên khung 390 × 844 (design `AnkiFieldPicker`).
const _childSheetTop = 120.0;

/// Mở khay đáy phủ trên màn hiện tại: lớp phủ `scrim`, bấm lớp phủ / kéo xuống / X → đóng.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required AppSheetHeight height,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: height != AppSheetHeight.low,
    useSafeArea: false,
    backgroundColor: AppColors.background,
    barrierColor: AppColors.scrim,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) {
      final top = switch (height) {
        AppSheetHeight.low => null,
        AppSheetHeight.tall => AppSizes.sheetTop,
        AppSheetHeight.child => _childSheetTop,
      };
      final child = builder(context);
      if (top == null) return child;
      final media = MediaQuery.of(context);
      return SizedBox(
        height: media.size.height - media.padding.top - top,
        child: child,
      );
    },
  );
}

/// Khung khay: tay kéo · header (tiêu đề `brand`, dòng phụ `caption` tuỳ chọn, nút Đóng) · thân · footer tuỳ chọn.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.body,
    this.subtitle,
    this.footer,
    this.expand = true,
  });

  final String title;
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
                      child: Text(title, style: AppTextStyles.brand),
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
                icon: AppIconKind.close,
                semanticLabel: closeLabel,
                color: AppColors.textPrimary,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
        if (expand) Expanded(child: body) else body,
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
