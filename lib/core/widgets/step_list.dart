import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Danh sách bước đánh số (design `components.md` · Danh sách bước): chữ 15 lh 1.5 `textPrimary`, căn trái, gap 6.
class StepList extends StatelessWidget {
  const StepList({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodyStrong.copyWith(
      fontWeight: AppTextStyles.body.fontWeight,
      fontVariations: AppTextStyles.body.fontVariations,
      height: 1.5,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSpacing.s24,
                child: Text('${i + 1}.', style: style),
              ),
              Expanded(child: Text(step, style: style)),
            ],
          ),
        ],
      ],
    );
  }
}
