import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/snackbar_host.dart';
import '../../../ui_kit/sheet/app_sheet.dart';
import '../../data/energy_models.dart';
import '../../domain/energy_day.dart';
import '../../services/energy_providers.dart';
import 'entry_sheet.dart';
import 'morning_sheet.dart';
import 'note_sheet.dart';
import 'sheet_outcome.dart';

/// Bottom space of the snackbar on the Record page: above the three action buttons, so it never covers them.
const double recordSnackClearance = Metrics.snackClearance + Metrics.buttonHeight * 2 + Space.s24;

/// The time a form on [day] starts with: now for today, 12:00 for a past day.
DateTime formTimeFor(DateTime now, DateTime day) {
  final today = energyDayOf(now);
  final target = DateTime(day.year, day.month, day.day);
  return target == today ? now : DateTime(day.year, day.month, day.day, 12);
}

/// Opens the form for a new daytime entry, or the morning form when the day of
/// [at] has no entry with values yet.
Future<void> openNewEntry(
  BuildContext context,
  WidgetRef ref, {
  DateTime? at,
  bool forceEntry = false,
  double snackClearance = Metrics.snackClearance,
}) async {
  final now = ref.read(clockProvider).now();
  final time = at ?? now;
  final service = ref.read(energyServiceProvider);
  final last = await service.lastValuesAt(now);
  final day = energyDayOf(time);
  final entries = await service.entriesBetween(DateTime(day.year, day.month, day.day, 4), DateTime(day.year, day.month, day.day + 1, 4));
  final morning = !forceEntry && isMorningDue(entries);
  final open = morning ? await service.openSleep() : null;
  if (!context.mounted) return;
  final outcome = await showAppSheet<SheetOutcome>(
    context,
    builder: (_) => morning
        ? MorningSheet(now: time, last: last, openSleepStart: open?.sleepStart)
        : EntrySheet(initialTime: time, last: last),
  );
  if (context.mounted) _report(context, ref, outcome, AppLocalizations.of(context).energy_entrySaved, snackClearance);
}

/// Opens the morning form for the current Energy_Day (also "Vstávám").
Future<void> openMorning(BuildContext context, WidgetRef ref, {double snackClearance = Metrics.snackClearance}) async {
  final now = ref.read(clockProvider).now();
  final service = ref.read(energyServiceProvider);
  final last = await service.lastValuesAt(now);
  final open = await service.openSleep();
  if (!context.mounted) return;
  final outcome = await showAppSheet<SheetOutcome>(
    context,
    builder: (_) => MorningSheet(now: now, last: last, openSleepStart: open?.sleepStart),
  );
  if (context.mounted) _report(context, ref, outcome, AppLocalizations.of(context).energy_entrySaved, snackClearance);
}

Future<void> openNewNote(BuildContext context, WidgetRef ref, {DateTime? at, double snackClearance = Metrics.snackClearance}) async {
  final now = ref.read(clockProvider).now();
  final outcome = await showAppSheet<SheetOutcome>(context, builder: (_) => NoteSheet(initialTime: at ?? now));
  if (context.mounted) _report(context, ref, outcome, AppLocalizations.of(context).energy_noteSaved, snackClearance);
}

/// Opens the edit form that fits the kind of [entry].
Future<void> openEdit(BuildContext context, WidgetRef ref, EnergyEntry entry, {double snackClearance = Metrics.snackClearance}) async {
  final now = ref.read(clockProvider).now();
  Widget builder(BuildContext _) => switch (entry.kind) {
    EntryKind.note => NoteSheet(initialTime: now, edit: entry),
    EntryKind.morning => MorningSheet(now: now, edit: entry),
    EntryKind.check => EntrySheet(initialTime: now, edit: entry),
  };
  final outcome = await showAppSheet<SheetOutcome>(context, builder: builder);
  if (context.mounted) {
    final l = AppLocalizations.of(context);
    _report(context, ref, outcome, entry.kind == EntryKind.note ? l.energy_noteSaved : l.energy_entrySaved, snackClearance);
  }
}

/// Shows the snackbar for a closed form: "saved", or "deleted" with an undo.
void _report(BuildContext context, WidgetRef ref, SheetOutcome? outcome, String savedText, double clearance) {
  final l = AppLocalizations.of(context);
  switch (outcome) {
    case SavedOutcome():
      showAppSnack(context, savedText, bottomClearance: clearance);
    case DeletedOutcome(:final snapshot):
      final service = ref.read(energyServiceProvider);
      showAppSnack(
        context,
        l.energy_entryDeleted,
        actionLabel: l.energy_undo,
        onAction: () => service.restore(snapshot),
        bottomClearance: clearance,
      );
    case null:
      break;
  }
}

/// Deletes [entry] after the caller confirmed, with the undo snackbar.
Future<void> deleteWithUndo(BuildContext context, WidgetRef ref, EnergyEntry entry) async {
  final service = ref.read(energyServiceProvider);
  final snapshot = await service.delete(entry.id);
  if (!context.mounted) return;
  _report(context, ref, SheetOutcome.deleted(snapshot), '', Metrics.snackClearance);
}
