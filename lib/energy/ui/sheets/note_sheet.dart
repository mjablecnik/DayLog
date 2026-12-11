import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/forms/error_text.dart';
import '../../../ui_kit/sheet/app_sheet.dart';
import '../../../ui_kit/sheet/confirm_destructive.dart';
import '../../data/energy_models.dart';
import '../../services/energy_providers.dart';
import '../widgets/form_parts.dart';
import '../widgets/tag_row.dart';
import '../widgets/time_chip.dart';
import 'sheet_outcome.dart';
import 'tag_picker_sheet.dart';

/// The Note_Sheet: a thought with an optional Tag set and no ratings.
class NoteSheet extends ConsumerStatefulWidget {
  const NoteSheet({super.key, required this.initialTime, this.edit});

  final DateTime initialTime;
  final EnergyEntry? edit;

  @override
  ConsumerState<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<NoteSheet> {
  late DateTime _time = widget.edit?.recordedAt ?? widget.initialTime;
  late Set<String> _tags = {...?widget.edit?.tagKeys};
  late final TextEditingController _text = TextEditingController(text: widget.edit?.note ?? '');
  String? _error;
  bool _dirty = false;

  bool get _editing => widget.edit != null;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _error = null;
  });

  Future<void> _save() async {
    final service = ref.read(energyServiceProvider);
    final draft = EntryDraft(kind: EntryKind.note, recordedAt: _time, note: _text.text, tagKeys: _tags);
    try {
      final edit = widget.edit;
      if (edit == null) {
        await service.create(draft);
      } else {
        await service.update(edit.id, draft);
      }
      if (mounted) AppSheet.close(context, const SheetOutcome.saved());
    } on DomainError catch (error) {
      if (mounted) setState(() => _error = domainErrorText(AppLocalizations.of(context), error));
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmDestructive(
      context,
      title: l.energy_deleteTitle,
      body: l.energy_deleteBody,
      confirmLabel: l.energy_delete,
      cancelLabel: l.common_cancel,
    );
    if (!confirmed || !mounted) return;
    final snapshot = await ref.read(energyServiceProvider).delete(widget.edit!.id);
    if (mounted) AppSheet.close(context, SheetOutcome.deleted(snapshot));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final blank = _text.text.trim().isEmpty;
    return AppSheet(
      title: _editing ? l.energy_editTitle : l.energy_noteTitle,
      isDirty: _dirty,
      headerExtra: _editing ? null : TimeChip(time: _time, withDate: true, onChanged: (t) => _touch(() => _time = t)),
      footer: SheetActions(
        flex: _editing ? const [2, 3] : const [1],
        children: _editing
            ? [
                AppButton.tonal(label: l.energy_delete, icon: IconAsset.trash, onPressed: _delete),
                AppButton.primary(label: l.energy_save, icon: IconAsset.check, onPressed: blank ? null : _save),
              ]
            : [AppButton.primary(label: l.energy_saveNote, icon: IconAsset.check, onPressed: blank ? null : _save)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_editing)
            Row(
              children: [
                DateChip(date: _time, onChanged: (t) => _touch(() => _time = t)),
                const SizedBox(width: Space.s8),
                TimeChip(time: _time, onChanged: (t) => _touch(() => _time = t)),
              ],
            ),
          NoteField(
            controller: _text,
            hint: l.energy_noteHint,
            autofocus: !_editing,
            onChanged: (_) => _touch(() {}),
          ),
          const SizedBox(height: Space.s12),
          TagRow(
            selected: _tags,
            onTap: () async {
              final picked = await showTagPicker(context, _tags);
              if (picked != null) _touch(() => _tags = picked);
            },
          ),
          if (_error != null) FormError(_error!),
        ],
      ),
    );
  }
}
