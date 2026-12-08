import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';
import 'choice_pill.dart';
import 'motion.dart';

/// Thẻ kết quả (design: Sentence): nền `surface`, bo 20, padding 18; câu tiếng Nhật đã nói với từ đích tô sáng,
/// rồi dấu "Đạt". Thẻ trượt: `FailResultCard` (fail_result_card.dart).
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.sentence,
    required this.highlightStart,
    required this.highlightEnd,
    this.target = '',
    this.readingChoices = const [],
    this.readingChosen,
    this.onChooseReading,
  });

  /// Câu speech-to-text nghe được.
  final String sentence;

  /// Vị trí từ đích trong [sentence] (chỉ số ký tự, [highlightEnd] không tính). Bằng nhau = không tô.
  final int highlightStart;
  final int highlightEnd;

  /// Hỏi cách đọc lần đầu (PracticeReading*, R-VAO-7): có [readingChoices] → thẻ hiện từ đích [target] và hàng nút
  /// chọn một thay cho câu đã nói; [readingChosen] = cách vừa chọn (hiện "Đã lưu…").
  final String target;
  final List<String> readingChoices;
  final String? readingChosen;
  final ValueChanged<String>? onChooseReading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.a11yResult,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (readingChoices.isEmpty)
              _Sentence(sentence, highlightStart, highlightEnd)
            else ...[
              Text(
                target,
                locale: const Locale('ja'),
                style: AppTextStyles.targetJa,
              ),
              const SizedBox(height: AppSpacing.s12),
              ReadingAsk(
                choices: readingChoices,
                chosen: readingChosen,
                onChoose: onChooseReading,
              ),
            ],
            const SizedBox(height: AppSpacing.s12),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: readingChoices.isEmpty ? 0 : AppSizes.touchMin,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: PassedBadge(label: l10n.practicePassed),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Khối "Từ này đọc là" + hàng nút chọn một (gap 8, wrap) + "Đã lưu, lần sau không hỏi nữa" khi đã chọn.
class ReadingAsk extends StatelessWidget {
  const ReadingAsk({
    super.key,
    required this.choices,
    required this.chosen,
    required this.onChoose,
  });

  final List<String> choices;
  final String? chosen;
  final ValueChanged<String>? onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = this.chosen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.practiceReadingAsk, style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final r in choices)
              ChoicePill(
                label: r,
                selected: r == chosen,
                fitContent: true,
                style: AppTextStyles.wordJa,
                locale: const Locale('ja'),
                // Chọn rồi thì thôi, thẻ đang chuyển.
                onTap: chosen == null && onChoose != null
                    ? () => onChoose!(r)
                    : null,
              ),
          ],
        ),
        if (chosen != null) ...[
          const SizedBox(height: AppSpacing.s8),
          FadeSwitcher(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.practiceReadingSaved,
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ],
    );
  }
}

class _Sentence extends StatelessWidget {
  const _Sentence(this.text, this.start, this.end);

  final String text;
  final int start;
  final int end;

  @override
  Widget build(BuildContext context) {
    final s = start.clamp(0, text.length);
    final e = end.clamp(s, text.length);
    return Text.rich(
      TextSpan(
        style: AppTextStyles.sentenceJa,
        children: [
          TextSpan(text: text.substring(0, s)),
          if (e > s)
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: AppColors.successTint,
                  borderRadius: BorderRadius.circular(AppRadius.mark),
                ),
                child: Text(
                  text.substring(s, e),
                  style: AppTextStyles.sentenceJa.copyWith(
                    color: AppColors.successText,
                  ),
                ),
              ),
            ),
          TextSpan(text: text.substring(e)),
        ],
      ),
      locale: const Locale('ja'),
    );
  }
}

/// Dấu tích trong vòng 22 (design: 14).
const _checkSize = 14.0;

/// Dấu "Đạt": vòng 22 màu `success`, dấu tích trắng 14, chữ `bodyStrong`. Hiện: vòng phóng 0.6 → 1 rồi vẽ dấu tích
/// (design Motion #6).
class PassedBadge extends StatefulWidget {
  const PassedBadge({super.key, required this.label});

  final String label;

  /// Vòng `success` phóng 0.6 → 1 trong ngần này, rồi vẽ dấu tích [AppMotion.fast] (design Motion #6).
  static const popDuration = Duration(milliseconds: 200);
  static const popFrom = 0.6;

  @override
  State<PassedBadge> createState() => _PassedBadgeState();
}

class _PassedBadgeState extends State<PassedBadge>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: PassedBadge.popDuration + AppMotion.fast,
  );
  bool _started = false;
  bool _reduced = false;

  /// Phần thời gian của bước phóng vòng trong cả chuyển động.
  static final _popEnd =
      PassedBadge.popDuration.inMilliseconds /
      (PassedBadge.popDuration + AppMotion.fast).inMilliseconds;

  late final _pop = CurvedAnimation(
    parent: _c,
    curve: Interval(0, _popEnd, curve: AppMotion.easeOut),
  );
  late final _draw = CurvedAnimation(
    parent: _c,
    curve: Interval(_popEnd, 1, curve: AppMotion.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Giảm chuyển động: không phóng, không vẽ dấu tích — huy hiệu hiện sẵn (thẻ kết quả vẫn mờ vào).
    _reduced = AppMotion.reduced(context);
    if (_reduced) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _draw.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Opacity(
            opacity: _pop.value,
            child: Transform.scale(
              scale:
                  PassedBadge.popFrom + (1 - PassedBadge.popFrom) * _pop.value,
              child: Container(
                width: AppSizes.badge,
                height: AppSizes.badge,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                // Vẽ dấu tích: hé dần từ trái sang phải (nét đi từ trái sang phải).
                child: SizedBox.square(
                  dimension: _checkSize,
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _draw.value,
                      child: const AppIcon(
                        AppIcons.check,
                        size: _checkSize,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(widget.label, style: AppTextStyles.bodyStrong),
      ],
    );
  }
}
