import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

/// Icon sóng của báo nhẹ (design: 16 — không có token riêng).
const _icon = 16.0;

/// Báo nhẹ thay dòng trên mic (PracticeNotHeard / TimedNotHeard): icon sóng 16 + chữ 14/500 `textPrimary`, gap 6,
/// đọc ngay cho trình đọc màn hình (`role="status"`).
class NotHeardStatus extends StatelessWidget {
  const NotHeardStatus({super.key, required this.text, this.icon = true});

  final String text;

  /// Báo "Nói thành câu" (TimedNoSituationShort) chỉ có chữ.
  final bool icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon) ...[
            const AppIcon(
              AppIcons.audioLines,
              size: _icon,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: AppSpacing.s6),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
