import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_providers.dart';
import 'package:daylog/energy/ui/screens/day_screen.dart';
import 'package:daylog/energy/ui/screens/energy_history_screen.dart';
import 'package:daylog/energy/ui/widgets/energy_chart.dart';
import 'package:daylog/energy/ui/widgets/energy_month_grid.dart';
import 'package:daylog/ui_kit/common/menu_button.dart';
import 'package:daylog/ui_kit/sheet/app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';
import '_energy_harness.dart';

void main() {
  final today = DateTime(2026, 12, 11);
  DateTime at(int h, [int m = 0]) => DateTime(2026, 12, 11, h, m);

  Future<void> tapKey(WidgetTester tester, EnergyHarness h, String key) async {
    await tester.tap(find.byKey(ValueKey<String>(key)));
    await h.settle(tester);
  }

  group('chart hours', () {
    test('06:00 to 22:00, widened to the hour before the first and after the last entry', () {
      final day = DateTime(2026, 12, 11);
      expect(chartHours(const [], day), (start: 6, end: 22));
      expect(chartHours([fakeEntry(at: at(7))], day), (start: 6, end: 22));
      expect(chartHours([fakeEntry(at: at(5, 30)), fakeEntry(id: 2, at: at(23, 10))], day), (start: 5, end: 24));
    });
  });

  group('Day page', () {
    energyTest('an empty day shows the empty state, no averages, and adds an entry from the button', (tester, h) async {
      await h.pump(tester, const DayScreen());
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('This day has no entries'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('day-summary')), findsNothing);
      expect(find.text('0 %'), findsNothing);
      await tapKey(tester, h, 'day-empty-add');
      // The entry form, not the morning form, with no history to start from.
      expect(find.text('How do you feel now?'), findsOneWidget);
      expect(find.text('50 %'), findsWidgets);
      expect(find.text('3 / 5'), findsWidgets);
      expect(find.text('not set'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'No change')).onPressed, isNull);
    });

    energyTest('a day with entries shows the four tiles, the sleep line, the chart and the list', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 10, 23, 40)));
      await h.run(
        tester,
        () => h.service.create(EntryDraft(
          kind: EntryKind.morning,
          recordedAt: at(7, 5),
          energy: 70,
          mood: 4,
          sleep: SleepDraft(sleepStart: DateTime(2026, 12, 10, 23, 40), wakeTime: at(7, 5), quality: 4, nightWakeups: 1),
        )),
      );
      await h.check(tester, at(9, 10), energy: 82, mood: 5, note: 'Dobré ráno', tags: {'coffee'});
      await h.check(tester, at(12), energy: 45, mood: 3, focus: null);
      await h.check(tester, at(15), energy: 60, mood: 4, focus: null);
      await h.run(tester, () => h.service.create(EntryDraft(kind: EntryKind.note, recordedAt: at(16), note: 'Bolí mě hlava')));
      await h.pump(tester, const DayScreen());
      final tiles = find.byKey(const ValueKey<String>('day-summary'));
      expect(find.descendant(of: tiles, matching: find.text('4')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.textContaining('64', findRichText: true)), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.textContaining('82', findRichText: true)), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('4.0')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('sleep-line')), findsOneWidget);
      expect(find.textContaining('7 h 25 min', findRichText: true), findsWidgets);
      expect(find.byKey(const ValueKey<String>('energy-chart')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('entry-list')), findsOneWidget);
      expect(find.text('ENTRIES · 4 + 1 NOTE'), findsOneWidget);
      expect(find.text('Bolí mě hlava'), findsOneWidget);
      // Fewer than four entries with values get no hint; four do not either.
      expect(find.byKey(const ValueKey<String>('few-entries-hint')), findsNothing);
    });

    energyTest('fewer than four entries get the hint under the chart', (tester, h) async {
      await h.check(tester, at(9));
      await h.check(tester, at(11));
      await h.pump(tester, const DayScreen());
      expect(find.text('2 entries may not describe the whole day.'), findsOneWidget);
    });

    energyTest('the next day button is disabled today and the days step across a month and a year', (tester, h) async {
      await h.pump(tester, const DayScreen(), locale: const Locale('en'));
      expect(tester.widget<InkResponse>(find.descendant(of: find.byKey(const ValueKey<String>('day-next')), matching: find.byType(InkResponse))).onTap, isNull);
    }, now: DateTime(2027, 1, 2, 10));

    energyTest('stepping back from 2 January goes to 1 January and 31 December', (tester, h) async {
      await h.pump(tester, const DayScreen());
      expect(find.text('Saturday, January 2, 2027'), findsOneWidget);
      await tapKey(tester, h, 'day-previous');
      expect(find.text('Friday, January 1, 2027'), findsOneWidget);
      expect(find.text('Friday'), findsOneWidget);
      await tapKey(tester, h, 'day-previous');
      expect(find.text('Thursday, December 31, 2026'), findsOneWidget);
      await tapKey(tester, h, 'day-next');
      expect(find.text('Friday, January 1, 2027'), findsOneWidget);
    }, now: DateTime(2027, 1, 2, 10));

    energyTest('adding on a past day starts the form at 12:00 of that day', (tester, h) async {
      await h.pump(tester, const DayScreen());
      await tapKey(tester, h, 'day-previous');
      await tester.tap(find.byTooltip('Add entry').first);
      await h.settle(tester);
      expect(find.text('How do you feel now?'), findsOneWidget);
      expect(find.textContaining('12:00'), findsOneWidget);
    });

    energyTest('a tap on a chart point shows its time, values and note', (tester, h) async {
      await h.check(tester, at(10), energy: 80, mood: 5, note: 'Fokus jede');
      await h.pump(tester, const DayScreen());
      final chart = tester.getRect(find.byKey(const ValueKey<String>('energy-chart')));
      // 10:00 on a 06:00-22:00 axis, energy 80 on the plot.
      final x = chart.left + 36 + (chart.width - 36 - 8) * (10 - 6) / 16;
      final y = chart.top + 12 + 150 - 150 * 0.8;
      await tester.tapAt(Offset(x, y));
      await tester.pump();
      expect(find.byKey(const ValueKey<String>('chart-popover')), findsOneWidget);
      final popover = find.byKey(const ValueKey<String>('chart-popover'));
      expect(find.descendant(of: popover, matching: find.text('10:00')), findsOneWidget);
      expect(find.descendant(of: popover, matching: find.text('energy 80 %, mood 5')), findsOneWidget);
      expect(find.descendant(of: popover, matching: find.text('Fokus jede')), findsOneWidget);
    });

    energyTest('a tap on an entry row edits it, and Delete asks before it removes it, with undo', (tester, h) async {
      final entry = await h.check(tester, at(10), energy: 80, mood: 5, note: 'Fokus jede');
      await h.pump(tester, const DayScreen());
      await tapKey(tester, h, 'entry-row-${entry.id}');
      expect(find.text('Edit entry'), findsOneWidget);
      expect(find.text('Fokus jede'), findsWidgets);
      await tester.tap(find.text('Delete').last);
      await h.settle(tester);
      expect(find.text('Delete this entry?'), findsOneWidget);
      await tester.tap(find.text('Delete').last);
      await h.settle(tester);
      expect(await tester.runAsync(h.service.allEntries), isEmpty);
      expect(find.text('Entry deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await h.settle(tester);
      final restored = (await tester.runAsync(h.service.allEntries))!;
      expect(restored.single.id, entry.id);
      expect(restored.single.note, 'Fokus jede');
    });

    energyTest('saving an edit updates the day at once', (tester, h) async {
      final entry = await h.check(tester, at(10), energy: 80, mood: 5);
      await h.pump(tester, const DayScreen());
      await tapKey(tester, h, 'entry-row-${entry.id}');
      await tester.tap(find.byKey(const ValueKey<String>('scale-option-2')));
      await tester.pump();
      await tester.tap(find.text('Save').last);
      await h.settle(tester);
      expect(find.textContaining('mood 2'), findsOneWidget);
      expect(find.byType(AppSheet), findsNothing);
    });
  });

  group('History page', () {
    energyTest('draws days with entries as raised cells and shows the selected day', (tester, h) async {
      await h.check(tester, DateTime(2026, 12, 10, 10), energy: 80);
      await h.check(tester, DateTime(2026, 12, 10, 12), energy: 60);
      await h.pump(tester, const EnergyHistoryScreen());
      expect(find.textContaining('December 2026', findRichText: true), findsOneWidget);
      expect(find.byKey(monthDayKey(DateTime(2026, 12, 10))), findsOneWidget);
      await tester.tap(find.byKey(monthDayKey(DateTime(2026, 12, 10))));
      await h.settle(tester);
      final row = find.byKey(const ValueKey<String>('history-day-row'));
      expect(find.descendant(of: row, matching: find.text('Thursday, December 10')), findsOneWidget);
      expect(find.descendant(of: row, matching: find.textContaining('2 entries · avg energy 70 % · avg mood 4.0')), findsOneWidget);
      await tester.tap(find.byKey(monthDayKey(DateTime(2026, 12, 9))));
      await h.settle(tester);
      expect(find.textContaining('no entries'), findsOneWidget);
    });

    energyTest('the month buttons switch months across the year boundary', (tester, h) async {
      await h.pump(tester, const EnergyHistoryScreen());
      expect(find.textContaining('December 2026', findRichText: true), findsOneWidget);
      await tapKey(tester, h, 'month-next');
      expect(find.textContaining('January 2027', findRichText: true), findsOneWidget);
      await tapKey(tester, h, 'month-previous');
      await tapKey(tester, h, 'month-previous');
      expect(find.textContaining('November 2026', findRichText: true), findsOneWidget);
    });

    energyTest('a week starts on Monday and the grid covers the month', (tester, h) async {
      await h.pump(tester, const EnergyHistoryScreen());
      expect(find.text('MON'), findsOneWidget);
      expect(find.text('SUN'), findsOneWidget);
      expect(EnergyMonthGrid.weekStarts(DateTime(2026, 12)).first, DateTime(2026, 11, 30));
      expect(EnergyMonthGrid.weekStarts(DateTime(2026, 12)), hasLength(5));
    });

    energyTest('the selected day row opens the Day page through the shell', (tester, h) async {
      String? opened;
      await h.pump(
        tester,
        ShellMenuScope(open: () {}, openPage: (name) => opened = name, child: const EnergyHistoryScreen()),
      );
      await tester.tap(find.byKey(monthDayKey(DateTime(2026, 12, 8))));
      await h.settle(tester);
      await tester.tap(find.byKey(const ValueKey<String>('history-day-row')));
      await h.settle(tester);
      expect(opened, 'energyDay');
      final container = ProviderScope.containerOf(tester.element(find.byType(EnergyHistoryScreen)));
      expect(container.read(selectedEnergyDayProvider), DateTime(2026, 12, 8));
    });
  });
  // Keep the shared constants referenced.
  assert(today.day == 11);
}
