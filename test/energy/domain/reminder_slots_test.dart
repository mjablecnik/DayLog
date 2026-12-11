import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/domain/energy_day.dart';
import 'package:daylog/energy/domain/reminder_slots.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' hide expect, group, test, setUp, tearDown, isNull;

import '../../helpers/generators.dart';

typedef _Case = ({
  int interval,
  int startMin,
  int length,
  DateTime now,
  bool enabled,
  bool respectMeetings,
  int? sleepOffsetMin,
  int? entryOffsetMin,
  List<int> meetingStarts,
  int daysWithValues,
});

DateTime _at(DateTime day, int minutes) => DateTime(day.year, day.month, day.day, 0, minutes);

void main() {
  final intervals = EnergySettings.intervals;

  Generator<_Case> anyCase() => any.combine5(
    any.intInRange(0, intervals.length),
    any.intInRange(0, 12 * 60),
    any.intInRange(30, 14 * 60),
    anyLocalInstant,
    any.intInRange(0, 1 << 6),
    (i, s, l, now, bits) => (
      interval: intervals[i],
      startMin: s,
      length: l,
      now: now,
      enabled: bits & 1 == 0 || bits & 2 == 0,
      respectMeetings: bits & 4 == 0,
      sleepOffsetMin: bits & 8 == 0 ? null : -(bits * 37 % 600),
      entryOffsetMin: bits & 16 == 0 ? null : -(bits * 11 % 90),
      meetingStarts: [for (var k = 0; k < (bits >> 5) + 1; k++) k * 190 + bits * 7],
      daysWithValues: bits & 3,
    ),
  );

  EnergySettings settingsOf(_Case c) => EnergySettings(
    remindersEnabled: c.enabled,
    windowStartMinutes: c.startMin,
    windowEndMinutes: c.startMin + c.length,
    intervalMinutes: c.interval,
    respectMeetings: c.respectMeetings,
  );

  List<MeetingSpan> meetingsOf(_Case c) => [
    for (final m in c.meetingStarts)
      (
        start: DateTime(c.now.year, c.now.month, c.now.day, 0, m),
        end: DateTime(c.now.year, c.now.month, c.now.day, 0, m + 50),
      ),
  ];

  Set<DateTime> daysOf(_Case c) => {
    for (var d = 0; d < c.daysWithValues; d++) DateTime(c.now.year, c.now.month, c.now.day + d),
  };

  List<ReminderSlot> run(_Case c, {int limit = 13}) => computeReminderSlots(
    settings: settingsOf(c),
    now: c.now,
    openSleepStart: c.sleepOffsetMin == null ? null : c.now.add(Duration(minutes: c.sleepOffsetMin!)),
    newestValueEntryAt: c.entryOffsetMin == null ? null : c.now.add(Duration(minutes: c.entryOffsetMin!)),
    energyDaysWithValues: daysOf(c),
    meetings: meetingsOf(c),
    limit: limit,
  );

  // Feature: energy-module, Property 1: Slots stay inside the window
  Glados(anyCase()).test('slots are after now, on the grid and inside the window', (c) {
    for (final slot in run(c)) {
      expect(slot.at.isAfter(c.now), isTrue);
      final day = DateTime(slot.at.year, slot.at.month, slot.at.day);
      final minutes = slot.at.hour * 60 + slot.at.minute;
      expect(slot.at, _at(day, minutes));
      expect(minutes, inInclusiveRange(c.startMin, c.startMin + c.length));
      expect((minutes - c.startMin) % c.interval, 0);
    }
  });

  // Feature: energy-module, Property 2: No slot during a meeting, after an entry, while asleep or when disabled
  Glados(anyCase()).test('slots avoid meetings, the quiet time after an entry and the night', (c) {
    final slots = run(c);
    if (!c.enabled) expect(slots, isEmpty);
    for (final slot in slots) {
      if (c.respectMeetings) {
        for (final m in meetingsOf(c)) {
          expect(!slot.at.isBefore(m.start) && slot.at.isBefore(m.end), isFalse);
        }
      }
      if (c.entryOffsetMin != null) {
        final entry = c.now.add(Duration(minutes: c.entryOffsetMin!));
        expect(slot.at.isBefore(entry.add(reminderQuietAfterEntry)), isFalse);
      }
      if (c.sleepOffsetMin != null) {
        final start = c.now.add(Duration(minutes: c.sleepOffsetMin!));
        var first = _at(DateTime(start.year, start.month, start.day), c.startMin);
        if (!first.isAfter(start)) first = _at(DateTime(start.year, start.month, start.day + 1), c.startMin);
        expect(slot.at.isBefore(first), isFalse);
      }
    }
  });

  // Feature: energy-module, Property 3: Bounded and ordered
  Glados(anyCase()).test('at most 13 slots, strictly increasing, the earliest of all', (c) {
    final slots = run(c);
    final all = run(c, limit: 1000);
    expect(slots.length, lessThanOrEqualTo(13));
    for (var i = 1; i < slots.length; i++) {
      expect(slots[i].at.isAfter(slots[i - 1].at), isTrue);
    }
    expect(slots, all.take(13).toList());
  });

  // Feature: energy-module, Property 4: Morning flag
  Glados(anyCase()).test('a slot is a morning slot exactly when its day has no entry with values', (c) {
    final days = daysOf(c);
    for (final slot in run(c)) {
      expect(slot.morning, !days.contains(energyDayOf(slot.at)));
    }
  });

  group('examples', () {
    final now = DateTime(2026, 12, 11, 17, 32);
    List<ReminderSlot> slots({
      EnergySettings settings = EnergySettings.defaults,
      DateTime? sleep,
      List<MeetingSpan> meetings = const [],
      DateTime? newest,
    }) => computeReminderSlots(
      settings: settings,
      now: now,
      openSleepStart: sleep,
      newestValueEntryAt: newest,
      energyDaysWithValues: {DateTime(2026, 12, 11)},
      meetings: meetings,
    );

    test('default settings give hourly slots until 21:00 and then 08:00 the next day', () {
      final result = slots().map((s) => s.at).toList();
      expect(result.take(5), [
        DateTime(2026, 12, 11, 18),
        DateTime(2026, 12, 11, 19),
        DateTime(2026, 12, 11, 20),
        DateTime(2026, 12, 11, 21),
        DateTime(2026, 12, 12, 8),
      ]);
      expect(slots().last.morning, isTrue);
    });

    test('a meeting from 18:30 to 19:30 drops the 19:00 slot only', () {
      final result = slots(
        meetings: [(start: DateTime(2026, 12, 11, 18, 30), end: DateTime(2026, 12, 11, 19, 30))],
      ).map((s) => s.at).toList();
      expect(result.contains(DateTime(2026, 12, 11, 19)), isFalse);
      expect(result.contains(DateTime(2026, 12, 11, 18)), isTrue);
      expect(result.contains(DateTime(2026, 12, 11, 20)), isTrue);
    });

    test('a meeting ending exactly at a slot does not drop it', () {
      final result = slots(
        meetings: [(start: DateTime(2026, 12, 11, 17, 30), end: DateTime(2026, 12, 11, 18))],
      ).map((s) => s.at);
      expect(result, contains(DateTime(2026, 12, 11, 18)));
    });

    test('an open sleep silences the evening and resumes at the window start in the morning variant', () {
      final result = slots(sleep: DateTime(2026, 12, 11, 17, 10));
      expect(result.first.at, DateTime(2026, 12, 12, 8));
      expect(result.first.morning, isTrue);
    });

    test('a recent entry drops a slot less than 15 minutes after it', () {
      final result = slots(newest: DateTime(2026, 12, 11, 17, 50)).map((s) => s.at).toList();
      expect(result.first, DateTime(2026, 12, 11, 19));
    });

    test('slots keep their wall-clock times across the daylight-saving change', () {
      final result = computeReminderSlots(
        settings: EnergySettings.defaults,
        now: DateTime(2026, 3, 28, 22),
        openSleepStart: null,
        newestValueEntryAt: null,
        energyDaysWithValues: const {},
        meetings: const [],
      );
      expect(result.first.at, DateTime(2026, 3, 29, 8));
      expect(result[1].at, DateTime(2026, 3, 29, 9));
    });

    test('nothing is scheduled while reminders are off', () {
      expect(slots(settings: const EnergySettings(remindersEnabled: false)), isEmpty);
    });
  });
}
