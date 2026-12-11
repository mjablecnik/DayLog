import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';

String _locale(BuildContext context) => AppLocalizations.of(context).localeName;

/// `14:45`.
String timeText(BuildContext context, DateTime time) =>
    DateFormat.Hm(_locale(context)).format(time);

/// `čtvrtek 11. prosince 2026`.
String fullDateText(BuildContext context, DateTime date) =>
    DateFormat.yMMMMEEEEd(_locale(context)).format(date);

/// `čt 11. 12.`.
String shortDateText(BuildContext context, DateTime date) =>
    DateFormat.MEd(_locale(context)).format(date);

/// `Středa`, the weekday with a capital.
String weekdayText(BuildContext context, DateTime date) {
  final name = DateFormat.EEEE(_locale(context)).format(date);
  return name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}

/// `Středa 10. prosince`.
String dayMonthText(BuildContext context, DateTime date) {
  final text = DateFormat.MMMMEEEEd(_locale(context)).format(date);
  return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
}

/// `Prosinec 2026`.
String monthYearParts(BuildContext context, DateTime month) {
  final text = DateFormat.yMMMM(_locale(context)).format(month);
  return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
}

/// `7 h 25 min` or `45 min`.
String durationText(AppLocalizations l, Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 60) return l.energy_durationMinutes(minutes);
  return l.energy_durationHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// `před 25 min`, `právě teď`.
String agoText(AppLocalizations l, Duration since) {
  final minutes = since.inMinutes;
  if (minutes < 1) return l.energy_agoNow;
  if (minutes < 60) return l.energy_agoMinutes(minutes);
  if (minutes < 24 * 60) return l.energy_agoHours(minutes ~/ 60);
  return l.energy_agoDays(minutes ~/ (24 * 60));
}

/// The energy value as `66 %`.
String percentText(AppLocalizations l, int value) => l.energy_percent(value);
