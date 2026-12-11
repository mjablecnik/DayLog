import '../../core/board_day.dart';
import '../data/energy_models.dart';

/// The Energy_Day of [recordedAt]: the Board_Day, which starts at 04:00 local time.
DateTime energyDayOf(DateTime recordedAt) => todayOf(recordedAt);

/// True when the Energy_Day has no Entry with values yet, so the first entry is the morning one.
bool isMorningDue(List<EnergyEntry> entriesOfDay) =>
    !entriesOfDay.any((entry) => entry.hasValues);

/// The values of the newest Entry with values at or before [before], or null.
LastValues? lastValues(List<EnergyEntry> entries, DateTime before) {
  EnergyEntry? newest;
  for (final entry in entries) {
    if (!entry.hasValues || entry.recordedAt.isAfter(before)) continue;
    if (newest == null || !entry.recordedAt.isBefore(newest.recordedAt)) {
      newest = entry;
    }
  }
  if (newest == null) return null;
  return (
    energy: newest.energy!,
    mood: newest.mood!,
    focus: newest.focus,
    at: newest.recordedAt,
  );
}
