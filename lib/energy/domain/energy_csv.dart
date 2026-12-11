import '../data/energy_models.dart';
import 'energy_day.dart';
import 'sleep_math.dart';

const List<String> energyCsvColumns = [
  'recorded_at',
  'energy_day',
  'kind',
  'energy',
  'mood',
  'focus',
  'note',
  'tags',
  'sleep_start',
  'wake_time',
  'sleep_minutes',
  'sleep_quality',
  'night_wakeups',
  'created_at',
  'updated_at',
];

/// ISO 8601 local time with its UTC offset, for example `2026-12-11T14:45:00+01:00`.
String isoWithOffset(DateTime time, [int? offsetMinutes]) {
  final offset = Duration(minutes: offsetMinutes ?? time.timeZoneOffset.inMinutes);
  String two(int value) => value.toString().padLeft(2, '0');
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  final local = time.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}'
      'T${two(local.hour)}:${two(local.minute)}:${two(local.second)}'
      '$sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
}

String _field(String? value) {
  if (value == null || value.isEmpty) return '';
  if (value.contains(RegExp('[",\r\n]'))) return '"${value.replaceAll('"', '""')}"';
  return value;
}

/// The CSV of [entries], oldest first, per RFC 4180 with `\r\n` line ends.
String buildEnergyCsv(List<EnergyEntry> entries) {
  final sorted = [...entries]..sort((a, b) {
    final byTime = a.recordedAt.compareTo(b.recordedAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });
  final buffer = StringBuffer()..write('${energyCsvColumns.join(',')}\r\n');
  for (final entry in sorted) {
    final sleep = entry.sleep;
    final day = energyDayOf(entry.recordedAt);
    final wake = sleep?.wakeTime;
    final Duration? length = wake == null ? null : sleepLength(sleep?.sleepStart, wake);
    final tags = entry.tagKeys.toList()..sort();
    final cells = <String?>[
      isoWithOffset(entry.recordedAt, entry.utcOffsetMinutes),
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
      entry.kind.name,
      entry.energy?.toString(),
      entry.mood?.toString(),
      entry.focus?.toString(),
      entry.note,
      tags.join(';'),
      sleep?.sleepStart == null ? null : isoWithOffset(sleep!.sleepStart!),
      sleep?.wakeTime == null ? null : isoWithOffset(sleep!.wakeTime!),
      length?.inMinutes.toString(),
      sleep?.quality?.toString(),
      sleep?.nightWakeups.toString(),
      isoWithOffset(entry.createdAt),
      isoWithOffset(entry.updatedAt),
    ];
    buffer.write('${cells.map(_field).join(',')}\r\n');
  }
  return buffer.toString();
}
