import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/ui/screens/record_screen.dart';
import 'package:daylog/energy/ui/sheets/entry_sheet.dart';
import 'package:daylog/energy/ui/sheets/morning_sheet.dart';
import 'package:daylog/energy/ui/sheets/note_sheet.dart';
import 'package:daylog/energy/ui/sheets/tag_picker_sheet.dart';
import 'package:daylog/energy/ui/sheets/sleep_dialog.dart';
import 'package:daylog/ui_kit/controls/value_slider.dart';
import 'package:daylog/ui_kit/sheet/app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_energy_harness.dart';

void main() {
  final at = DateTime(2026, 12, 11, 17, 30);

  Future<void> tapText(WidgetTester tester, EnergyHarness h, String text) async {
    await tester.tap(find.text(text).first);
    await h.settle(tester);
  }

  /// True when the open sheet's body does not scroll.
  bool sheetFits(WidgetTester tester) {
    final scrollable = find.descendant(of: find.byType(AppSheet), matching: find.byType(Scrollable)).first;
    return tester.state<ScrollableState>(scrollable).position.maxScrollExtent == 0;
  }

  group('Record page', () {
    energyTest('without an entry it invites the first one and opens the morning form', (tester, h) async {
      await h.pump(tester, const RecordScreen());
      expect(find.text('Energy'), findsOneWidget);
      expect(find.text('No entry yet'), findsOneWidget);
      expect(find.text('New entry'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Going to sleep'), findsOneWidget);
      await tapText(tester, h, 'New entry');
      expect(find.byType(MorningSheet), findsOneWidget);
      expect(find.text('Good morning'), findsOneWidget);
    });

    energyTest('with an entry it shows the last state, today and opens the entry form', (tester, h) async {
      await h.check(tester, at, tags: {'fitness'});
      await h.pump(tester, const RecordScreen());
      expect(find.byKey(const ValueKey<String>('last-state-card')), findsOneWidget);
      expect(find.textContaining('66', findRichText: true), findsWidgets);
      expect(find.text('4 / 5'), findsWidgets);
      expect(find.textContaining('Fitness'), findsOneWidget);
      expect(find.text('focus 60 %'), findsOneWidget);
      expect(find.text('LAST · 17:30'), findsOneWidget);
      expect(find.text('32 min ago'), findsOneWidget);
      expect(find.textContaining('Today 1 entry'), findsOneWidget);
      await tapText(tester, h, 'New entry');
      expect(find.byType(EntrySheet), findsOneWidget);
      expect(find.text('How do you feel now?'), findsOneWidget);
    });

    energyTest('the action buttons sit at the bottom, Note and Going to sleep above New entry', (tester, h) async {
      await h.pump(tester, const RecordScreen());
      final note = tester.getRect(find.byKey(const ValueKey<String>('note-button')));
      final sleep = tester.getRect(find.byKey(const ValueKey<String>('sleep-button')));
      final primary = tester.getRect(find.byKey(const ValueKey<String>('new-entry-button')));
      expect(note.bottom, lessThan(primary.top));
      expect(sleep.bottom, lessThan(primary.top));
      expect(note.right, lessThan(sleep.left));
      expect(primary.bottom, greaterThan(700));
    });

    energyTest('Going to sleep asks, then shows the night card with its actions', (tester, h) async {
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Going to sleep');
      expect(find.byType(SleepDialog), findsOneWidget);
      expect(find.text('Going to sleep?'), findsOneWidget);
      await tapText(tester, h, 'Good night');
      expect(find.byKey(RecordScreen.nightKey), findsOneWidget);
      expect(find.text('Waking up · morning entry'), findsOneWidget);
      expect(find.text('Cancel sleep'), findsOneWidget);
      expect(find.text('Reminders silenced'), findsOneWidget);
      expect((await tester.runAsync(h.service.openSleep))!.sleepStart, h.clock.now());
    });

    energyTest('Cancel sleep removes the night, Waking up opens the morning form with the start', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 10, 23, 40)));
      await h.pump(tester, const RecordScreen());
      expect(find.byKey(RecordScreen.nightKey), findsOneWidget);
      expect(find.textContaining('23:40'), findsWidgets);
      await tapText(tester, h, 'Waking up · morning entry');
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('sleep-start-chip')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey<String>('sleep-start-chip')), matching: find.text('Yesterday 23:40', skipOffstage: false)), findsNothing);
      expect(find.text('23:40', findRichText: true).evaluate().isNotEmpty || find.textContaining('23:40').evaluate().isNotEmpty, isTrue);
    });

    energyTest('Cancel sleep deletes the open sleep', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 11, 17)));
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Cancel sleep');
      expect(find.byKey(RecordScreen.nightKey), findsNothing);
      expect(await tester.runAsync(h.service.openSleep), isNull);
    });

    energyTest('a saved entry shows at once without a refresh', (tester, h) async {
      await h.pump(tester, const RecordScreen());
      expect(find.text('No entry yet'), findsOneWidget);
      await h.check(tester, at);
      expect(find.text('No entry yet'), findsNothing);
      expect(find.textContaining('66', findRichText: true), findsWidgets);
    });
  });

  group('Entry sheet', () {
    energyTest('starts at the last values, marks the last energy and saves unchanged in one tap', (tester, h) async {
      await h.check(tester, at, energy: 66, mood: 4, focus: 60);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      expect(find.text('66 %'), findsWidgets);
      expect(find.text('last 66 %'), findsOneWidget);
      expect(find.text('60 %'), findsOneWidget);
      expect(find.text('4 / 5'), findsWidgets);
      expect(find.text('Tags · optional'), findsOneWidget);
      await tapText(tester, h, 'No change');
      final entries = (await tester.runAsync(h.service.allEntries))!;
      expect(entries, hasLength(2));
      expect((entries.last.energy, entries.last.mood, entries.last.focus), (66, 4, 60));
      expect(entries.last.recordedAt, h.clock.now());
      expect(find.text('Entry saved'), findsOneWidget);
    });

    energyTest('the form does not open the keyboard and fits a 390 x 844 phone without scrolling', (tester, h) async {
      await h.check(tester, at);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      expect(FocusManager.instance.primaryFocus?.context?.widget is EditableText, isFalse);
      expect(sheetFits(tester), isTrue);
    });

    energyTest('the note field starts two lines high, grows and keeps Enter as a new line', (tester, h) async {
      await h.check(tester, at);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      final field = find.byKey(const ValueKey<String>('energy-note-field'));
      final empty = tester.getSize(field).height;
      await tester.enterText(field, 'a\nb\nc\nd\ne\nf\ng\nh');
      await tester.pump();
      final grown = tester.getSize(field).height;
      expect(grown, greaterThan(empty));
      final textField = tester.widget<TextField>(field);
      expect(textField.maxLines, 6);
      expect(textField.minLines, 2);
      expect(textField.textInputAction, TextInputAction.newline);
    });

    energyTest('Save stores the shown values, tags and note', (tester, h) async {
      await h.check(tester, at);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      await tester.tap(find.byKey(const ValueKey<String>('scale-option-2')));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey<String>('energy-note-field')), 'Long meeting');
      await tester.tap(find.byKey(const ValueKey<String>('tag-row')));
      await h.settle(tester);
      expect(find.byType(TagPickerSheet), findsOneWidget);
      expect(find.text('Done · 0'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('tag-meeting')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('tag-coffee')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('tag-water')));
      await tester.pump();
      expect(find.text('Done · 3'), findsOneWidget);
      await tapText(tester, h, 'Done · 3');
      expect(find.textContaining('+1'), findsOneWidget);
      await tester.tap(find.text('Save').last);
      await h.settle(tester);
      final saved = (await tester.runAsync(h.service.allEntries))!.last;
      expect(saved.mood, 2);
      expect(saved.note, 'Long meeting');
      expect(saved.tagKeys, {'meeting', 'coffee', 'water'});
    });

    energyTest('a time in the future is refused and the form stays open', (tester, h) async {
      await h.check(tester, at);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      h.clock.set(DateTime(2026, 12, 11, 17));
      await tester.tap(find.text('Save').last);
      await h.settle(tester);
      expect(find.text('The time cannot be in the future'), findsOneWidget);
      expect(find.text('How do you feel now?'), findsOneWidget);
      expect((await tester.runAsync(h.service.allEntries))!, hasLength(1));
    });

    energyTest('the focus slider can be cleared and set again by a touch', (tester, h) async {
      await h.check(tester, at, focus: 60);
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'New entry');
      expect(find.text('not set'), findsNothing);
      await tester.tap(find.byKey(const ValueKey<String>('value-slider-clear')));
      await tester.pump();
      expect(find.text('not set'), findsOneWidget);
      final focusTrack = find.byType(ValueSlider).last;
      final rect = tester.getRect(focusTrack);
      await tester.tapAt(Offset(rect.left + rect.width / 2, rect.top + 52));
      await tester.pump();
      expect(find.text('not set'), findsNothing);
    });
  });

  group('Note and morning sheets', () {
    energyTest('the note sheet opens the keyboard, disables Save until there is text and saves a note', (tester, h) async {
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Note');
      expect(find.byType(NoteSheet), findsOneWidget);
      expect(find.text('Save note'), findsOneWidget);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isTrue);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save note')).onPressed, isNull);
      await tester.enterText(find.byKey(const ValueKey<String>('energy-note-field')), 'A thought');
      await tester.pump();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save note')).onPressed, isNotNull);
      await tester.tap(find.text('Save note'));
      await h.settle(tester);
      final note = (await tester.runAsync(h.service.allEntries))!.single;
      expect(note.kind, EntryKind.note);
      expect(note.note, 'A thought');
      expect(find.text('Note saved'), findsOneWidget);
    });

    energyTest('a note counts neither as the last state nor against the morning form', (tester, h) async {
      await h.run(tester, () => h.service.create(EntryDraft(kind: EntryKind.note, recordedAt: at, note: 'n')));
      await h.pump(tester, const RecordScreen());
      expect(find.text('No entry yet'), findsOneWidget);
      await tapText(tester, h, 'New entry');
      expect(find.text('Good morning'), findsOneWidget);
    });

    energyTest('the morning form shows the sleep card, one screen, and saves the sleep', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 10, 23, 40)));
      h.clock.set(DateTime(2026, 12, 11, 7, 5));
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Waking up · morning entry');
      expect(find.byKey(const ValueKey<String>('sleep-card')), findsOneWidget);
      expect(find.text('Sleep quality'), findsOneWidget);
      expect(find.text('1 terrible · 5 excellent'), findsOneWidget);
      expect(find.text('Woke up in the night'), findsOneWidget);
      expect(find.text('0×'), findsOneWidget);
      expect(find.text('7 h 25 min'), findsOneWidget);
      expect(find.text('Tags'), findsNothing);
      expect(sheetFits(tester), isTrue);
      await tester.tap(find.text('4').first);
      await tester.pump();
      await tester.tap(find.text('Save morning'));
      await h.settle(tester);
      final entry = (await tester.runAsync(h.service.allEntries))!.single;
      expect(entry.kind, EntryKind.morning);
      expect(entry.sleep!.sleepStart, DateTime(2026, 12, 10, 23, 40));
      expect(entry.sleep!.wakeTime, h.clock.now());
      expect(await tester.runAsync(h.service.openSleep), isNull);
    });

    energyTest('a second morning entry for the day is refused with its message', (tester, h) async {
      await h.run(tester, () => h.service.create(EntryDraft(kind: EntryKind.morning, recordedAt: DateTime(2026, 12, 11, 7), energy: 50, mood: 3, sleep: SleepDraft(wakeTime: DateTime(2026, 12, 11, 7)))));
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 11, 17)));
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Waking up · morning entry');
      await tester.tap(find.text('Save morning'));
      await h.settle(tester);
      expect(find.text('A morning entry for this day already exists'), findsOneWidget);
    });

    energyTest('a sleep start after the wake time is refused', (tester, h) async {
      await h.run(tester, () => h.service.goToSleep(DateTime(2026, 12, 11, 18)));
      h.clock.set(DateTime(2026, 12, 11, 17, 59));
      await h.pump(tester, const RecordScreen());
      await tapText(tester, h, 'Waking up · morning entry');
      await tester.tap(find.text('Save morning'));
      await h.settle(tester);
      expect(find.text('Falling asleep must be before waking up'), findsOneWidget);
    });
  });
}
