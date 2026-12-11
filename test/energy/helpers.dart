import 'package:daylog/energy/data/energy_models.dart';

/// A stored-looking Entry for domain tests.
EnergyEntry fakeEntry({
  int id = 1,
  EntryKind kind = EntryKind.check,
  required DateTime at,
  int? energy,
  int? mood,
  int? focus,
  String? note,
  Set<String> tags = const {},
  SleepRecord? sleep,
}) {
  final hasValues = kind != EntryKind.note;
  return EnergyEntry(
    id: id,
    kind: kind,
    recordedAt: at,
    utcOffsetMinutes: at.timeZoneOffset.inMinutes,
    energy: hasValues ? (energy ?? 50) : null,
    mood: hasValues ? (mood ?? 3) : null,
    focus: hasValues ? focus : null,
    note: note,
    tagKeys: tags,
    sleep: sleep,
    createdAt: at,
    updatedAt: at,
  );
}
