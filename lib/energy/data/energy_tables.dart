// The CHECK constraints reference their own column getter, which is the
// documented Drift pattern, so the recursive_getters lint does not apply here.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// One record of the Energy module: a check (energy and mood), a morning entry
/// (a check linked to a sleep) or a note (text only). Local time is stored with
/// its UTC offset in minutes.
@DataClassName('EnergyEntryRow')
@TableIndex(name: 'idx_energy_entries_recorded_at', columns: {#recordedAt})
class EnergyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `check` | `morning` | `note`.
  TextColumn get kind => text().check(kind.isIn(const ['check', 'morning', 'note']))();
  DateTimeColumn get recordedAt => dateTime()();
  IntColumn get utcOffsetMinutes => integer()();
  IntColumn get energy => integer().nullable().check(energy.isBetweenValues(0, 100))();
  IntColumn get mood => integer().nullable().check(mood.isBetweenValues(1, 5))();
  IntColumn get focus => integer().nullable().check(focus.isBetweenValues(0, 100))();
  TextColumn get note => text().nullable()();
  IntColumn get sleepId =>
      integer().nullable().references(EnergySleeps, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<String> get customConstraints => const [
    "CHECK (kind = 'note' OR (energy IS NOT NULL AND mood IS NOT NULL))",
    "CHECK (kind <> 'note' OR (note IS NOT NULL AND length(trim(note)) > 0))",
  ];
}

/// A Tag of an entry by its stable key.
@DataClassName('EnergyEntryTagRow')
class EnergyEntryTags extends Table {
  IntColumn get entryId =>
      integer().references(EnergyEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagKey => text()();

  @override
  Set<Column> get primaryKey => {entryId, tagKey};
}

/// One night. Open while it has a start and no wake time.
@DataClassName('EnergySleepRow')
class EnergySleeps extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get sleepStart => dateTime().nullable()();
  DateTimeColumn get wakeTime => dateTime().nullable()();
  IntColumn get quality => integer().nullable().check(quality.isBetweenValues(1, 5))();
  IntColumn get nightWakeups =>
      integer().withDefault(const Constant(0)).check(nightWakeups.isBiggerOrEqualValue(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// The reminder settings, a single row with `id = 1`.
@DataClassName('EnergySettingsRow')
class EnergySettingsTable extends Table {
  @override
  String get tableName => 'energy_settings';

  IntColumn get id => integer()();
  BoolColumn get remindersEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get windowStartMinutes => integer().withDefault(const Constant(480))();
  IntColumn get windowEndMinutes => integer().withDefault(const Constant(1260))();
  IntColumn get intervalMinutes => integer()
      .withDefault(const Constant(60))
      .check(intervalMinutes.isIn(const [30, 45, 60, 90, 120]))();
  BoolColumn get respectMeetings => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const ['CHECK (window_end_minutes > window_start_minutes)'];
}
