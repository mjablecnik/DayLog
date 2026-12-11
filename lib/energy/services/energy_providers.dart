import 'dart:async';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show BuildContext, TimeOfDay, showTimePicker;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../calendar/services/calendar_providers.dart';
import '../../core/board_day.dart';
import '../../core/clock_provider.dart';
import '../../database/providers.dart';
import '../../l10n/app_localizations.dart';
import '../data/energy_models.dart';
import '../domain/reminder_slots.dart' show MeetingSpan;
import 'energy_reminder_scheduler.dart';
import 'energy_service.dart';

final energyServiceProvider = Provider<EnergyService>(
  (ref) => EnergyService(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// The shared notification plugin. `lib/startup.dart` overrides it, so this
/// feature never imports the time tracking feature that owns the plugin.
final energyNotificationPluginProvider = Provider<FlutterLocalNotificationsPlugin>(
  (ref) => throw UnimplementedError('energyNotificationPluginProvider is not overridden'),
);

/// Loads the localizations of the app language; overridden by `lib/startup.dart`.
final energyL10nLoaderProvider = Provider<Future<AppLocalizations> Function()>(
  (ref) => throw UnimplementedError('energyL10nLoaderProvider is not overridden'),
);

final energySchedulerProvider = Provider<EnergyReminderScheduler>(
  (ref) => EnergyReminderScheduler(
    ref.watch(energyNotificationPluginProvider),
    ref.watch(energyServiceProvider),
    ref.watch(calendarServiceProvider),
    ref.watch(clockProvider),
    ref.watch(energyL10nLoaderProvider),
  ),
);

final energySettingsProvider = StreamProvider<EnergySettings>(
  (ref) => ref.watch(energyServiceProvider).watchSettings(),
);

/// The current time, refreshed every minute: "25 min ago" and the day change follow it.
final energyNowProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<DateTime>();
  controller.add(clock.now());
  final timer = Timer.periodic(const Duration(minutes: 1), (_) => controller.add(clock.now()));
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

/// The Energy_Day of now.
final energyTodayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(energyNowProvider).value ?? ref.watch(clockProvider).now();
  return todayOf(now);
});

/// The Entries of one Energy_Day, oldest first.
final energyDayProvider = StreamProvider.family<List<EnergyEntry>, DateTime>(
  (ref, day) => ref.watch(energyServiceProvider).watchDay(day),
);

/// The Entries of one calendar month, for the history grid.
final energyMonthProvider = StreamProvider.family<List<EnergyEntry>, DateTime>((ref, month) {
  final first = DateTime(month.year, month.month);
  final last = DateTime(month.year, month.month + 1, 0);
  return ref.watch(energyServiceProvider).watchRange(first, last);
});

final newestEntryProvider = StreamProvider<EnergyEntry?>(
  (ref) => ref.watch(energyServiceProvider).watchNewestWithValues(),
);

final openSleepProvider = StreamProvider<SleepRecord?>(
  (ref) => ref.watch(energyServiceProvider).watchOpenSleep(),
);

/// The time of the next Energy_Reminder, or null when none is planned.
final nextReminderProvider = FutureProvider<DateTime?>((ref) async {
  // Everything the plan depends on, so the row follows it.
  ref.watch(energySettingsProvider);
  ref.watch(newestEntryProvider);
  ref.watch(openSleepProvider);
  ref.watch(energyNowProvider);
  try {
    return await ref.watch(energySchedulerProvider).nextReminder();
  } on UnimplementedError {
    // No notification plugin (tests, platforms without one): no reminder is planned.
    return null;
  }
});

/// Whether the system lets the app show notifications; null while unknown.
final notificationsAllowedProvider = FutureProvider<bool>((ref) async {
  try {
    return await ref.watch(energySchedulerProvider).notificationsAllowed();
  } on UnimplementedError {
    return true;
  }
});

/// The Energy_Day shown by the Day_Page, null for today.
final selectedEnergyDayProvider = NotifierProvider<SelectedEnergyDay, DateTime?>(SelectedEnergyDay.new);

class SelectedEnergyDay extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void select(DateTime? day) => state = day;
}

/// The month shown by the Energy_History_Page, null for the month of today.
final historyMonthProvider = NotifierProvider<HistoryMonth, DateTime?>(HistoryMonth.new);

class HistoryMonth extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void select(DateTime? month) => state = month;
}

/// True while an Energy_Reminder asked to open the entry form; the Shell consumes it.
final pendingEnergyOpenProvider = NotifierProvider<PendingEnergyOpen, bool>(PendingEnergyOpen.new);

class PendingEnergyOpen extends Notifier<bool> {
  @override
  bool build() => false;

  @visibleForTesting
  void set(bool value) => state = value;

  void request() => state = true;

  void clear() => state = false;
}

/// The timed Calendar events of one Energy_Day, for the shaded bands of the chart.
final energyMeetingsProvider = StreamProvider.family<List<MeetingSpan>, DateTime>((ref, day) {
  return ref.watch(calendarServiceProvider).watchRange(day, DateTime(day.year, day.month, day.day + 1)).map(
    (occurrences) => [
      for (final o in occurrences)
        if (!o.event.allDay)
          (
            start: DateTime(o.start.year, o.start.month, o.start.day, 0, o.event.startMinute!),
            end: DateTime(o.end.year, o.end.month, o.end.day, 0, o.event.endMinute!),
          ),
    ],
  );
});

/// Plays the reminder sound once, for the preview in Settings.
final energySoundPreviewProvider = Provider<Future<void> Function()>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return () => player.play(AssetSource('sounds/energy_reminder.wav'));
});

/// Writes [content] to a file called [fileName] and opens the share sheet with it.
typedef CsvSharer = Future<void> Function(String fileName, String content, Rect? origin);

final energyCsvSharerProvider = Provider<CsvSharer>(
  (ref) => (fileName, content, origin) async {
    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, fileName));
    await file.writeAsString(content, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin));
  },
);

/// Asks for a time of day. The default opens the system time picker; tests replace it.
typedef TimePick = Future<TimeOfDay?> Function(BuildContext context, TimeOfDay initial, String help);

final energyTimePickProvider = Provider<TimePick>(
  (ref) => (context, initial, help) => showTimePicker(context: context, initialTime: initial, helpText: help),
);
