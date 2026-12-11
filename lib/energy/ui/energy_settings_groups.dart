import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock_provider.dart';
import '../../core/errors.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../ui_kit/common/app_icon.dart';
import '../../ui_kit/common/app_segmented.dart';
import '../../ui_kit/common/settings_group.dart';
import '../../ui_kit/common/snackbar_host.dart';
import '../../ui_kit/layout/grouped_list.dart';
import '../data/energy_models.dart';
import '../domain/energy_csv.dart';
import '../services/energy_providers.dart';

/// The two Energy groups of the Settings page: the reminders and the data.
class EnergySettingsGroups extends ConsumerWidget {
  const EnergySettingsGroups({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(label: l.energy_settingsReminders, child: const _RemindersGroup()),
        const SizedBox(height: Space.s24),
        SettingsGroup(label: l.energy_settingsData, child: const _DataGroup()),
        Padding(
          padding: const EdgeInsets.only(top: Space.s8),
          child: Text(
            l.energy_settingsDataHint,
            style: context.bodyText.bodyMedium?.copyWith(color: context.palette.textFaint),
          ),
        ),
      ],
    );
  }
}

class _RemindersGroup extends ConsumerWidget {
  const _RemindersGroup();

  String _minutes(BuildContext context, int minutes) {
    final h = minutes ~/ 60;
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _update(BuildContext context, WidgetRef ref, EnergySettings next) async {
    try {
      await ref.read(energyServiceProvider).updateSettings(next);
    } on DomainError catch (error) {
      if (context.mounted && error is InvalidWindowError) {
        showAppSnack(context, AppLocalizations.of(context).energy_errorWindow);
      }
    }
  }

  Future<void> _toggleReminders(BuildContext context, WidgetRef ref, EnergySettings settings, bool on) async {
    await _update(context, ref, settings.copyWith(remindersEnabled: on));
    if (on) {
      final scheduler = ref.read(energySchedulerProvider);
      if (!await scheduler.notificationsAllowed()) await scheduler.requestPermission();
      ref.invalidate(notificationsAllowedProvider);
    }
  }

  Future<void> _pickWindow(BuildContext context, WidgetRef ref, EnergySettings settings) async {
    final l = AppLocalizations.of(context);
    final start = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.windowStartMinutes ~/ 60, minute: settings.windowStartMinutes % 60),
      helpText: l.energy_settingsWindowStart,
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.windowEndMinutes ~/ 60, minute: settings.windowEndMinutes % 60),
      helpText: l.energy_settingsWindowEnd,
    );
    if (end == null || !context.mounted) return;
    await _update(
      context,
      ref,
      settings.copyWith(
        windowStartMinutes: start.hour * 60 + start.minute,
        windowEndMinutes: end.hour * 60 + end.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(energySettingsProvider).value ?? EnergySettings.defaults;
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final p = context.palette;
    return GroupedList(
      children: [
        ListRow(
          key: const ValueKey<String>('energy-reminders-row'),
          leading: const IconTile(IconAsset.bell),
          title: l.energy_settingsRemindersRow,
          subtitle: settings.remindersEnabled && !allowed ? l.energy_notificationsDenied : null,
          subtitleColor: p.destructiveText,
          trailing: Switch(
            key: const ValueKey<String>('energy-reminders-switch'),
            value: settings.remindersEnabled,
            onChanged: (on) => _toggleReminders(context, ref, settings, on),
          ),
        ),
        ListRow(
          key: const ValueKey<String>('energy-window-row'),
          leading: const IconTile(IconAsset.clock),
          title: l.energy_settingsWindow,
          value: '${_minutes(context, settings.windowStartMinutes)} – ${_minutes(context, settings.windowEndMinutes)}',
          showChevron: true,
          onTap: () => _pickWindow(context, ref, settings),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.s16, vertical: Space.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.energy_settingsInterval, style: context.bodyText.titleMedium),
              const SizedBox(height: Space.s8),
              AppSegmented<int>(
                key: const ValueKey<String>('energy-interval'),
                options: [
                  SegmentedOption(value: 30, label: l.energy_interval30),
                  SegmentedOption(value: 45, label: l.energy_interval45),
                  SegmentedOption(value: 60, label: l.energy_interval60),
                  SegmentedOption(value: 90, label: l.energy_interval90),
                  SegmentedOption(value: 120, label: l.energy_interval120),
                ],
                selected: settings.intervalMinutes,
                onChanged: (v) => _update(context, ref, settings.copyWith(intervalMinutes: v)),
              ),
            ],
          ),
        ),
        ListRow(
          leading: const IconTile(IconAsset.calendar),
          title: l.energy_settingsMeetings,
          subtitle: l.energy_settingsMeetingsSub,
          trailing: Switch(
            key: const ValueKey<String>('energy-meetings-switch'),
            value: settings.respectMeetings,
            onChanged: (on) => _update(context, ref, settings.copyWith(respectMeetings: on)),
          ),
        ),
        ListRow(
          key: const ValueKey<String>('energy-sound-row'),
          leading: const IconTile(IconAsset.bell),
          title: l.energy_settingsSound,
          value: l.energy_soundName,
          showChevron: true,
          onTap: () => ref.read(energySoundPreviewProvider)(),
        ),
      ],
    );
  }
}

class _DataGroup extends ConsumerStatefulWidget {
  const _DataGroup();

  @override
  ConsumerState<_DataGroup> createState() => _DataGroupState();
}

class _DataGroupState extends ConsumerState<_DataGroup> {
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busy = true);
    try {
      final entries = await ref.read(energyServiceProvider).allEntries();
      if (entries.isEmpty) {
        if (mounted) showAppSnack(context, l.energy_exportEmpty);
        return;
      }
      final now = ref.read(clockProvider).now();
      final date =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      await ref.read(energyCsvSharerProvider)('daylog-energie-$date.csv', buildEnergyCsv(entries), origin);
    } catch (_) {
      if (mounted) showAppSnack(context, l.energy_exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GroupedList(
      children: [
        ListRow(
          key: const ValueKey<String>('energy-export-row'),
          leading: const IconTile(IconAsset.download),
          title: l.energy_settingsExport,
          subtitle: l.energy_settingsExportSub,
          showChevron: true,
          onTap: _busy ? null : _export,
        ),
      ],
    );
  }
}
