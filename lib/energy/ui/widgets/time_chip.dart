import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import 'energy_format.dart';

/// A tappable chip with a time. A tap opens the time picker, or the date and
/// then the time picker with [withDate]. [time] may be null (an unknown sleep
/// start), then [placeholder] is shown.
class TimeChip extends ConsumerWidget {
  const TimeChip({
    super.key,
    required this.time,
    required this.onChanged,
    this.withDate = false,
    this.icon = IconAsset.clock,
    this.placeholder,
    this.label,
    this.semanticLabel,
    this.resolve,
    this.alwaysShowDate = false,
    this.hideDaysBefore = 0,
  });

  final DateTime? time;
  final ValueChanged<DateTime> onChanged;

  /// Ask for the date too.
  final bool withDate;

  final String icon;
  final String? placeholder;

  /// Replaces the shown time text, for example "23:40 · změnit".
  final String? label;
  final String? semanticLabel;

  /// Show the date even when it is today, for the edit forms.
  final bool alwaysShowDate;

  /// The date stays hidden for a time up to this many days before today: 1 for a sleep start.
  final int hideDaysBefore;

  /// Turns the picked time of day into a date and time; by default it keeps the date of [time].
  final DateTime Function(TimeOfDay picked)? resolve;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final now = ref.read(clockProvider).now();
    final current = time ?? now;
    var date = DateTime(current.year, current.month, current.day);
    if (withDate) {
      final today = DateTime(now.year, now.month, now.day);
      final picked = await showDatePicker(
        context: context,
        initialDate: date.isAfter(today) ? today : date,
        firstDate: DateTime(2020),
        lastDate: today,
      );
      if (picked == null || !context.mounted) return;
      date = picked;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
      helpText: l.energy_timePickerHelp,
    );
    if (pickedTime == null) return;
    onChanged(
      resolve != null && !withDate
          ? resolve!(pickedTime)
          : DateTime(date.year, date.month, date.day, pickedTime.hour, pickedTime.minute),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider).now();
    final value = time;
    final String text;
    if (label != null) {
      text = label!;
    } else if (value == null) {
      text = placeholder ?? l.energy_sleepAdd;
    } else {
      final daysAgo = DateTime(now.year, now.month, now.day).difference(DateTime(value.year, value.month, value.day)).inDays;
      final hideDate = !alwaysShowDate && daysAgo >= 0 && daysAgo <= hideDaysBefore;
      text = !hideDate
          ? '${shortDateText(context, value)} ${timeText(context, value)}'
          : timeText(context, value);
    }
    return Semantics(
      button: true,
      label: semanticLabel ?? (value == null ? null : l.energy_timeChip(timeText(context, value))),
      value: semanticLabel == null ? null : text,
      excludeSemantics: true,
      onTap: () => _pick(context, ref),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(context, ref),
        child: SizedBox(
          height: Metrics.touchTarget,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: Metrics.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: Space.s12),
              decoration: BoxDecoration(
                color: p.tone,
                borderRadius: BorderRadius.circular(Radii.control),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(icon, size: Metrics.iconSmall, color: p.textDim),
                  const SizedBox(width: Space.s6),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.bodyText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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

/// A chip with a date; a tap opens the date picker and keeps the time of day.
class DateChip extends ConsumerWidget {
  const DateChip({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final now = ref.watch(clockProvider).now();
    Future<void> pick() async {
      final today = DateTime(now.year, now.month, now.day);
      final initial = DateTime(date.year, date.month, date.day);
      final picked = await showDatePicker(
        context: context,
        initialDate: initial.isAfter(today) ? today : initial,
        firstDate: DateTime(2020),
        lastDate: today,
      );
      if (picked == null) return;
      onChanged(DateTime(picked.year, picked.month, picked.day, date.hour, date.minute));
    }

    return Semantics(
      button: true,
      label: shortDateText(context, date),
      excludeSemantics: true,
      onTap: pick,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: pick,
        child: SizedBox(
          height: Metrics.touchTarget,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: Metrics.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: Space.s12),
              decoration: BoxDecoration(color: p.tone, borderRadius: BorderRadius.circular(Radii.control)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(IconAsset.calendar, size: Metrics.iconSmall, color: p.textDim),
                  const SizedBox(width: Space.s6),
                  Text(
                    shortDateText(context, date),
                    style: context.bodyText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
