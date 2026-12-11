import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/ui/energy_settings_groups.dart';
import 'package:daylog/energy/ui/screens/day_screen.dart';
import 'package:daylog/energy/ui/screens/energy_history_screen.dart';
import 'package:daylog/energy/ui/screens/record_screen.dart';
import 'package:daylog/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../energy/ui/_energy_harness.dart';

/// Golden comparison of the Energy module in Czech and in both themes on a
/// 390x844 screen, to be compared by eye with `.design/energy-preview/renders/`.
///
/// Regenerate after an intended visual change with
/// `flutter test --update-goldens test/goldens/energy_golden_test.dart`.
void main() {
  const themes = <String, AppPalette>{'dark': AppPalette.guildBoard, 'light': AppPalette.daylight};
  const cs = Locale('cs');
  DateTime at(int h, [int m = 0]) => DateTime(2026, 12, 11, h, m);

  /// Today as in the design: a morning entry with its sleep, five checks and a note.
  Future<void> seedDay(WidgetTester tester, EnergyHarness h) async {
    await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 10, 23, 40)));
    await h.run(
      tester,
      () => h.service.create(EntryDraft(
        kind: EntryKind.morning,
        recordedAt: at(7, 5),
        energy: 70,
        mood: 4,
        focus: 65,
        note: 'Spal jsem docela dobře, jednou jsem se vzbudil.',
        sleep: SleepDraft(sleepStart: DateTime(2026, 12, 10, 23, 40), wakeTime: at(7, 5), quality: 4, nightWakeups: 1),
      )),
    );
    await h.check(tester, at(9, 10), energy: 78, mood: 4, focus: 70, tags: {'coffee'});
    await h.check(tester, at(10, 40), energy: 82, mood: 5, focus: 85, tags: {'deep_work'});
    await h.check(tester, at(12, 15), energy: 60, mood: 3, focus: 55, note: 'Po obědě těžký.', tags: {'meal'});
    await h.check(tester, at(14, 45), energy: 45, mood: 3, focus: 40, note: 'Dlouhá schůzka, vyždímaný.', tags: {'meeting'});
    await h.check(tester, at(15, 50), energy: 52, mood: 3, focus: 50, tags: {'coffee', 'snack'});
    await h.run(tester, () => h.service.create(EntryDraft(kind: EntryKind.note, recordedAt: at(16, 20), note: 'Trochu mě bolí hlava.', tagKeys: const {'pain'})));
    await h.check(tester, at(17, 30), energy: 66, mood: 4, focus: 60, tags: {'fitness'});
  }

  Future<void> shot(WidgetTester tester, String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('energy_$name.png'));

  for (final theme in themes.entries) {
    final suffix = theme.key;

    energyTest('Record page ${theme.key}', (tester, h) async {
      await seedDay(tester, h);
      await h.run(tester, () => h.service.cancelSleep());
      await h.pump(tester, const RecordScreen(), locale: cs);
      await shot(tester, 'record_$suffix');
    }, palette: theme.value);

    energyTest('Record page at night ${theme.key}', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 11, 17, 29)));
      await h.pump(tester, const RecordScreen(), locale: cs);
      await shot(tester, 'night_$suffix');
    }, palette: theme.value);

    energyTest('Entry sheet ${theme.key}', (tester, h) async {
      await seedDay(tester, h);
      await h.pump(tester, const RecordScreen(), locale: cs);
      await tester.tap(find.byKey(const ValueKey<String>('new-entry-button')));
      await h.settle(tester);
      await shot(tester, 'entry_sheet_$suffix');
    }, palette: theme.value);

    energyTest('Morning sheet ${theme.key}', (tester, h) async {
      h.clock.set(DateTime(2026, 12, 11, 7, 5));
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 10, 23, 40)));
      await h.pump(tester, const RecordScreen(), locale: cs);
      await tester.tap(find.byKey(const ValueKey<String>('wake-button')));
      await h.settle(tester);
      await shot(tester, 'morning_sheet_$suffix');
    }, palette: theme.value);

    energyTest('Tag picker ${theme.key}', (tester, h) async {
      await seedDay(tester, h);
      await h.pump(tester, const RecordScreen(), locale: cs);
      await tester.tap(find.byKey(const ValueKey<String>('new-entry-button')));
      await h.settle(tester);
      await tester.tap(find.byKey(const ValueKey<String>('tag-row')));
      await h.settle(tester);
      await tester.tap(find.byKey(const ValueKey<String>('tag-snack')));
      await tester.tap(find.byKey(const ValueKey<String>('tag-water')));
      await tester.tap(find.byKey(const ValueKey<String>('tag-friends')));
      await h.settle(tester);
      await shot(tester, 'tag_picker_$suffix');
    }, palette: theme.value);

    energyTest('Day page ${theme.key}', (tester, h) async {
      await seedDay(tester, h);
      await h.db.customStatement(
        "INSERT INTO calendar_events(name,event_type,start_date,end_date,start_minute,end_minute,created_at,updated_at) VALUES ('Schůzka','meeting','2026-12-11','2026-12-11',810,885,0,0)",
      );
      await h.pump(tester, const DayScreen(), locale: cs);
      await shot(tester, 'day_$suffix');
    }, palette: theme.value);

    energyTest('Empty day ${theme.key}', (tester, h) async {
      await h.pump(tester, const DayScreen(), locale: cs);
      await shot(tester, 'day_empty_$suffix');
    }, palette: theme.value);

    energyTest('History ${theme.key}', (tester, h) async {
      await seedDay(tester, h);
      for (final back in [1, 2, 3, 5, 8, 9]) {
        await h.check(tester, DateTime(2026, 12, 11 - back, 10), energy: 20 + back * 8, mood: 1 + back % 5);
      }
      await h.pump(tester, const EnergyHistoryScreen(), locale: cs);
      await shot(tester, 'history_$suffix');
    }, palette: theme.value);

    energyTest('Settings groups ${theme.key}', (tester, h) async {
      await h.pump(
        tester,
        const Scaffold(body: SingleChildScrollView(child: Padding(padding: EdgeInsets.all(20), child: EnergySettingsGroups()))),
        locale: cs,
      );
      await shot(tester, 'settings_$suffix');
    }, palette: theme.value);
  }
}
