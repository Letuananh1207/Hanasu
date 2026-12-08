import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/message_block.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/sheet_buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../logic/word_queue.dart';
import '../logic/words_notifier.dart';
import 'anki_sheet.dart';
import 'widgets/reading_pick_sheet.dart';
import 'widgets/word_row.dart';

/// Tab cao 36 (thiết kế `Words*` — không có token riêng).
const _tabHeight = 36.0;

/// Khối thông báo khi tab trống: đáy padding 80 (thiết kế `WordsQueueEmpty`).
const _emptyBottom = 80.0;

/// Mở khay **Từ chờ vào app** (thiết kế 2026-12-08.8, `Words*`): khay cao trên Trang chủ, 3 tab.
Future<void> showWordsSheet(BuildContext context) => showAppSheet<void>(
  context,
  height: AppSheetHeight.tall,
  builder: (_) => const WordsSheet(),
);

class WordsSheet extends ConsumerStatefulWidget {
  const WordsSheet({super.key});

  @override
  ConsumerState<WordsSheet> createState() => _WordsSheetState();
}

class _WordsSheetState extends ConsumerState<WordsSheet> {
  WordsTab _tab = WordsTab.queue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(wordsProvider).value;
    if (view != null && !view.connected) {
      return AppSheetFrame(
        title: l10n.wordsTitle,
        closeLabel: l10n.a11yClose,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: MessageBlock(
              icon: AppIcons.cards,
              title: l10n.wordsNotConnectedTitle,
              body: l10n.wordsNotConnectedBody,
            ),
          ),
        ),
        footer: [
          PrimaryButton(
            label: l10n.ankiTitle,
            onPressed: () {
              final navigator = Navigator.of(context);
              final home = navigator.context;
              navigator.pop();
              showAnkiSheet(home);
            },
          ),
        ],
      );
    }
    return AppSheetFrame(
      title: l10n.wordsTitle,
      closeLabel: l10n.a11yClose,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Tabs(
              selected: _tab,
              labels: {
                WordsTab.queue: l10n.wordsTabQueue,
                WordsTab.inApp: l10n.wordsTabInApp,
                WordsTab.missing: l10n.wordsTabMissing,
              },
              onSelect: (t) => setState(() => _tab = t),
            ),
            Expanded(
              // Đổi tab: nội dung mới mờ vào, không trượt ngang (Motion #11).
              child: FadeSwitcher(
                alignment: Alignment.topCenter,
                child: view == null
                    ? const SizedBox.expand(key: ValueKey('loading'))
                    : KeyedSubtree(
                        key: ValueKey(_tab),
                        child: _TabContent(tab: _tab, words: view.of(_tab)),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabContent extends ConsumerWidget {
  const _TabContent({required this.tab, required this.words});

  final WordsTab tab;
  final List<QueueWord> words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (words.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: MessageBlock(
            icon: tab == WordsTab.missing ? AppIcons.check : AppIcons.cards,
            title: switch (tab) {
              WordsTab.queue => l10n.wordsQueueEmptyTitle,
              WordsTab.inApp => l10n.wordsInAppEmptyTitle,
              WordsTab.missing => l10n.wordsMissingEmptyTitle,
            },
            body: tab == WordsTab.queue ? l10n.wordsQueueEmptyBody : null,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s8,
              0,
              AppSpacing.s8,
              _emptyBottom,
            ),
          ),
        ),
      );
    }
    final notifier = ref.read(wordsProvider.notifier);
    final checkable = tab != WordsTab.missing;
    return ListView(
      padding: EdgeInsets.only(
        bottom: AppSpacing.s34 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.s12,
            bottom: AppSpacing.s4,
          ),
          child: Text(switch (tab) {
            WordsTab.queue => l10n.wordsQueueIntro,
            WordsTab.inApp => l10n.wordsInAppIntro,
            WordsTab.missing => l10n.wordsMissingIntro,
          }, style: AppTextStyles.caption.copyWith(height: 1.5)),
        ),
        for (final w in words)
          WordRow(
            key: ValueKey(w.noteId),
            word: w,
            onToggle: checkable ? () => notifier.toggle(w) : null,
            onPickReading: checkable
                ? () async {
                    final r = await showReadingPickSheet(context, w);
                    if (r != null) await notifier.chooseReading(w, r);
                  }
                : null,
          ),
      ],
    );
  }
}

/// Tab trong khay (`components.md` · Tab trong khay): nền `track` bo `pill` padding 4; mỗi tab co theo chữ rồi chia
/// đều phần dư (`flex: 1 1 auto`). Không số đếm trên tab.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.selected,
    required this.labels,
    required this.onSelect,
  });

  final WordsTab selected;
  final Map<WordsTab, String> labels;
  final ValueChanged<WordsTab> onSelect;

  static final _style = AppTextStyles.caption.copyWith(
    fontWeight: FontWeight.w500,
    fontVariations: const [FontVariation('wght', 500)],
  );

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double widthOf(String s) =>
        (TextPainter(
          text: TextSpan(text: s, style: _style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout()).width +
        AppSpacing.s12 * 2;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.track,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final widths = {
              for (final t in WordsTab.values) t: widthOf(labels[t]!),
            };
            final spare =
                (box.maxWidth - widths.values.fold(0.0, (a, b) => a + b)) /
                WordsTab.values.length;
            Widget tab(WordsTab t) => _Tab(
              label: labels[t]!,
              selected: t == selected,
              onTap: () => onSelect(t),
            );
            return Row(
              children: [
                for (final t in WordsTab.values)
                  if (spare > 0)
                    SizedBox(width: widths[t]! + spare, child: tab(t))
                  else
                    // Chữ hệ thống lớn, không đủ chỗ: chia theo độ rộng chữ, chữ thu nhỏ vừa ô — không cắt chữ.
                    Expanded(flex: widths[t]!.round(), child: tab(t)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          height: _tabHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.textPrimary : AppColors.track,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: _Tabs._style.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
