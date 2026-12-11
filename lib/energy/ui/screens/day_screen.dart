import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock_provider.dart';
import '../../../core/event_type.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/controls/step_button.dart';
import '../../../ui_kit/layout/app_header.dart';
import '../../../ui_kit/layout/header_action.dart';
import '../../data/energy_models.dart';
import '../../domain/day_summary.dart';
import '../../domain/reminder_slots.dart' show MeetingSpan;
import '../../domain/sleep_math.dart';
import '../../services/energy_providers.dart';
import '../sheets/entry_flow.dart';
import '../widgets/day_summary_tiles.dart';
import '../widgets/energy_chart.dart';
import '../widgets/energy_format.dart';
import '../widgets/entry_list.dart';
import '../widgets/last_state_card.dart';

/// The Den page: the summary, the chart and the entries of one Energy_Day,
/// today by default, with buttons to step through the days.
class DayScreen extends ConsumerWidget {
  const DayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final today = ref.watch(energyTodayProvider);
    final day = ref.watch(selectedEnergyDayProvider) ?? today;
    final isToday = day == today;
    final entries = ref.watch(energyDayProvider(day)).value ?? const <EnergyEntry>[];
    final meetings = ref.watch(energyMeetingsProvider(day)).value ?? const [];
    final summary = DaySummary.of(entries);
    final selected = ref.read(selectedEnergyDayProvider.notifier);
    final now = ref.watch(clockProvider).now();

    void step(int days) => selected.select(DateTime(day.year, day.month, day.day + days));
    void add() => openNewEntry(context, ref, at: formTimeFor(now, day), forceEntry: true);

    final sleep = entries.where((e) => e.sleep?.wakeTime != null).map((e) => e.sleep!).firstOrNull;
    final sleepLen = sleep == null ? null : sleepLength(sleep.sleepStart, sleep.wakeTime!);

    return Scaffold(
      backgroundColor: p.board,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: isToday ? l.energy_dayToday : weekdayText(context, day),
              subtitle: fullDateText(context, day),
              trailing: [
                HeaderAction(icon: IconAsset.plus, semanticLabel: l.energy_addEntry, onPressed: add),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StepButton(
                      key: const ValueKey<String>('day-previous'),
                      icon: IconAsset.chevronLeft,
                      label: l.energy_prevDay,
                      onPressed: () => step(-1),
                    ),
                    StepButton(
                      key: const ValueKey<String>('day-next'),
                      icon: IconAsset.chevronRight,
                      label: l.energy_nextDay,
                      onPressed: isToday ? null : () => step(1),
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
                    if (summary == null)
                      EmptyStateCard(
                        icon: IconAsset.bolt,
                        title: l.energy_dayEmptyTitle,
                        body: l.energy_dayEmptyBody,
                        child: AppButton.primary(
                          key: const ValueKey<String>('day-empty-add'),
                          label: l.energy_addEntry,
                          icon: IconAsset.plus,
                          onPressed: add,
                        ),
                      )
                    else ...[
                      DaySummaryTiles(summary: summary),
                      if (sleep != null) ...[
                        const SizedBox(height: Space.s12),
                        _SleepLine(sleep: sleep, length: sleepLen),
                      ],
                    ],
                    const SizedBox(height: Space.s12),
                    _ChartCard(day: day, entries: entries, meetings: meetings, valued: summary?.count ?? 0),
                    if (summary != null && summary.count < 4)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.s12),
                        child: Text(
                          l.energy_fewEntriesHint(summary.count),
                          key: const ValueKey<String>('few-entries-hint'),
                          textAlign: TextAlign.center,
                          style: context.bodyText.bodyMedium?.copyWith(color: p.textFaint),
                        ),
                      ),
                    if (entries.isNotEmpty) ...[
                      const SizedBox(height: Space.s16),
                      EntryList(entries: entries),
                    ],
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

class _SleepLine extends StatelessWidget {
  const _SleepLine({required this.sleep, required this.length});

  final SleepRecord sleep;
  final Duration? length;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final quality = sleep.quality ?? 0;
    final text = length == null
        ? l.energy_sleepLineUnknown(quality, sleep.nightWakeups)
        : l.energy_sleepLine(durationText(l, length!), quality, sleep.nightWakeups);
    final bold = length == null ? '' : durationText(l, length!);
    return Container(
      key: const ValueKey<String>('sleep-line'),
      padding: const EdgeInsets.symmetric(horizontal: Space.s16, vertical: Space.s14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.group),
        border: Border.all(color: p.boardLine, width: Metrics.hairline),
      ),
      child: Row(
        children: [
          AppIcon(IconAsset.moon, size: Metrics.iconSize + Space.s4, color: p.brassText),
          const SizedBox(width: Space.s12),
          Expanded(
            child: Semantics(
              label: l.energy_sleepSemantic,
              value: text,
              excludeSemantics: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: bold,
                      style: context.bodyText.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: bold.isEmpty ? text : text.substring(bold.length)),
                  ],
                ),
                style: context.bodyText.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.day, required this.entries, required this.meetings, required this.valued});

  final DateTime day;
  final List<EnergyEntry> entries;
  final List<MeetingSpan> meetings;
  final int valued;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    return Opacity(
      opacity: valued == 0 ? 0.45 : 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(Space.s8, Space.s8, Space.s8, Space.s12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(Radii.tile),
          border: Border.all(color: p.boardLine, width: Metrics.hairline),
        ),
        child: Column(
          children: [
            EnergyChart(day: day, entries: entries, meetings: meetings),
            Wrap(
              spacing: Space.s16,
              runSpacing: Space.s4,
              alignment: WrapAlignment.center,
              children: [
                _Legend(color: p.brass, label: l.energy_legendEnergy),
                _Legend(color: p.mood, label: l.energy_legendMood),
                _Legend(color: p.eventColor(EventType.meeting), label: l.energy_legendMeeting),
                _Legend(color: p.brass.withValues(alpha: 0.6), label: l.energy_legendNote),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: Space.s12,
        height: Space.s12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Radii.chipSmall)),
      ),
      const SizedBox(width: Space.s6),
      Text(label, style: context.bodyText.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
    ],
  );
}
