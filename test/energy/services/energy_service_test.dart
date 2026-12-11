import 'package:daylog/core/errors.dart';
import 'package:daylog/database/app_database.dart';
import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixed_clock.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FixedClock clock;
  late EnergyService service;

  setUp(() {
    db = createTestDatabase();
    clock = FixedClock(DateTime(2026, 12, 11, 18, 2));
    service = EnergyService(db, clock);
  });
  tearDown(() => db.close());

  EntryDraft check(DateTime at, {int energy = 60, int mood = 3, int? focus, String? note, Set<String> tags = const {}}) =>
      EntryDraft(kind: EntryKind.check, recordedAt: at, energy: energy, mood: mood, focus: focus, note: note, tagKeys: tags);

  EntryDraft morning(DateTime wake, {DateTime? start, int quality = 4, int wakeups = 1}) => EntryDraft(
    kind: EntryKind.morning,
    recordedAt: wake,
    energy: 70,
    mood: 4,
    sleep: SleepDraft(sleepStart: start, wakeTime: wake, quality: quality, nightWakeups: wakeups),
  );

  test('settings default to 08:00-21:00 hourly with meetings respected', () async {
    final settings = await service.settings();
    expect(settings, EnergySettings.defaults);
    expect(settings.windowStartMinutes, 480);
    expect(settings.windowEndMinutes, 1260);
  });

  group('create', () {
    test('stores values, tags, offset and times, and reads them back', () async {
      final at = DateTime(2026, 12, 11, 14, 45);
      final entry = await service.create(check(at, focus: 60, note: ' hello ', tags: {'coffee', 'meeting'}));
      expect(entry.kind, EntryKind.check);
      expect(entry.recordedAt, at);
      expect(entry.utcOffsetMinutes, at.timeZoneOffset.inMinutes);
      expect((entry.energy, entry.mood, entry.focus), (60, 3, 60));
      expect(entry.note, 'hello');
      expect(entry.tagKeys, {'coffee', 'meeting'});
      expect(entry.createdAt, clock.now());
      expect(entry.updatedAt, clock.now());
    });

    test('every save is a new entry', () async {
      final at = DateTime(2026, 12, 11, 14);
      await service.create(check(at));
      await service.create(check(at));
      expect(await service.allEntries(), hasLength(2));
    });

    test('a future time is refused', () {
      expect(
        service.create(check(clock.now().add(const Duration(minutes: 1)))),
        throwsA(isA<FutureTimeError>()),
      );
    });

    test('a note needs text; a check needs energy and mood', () async {
      final at = DateTime(2026, 12, 11, 10);
      expect(
        service.create(EntryDraft(kind: EntryKind.note, recordedAt: at, note: '  ')),
        throwsA(isA<BlankNoteError>()),
      );
      expect(
        service.create(EntryDraft(kind: EntryKind.check, recordedAt: at, mood: 3)),
        throwsA(isA<MissingValueError>()),
      );
      expect(
        service.create(EntryDraft(kind: EntryKind.check, recordedAt: at, energy: 5)),
        throwsA(isA<MissingValueError>()),
      );
      expect(await service.allEntries(), isEmpty);
    });

    test('a note stores no values', () async {
      final entry = await service.create(
        EntryDraft(kind: EntryKind.note, recordedAt: DateTime(2026, 12, 11, 10), note: 'thought', energy: 99, mood: 5),
      );
      expect(entry.energy, isNull);
      expect(entry.mood, isNull);
      expect(entry.hasValues, isFalse);
    });
  });

  group('morning entry and sleep', () {
    test('completes the open sleep', () async {
      final start = DateTime(2026, 12, 10, 23, 40);
      await service.goToSleep(start.subtract(const Duration(days: 0)).isBefore(clock.now()) ? start : start);
      expect((await service.openSleep())!.sleepStart, start);
      final wake = DateTime(2026, 12, 11, 7, 5);
      final entry = await service.create(morning(wake, start: start));
      expect(entry.kind, EntryKind.morning);
      expect(entry.sleep!.sleepStart, start);
      expect(entry.sleep!.wakeTime, wake);
      expect(entry.sleep!.quality, 4);
      expect(entry.sleep!.nightWakeups, 1);
      expect(await service.openSleep(), isNull);
      expect(await db.select(db.energySleeps).get(), hasLength(1));
    });

    test('creates a sleep without an open one, also with an unknown start', () async {
      final entry = await service.create(morning(DateTime(2026, 12, 11, 7, 5)));
      expect(entry.sleep!.sleepStart, isNull);
      expect(entry.sleep!.isOpen, isFalse);
    });

    test('refuses a start that is not before the wake time', () {
      final wake = DateTime(2026, 12, 11, 7);
      expect(service.create(morning(wake, start: wake)), throwsA(isA<SleepOrderError>()));
    });

    test('refuses a second morning entry for one day, but allows the next day', () async {
      await service.create(morning(DateTime(2026, 12, 11, 7)));
      expect(service.create(morning(DateTime(2026, 12, 11, 9))), throwsA(isA<MorningExistsError>()));
      clock.set(DateTime(2026, 12, 12, 9));
      await service.create(morning(DateTime(2026, 12, 12, 8)));
    });

    test('goToSleep twice moves the start; cancelSleep removes it', () async {
      await service.goToSleep(DateTime(2026, 12, 11, 17));
      final moved = await service.goToSleep(DateTime(2026, 12, 11, 17, 30));
      expect(await db.select(db.energySleeps).get(), hasLength(1));
      expect(moved.sleepStart, DateTime(2026, 12, 11, 17, 30));
      await service.cancelSleep();
      expect(await service.openSleep(), isNull);
      expect(await db.select(db.energySleeps).get(), isEmpty);
    });

    test('goToSleep refuses a future start', () {
      expect(service.goToSleep(clock.now().add(const Duration(hours: 1))), throwsA(isA<FutureTimeError>()));
    });
  });

  group('update, delete and undo', () {
    test('update changes the values and the last change time only', () async {
      final entry = await service.create(check(DateTime(2026, 12, 11, 12), tags: {'tea'}));
      clock.advance(const Duration(minutes: 5));
      final updated = await service.update(entry.id, check(DateTime(2026, 12, 11, 11, 30), energy: 20, mood: 2, tags: {'coffee'}));
      expect(updated.energy, 20);
      expect(updated.recordedAt, DateTime(2026, 12, 11, 11, 30));
      expect(updated.tagKeys, {'coffee'});
      expect(updated.createdAt, entry.createdAt);
      expect(updated.updatedAt, clock.now());
    });

    test('updating a morning entry updates its sleep and keeps one morning per day', () async {
      final entry = await service.create(morning(DateTime(2026, 12, 11, 7), start: DateTime(2026, 12, 10, 23)));
      final updated = await service.update(entry.id, morning(DateTime(2026, 12, 11, 7, 30), start: DateTime(2026, 12, 10, 22), quality: 2, wakeups: 3));
      expect(updated.sleep!.quality, 2);
      expect(updated.sleep!.nightWakeups, 3);
      expect(updated.sleep!.sleepStart, DateTime(2026, 12, 10, 22));
      expect(await db.select(db.energySleeps).get(), hasLength(1));
    });

    test('deleting a morning entry deletes its tags and its sleep; undo restores everything', () async {
      final entry = await service.create(
        EntryDraft(
          kind: EntryKind.morning,
          recordedAt: DateTime(2026, 12, 11, 7),
          energy: 70,
          mood: 4,
          tagKeys: const {'tea'},
          sleep: SleepDraft(sleepStart: DateTime(2026, 12, 10, 23), wakeTime: DateTime(2026, 12, 11, 7), quality: 5),
        ),
      );
      final snapshot = await service.delete(entry.id);
      expect(await service.allEntries(), isEmpty);
      expect(await db.select(db.energySleeps).get(), isEmpty);
      expect(await db.select(db.energyEntryTags).get(), isEmpty);
      await service.restore(snapshot);
      final restored = (await service.allEntries()).single;
      expect(restored.id, entry.id);
      expect(restored.tagKeys, {'tea'});
      expect(restored.sleep!.quality, 5);
      expect(restored.sleep!.wakeTime, DateTime(2026, 12, 11, 7));
    });
  });

  group('last values and Unchanged_Action', () {
    test('no history: nothing is saved', () async {
      expect(await service.saveUnchanged(), isNull);
      expect(await service.lastValuesAt(), isNull);
    });

    test('saves the newest values at the current time and ignores notes', () async {
      await service.create(check(DateTime(2026, 12, 11, 9), energy: 40, mood: 2, focus: 30));
      await service.create(check(DateTime(2026, 12, 11, 12), energy: 66, mood: 4, focus: 60));
      await service.create(EntryDraft(kind: EntryKind.note, recordedAt: DateTime(2026, 12, 11, 13), note: 'n'));
      final entry = (await service.saveUnchanged(tagKeys: {'water'}))!;
      expect((entry.energy, entry.mood, entry.focus), (66, 4, 60));
      expect(entry.recordedAt, clock.now());
      expect(entry.tagKeys, {'water'});
      expect(entry.kind, EntryKind.check);
    });
  });

  group('streams', () {
    test('watchDay uses the 04:00 boundary and updates at once', () async {
      final day = DateTime(2026, 12, 11);
      final emissions = <List<int>>[];
      final sub = service.watchDay(day).listen((entries) => emissions.add(entries.map((e) => e.id).toList()));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await service.create(check(DateTime(2026, 12, 11, 3, 59)));
      final inside = await service.create(check(DateTime(2026, 12, 11, 4)));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(emissions.last, [inside.id]);
      await sub.cancel();
    });

    test('watchOpenSleep and watchSettings emit changes', () async {
      final sleeps = <SleepRecord?>[];
      final settings = <EnergySettings>[];
      final a = service.watchOpenSleep().listen(sleeps.add);
      final b = service.watchSettings().listen(settings.add);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await service.goToSleep(DateTime(2026, 12, 11, 17));
      await service.updateSettings(EnergySettings.defaults.copyWith(intervalMinutes: 90));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(sleeps.first, isNull);
      expect(sleeps.last!.isOpen, isTrue);
      expect(settings.last.intervalMinutes, 90);
      await a.cancel();
      await b.cancel();
    });
  });

  group('settings', () {
    test('a window that ends at or before its start is refused', () {
      expect(
        service.updateSettings(EnergySettings.defaults.copyWith(windowStartMinutes: 600, windowEndMinutes: 600)),
        throwsA(isA<InvalidWindowError>()),
      );
    });

    test('an interval that is not offered is refused', () {
      expect(service.updateSettings(EnergySettings.defaults.copyWith(intervalMinutes: 50)), throwsA(isA<InvalidWindowError>()));
    });

    test('settings persist', () async {
      await service.updateSettings(
        const EnergySettings(remindersEnabled: false, windowStartMinutes: 420, windowEndMinutes: 1200, intervalMinutes: 45, respectMeetings: false),
      );
      final stored = await service.settings();
      expect(stored.remindersEnabled, isFalse);
      expect(stored.windowStartMinutes, 420);
      expect(stored.intervalMinutes, 45);
      expect(stored.respectMeetings, isFalse);
    });
  });

  test('the database refuses values outside their range', () async {
    await expectLater(
      db.into(db.energyEntries).insert(
        EnergyEntriesCompanion.insert(
          kind: 'check',
          recordedAt: clock.now(),
          utcOffsetMinutes: 0,
          energy: const Value(101),
          mood: const Value(3),
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      ),
      throwsA(anything),
    );
  });
}
