import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Thanh tiến độ phiên (design: header Luyện): cao 4, bo tròn, nền `track`, phần đã làm `textPrimary`.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value});

  /// 0–1.
  final double value;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.pill);
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: AppSizes.progressHeight,
        color: AppColors.track,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: radius,
            ),
            child: const SizedBox(height: AppSizes.progressHeight),
          ),
        ),
      ),
    );
  }
}
