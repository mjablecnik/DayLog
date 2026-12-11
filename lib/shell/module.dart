import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import '../ui_kit/common/app_icon.dart';
import 'destination.dart';

enum Module {
  time([Destination.timer, Destination.history, Destination.statistics]),
  quests([Destination.quests, Destination.missions]),
  office([Destination.calendar, Destination.notes]),
  energy([Destination.energy, Destination.energyDay, Destination.energyHistory]),
  settings([Destination.settings]);

  const Module(this.pages);

  final List<Destination> pages;

  static const launchable = [time, quests, office, energy];

  /// The Module icon: its own asset for the Office and Energy modules, else the first page icon.
  String get icon => switch (this) {
    office => IconAsset.briefcase,
    energy => IconAsset.bolt,
    _ => pages.first.icon,
  };

  /// The Module name: its own string for the Office and Energy modules, else the first page label.
  String label(AppLocalizations strings) => switch (this) {
    office => strings.shell_moduleOffice,
    energy => strings.energy_moduleName,
    _ => pages.first.label(strings),
  };
}

@immutable
class ShellLocation {
  ShellLocation({
    required this.module,
    required Map<Module, Destination> pageOf,
    this.previous,
  }) : pageOf = Map.unmodifiable(pageOf);

  factory ShellLocation.initial() => ShellLocation.at(Destination.timer);

  factory ShellLocation.at(Destination destination) => ShellLocation(
    module: destination.module,
    pageOf: {destination.module: destination},
  );

  final Module module;
  final Map<Module, Destination> pageOf;
  final Module? previous;

  Destination get destination => pageOf[module] ?? module.pages.first;

  ShellLocation show(Destination destination) {
    final target = destination.module;
    if (destination == this.destination) return this;
    return ShellLocation(
      module: target,
      pageOf: {...pageOf, target: destination},
      previous: target == module ? previous : module,
    );
  }

  ShellLocation switchTo(Module target) =>
      show(pageOf[target] ?? target.pages.first);

  ShellLocation back() => previous == null ? this : switchTo(previous!);
}
