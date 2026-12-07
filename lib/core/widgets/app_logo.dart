import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Logo 32 × 32 bo 9, nền đen, chữ 話 (design: Main → header).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.logo,
        height: AppSizes.logo,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(AppRadius.logo),
        ),
        child: const Text('話', style: AppTextStyles.logo),
      ),
    );
  }
}
