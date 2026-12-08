import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../budget/data/models/budget.dart';
import '../logic/daily_minutes_notifier.dart';

/// Lưới nút phút: 3 cột (thiết kế `SettingsMinutes`).
const _columns = 3;

/// Phút luyện mỗi ngày trong khay Cài đặt (thiết kế 2026-12-08.7): câu hỏi, 6 nút chọn một, dòng ước lượng.
class DailyMinutesSection extends ConsumerWidget {
  const DailyMinutesSection({required this.connected, super.key});

  /// Chưa kết nối Anki → ẩn dòng ước lượng (`SettingsMinutesNoAnki`).
  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dailyMinutesProvider).value;
    final chosen = view?.chosen ?? defaultDailyMinutes;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.dailyMinutesQuestion, style: AppTextStyles.button),
          const SizedBox(height: AppSpacing.s14),
          LayoutBuilder(
            builder: (context, box) {
              final width =
                  (box.maxWidth - AppSpacing.s8 * (_columns - 1)) / _columns;
              return Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final m in dailyMinuteChoices)
                    SizedBox(
                      width: width,
                      child: ChoicePill(
                        label: l10n.dailyMinutesOption(m),
                        selected: m == chosen,
                        onTap: view == null
                            ? null
                            : () => ref
                                  .read(dailyMinutesProvider.notifier)
                                  .choose(m),
                      ),
                    ),
                ],
              );
            },
          ),
          if (connected && view != null) ...[
            const SizedBox(height: AppSpacing.s14),
            Semantics(
              liveRegion: true,
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                child: _Estimate(
                  key: ValueKey((view.estimate, view.fromTomorrow)),
                  view: view,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Estimate extends StatelessWidget {
  const _Estimate({required this.view, super.key});

  final DailyMinutesView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.s6,
      children: [
        Text(
          view.estimate > 0
              ? l10n.dailyMinutesEstimate(view.estimate)
              : l10n.dailyMinutesNoNew,
          style: AppTextStyles.caption,
        ),
        if (view.fromTomorrow) ...[
          ExcludeSemantics(child: Text('·', style: AppTextStyles.caption)),
          Text(
            l10n.dailyMinutesNextDay,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ],
    );
  }
}
