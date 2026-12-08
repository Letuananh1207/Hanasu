import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';

/// Footer đặt nút chính đúng chỗ (design `Layout`, 2026-12-08.10): tâm nút chính cách đáy màn
/// `actionCenterFromBottom` (y 676) trên mọi màn và mọi trạng thái — mic Luyện, "Bắt đầu" Trang chủ, nút đen.
/// [status] (dòng ngắn trên nút) đặt ngay trên; [secondary] (Gợi ý) dưới nút cách [gap], ẩn thì vẫn giữ chỗ.
/// Đặt ở đáy màn, **ngoài** vùng an toàn dưới (mốc đã tính cả thanh home).
class ActionFooter extends StatelessWidget {
  const ActionFooter({
    super.key,
    required this.primary,
    required this.anchor,
    this.status,
    this.secondary,
    this.gap = AppSpacing.s20,
  });

  final Widget primary;

  /// Khoảng từ đỉnh [primary] tới tâm của nó (mic 88 → 44; nút mic Trang chủ có nhãn dưới → 48).
  final double anchor;
  final Widget? status;
  final Widget? secondary;

  /// Khoảng giữa dòng trạng thái / nút chính / nút phụ (20; 16 khi có vòng thời gian).
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?status,
        if (status != null) SizedBox(height: gap),
        SizedBox(
          height: anchor + AppSizes.actionCenterFromBottom,
          // Phần dưới tâm nút (168) luôn lớn hơn vùng cử chỉ của máy (≤ 48) và nút phụ (≤ 64).
          child: Column(
            children: [
              primary,
              if (secondary != null) ...[SizedBox(height: gap), secondary!],
            ],
          ),
        ),
      ],
    );
  }
}
