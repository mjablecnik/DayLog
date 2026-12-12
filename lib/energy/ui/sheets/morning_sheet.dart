import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/controls/scale_picker.dart';
import '../../../ui_kit/controls/value_slider.dart';
import '../../../ui_kit/forms/error_text.dart';
import '../../../ui_kit/sheet/app_sheet.dart';
import '../../../ui_kit/sheet/confirm_destructive.dart';
import '../../data/energy_models.dart';
import '../../domain/sleep_math.dart';
import '../../services/energy_providers.dart';
import '../widgets/energy_format.dart';
import '../widgets/form_parts.dart';
import '../widgets/time_chip.dart';
import 'sheet_outcome.dart';

/// The Morning_Sheet: how the night went and how the day starts, on one screen.
class MorningSheet extends ConsumerStatefulWidget {
  const MorningSheet({super.key, required this.now, this.last, this.openSleepStart, this.edit});

  final DateTime now;
  final LastValues? last;

  /// The start of the Open_Sleep, prefilled as the Sleep_Start.
  final DateTime? openSleepStart;

  /// The morning entry being edited, or null for a new one.
  final EnergyEntry? edit;

  @override
  ConsumerState<MorningSheet> createState() => _MorningSheetState();
}

class _MorningSheetState extends ConsumerState<MorningSheet> {
  late DateTime _wake = widget.edit?.sleep?.wakeTime ?? widget.edit?.recordedAt ?? widget.now;
  late DateTime? _start = widget.edit != null ? widget.edit!.sleep?.sleepStart : widget.openSleepStart;
  late int _quality = widget.edit?.sleep?.quality ?? 3;
  late int _wakeups = widget.edit?.sleep?.nightWakeups ?? 0;
  late int _energy = widget.edit?.energy ?? widget.last?.energy ?? 50;
  late int _mood = widget.edit?.mood ?? widget.last?.mood ?? 3;
  late int? _focus = widget.edit != null ? widget.edit!.focus : widget.last?.focus;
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

  DateTime _startFor(TimeOfDay picked) {
    final candidate = DateTime(_wake.year, _wake.month, _wake.day, picked.hour, picked.minute);
    return candidate.isBefore(_wake) ? candidate : DateTime(_wake.year, _wake.month, _wake.day - 1, picked.hour, picked.minute);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (validateSleep(_start, _wake) != null) {
      setState(() => _error = l.energy_errorSleepOrder);
      return;
    }
    final draft = EntryDraft(
      kind: EntryKind.morning,
      recordedAt: _wake,
      energy: _energy,
      mood: _mood,
      focus: _focus,
      note: _note.text,
      sleep: SleepDraft(sleepStart: _start, wakeTime: _wake, quality: _quality, nightWakeups: _wakeups),
    );
    final service = ref.read(energyServiceProvider);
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
      body: l.energy_deleteMorningBody,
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
    final p = context.palette;
    final length = sleepLength(_start, _wake);
    final validLength = length != null && !length.isNegative && length > Duration.zero;
    return AppSheet(
      title: _editing ? l.energy_editTitle : l.energy_morningTitle,
      subtitle: _editing ? null : fullDateText(context, _wake),
      isDirty: _dirty,
      footer: SheetActions(
        flex: _editing ? const [2, 3] : const [1],
        children: _editing
            ? [
                AppButton.tonal(label: l.energy_delete, icon: IconAsset.trash, onPressed: _delete),
                AppButton.primary(label: l.energy_save, icon: IconAsset.check, onPressed: _save),
              ]
            : [AppButton.primary(label: l.energy_saveMorning, icon: IconAsset.check, onPressed: _save)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const ValueKey<String>('sleep-card'),
            padding: const EdgeInsets.symmetric(horizontal: Space.s16, vertical: Space.s4),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(Radii.group),
              border: Border.all(color: p.boardLine, width: Metrics.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      // The two chips keep their natural width and shrink only when a date makes them too wide.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TimeChip(
                              key: const ValueKey<String>('sleep-start-chip'),
                              time: _start,
                              icon: IconAsset.moon,
                              placeholder: l.energy_sleepAdd,
                              semanticLabel: l.energy_sleepStartChip,
                              withDate: _editing,
                              alwaysShowDate: _editing,
                              hideDaysBefore: 1,
                              resolve: _startFor,
                              onChanged: (t) => _touch(() => _start = t),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Space.s8),
                              child: AppIcon(IconAsset.arrowRight, color: p.textFaint, size: Metrics.iconSmall),
                            ),
                            TimeChip(
                              key: const ValueKey<String>('wake-chip'),
                              time: _wake,
                              icon: IconAsset.sun,
                              semanticLabel: l.energy_wakeChip,
                              withDate: _editing,
                              alwaysShowDate: _editing,
                              onChanged: (t) => _touch(() => _wake = t),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.s8),
                    if (validLength)
                      Text(
                        durationText(l, length),
                        key: const ValueKey<String>('sleep-length'),
                        style: context.displayText.titleMedium?.copyWith(color: p.brassText),
                      ),
                  ],
                ),
                Row(
                  children: [
                    Text(l.energy_sleepQuality, style: context.bodyText.titleLarge),
                    const Spacer(),
                    Text(l.energy_sleepQualityHint, style: context.bodyText.bodySmall?.copyWith(color: p.textDim)),
                  ],
                ),
                const SizedBox(height: Space.s6),
                ScalePicker(
                  value: _quality,
                  onChanged: (v) => _touch(() => _quality = v),
                  minLabel: l.energy_sleepQualityMin,
                  maxLabel: l.energy_sleepQualityMax,
                  showLabels: false,
                ),
                const SizedBox(height: Space.s12),
                Row(
                  children: [
                    Expanded(child: Text(l.energy_nightWakeups, style: context.bodyText.titleLarge)),
                    _Stepper(value: _wakeups, onChanged: (v) => _touch(() => _wakeups = v)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s12),
          ValueSlider(
            value: _energy,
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
          const SizedBox(height: Space.s12),
          NoteField(controller: _note, hint: l.energy_morningNoteHint, onChanged: (_) => _touch(() {})),
          if (_error != null) FormError(_error!),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    Widget button(String icon, String label, VoidCallback? onTap) => Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: Metrics.touchTarget,
          child: Center(
            child: Container(
              width: Metrics.iconButton + Space.s6,
              height: Metrics.iconButton + Space.s6,
              decoration: BoxDecoration(color: p.tone, shape: BoxShape.circle),
              child: Center(
                child: AppIcon(icon, size: Metrics.iconSmall, color: onTap == null ? p.textFaint : p.text),
              ),
            ),
          ),
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: p.field,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: p.boardLine, width: Metrics.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(IconAsset.minus, l.energy_nightWakeups, value > 0 ? () => onChanged(value - 1) : null),
          SizedBox(
            width: Metrics.touchTarget,
            child: Text(
              l.energy_wakeupsValue(value),
              textAlign: TextAlign.center,
              style: context.bodyText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          button(IconAsset.plus, l.energy_nightWakeups, () => onChanged(value + 1)),
        ],
      ),
    );
  }
}
