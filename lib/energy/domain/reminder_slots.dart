import 'package:flutter/foundation.dart';

import '../data/energy_models.dart';
import 'energy_day.dart';

/// A planned time of an Energy_Reminder. [morning] marks a slot whose Energy_Day has no Entry with values yet.
@immutable
class ReminderSlot {
  const ReminderSlot(this.at, {required this.morning});

  final DateTime at;
  final bool morning;

  @override
  bool operator ==(Object other) =>
      other is ReminderSlot && other.at == at && other.morning == morning;

  @override
  int get hashCode => Object.hash(at, morning);
}

typedef MeetingSpan = ({DateTime start, DateTime end});

/// How soon after an Entry with values the next reminder may come.
const Duration reminderQuietAfterEntry = Duration(minutes: 15);

/// The Reminder_Slots after [now], earliest first.
///
/// Candidate times lie on the grid `windowStart + k * interval <= windowEnd` of
/// each local date, built with the `DateTime` constructor so a daylight-saving
/// change keeps them on the same wall-clock times.
List<ReminderSlot> computeReminderSlots({
  required EnergySettings settings,
  required DateTime now,
  required DateTime? openSleepStart,
  required DateTime? newestValueEntryAt,
  required Set<DateTime> energyDaysWithValues,
  required List<MeetingSpan> meetings,
  int limit = 13,
  Duration horizon = const Duration(hours: 48),
}) {
  if (!settings.remindersEnabled) return const [];
  final until = now.add(horizon);
  DateTime? silentUntil;
  if (openSleepStart != null) {
    silentUntil = _firstWindowStartAfter(settings, openSleepStart);
  }
  final slots = <ReminderSlot>[];
  var day = DateTime(now.year, now.month, now.day);
  while (!day.isAfter(until)) {
    for (
      var minutes = settings.windowStartMinutes;
      minutes <= settings.windowEndMinutes;
      minutes += settings.intervalMinutes
    ) {
      final at = DateTime(day.year, day.month, day.day, 0, minutes);
      // A wall-clock time skipped by the spring-forward change has no real slot.
      if (at.hour * 60 + at.minute != minutes) continue;
      if (!at.isAfter(now) || at.isAfter(until)) continue;
      if (silentUntil != null && at.isBefore(silentUntil)) continue;
      if (newestValueEntryAt != null &&
          at.isBefore(newestValueEntryAt.add(reminderQuietAfterEntry))) {
        continue;
      }
      if (settings.respectMeetings &&
          meetings.any((m) => !at.isBefore(m.start) && at.isBefore(m.end))) {
        continue;
      }
      slots.add(
        ReminderSlot(at, morning: !energyDaysWithValues.contains(energyDayOf(at))),
      );
    }
    day = DateTime(day.year, day.month, day.day + 1);
  }
  slots.sort((a, b) => a.at.compareTo(b.at));
  return slots.length > limit ? slots.sublist(0, limit) : slots;
}

/// The first start of the Reminder_Window strictly after [moment].
DateTime _firstWindowStartAfter(EnergySettings settings, DateTime moment) {
  var start = DateTime(moment.year, moment.month, moment.day, 0, settings.windowStartMinutes);
  if (!start.isAfter(moment)) {
    start = DateTime(moment.year, moment.month, moment.day + 1, 0, settings.windowStartMinutes);
  }
  return start;
}
