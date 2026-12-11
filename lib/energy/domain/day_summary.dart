import 'package:flutter/foundation.dart';

import '../data/energy_models.dart';

/// The summary of one Energy_Day, from its Entries with values only.
@immutable
class DaySummary {
  const DaySummary({
    required this.count,
    required this.avgEnergy,
    required this.maxEnergy,
    required this.minEnergy,
    required this.avgMood,
  });

  final int count;
  final int avgEnergy;
  final int maxEnergy;
  final int minEnergy;
  final double avgMood;

  /// Null when [entriesOfDay] holds no Entry with values: an empty day has no averages.
  static DaySummary? of(List<EnergyEntry> entriesOfDay) {
    final valued = entriesOfDay.where((entry) => entry.hasValues).toList();
    if (valued.isEmpty) return null;
    final energies = valued.map((entry) => entry.energy!).toList();
    final moods = valued.map((entry) => entry.mood!).toList();
    return DaySummary(
      count: valued.length,
      avgEnergy: (energies.reduce((a, b) => a + b) / valued.length).round(),
      maxEnergy: energies.reduce((a, b) => a > b ? a : b),
      minEnergy: energies.reduce((a, b) => a < b ? a : b),
      avgMood: moods.reduce((a, b) => a + b) / valued.length,
    );
  }
}
