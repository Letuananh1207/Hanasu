import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/hints.dart';

/// Thẻ gợi ý (design `HintOne`, `HintTwo`, `HintAll`, `HintTimed`; R-CHAM-6): luôn đủ 3 hàng âm đầu · bộ kanji ·
/// số mora; mức chưa mở có nhãn mờ 60% và vạch xám thay giá trị.
class HintCard extends StatelessWidget {
  const HintCard({super.key, required this.hints, required this.opened});

  final HintContent hints;

  /// Số mức đã mở, 1–3.
  final int opened;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.practiceHint,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s18,
          vertical: AppSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          children: [
            _HintRow(
              label: l10n.hintFirstSound,
              open: opened >= 1,
              child: Text(hints.firstSound, style: AppTextStyles.hintJa),
            ),
            _HintRow(
              label: l10n.hintRadical,
              open: opened >= 2,
              child: Text(hints.radical, style: AppTextStyles.hintJa),
            ),
            _HintRow(
              label: l10n.hintMora,
              open: opened >= 3,
              last: true,
              child: Text(
                l10n.hintMoraCount(hints.moraCount),
                style: AppTextStyles.bodyStrong,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({
    required this.label,
    required this.open,
    required this.child,
    this.last = false,
  });

  final String label;
  final bool open;
  final Widget child;
  final bool last;

  /// Mở một mức gợi ý: mờ chéo (design Motion #7).
  static const _fade = Duration(milliseconds: 200);

  /// Độ mờ nhãn của mức chưa mở.
  static const _lockedOpacity = 0.6;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.s48),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedOpacity(
            opacity: open ? 1 : _lockedOpacity,
            duration: _fade,
            child: Text(label, style: AppTextStyles.caption),
          ),
          const SizedBox(width: AppSpacing.s12),
          // Mở: vạch xám mờ đi, chữ mờ vào tại chỗ 200 ms (design Motion #7).
          Flexible(
            child: FadeSwitcher(
              duration: _fade,
              alignment: Alignment.centerRight,
              child: open
                  ? KeyedSubtree(key: const ValueKey(true), child: child)
                  : Semantics(
                      key: const ValueKey(false),
                      container: true,
                      label: AppLocalizations.of(context).hintLocked,
                      child: Container(
                        width: AppSpacing.s32,
                        height: AppSpacing.s8,
                        decoration: BoxDecoration(
                          color: AppColors.track,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
