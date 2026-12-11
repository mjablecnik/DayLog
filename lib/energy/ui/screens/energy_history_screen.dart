import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/common/menu_button.dart';
import '../../../ui_kit/controls/step_button.dart';
import '../../../ui_kit/layout/app_header.dart';
import '../../../ui_kit/layout/grouped_list.dart';
import '../../data/energy_models.dart';
import '../../domain/day_summary.dart';
import '../../domain/energy_day.dart';
import '../../services/energy_providers.dart';
import '../widgets/energy_format.dart';
import '../widgets/energy_month_grid.dart';

/// The Historie page: a month calendar of the records; a tap on a day shows
/// its summary, a tap on the summary opens the Den page for that day.
class EnergyHistoryScreen extends ConsumerWidget {
  const EnergyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final today = ref.watch(energyTodayProvider);
    final month = ref.watch(historyMonthProvider) ?? DateTime(today.year, today.month);
    final selectedDay = ref.watch(selectedEnergyDayProvider) ?? today;
    final entries = ref.watch(energyMonthProvider(month)).value ?? const <EnergyEntry>[];
    final byDay = <DateTime, List<EnergyEntry>>{};
    for (final entry in entries) {
      byDay.putIfAbsent(energyDayOf(entry.recordedAt), () => []).add(entry);
    }
    final averages = <DateTime, int>{
      for (final e in byDay.entries)
        if (DaySummary.of(e.value) case final summary?) e.key: summary.avgEnergy,
    };
    final monthNotifier = ref.read(historyMonthProvider.notifier);
    void shift(int months) => monthNotifier.select(DateTime(month.year, month.month + months));
    final summary = DaySummary.of(byDay[selectedDay] ?? const []);
    final showRow = selectedDay.year == month.year && selectedDay.month == month.month;
    final monthName = DateFormat.MMMM(l.localeName).format(month);
    final capitalized = '${monthName[0].toUpperCase()}${monthName.substring(1)}';

    return Scaffold(
      backgroundColor: p.board,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: capitalized,
              titleSuffix: '${month.year}',
              trailing: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StepButton(
                      key: const ValueKey<String>('month-previous'),
                      icon: IconAsset.chevronLeft,
                      label: l.energy_historyPrevMonth,
                      onPressed: () => shift(-1),
                    ),
                    StepButton(
                      key: const ValueKey<String>('month-next'),
                      icon: IconAsset.chevronRight,
                      label: l.energy_historyNextMonth,
                      onPressed: () => shift(1),
                    ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Space.s20, Space.s4, Space.s20, Space.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EnergyMonthGrid(
                      month: month,
                      averages: averages,
                      today: today,
                      selected: showRow ? selectedDay : null,
                      onSelect: (day) => ref.read(selectedEnergyDayProvider.notifier).select(day),
                    ),
                    if (showRow) ...[
                      const SizedBox(height: Space.s16),
                      GroupedList(
                        children: [
                          ListRow(
                            key: const ValueKey<String>('history-day-row'),
                            leading: const IconTile(IconAsset.bolt),
                            title: dayMonthText(context, selectedDay),
                            subtitle: summary == null
                                ? l.energy_historyNoEntries
                                : l.energy_historySummary(
                                    summary.count,
                                    summary.avgEnergy,
                                    NumberFormat('0.0', l.localeName).format(summary.avgMood),
                                  ),
                            showChevron: true,
                            onTap: () => ShellMenuScope.maybeOf(context)?.openPage?.call('energyDay'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: Space.s12),
                    Row(
                      children: [
                        Container(
                          width: Space.s16,
                          height: Space.s16,
                          decoration: BoxDecoration(color: p.brass, borderRadius: BorderRadius.circular(Radii.chipSmall)),
                        ),
                        const SizedBox(width: Space.s10),
                        Expanded(
                          child: Text(
                            l.energy_historyLegend,
                            style: context.bodyText.bodyMedium?.copyWith(color: p.textDim, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
