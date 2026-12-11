import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/errors.dart';
import '../../database/app_database.dart';
import '../../core/board_day.dart';
import '../data/energy_mappers.dart';
import '../data/energy_models.dart';
import '../domain/energy_day.dart';
import '../domain/sleep_math.dart';

/// Reads and writes Energy entries, sleeps and settings. Every write is one transaction.
class EnergyService {
  EnergyService(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  // ---- reads ----

  /// The Entries of [energyDay], oldest first.
  Stream<List<EnergyEntry>> watchDay(DateTime energyDay) {
    final range = boardDayRange(energyDay, energyDay);
    return _watchEntries(range.start, range.end);
  }

  /// The Entries from the first day [fromDay] to the last day [toDay], oldest first.
  Stream<List<EnergyEntry>> watchRange(DateTime fromDay, DateTime toDay) {
    final range = boardDayRange(fromDay, toDay);
    return _watchEntries(range.start, range.end);
  }

  /// The newest Entry with values, or null.
  Stream<EnergyEntry?> watchNewestWithValues() => (_db.select(_db.energyEntries)
        ..where((t) => t.kind.isIn(const ['check', 'morning']))
        ..orderBy([(t) => OrderingTerm.desc(t.recordedAt), (t) => OrderingTerm.desc(t.id)])
        ..limit(1))
      .watch()
      .asyncMap((rows) async => (await _hydrate(rows)).firstOrNull);

  Stream<SleepRecord?> watchOpenSleep() => (_db.select(_db.energySleeps)
        ..where((t) => t.wakeTime.isNull() & t.sleepStart.isNotNull())
        ..orderBy([(t) => OrderingTerm.desc(t.sleepStart)])
        ..limit(1))
      .watch()
      .map((rows) => rows.firstOrNull?.toModel());

  Stream<EnergySettings> watchSettings() => (_db.select(_db.energySettingsTable)
        ..where((t) => t.id.equals(1)))
      .watch()
      .map((rows) => rows.firstOrNull?.toModel() ?? EnergySettings.defaults);

  Future<EnergySettings> settings() async =>
      (await (_db.select(_db.energySettingsTable)..where((t) => t.id.equals(1))).getSingleOrNull())
          ?.toModel() ??
      EnergySettings.defaults;

  Future<SleepRecord?> openSleep() async => (await (_db.select(_db.energySleeps)
            ..where((t) => t.wakeTime.isNull() & t.sleepStart.isNotNull())
            ..orderBy([(t) => OrderingTerm.desc(t.sleepStart)])
            ..limit(1))
          .getSingleOrNull())
      ?.toModel();

  Future<List<EnergyEntry>> allEntries() async => _hydrate(
    await (_db.select(_db.energyEntries)
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt), (t) => OrderingTerm.asc(t.id)]))
        .get(),
  );

  Future<List<EnergyEntry>> entriesBetween(DateTime start, DateTime end) async => _hydrate(
    await (_db.select(_db.energyEntries)
          ..where((t) => t.recordedAt.isBiggerOrEqualValue(start) & t.recordedAt.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt), (t) => OrderingTerm.asc(t.id)]))
        .get(),
  );

  /// The newest Entry with values at or before [before], or null.
  Future<EnergyEntry?> newestWithValues({DateTime? before}) async {
    final rows = await (_db.select(_db.energyEntries)
          ..where((t) {
            final valued = t.kind.isIn(const ['check', 'morning']);
            return before == null ? valued : valued & t.recordedAt.isSmallerOrEqualValue(before);
          })
          ..orderBy([(t) => OrderingTerm.desc(t.recordedAt), (t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .get();
    return (await _hydrate(rows)).firstOrNull;
  }

  /// The Last_Values at [at] (now by default), or null without history.
  Future<LastValues?> lastValuesAt([DateTime? at]) async {
    final entry = await newestWithValues(before: at ?? _clock.now());
    if (entry == null) return null;
    return (energy: entry.energy!, mood: entry.mood!, focus: entry.focus, at: entry.recordedAt);
  }

  // ---- writes ----

  Future<EnergyEntry> create(EntryDraft draft) => _db.runTransaction(() async {
    final now = _clock.now();
    _validate(draft, now);
    int? sleepId;
    if (draft.kind == EntryKind.morning) {
      await _ensureNoMorning(draft.recordedAt);
      sleepId = await _writeSleep(draft.sleep!, now, reuseOpen: true);
    }
    final id = await _db.into(_db.energyEntries).insert(
      EnergyEntriesCompanion.insert(
        kind: draft.kind.name,
        recordedAt: draft.recordedAt,
        utcOffsetMinutes: draft.recordedAt.timeZoneOffset.inMinutes,
        energy: Value(draft.kind == EntryKind.note ? null : draft.energy),
        mood: Value(draft.kind == EntryKind.note ? null : draft.mood),
        focus: Value(draft.kind == EntryKind.note ? null : draft.focus),
        note: Value(_cleanNote(draft.note)),
        sleepId: Value(sleepId),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _writeTags(id, draft.tagKeys);
    return (await _load(id))!;
  });

  Future<EnergyEntry> update(int id, EntryDraft draft) => _db.runTransaction(() async {
    final now = _clock.now();
    final existing = await (_db.select(_db.energyEntries)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) throw NotFoundError('energy entry', id);
    final kind = EntryKind.fromKey(existing.kind);
    final EntryDraft effective = EntryDraft(
      kind: kind,
      recordedAt: draft.recordedAt,
      energy: draft.energy,
      mood: draft.mood,
      focus: draft.focus,
      note: draft.note,
      tagKeys: draft.tagKeys,
      sleep: draft.sleep,
    );
    _validate(effective, now);
    int? sleepId = existing.sleepId;
    if (kind == EntryKind.morning) {
      await _ensureNoMorning(draft.recordedAt, except: id);
      final sleep = draft.sleep;
      if (sleep != null) {
        if (sleepId == null) {
          sleepId = await _writeSleep(sleep, now);
        } else {
          await (_db.update(_db.energySleeps)..where((t) => t.id.equals(sleepId!))).write(
            EnergySleepsCompanion(
              sleepStart: Value(sleep.sleepStart),
              wakeTime: Value(sleep.wakeTime),
              quality: Value(sleep.quality),
              nightWakeups: Value(sleep.nightWakeups),
              updatedAt: Value(now),
            ),
          );
        }
      }
    }
    await (_db.update(_db.energyEntries)..where((t) => t.id.equals(id))).write(
      EnergyEntriesCompanion(
        recordedAt: Value(draft.recordedAt),
        utcOffsetMinutes: Value(draft.recordedAt.timeZoneOffset.inMinutes),
        energy: Value(kind == EntryKind.note ? null : draft.energy),
        mood: Value(kind == EntryKind.note ? null : draft.mood),
        focus: Value(kind == EntryKind.note ? null : draft.focus),
        note: Value(_cleanNote(draft.note)),
        sleepId: Value(sleepId),
        updatedAt: Value(now),
      ),
    );
    await _writeTags(id, draft.tagKeys);
    return (await _load(id))!;
  });

  /// Deletes the Entry, its Tags and, for a morning entry, its Sleep. The result brings it back with [restore].
  Future<DeletedEntry> delete(int id) => _db.runTransaction(() async {
    final entry = await _load(id);
    if (entry == null) throw NotFoundError('energy entry', id);
    await (_db.delete(_db.energyEntries)..where((t) => t.id.equals(id))).go();
    final sleep = entry.sleep;
    if (entry.kind == EntryKind.morning && sleep != null) {
      await (_db.delete(_db.energySleeps)..where((t) => t.id.equals(sleep.id))).go();
    }
    return DeletedEntry(entry);
  });

  Future<void> restore(DeletedEntry snapshot) => _db.runTransaction(() async {
    final entry = snapshot.entry;
    final sleep = entry.sleep;
    if (sleep != null) {
      await _db.into(_db.energySleeps).insert(
        EnergySleepsCompanion.insert(
          id: Value(sleep.id),
          sleepStart: Value(sleep.sleepStart),
          wakeTime: Value(sleep.wakeTime),
          quality: Value(sleep.quality),
          nightWakeups: Value(sleep.nightWakeups),
          createdAt: entry.createdAt,
          updatedAt: entry.updatedAt,
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
    await _db.into(_db.energyEntries).insert(
      EnergyEntriesCompanion.insert(
        id: Value(entry.id),
        kind: entry.kind.name,
        recordedAt: entry.recordedAt,
        utcOffsetMinutes: entry.utcOffsetMinutes,
        energy: Value(entry.energy),
        mood: Value(entry.mood),
        focus: Value(entry.focus),
        note: Value(entry.note),
        sleepId: Value(sleep?.id),
        createdAt: entry.createdAt,
        updatedAt: entry.updatedAt,
      ),
      mode: InsertMode.insertOrReplace,
    );
    await _writeTags(entry.id, entry.tagKeys);
  });

  /// Saves a check entry with the Last_Values at [at] (now by default); null without history.
  Future<EnergyEntry?> saveUnchanged({String? note, Set<String> tagKeys = const {}, DateTime? at}) async {
    final time = at ?? _clock.now();
    final last = await lastValuesAt(time);
    if (last == null) return null;
    return create(
      EntryDraft(
        kind: EntryKind.check,
        recordedAt: time,
        energy: last.energy,
        mood: last.mood,
        focus: last.focus,
        note: note,
        tagKeys: tagKeys,
      ),
    );
  }

  /// Creates the Open_Sleep, or moves the start of the existing one.
  Future<SleepRecord> goToSleep(DateTime sleepStart) => _db.runTransaction(() async {
    final now = _clock.now();
    if (sleepStart.isAfter(now)) throw const FutureTimeError();
    final open = await openSleep();
    if (open != null) {
      await (_db.update(_db.energySleeps)..where((t) => t.id.equals(open.id))).write(
        EnergySleepsCompanion(sleepStart: Value(sleepStart), updatedAt: Value(now)),
      );
      return SleepRecord(id: open.id, sleepStart: sleepStart);
    }
    final id = await _db.into(_db.energySleeps).insert(
      EnergySleepsCompanion.insert(sleepStart: Value(sleepStart), createdAt: now, updatedAt: now),
    );
    return SleepRecord(id: id, sleepStart: sleepStart);
  });

  Future<void> cancelSleep() => _db.runTransaction(() async {
    final open = await openSleep();
    if (open == null) return;
    await (_db.delete(_db.energySleeps)..where((t) => t.id.equals(open.id))).go();
  });

  Future<void> updateSettings(EnergySettings settings) => _db.runTransaction(() async {
    if (settings.windowEndMinutes <= settings.windowStartMinutes ||
        !EnergySettings.intervals.contains(settings.intervalMinutes)) {
      throw const InvalidWindowError();
    }
    await _db.into(_db.energySettingsTable).insertOnConflictUpdate(
      EnergySettingsTableCompanion(
        id: const Value(1),
        remindersEnabled: Value(settings.remindersEnabled),
        windowStartMinutes: Value(settings.windowStartMinutes),
        windowEndMinutes: Value(settings.windowEndMinutes),
        intervalMinutes: Value(settings.intervalMinutes),
        respectMeetings: Value(settings.respectMeetings),
      ),
    );
  });

  // ---- helpers ----

  Stream<List<EnergyEntry>> _watchEntries(DateTime start, DateTime end) => (_db.select(_db.energyEntries)
        ..where((t) => t.recordedAt.isBiggerOrEqualValue(start) & t.recordedAt.isSmallerThanValue(end))
        ..orderBy([(t) => OrderingTerm.asc(t.recordedAt), (t) => OrderingTerm.asc(t.id)]))
      .watch()
      .asyncMap(_hydrate);

  Future<EnergyEntry?> _load(int id) async =>
      (await _hydrate(await (_db.select(_db.energyEntries)..where((t) => t.id.equals(id))).get())).firstOrNull;

  Future<List<EnergyEntry>> _hydrate(List<EnergyEntryRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((row) => row.id).toList();
    final tagRows = await (_db.select(_db.energyEntryTags)..where((t) => t.entryId.isIn(ids))).get();
    final tags = <int, Set<String>>{};
    for (final tag in tagRows) {
      tags.putIfAbsent(tag.entryId, () => {}).add(tag.tagKey);
    }
    final sleepIds = rows.map((row) => row.sleepId).whereType<int>().toList();
    final sleeps = sleepIds.isEmpty
        ? const <int, SleepRecord>{}
        : {
            for (final sleep in await (_db.select(_db.energySleeps)..where((t) => t.id.isIn(sleepIds))).get())
              sleep.id: sleep.toModel(),
          };
    return [
      for (final row in rows) row.toModel(tagKeys: tags[row.id] ?? const {}, sleep: sleeps[row.sleepId]),
    ];
  }

  void _validate(EntryDraft draft, DateTime now) {
    if (draft.recordedAt.isAfter(now)) throw const FutureTimeError();
    if (draft.kind == EntryKind.note) {
      if (draft.note == null || draft.note!.trim().isEmpty) throw const BlankNoteError();
      return;
    }
    if (draft.energy == null) throw const MissingValueError('energy');
    if (draft.mood == null) throw const MissingValueError('mood');
    if (draft.kind == EntryKind.morning) {
      final sleep = draft.sleep;
      if (sleep == null) throw const MissingValueError('sleep');
      if (validateSleep(sleep.sleepStart, sleep.wakeTime) != null) throw const SleepOrderError();
    }
  }

  Future<void> _ensureNoMorning(DateTime recordedAt, {int? except}) async {
    final day = energyDayOf(recordedAt);
    final range = boardDayRange(day, day);
    final rows = await (_db.select(_db.energyEntries)
          ..where((t) =>
              t.kind.equals('morning') &
              t.recordedAt.isBiggerOrEqualValue(range.start) &
              t.recordedAt.isSmallerThanValue(range.end)))
        .get();
    if (rows.any((row) => row.id != except)) throw const MorningExistsError();
  }

  /// Completes the Open_Sleep (when [reuseOpen]) or creates a Sleep; returns its id.
  Future<int> _writeSleep(SleepDraft sleep, DateTime now, {bool reuseOpen = false}) async {
    final open = reuseOpen ? await openSleep() : null;
    if (open != null) {
      await (_db.update(_db.energySleeps)..where((t) => t.id.equals(open.id))).write(
        EnergySleepsCompanion(
          sleepStart: Value(sleep.sleepStart ?? open.sleepStart),
          wakeTime: Value(sleep.wakeTime),
          quality: Value(sleep.quality),
          nightWakeups: Value(sleep.nightWakeups),
          updatedAt: Value(now),
        ),
      );
      return open.id;
    }
    return _db.into(_db.energySleeps).insert(
      EnergySleepsCompanion.insert(
        sleepStart: Value(sleep.sleepStart),
        wakeTime: Value(sleep.wakeTime),
        quality: Value(sleep.quality),
        nightWakeups: Value(sleep.nightWakeups),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> _writeTags(int entryId, Set<String> keys) async {
    await (_db.delete(_db.energyEntryTags)..where((t) => t.entryId.equals(entryId))).go();
    for (final key in keys) {
      await _db.into(_db.energyEntryTags).insert(
        EnergyEntryTagsCompanion.insert(entryId: entryId, tagKey: key),
      );
    }
  }

  String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
