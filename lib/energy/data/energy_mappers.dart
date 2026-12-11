import '../../database/app_database.dart';
import 'energy_models.dart';

extension EnergySleepRowMapper on EnergySleepRow {
  SleepRecord toModel() => SleepRecord(
    id: id,
    sleepStart: sleepStart,
    wakeTime: wakeTime,
    quality: quality,
    nightWakeups: nightWakeups,
  );
}

extension EnergyEntryRowMapper on EnergyEntryRow {
  EnergyEntry toModel({Set<String> tagKeys = const {}, SleepRecord? sleep}) => EnergyEntry(
    id: id,
    kind: EntryKind.fromKey(kind),
    recordedAt: recordedAt,
    utcOffsetMinutes: utcOffsetMinutes,
    energy: energy,
    mood: mood,
    focus: focus,
    note: note,
    tagKeys: tagKeys,
    sleep: sleep,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension EnergySettingsRowMapper on EnergySettingsRow {
  EnergySettings toModel() => EnergySettings(
    remindersEnabled: remindersEnabled,
    windowStartMinutes: windowStartMinutes,
    windowEndMinutes: windowEndMinutes,
    intervalMinutes: intervalMinutes,
    respectMeetings: respectMeetings,
  );
}
