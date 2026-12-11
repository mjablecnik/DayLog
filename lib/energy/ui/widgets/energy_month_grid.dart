import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/controls/choice_chip.dart' show tintFill;

Key monthDayKey(DateTime day) => ValueKey<String>('month-day-${day.year}-${day.month}-${day.day}');

/// A month of weeks starting on Monday. A day with entries is a raised cell
/// with a bar whose length and strength follow its average energy; today is
/// outlined and the selected day is filled with the accent colour.
class EnergyMonthGrid extends StatelessWidget {
  const EnergyMonthGrid({
    super.key,
    required this.month,
    required this.averages,
    required this.today,
    required this.selected,
    required this.onSelect,
  });

  /// The first day of the month shown.
  final DateTime month;

  /// The average energy of each day with entries, keyed by the date.
  final Map<DateTime, int> averages;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  /// The Mondays of the weeks that cover [month].
  static List<DateTime> weekStarts(DateTime month) {
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    var start = DateTime(first.year, first.month, first.day - (first.weekday - 1));
    final weeks = <DateTime>[];
    while (!start.isAfter(last)) {
      weeks.add(start);
      start = DateTime(start.year, start.month, start.day + 7);
    }
    return weeks;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final symbols = DateFormat.E(l.localeName);
    final monday = DateTime(2024, 1, 1);
    return Container(
      key: const ValueKey<String>('month-grid'),
      padding: const EdgeInsets.all(Space.s8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.tile),
        border: Border.all(color: p.boardLine, width: Metrics.hairline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.s8),
                    child: Text(
                      symbols.format(DateTime(monday.year, monday.month, monday.day + i)).toUpperCase(),
                      textAlign: TextAlign.center,
                      style: context.bodyText.labelSmall?.copyWith(color: p.textFaint),
                    ),
                  ),
                ),
            ],
          ),
          for (final week in weekStarts(month))
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _cell(context, DateTime(week.year, week.month, week.day + i))),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime day) {
    final p = context.palette;
    final inMonth = day.month == month.month;
    final average = averages[day];
    final isToday = day == today;
    final isSelected = selected == day;
    final text = context.bodyText;
    final Color numberColor = isSelected
        ? p.inkOnBrass
        : inMonth
        ? (average != null ? p.text : p.textDim)
        : p.textFaint.withValues(alpha: 0.5);
    return Semantics(
      button: inMonth,
      selected: isSelected,
      label: '${day.day}',
      excludeSemantics: true,
      onTap: inMonth ? () => onSelect(day) : null,
      child: GestureDetector(
        key: monthDayKey(day),
        behavior: HitTestBehavior.opaque,
        onTap: inMonth ? () => onSelect(day) : null,
        child: Padding(
          padding: const EdgeInsets.all(Space.s2),
          child: Container(
            height: Metrics.touchTarget + Space.s8,
            decoration: BoxDecoration(
              color: isSelected
                  ? p.brass
                  : average != null && inMonth
                  ? tintFill(p.text, p.card, 0.04)
                  : null,
              borderRadius: BorderRadius.circular(Radii.control),
              border: isSelected
                  ? null
                  : isToday
                  ? Border.all(color: p.brass, width: Metrics.focusBorder)
                  : average != null && inMonth
                  ? Border.all(color: p.boardLine, width: Metrics.hairline)
                  : null,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxBar = constraints.maxWidth - Space.s20;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${day.day}',
                      style: text.titleMedium?.copyWith(color: numberColor, fontWeight: average != null ? FontWeight.w700 : FontWeight.w500),
                    ),
                    if (average != null && inMonth) ...[
                      const SizedBox(height: Space.s4),
                      Container(
                        height: Space.s4,
                        width: Space.s10 + (maxBar - Space.s10) * average / 100,
                        decoration: BoxDecoration(
                          color: (isSelected ? p.inkOnBrass : p.brass).withValues(alpha: 0.35 + 0.65 * average / 100),
                          borderRadius: BorderRadius.circular(Radii.pill),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
