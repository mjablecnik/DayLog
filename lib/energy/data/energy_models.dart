import 'package:flutter/foundation.dart';

/// The three kinds of Entry.
enum EntryKind {
  check,
  morning,
  note;

  static EntryKind fromKey(String key) =>
      EntryKind.values.firstWhere((kind) => kind.name == key);
}

/// One night of sleep. Open while it has a start and no wake time.
@immutable
class SleepRecord {
  const SleepRecord({
    required this.id,
    this.sleepStart,
    this.wakeTime,
    this.quality,
    this.nightWakeups = 0,
  });

  final int id;
  final DateTime? sleepStart;
  final DateTime? wakeTime;
  final int? quality;
  final int nightWakeups;

  bool get isOpen => wakeTime == null && sleepStart != null;
}

/// A stored Entry with its Tags and, for a morning entry, its Sleep.
@immutable
class EnergyEntry {
  const EnergyEntry({
    required this.id,
    required this.kind,
    required this.recordedAt,
    required this.utcOffsetMinutes,
    this.energy,
    this.mood,
    this.focus,
    this.note,
    this.tagKeys = const {},
    this.sleep,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final EntryKind kind;
  final DateTime recordedAt;
  final int utcOffsetMinutes;
  final int? energy;
  final int? mood;
  final int? focus;
  final String? note;
  final Set<String> tagKeys;
  final SleepRecord? sleep;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Check and morning entries carry values; notes do not.
  bool get hasValues => kind != EntryKind.note;

  bool get hasNote => note != null && note!.trim().isNotEmpty;
}

/// The reminder settings.
@immutable
class EnergySettings {
  const EnergySettings({
    this.remindersEnabled = true,
    this.windowStartMinutes = 480,
    this.windowEndMinutes = 1260,
    this.intervalMinutes = 60,
    this.respectMeetings = true,
  });

  static const defaults = EnergySettings();
  static const intervals = [30, 45, 60, 90, 120];

  final bool remindersEnabled;
  final int windowStartMinutes;
  final int windowEndMinutes;
  final int intervalMinutes;
  final bool respectMeetings;

  EnergySettings copyWith({
    bool? remindersEnabled,
    int? windowStartMinutes,
    int? windowEndMinutes,
    int? intervalMinutes,
    bool? respectMeetings,
  }) => EnergySettings(
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    windowStartMinutes: windowStartMinutes ?? this.windowStartMinutes,
    windowEndMinutes: windowEndMinutes ?? this.windowEndMinutes,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    respectMeetings: respectMeetings ?? this.respectMeetings,
  );

  @override
  bool operator ==(Object other) =>
      other is EnergySettings &&
      other.remindersEnabled == remindersEnabled &&
      other.windowStartMinutes == windowStartMinutes &&
      other.windowEndMinutes == windowEndMinutes &&
      other.intervalMinutes == intervalMinutes &&
      other.respectMeetings == respectMeetings;

  @override
  int get hashCode => Object.hash(
    remindersEnabled,
    windowStartMinutes,
    windowEndMinutes,
    intervalMinutes,
    respectMeetings,
  );
}

/// The sleep part of a morning entry as the form holds it.
@immutable
class SleepDraft {
  const SleepDraft({
    this.sleepStart,
    required this.wakeTime,
    this.quality = 3,
    this.nightWakeups = 0,
  });

  final DateTime? sleepStart;
  final DateTime wakeTime;
  final int quality;
  final int nightWakeups;
}

/// The editable fields of an Entry.
@immutable
class EntryDraft {
  const EntryDraft({
    required this.kind,
    required this.recordedAt,
    this.energy,
    this.mood,
    this.focus,
    this.note,
    this.tagKeys = const {},
    this.sleep,
  });

  final EntryKind kind;
  final DateTime recordedAt;
  final int? energy;
  final int? mood;
  final int? focus;
  final String? note;
  final Set<String> tagKeys;
  final SleepDraft? sleep;
}

/// The values of the newest Entry with values.
typedef LastValues = ({int energy, int mood, int? focus, DateTime at});

/// What an undo needs to bring a deleted Entry back.
@immutable
class DeletedEntry {
  const DeletedEntry(this.entry);

  final EnergyEntry entry;
}
