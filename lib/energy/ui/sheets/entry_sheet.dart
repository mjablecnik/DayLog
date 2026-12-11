import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/controls/scale_picker.dart';
import '../../../ui_kit/controls/value_slider.dart';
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

/// The form of a daytime Check_Entry, new or edited. Energy, mood and focus
/// start at the Last_Values, so "Beze změny" is one tap.
class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({super.key, required this.initialTime, this.last, this.edit});

  final DateTime initialTime;
  final LastValues? last;

  /// The Entry being edited, or null for a new one.
  final EnergyEntry? edit;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> {
  late DateTime _time = widget.edit?.recordedAt ?? widget.initialTime;
  late int _energy = widget.edit?.energy ?? widget.last?.energy ?? 50;
  late int _mood = widget.edit?.mood ?? widget.last?.mood ?? 3;
  late int? _focus = widget.edit != null ? widget.edit!.focus : widget.last?.focus;
  late Set<String> _tags = {...?widget.edit?.tagKeys};
  late final TextEditingController _note = TextEditingController(text: widget.edit?.note ?? '');
  String? _error;
  bool _dirty = false;

  bool get _editing => widget.edit != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _error = null;
  });

  EntryDraft _draft({bool unchanged = false}) {
    final last = widget.last;
    return EntryDraft(
      kind: widget.edit?.kind ?? EntryKind.check,
      recordedAt: _time,
      energy: unchanged ? last!.energy : _energy,
      mood: unchanged ? last!.mood : _mood,
      focus: unchanged ? last!.focus : _focus,
      note: _note.text,
      tagKeys: _tags,
    );
  }

  Future<void> _save({bool unchanged = false}) async {
    final service = ref.read(energyServiceProvider);
    try {
      final edit = widget.edit;
      if (edit == null) {
        await service.create(_draft(unchanged: unchanged));
      } else {
        await service.update(edit.id, _draft());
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

  Future<void> _pickTags() async {
    final picked = await showTagPicker(context, _tags);
    if (picked != null) _touch(() => _tags = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final last = widget.last;
    final timeChips = _editing
        ? [DateChip(date: _time, onChanged: (t) => _touch(() => _time = t)), TimeChip(time: _time, onChanged: (t) => _touch(() => _time = t))]
        : [TimeChip(time: _time, withDate: true, onChanged: (t) => _touch(() => _time = t))];
    return AppSheet(
      title: _editing ? l.energy_editTitle : l.energy_entryTitle,
      isDirty: _dirty,
      headerExtra: _editing ? null : timeChips.first,
      footer: SheetActions(
        flex: const [2, 3],
        children: _editing
            ? [
                AppButton.tonal(label: l.energy_delete, icon: IconAsset.trash, onPressed: _delete),
                AppButton.primary(label: l.energy_save, icon: IconAsset.check, onPressed: _save),
              ]
            : [
                AppButton.tonal(
                  label: l.energy_unchanged,
                  onPressed: last == null ? null : () => _save(unchanged: true),
                ),
                AppButton.primary(label: l.energy_save, icon: IconAsset.check, onPressed: _save),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_editing) Row(children: [...timeChips.expand((chip) => [chip, const SizedBox(width: Space.s8)])]),
          ValueSlider(
            value: _energy,
            ghost: _editing ? null : last?.energy,
            hint: _editing || last == null ? null : l.energy_lastTick(last.energy),
            onChanged: (v) => _touch(() => _energy = v!),
            label: l.energy_energy,
            minLabel: l.energy_energyMin,
            maxLabel: l.energy_energyMax,
          ),
          const SizedBox(height: Space.s8),
          ScaleHeader(label: l.energy_mood, value: _mood),
          ScalePicker(
            value: _mood,
            tone: ScaleTone.mood,
            onChanged: (v) => _touch(() => _mood = v),
            minLabel: l.energy_moodMin,
            maxLabel: l.energy_moodMax,
          ),
          const SizedBox(height: Space.s8),
          ValueSlider(
            value: _focus,
            optional: true,
            optionalText: l.energy_optional,
            unsetText: l.energy_unset,
            onChanged: (v) => _touch(() => _focus = v),
            label: l.energy_focus,
            minLabel: l.energy_focusMin,
            maxLabel: l.energy_focusMax,
          ),
          const SizedBox(height: Space.s16),
          TagRow(selected: _tags, onTap: _pickTags),
          const SizedBox(height: Space.s12),
          NoteField(controller: _note, hint: l.energy_entryNoteHint, onChanged: (_) => _touch(() {})),
          if (_error != null) FormError(_error!),
        ],
      ),
    );
  }
}
