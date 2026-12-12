import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_providers.dart';
import 'package:daylog/energy/ui/energy_export_option.dart';
import 'package:daylog/energy/ui/energy_settings_groups.dart';
import 'package:daylog/settings/ui/export_row.dart';
import 'package:daylog/ui_kit/layout/grouped_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '_energy_harness.dart';

void main() {
  final shared = <(String, String)>[];
  var played = 0;

  Future<void> pumpSettings(WidgetTester tester, EnergyHarness h, {Locale locale = const Locale('en'), List<Override> more = const []}) async {
    shared.clear();
    played = 0;
    h.extraOverrides = [
      energySoundPreviewProvider.overrideWithValue(() async => played++),
      energyCsvSharerProvider.overrideWithValue((name, content, origin) async => shared.add((name, content))),
      ...more,
    ];
    await h.pump(tester, SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [const EnergySettingsGroups(), GroupedList(children: [ExportRow(extraOptions: [energyExportOption])])]))), locale: locale);
  }

  energyTest('shows the reminders group with every row', (tester, h) async {
    await pumpSettings(tester, h);
    expect(find.text('ENERGY · REMINDERS'), findsOneWidget);
    expect(find.text('ENERGY · DATA'), findsNothing);
    for (final text in ['Reminders', 'Active window', 'Interval', 'Skip meetings', 'timed events from the Calendar', 'Reminder sound', 'Drop', 'Export data']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('8:00 – 21:00'), findsOneWidget);
    for (final text in ['30 min', '45 min', '1 h', '1.5 h', '2 h']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  energyTest('the switches and the interval are stored', (tester, h) async {
    await pumpSettings(tester, h);
    await tester.tap(find.byKey(const ValueKey<String>('energy-reminders-switch')));
    await h.settle(tester);
    await tester.tap(find.byKey(const ValueKey<String>('energy-meetings-switch')));
    await h.settle(tester);
    await tester.tap(find.text('1.5 h'));
    await h.settle(tester);
    final stored = (await tester.runAsync(h.service.settings))!;
    expect(stored.remindersEnabled, isFalse);
    expect(stored.respectMeetings, isFalse);
    expect(stored.intervalMinutes, 90);
    // The values survive a new read of the stream: they are in the database.
    expect(await tester.runAsync(() => h.service.watchSettings().first), stored);
  });

  energyTest('a window that ends before it starts is refused with its message', (tester, h) async {
    final picks = [const TimeOfDay(hour: 22, minute: 0), const TimeOfDay(hour: 9, minute: 0)];
    final helps = <String>[];
    await pumpSettings(tester, h, more: [
      energyTimePickProvider.overrideWithValue((context, initial, help) async {
        helps.add(help);
        return picks.removeAt(0);
      }),
    ]);
    await tester.tap(find.byKey(const ValueKey<String>('energy-window-row')));
    await h.settle(tester);
    expect(helps, ['Window start', 'Window end']);
    expect(find.text('The end must be after the start'), findsOneWidget);
    final stored = (await tester.runAsync(h.service.settings))!;
    expect((stored.windowStartMinutes, stored.windowEndMinutes), (480, 1260));
  });

  energyTest('a valid window is stored and shown', (tester, h) async {
    final picks = [const TimeOfDay(hour: 7, minute: 30), const TimeOfDay(hour: 20, minute: 0)];
    await pumpSettings(tester, h, more: [
      energyTimePickProvider.overrideWithValue((context, initial, help) async => picks.removeAt(0)),
    ]);
    await tester.tap(find.byKey(const ValueKey<String>('energy-window-row')));
    await h.settle(tester);
    expect(find.text('7:30 – 20:00'), findsOneWidget);
    final stored = (await tester.runAsync(h.service.settings))!;
    expect((stored.windowStartMinutes, stored.windowEndMinutes), (450, 1200));
  });

  energyTest('the sound row plays the sound once', (tester, h) async {
    await pumpSettings(tester, h);
    await tester.tap(find.byKey(const ValueKey<String>('energy-sound-row')));
    await h.settle(tester);
    expect(played, 1);
  });

  energyTest('exporting without entries shows the message and creates no file', (tester, h) async {
    await pumpSettings(tester, h);
    await tester.tap(find.text('Export data'));
    await h.settle(tester);
    expect(find.text('Complete backup (JSON)'), findsOneWidget);
    await tester.tap(find.text('Energy as a table (CSV)'));
    await h.settle(tester);
    expect(find.text('There are no entries yet'), findsOneWidget);
    expect(shared, isEmpty);
  });

  energyTest('exporting hands the CSV with the dated file name to the share sheet', (tester, h) async {
    await h.run(tester, () => h.service.create(EntryDraft(kind: EntryKind.check, recordedAt: DateTime(2026, 12, 11, 10), energy: 70, mood: 4, note: 'a, "b"', tagKeys: const {'coffee'})));
    await pumpSettings(tester, h);
    await tester.tap(find.text('Export data'));
    await h.settle(tester);
    expect(find.text('Complete backup (JSON)'), findsOneWidget);
    await tester.tap(find.text('Energy as a table (CSV)'));
    await h.settle(tester);
    expect(shared, hasLength(1));
    expect(shared.single.$1, 'daylog-energie-2026-12-11.csv');
    final lines = shared.single.$2.split('\r\n');
    expect(lines.first, startsWith('recorded_at,energy_day,kind,energy,mood,focus,note,tags'));
    expect(lines[1], contains(',check,70,4,,"a, ""b""",coffee,'));
  });
}
