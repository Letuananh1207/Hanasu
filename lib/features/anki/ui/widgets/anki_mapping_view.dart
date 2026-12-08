import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../logic/anki_setup_notifier.dart';
import '../../logic/anki_setup_state.dart';
import '../../logic/mapping_draft.dart';
import 'field_box.dart';
import 'field_picker_sheet.dart';
import 'preview_card.dart';

/// Bước 2 · Ghép trường (design `AnkiMapping`, `AnkiMappingMulti`, `AnkiMappingMissing`).
class AnkiMappingView extends StatelessWidget {
  const AnkiMappingView({
    super.key,
    required this.state,
    required this.notifier,
  });

  final SetupMapping state;
  final AnkiSetupNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = state.current;
    final draft = state.currentDraft;
    if (type == null || draft == null) {
      return AppSheetBody(
        children: [Text(l10n.ankiGuessed, style: AppTextStyles.body)],
      );
    }
    final sample = state.currentSample;

    Future<void> pickOne(
      String label,
      String? current,
      ValueChanged<String?> set,
    ) => showFieldPicker(
      context,
      title: l10n.ankiPickerTitle(label),
      noteTypeName: type.name,
      type: type,
      sample: sample,
      selected: [?current],
      multiple: false,
      onDone: (v) => set(v.firstOrNull),
    );

    return AppSheetBody(
      children: [
        if (state.noteTypes.length >= 2)
          _NoteTypeTabs(state: state, onSelect: notifier.selectNoteType),
        if (!draft.isComplete)
          _WarningNote(text: l10n.ankiUnmappedWarning)
        else ...[
          Text(
            l10n.ankiGuessed,
            style: AppTextStyles.body.copyWith(height: 1.5),
          ),
          if (state.noteTypes.length < 2)
            boldPart(
              l10n.ankiNoteType(type.name),
              type.name,
              AppTextStyles.caption,
              AppTextStyles.label,
            ),
        ],
        FieldBox(
          label: l10n.ankiFieldTarget,
          values: [?draft.target],
          error: draft.target == null,
          onTap: () =>
              pickOne(l10n.ankiFieldTarget, draft.target, notifier.setTarget),
        ),
        FieldBox(
          label: l10n.ankiFieldMeaning,
          values: [?draft.meaningVi],
          error: draft.meaningVi == null,
          onTap: () => pickOne(
            l10n.ankiFieldMeaning,
            draft.meaningVi,
            notifier.setMeaning,
          ),
        ),
        FieldBox(
          label: l10n.ankiFieldReading,
          optional: true,
          values: [?draft.reading],
          onTap: () => pickOne(
            l10n.ankiFieldReading,
            draft.reading,
            notifier.setReading,
          ),
        ),
        FieldBox(
          label: l10n.ankiFieldSituations,
          values: draft.situations,
          chips: true,
          onTap: () => showFieldPicker(
            context,
            title: l10n.ankiPickerTitle(l10n.ankiFieldSituations),
            noteTypeName: type.name,
            type: type,
            sample: sample,
            selected: draft.situations,
            multiple: true,
            hint: l10n.ankiPickerSituationsHint,
            onDone: notifier.setSituations,
          ),
        ),
        boldPart(
          l10n.ankiSituationsNote,
          l10n.devAnkiSituationsBold,
          AppTextStyles.caption.copyWith(height: 1.5),
          AppTextStyles.label.copyWith(height: 1.5),
        ),
        if (draft.isComplete && sample != null)
          PreviewCard(note: previewNote(sample, type, draft)),
      ],
    );
  }
}

/// [full] với đoạn [bold] in đậm (lần xuất hiện đầu tiên).
Widget boldPart(
  String full,
  String bold,
  TextStyle style,
  TextStyle boldStyle,
) {
  final i = full.indexOf(bold);
  if (bold.isEmpty || i < 0) return Text(full, style: style);
  return Text.rich(
    TextSpan(
      style: style,
      children: [
        TextSpan(text: full.substring(0, i)),
        TextSpan(text: bold, style: boldStyle),
        TextSpan(text: full.substring(i + bold.length)),
      ],
    ),
  );
}

class _NoteTypeTabs extends StatelessWidget {
  const _NoteTypeTabs({required this.state, required this.onSelect});

  final SetupMapping state;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, t) in state.noteTypes.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s8),
            _Tab(
              label: t.name,
              suffix: state.isComplete(t.id)
                  ? null
                  : ' · ${l10n.ankiNoteTypeUnmapped}',
              selected: t.id == state.currentTypeId,
              onTap: () => onSelect(t.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.suffix,
  });

  final String label;
  final String? suffix;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.onPrimary : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.textPrimary : AppColors.background,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.textPrimary : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            height: AppSizes.touchMin,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            alignment: Alignment.center,
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.bodyStrong.copyWith(color: color),
                children: [
                  TextSpan(text: label),
                  if (suffix != null)
                    TextSpan(
                      text: suffix,
                      style: AppTextStyles.body.copyWith(
                        color: color.withValues(alpha: 0.75),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối cảnh báo (design `AnkiMappingMissing`): nền `surface`, bo 12, icon cảnh báo 18 + chữ 14.
class _WarningNote extends StatelessWidget {
  const _WarningNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: AppIcon(
              AppIcons.alert,
              size: AppSizes.iconHint,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
