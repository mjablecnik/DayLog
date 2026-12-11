import 'package:flutter_test/flutter_test.dart';
import 'package:daylog/shell/deep_link.dart';
import 'package:daylog/shell/destination.dart';
import 'package:daylog/shell/module.dart';

void main() {
  test('every destination appears in exactly one module', () {
    final pages = Module.values.expand((module) => module.pages).toList();
    expect(pages, unorderedEquals(Destination.values));
    for (final module in Module.values) {
      expect(module.pages.every((page) => page.module == module), isTrue);
    }
  });

  test('switching restores the page and toggles the previous module', () {
    final location = ShellLocation.initial()
        .show(Destination.history)
        .show(Destination.missions)
        .switchTo(Module.office);
    expect(location.destination, Destination.calendar);
    expect(location.back().destination, Destination.missions);
    expect(location.back().back().destination, Destination.calendar);
    expect(location.switchTo(Module.time).destination, Destination.history);
    expect(location.switchTo(Module.office), same(location));
  });

  test('the launchable modules are Time, Quests, Office and Energy', () {
    expect(Module.launchable, [Module.time, Module.quests, Module.office, Module.energy]);
    expect(Module.energy.pages, [Destination.energy, Destination.energyDay, Destination.energyHistory]);
    expect(Module.office.pages, [Destination.calendar, Destination.notes]);
    expect(Destination.calendar.module, Module.office);
    expect(Destination.notes.module, Module.office);
  });

  test('switching back to Office restores the last page', () {
    final location = ShellLocation.initial()
        .show(Destination.notes)
        .switchTo(Module.time)
        .switchTo(Module.office);
    expect(location.destination, Destination.notes);
  });

  test('calendar and notes switch inside one module and keep the previous module', () {
    final inOffice = ShellLocation.initial().show(Destination.calendar);
    final switched = inOffice.show(Destination.notes);
    expect(switched.module, Module.office);
    expect(switched.previous, inOffice.previous);
    expect(switched.previous, Module.time);
  });

  test('daylog://energy opens the Record page and the other pages have their links', () {
    expect(destinationFromUri(Uri.parse('daylog://energy')), Destination.energy);
    expect(destinationFromUri(Uri.parse('daylog://energyDay')), Destination.energyDay);
    expect(destinationFromUri(Uri.parse('daylog://energyhistory')), Destination.energyHistory);
  });

  test('daylog://calendar and daylog://notes open the Office pages', () {
    expect(destinationFromUri(Uri.parse('daylog://calendar')), Destination.calendar);
    expect(destinationFromUri(Uri.parse('daylog://notes')), Destination.notes);
  });

  test('daylog://<name> opens each Destination, in any letter case and with a path form', () {
    for (final Destination d in Destination.values) {
      expect(destinationFromUri(Uri.parse('daylog://${d.linkName}')), d);
      expect(destinationFromUri(Uri.parse('daylog://${d.linkName.toUpperCase()}')), d);
      expect(destinationFromUri(Uri.parse('daylog:///${d.linkName}')), d);
    }
  });

  // Feature: app-foundation, Property 2: Foreign links are ignored
  test('other schemes, unknown hosts and the Live Activity action links are ignored', () {
    for (final String link in <String>[
      'questlog://calendar',
      'timelogapp://timer',
      'https://calendar',
      'daylog://nowhere',
      'daylog://action/stop',
      'daylog://',
    ]) {
      expect(destinationFromUri(Uri.parse(link)), isNull, reason: link);
    }
  });
}
