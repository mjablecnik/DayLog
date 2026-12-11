import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/common/menu_button.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/layout/app_header.dart';
import '../../../ui_kit/layout/grouped_list.dart';
import '../../data/energy_models.dart';
import '../../domain/energy_day.dart';
import '../../domain/day_summary.dart';
import '../../domain/sleep_math.dart';
import '../../services/energy_providers.dart';
import '../sheets/entry_flow.dart';
import '../sheets/sleep_dialog.dart';
import '../widgets/energy_format.dart';
import '../widgets/last_state_card.dart';
import '../widgets/time_chip.dart';

/// The Záznam page, the home of the Energy module: the last state, the next
/// reminder and the actions within thumb reach above the module bar.
class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key});

  static const nightKey = ValueKey<String>('night-card');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final now = ref.watch(energyNowProvider).value ?? ref.watch(clockProvider).now();
    final sleep = ref.watch(openSleepProvider).value;
    final newest = ref.watch(newestEntryProvider).value;
    final asleep = sleep != null && sleep.isOpen;
    return Scaffold(
      backgroundColor: p.board,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(title: l.energy_recordTitle, subtitle: fullDateText(context, now)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: Space.s20, vertical: Space.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (asleep)
                      _NightCard(start: sleep.sleepStart!)
                    else if (newest == null)
                      EmptyStateCard(
                        icon: IconAsset.bolt,
                        title: l.energy_emptyCardTitle,
                        body: l.energy_emptyCardBody,
                      )
                    else
                      LastStateCard(entry: newest, now: now),
                    const SizedBox(height: Space.s16),
                    asleep ? const _MutedRow() : _InfoRows(now: now),
                  ],
                ),
              ),
            ),
            _Actions(asleep: asleep),
          ],
        ),
      ),
    );
  }
}

class _NightCard extends ConsumerWidget {
  const _NightCard({required this.start});

  final DateTime start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      key: RecordScreen.nightKey,
      padding: const EdgeInsets.all(Space.s24),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.tile),
        border: Border.all(color: p.boardLine, width: Metrics.hairline),
      ),
      child: Column(
        children: [
          IconTile(IconAsset.moon, size: Metrics.dialogIcon + Space.s16),
          const SizedBox(height: Space.s16),
          Text(l.energy_nightTitle, style: context.displayText.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Space.s8),
          Text(
            l.energy_nightBody(timeText(context, start)),
            textAlign: TextAlign.center,
            style: context.bodyText.bodyLarge?.copyWith(color: p.textDim),
          ),
          const SizedBox(height: Space.s8),
          TimeChip(
            key: const ValueKey<String>('night-chip'),
            time: start,
            label: l.energy_nightChange(timeText(context, start)),
            semanticLabel: l.energy_sleepStartChip,
            resolve: (picked) => latestBefore(ref.read(clockProvider).now(), picked),
            onChanged: (t) => ref.read(energyServiceProvider).goToSleep(t),
          ),
        ],
      ),
    );
  }
}

class _MutedRow extends StatelessWidget {
  const _MutedRow();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GroupedList(
      children: [
        ListRow(
          leading: const IconTile(IconAsset.bell),
          title: l.energy_remindersMuted,
          subtitle: l.energy_remindersMutedSub,
        ),
      ],
    );
  }
}

class _InfoRows extends ConsumerWidget {
  const _InfoRows({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(energySettingsProvider).value ?? EnergySettings.defaults;
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final next = ref.watch(nextReminderProvider).value;
    final today = energyDayOf(now);
    final entries = ref.watch(energyDayProvider(today)).value ?? const <EnergyEntry>[];
    final summary = DaySummary.of(entries);
    final sleep = entries.where((e) => e.sleep?.wakeTime != null).map((e) => e.sleep!).firstOrNull;
    final sleepLen = sleep == null ? null : sleepLength(sleep.sleepStart, sleep.wakeTime!);

    String reminderTitle;
    String? reminderSub;
    if (!settings.remindersEnabled) {
      reminderTitle = l.energy_remindersOff;
    } else if (!allowed) {
      reminderTitle = l.energy_notificationsDenied;
    } else if (next == null) {
      reminderTitle = l.energy_noNextReminder;
    } else {
      reminderTitle = l.energy_nextReminder(timeText(context, next));
      reminderSub = l.energy_windowSummary(
        settings.intervalMinutes == 60
            ? l.energy_intervalEveryHour
            : l.energy_intervalEveryMinutes(settings.intervalMinutes),
        _minutesText(context, settings.windowStartMinutes),
        _minutesText(context, settings.windowEndMinutes),
      );
    }
    return GroupedList(
      children: [
        ListRow(
          key: const ValueKey<String>('next-reminder-row'),
          leading: const IconTile(IconAsset.bell),
          title: reminderTitle,
          subtitle: reminderSub,
        ),
        ListRow(
          key: const ValueKey<String>('today-row'),
          leading: const IconTile(IconAsset.calendar),
          title: summary == null ? l.energy_todayRowEmpty : l.energy_todayRow(summary.count, summary.avgEnergy),
          subtitle: sleepLen == null ? null : l.energy_todaySleep(durationText(l, sleepLen)),
          showChevron: true,
          onTap: () {
            ref.read(selectedEnergyDayProvider.notifier).select(null);
            ShellMenuScope.maybeOf(context)?.openPage?.call('energyDay');
          },
        ),
      ],
    );
  }

  String _minutesText(BuildContext context, int minutes) =>
      timeText(context, DateTime(2000, 1, 1, 0, minutes));
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.asleep});

  final bool asleep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider).now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.s20, Space.s8, Space.s20, Space.s12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton.tonal(
                  key: const ValueKey<String>('note-button'),
                  label: l.energy_note,
                  icon: IconAsset.edit,
                  onPressed: () => openNewNote(context, ref, snackClearance: recordSnackClearance),
                ),
              ),
              const SizedBox(width: Space.s12),
              Expanded(
                child: asleep
                    ? AppButton.tonal(
                        key: const ValueKey<String>('cancel-sleep-button'),
                        label: l.energy_cancelSleep,
                        icon: IconAsset.close,
                        onPressed: () => ref.read(energyServiceProvider).cancelSleep(),
                      )
                    : AppButton.tonal(
                        key: const ValueKey<String>('sleep-button'),
                        label: l.energy_goToSleep,
                        icon: IconAsset.moon,
                        onPressed: () async {
                          final start = await showSleepDialog(context, initial: now);
                          if (start != null) await ref.read(energyServiceProvider).goToSleep(start);
                        },
                      ),
              ),
            ],
          ),
          const SizedBox(height: Space.s12),
          asleep
              ? AppButton.primary(
                  key: const ValueKey<String>('wake-button'),
                  label: l.energy_wakeUp,
                  icon: IconAsset.sun,
                  onPressed: () => openMorning(context, ref, snackClearance: recordSnackClearance),
                )
              : AppButton.primary(
                  key: const ValueKey<String>('new-entry-button'),
                  label: l.energy_newEntry,
                  icon: IconAsset.plus,
                  onPressed: () => openNewEntry(context, ref, snackClearance: recordSnackClearance),
                ),
        ],
      ),
    );
  }
}
