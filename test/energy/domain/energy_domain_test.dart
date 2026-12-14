import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/domain/day_summary.dart';
import 'package:daylog/energy/domain/energy_day.dart';
import 'package:daylog/energy/domain/sleep_math.dart';
import 'package:daylog/energy/domain/tag_catalog.dart';
import 'package:flutter_test/flutter_test.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart' as ft show isNull;
import 'package:glados/glados.dart' hide expect, group, test, setUp, tearDown, isNull;

import '../../helpers/generators.dart';
import '../helpers.dart';

typedef _Spec = ({int minute, int kindIndex, int energy, int mood});

void main() {
  group('energyDayOf', () {
    test('changes at 04:00', () {
      expect(energyDayOf(DateTime(2026, 12, 11, 3, 59)), DateTime(2026, 12, 10));
      expect(energyDayOf(DateTime(2026, 12, 11, 4)), DateTime(2026, 12, 11));
    });

    test('keeps its date across the daylight-saving changes of 2026', () {
      expect(energyDayOf(DateTime(2026, 3, 29, 3, 30)), DateTime(2026, 3, 28));
      expect(energyDayOf(DateTime(2026, 3, 29, 4, 30)), DateTime(2026, 3, 29));
      expect(energyDayOf(DateTime(2026, 10, 25, 5)), DateTime(2026, 10, 25));
    });
  });

  group('isMorningDue', () {
    test('is true until an entry with values exists', () {
      final note = fakeEntry(kind: EntryKind.note, at: DateTime(2026, 12, 11, 9), note: 'x');
      expect(isMorningDue(const []), isTrue);
      expect(isMorningDue([note]), isTrue);
      expect(isMorningDue([note, fakeEntry(id: 2, at: DateTime(2026, 12, 11, 10))]), isFalse);
    });
  });

  group('sleepLength', () {
    test('is the time from start to wake, and null without a start', () {
      expect(
        sleepLength(DateTime(2026, 12, 10, 23, 40), DateTime(2026, 12, 11, 7, 5)),
        const Duration(hours: 7, minutes: 25),
      );
      expect(sleepLength(null, DateTime(2026, 12, 11, 7)), ft.isNull);
    });

    test('validateSleep refuses a start that is not before the wake time', () {
      final wake = DateTime(2026, 12, 11, 7);
      expect(validateSleep(wake, wake), SleepError.startNotBeforeWake);
      expect(validateSleep(wake.add(const Duration(hours: 1)), wake), SleepError.startNotBeforeWake);
      expect(validateSleep(wake.subtract(const Duration(hours: 8)), wake), ft.isNull);
      expect(validateSleep(null, wake), ft.isNull);
    });
  });

  group('tagCatalog', () {
    test('has 23 unique keys in five groups', () {
      expect(tagCatalog, hasLength(5));
      final keys = tagCatalog.expand((g) => g.tags).map((t) => t.key).toList();
      expect(keys, hasLength(23));
      expect(keys.toSet(), hasLength(23));
      expect(tagsByKey.keys.toSet(), keys.toSet());
    });
  });

  Generator<_Spec> anySpec() => any.combine4(
    any.intInRange(0, 24 * 60),
    any.intInRange(0, 3),
    any.intInRange(0, 101),
    any.intInRange(1, 6),
    (minute, kindIndex, energy, mood) => (minute: minute, kindIndex: kindIndex, energy: energy, mood: mood),
  );

  EnergyEntry fromSpec(int id, _Spec s) {
    final kind = EntryKind.values[s.kindIndex];
    return fakeEntry(
      id: id,
      kind: kind,
      at: DateTime(2026, 12, 11, 4, s.minute),
      energy: s.energy,
      mood: s.mood,
      note: kind == EntryKind.note ? 'n' : null,
    );
  }

  // Feature: energy-module, Property 5: Day summary uses only valued entries
  Glados(any.list(anySpec())).test('DaySummary counts only entries with values', (specs) {
    final entries = [for (var i = 0; i < specs.length; i++) fromSpec(i + 1, specs[i])];
    final valued = entries.where((e) => e.kind != EntryKind.note).toList();
    final summary = DaySummary.of(entries);
    if (valued.isEmpty) {
      expect(summary, ft.isNull);
      return;
    }
    final energies = valued.map((e) => e.energy!).toList();
    expect(summary!.count, valued.length);
    expect(summary.maxEnergy, energies.reduce((a, b) => a > b ? a : b));
    expect(summary.minEnergy, energies.reduce((a, b) => a < b ? a : b));
    expect(summary.avgEnergy, (energies.reduce((a, b) => a + b) / valued.length).round());
    expect(summary.avgMood, closeTo(valued.map((e) => e.mood!).reduce((a, b) => a + b) / valued.length, 1e-9));
  });

  // Feature: energy-module, Property 7: Last values
  Glados2(any.list(anySpec()), anyLocalInstant).test('lastValues is the newest valued entry at or before t', (specs, t) {
    final entries = [for (var i = 0; i < specs.length; i++) fromSpec(i + 1, specs[i])];
    final eligible = entries.where((e) => e.kind != EntryKind.note && !e.recordedAt.isAfter(t)).toList();
    final last = lastValues(entries, t);
    if (eligible.isEmpty) {
      expect(last, ft.isNull);
      return;
    }
    final newestAt = eligible.map((e) => e.recordedAt).reduce((a, b) => a.isAfter(b) ? a : b);
    expect(last!.at, newestAt);
    expect(
      eligible.where((e) => e.recordedAt == newestAt).any((e) => e.energy == last.energy && e.mood == last.mood),
      isTrue,
    );
  });
}
