import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/select_row.dart';
import '../../../../core/widgets/sheet_buttons.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../data/models/anki_catalog.dart';
import '../../logic/mapping_draft.dart';

/// Dòng trường trong khay chọn trường cao tối thiểu 56 (design `AnkiFieldPicker`).
const _fieldRowHeight = 56.0;

/// Khay con chọn trường (design `AnkiFieldPicker`), phủ trên bước ghép. [multiple]: chọn nhiều + nút "Xong";
/// chọn một: bấm là chọn và đóng, bấm lại trường đang chọn là bỏ chọn.
Future<void> showFieldPicker(
  BuildContext context, {
  required String title,
  required String noteTypeName,
  required AnkiNoteType type,
  required RawAnkiNote? sample,
  required List<String> selected,
  required bool multiple,
  required ValueChanged<List<String>> onDone,
  String? hint,
}) => showAppSheet<void>(
  context,
  height: AppSheetHeight.child,
  builder: (_) => FieldPickerSheet(
    title: title,
    noteTypeName: noteTypeName,
    type: type,
    sample: sample,
    selected: selected,
    multiple: multiple,
    hint: hint,
    onDone: onDone,
  ),
);

class FieldPickerSheet extends StatefulWidget {
  const FieldPickerSheet({
    super.key,
    required this.title,
    required this.noteTypeName,
    required this.type,
    required this.sample,
    required this.selected,
    required this.multiple,
    required this.onDone,
    this.hint,
  });

  final String title;
  final String noteTypeName;
  final AnkiNoteType type;
  final RawAnkiNote? sample;
  final List<String> selected;
  final bool multiple;
  final String? hint;
  final ValueChanged<List<String>> onDone;

  @override
  State<FieldPickerSheet> createState() => _FieldPickerSheetState();
}

class _FieldPickerSheetState extends State<FieldPickerSheet> {
  late final List<String> _picked = [...widget.selected];

  void _tap(String field) {
    if (widget.multiple) {
      setState(
        () => _picked.contains(field)
            ? _picked.remove(field)
            : _picked.add(field),
      );
      return;
    }
    widget.onDone(_picked.contains(field) ? const [] : [field]);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sample = widget.sample;
    // Giữ thứ tự trường như note type khi chọn nhiều.
    List<String> ordered() => [
      for (final f in widget.type.fieldNames)
        if (_picked.contains(f)) f,
    ];
    return AppSheetFrame(
      title: widget.title,
      subtitle: l10n.ankiNoteType(widget.noteTypeName),
      closeLabel: l10n.a11yClose,
      body: AppSheetBody(
        children: [
          if (widget.hint != null)
            Text(widget.hint!, style: AppTextStyles.body.copyWith(height: 1.5)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final f in widget.type.fieldNames)
                SelectRow(
                  title: f,
                  minHeight: _fieldRowHeight,
                  subtitleEllipsis: true,
                  subtitle: switch (sample == null
                      ? ''
                      : sampleValue(sample, widget.type, f)) {
                    '' => l10n.ankiFieldEmptySample,
                    final v => v,
                  },
                  state: _picked.contains(f) ? CheckState.on : CheckState.off,
                  onTap: () => _tap(f),
                ),
            ],
          ),
        ],
      ),
      footer: widget.multiple
          ? [
              PrimaryButton(
                label: l10n.ankiDone,
                onPressed: () {
                  widget.onDone(ordered());
                  Navigator.of(context).pop();
                },
              ),
            ]
          : null,
    );
  }
}
