import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../calendar/data/calendar_models.dart';
import '../../calendar/services/calendar_service.dart';
import '../../core/board_day.dart';
import '../../core/clock.dart';
import '../../database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../domain/energy_day.dart';
import '../domain/reminder_slots.dart';
import 'energy_notifications.dart';
import 'energy_service.dart';

const String energyChannelId = 'energy_reminders';
const String energyChannelName = 'Energy reminders';
const String energySoundFileName = 'energy_reminder.wav';

/// Plans the Energy_Reminders and hands them to the notification plugin.
///
/// iOS cannot run code when a notification fires, so the slots are computed
/// ahead (the earliest 13) and recomputed on every change that can move them.
class EnergyReminderScheduler {
  EnergyReminderScheduler(
    this._plugin,
    this._service,
    this._calendar,
    this._clock,
    this._loadL10n,
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final EnergyService _service;
  final CalendarService _calendar;
  final Clock _clock;
  final Future<AppLocalizations> Function() _loadL10n;

  /// The slots after now with everything that filters them.
  Future<List<ReminderSlot>> plannedSlots() async {
    final settings = await _service.settings();
    final now = _clock.now();
    final today = todayOf(now);
    final from = boardDayStartOf(today);
    final to = boardDayStartOf(DateTime(today.year, today.month, today.day + 4));
    final entries = await _service.entriesBetween(from, to);
    final newest = await _service.newestWithValues(before: now);
    final sleep = await _service.openSleep();
    final meetings = settings.respectMeetings ? await _meetings(today) : const <MeetingSpan>[];
    return computeReminderSlots(
      settings: settings,
      now: now,
      openSleepStart: sleep?.sleepStart,
      newestValueEntryAt: newest?.recordedAt,
      energyDaysWithValues: {
        for (final entry in entries)
          if (entry.hasValues) energyDayOf(entry.recordedAt),
      },
      meetings: meetings,
    );
  }

  /// The timed Calendar events of today and the next two days as intervals.
  Future<List<MeetingSpan>> _meetings(DateTime today) async {
    final occurrences = await _calendar.occurrencesIn(today, DateTime(today.year, today.month, today.day + 3));
    return [
      for (final o in occurrences)
        if (!o.event.allDay) _interval(o),
    ];
  }

  MeetingSpan _interval(EventOccurrence o) {
    final start = DateTime(o.start.year, o.start.month, o.start.day, 0, o.event.startMinute!);
    final end = DateTime(o.end.year, o.end.month, o.end.day, 0, o.event.endMinute!);
    return (start: start, end: end);
  }

  /// The time of the first planned reminder, or null.
  Future<DateTime?> nextReminder() async => (await plannedSlots()).firstOrNull?.at;

  /// Cancels the Energy_Reminders and schedules the planned ones.
  Future<void> reschedule() async {
    for (var i = 0; i < energyMaxScheduled; i++) {
      await _plugin.cancel(id: energyNotificationIdBase + i);
    }
    final slots = await plannedSlots();
    if (slots.isEmpty) return;
    final l10n = await _loadL10n();
    final last = await _service.lastValuesAt();
    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      final String title;
      final String body;
      if (slot.morning || last == null) {
        title = l10n.energy_notificationMorningTitle;
        body = l10n.energy_notificationMorningBody;
      } else {
        title = l10n.energy_notificationTitle;
        body = l10n.energy_notificationBody(last.energy, DateFormat.Hm().format(last.at));
      }
      final morning = slot.morning || last == null;
      await _plugin.zonedSchedule(
        id: energyNotificationIdBase + i,
        scheduledDate: tz.TZDateTime.from(slot.at, tz.local),
        title: title,
        body: body,
        payload: morning ? energyPayloadMorning : energyPayloadOpen,
        notificationDetails: NotificationDetails(
          android: const AndroidNotificationDetails(
            energyChannelId,
            energyChannelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            sound: energySoundFileName,
            presentAlert: true,
            presentSound: true,
            presentBadge: false,
            threadIdentifier: 'energy',
            categoryIdentifier: morning ? energyMorningCategoryId : energyCategoryId,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Re-reads the device time zone, so slots keep their wall-clock times after a trip.
  Future<void> refreshTimeZone() async {
    try {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Keeps the zone that is set.
    }
  }

  /// Whether the system lets the app show notifications. Platforms without a
  /// permission prompt count as allowed.
  Future<bool> notificationsAllowed() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios == null) return true;
    final options = await ios.checkPermissions();
    return options?.isEnabled ?? true;
  }

  /// Asks for the notification permission; true when it is granted.
  Future<bool> requestPermission() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios == null) return true;
    return await ios.requestPermissions(alert: true, badge: false, sound: true) ?? false;
  }
}

/// Recomputes the reminders when something that moves them changes: an entry,
/// a sleep or a setting, a Calendar event, the App returning to the foreground.
class EnergyReminderTriggers with WidgetsBindingObserver {
  EnergyReminderTriggers(this._db, this._scheduler, {this.debounce = const Duration(milliseconds: 500)});

  final AppDatabase _db;
  final EnergyReminderScheduler _scheduler;
  final Duration debounce;
  StreamSubscription<Object?>? _subscription;
  Timer? _timer;
  bool _started = false;

  /// Plans once now and then on every change.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _scheduler.refreshTimeZone();
    await _scheduler.reschedule();
    _subscription = _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _db.energyEntries,
            _db.energySleeps,
            _db.energySettingsTable,
            _db.calendarEvents,
            _db.calendarSkippedDates,
          ]),
        )
        .listen((_) => request());
    WidgetsBinding.instance.addObserver(this);
  }

  /// Schedules a recompute, merging requests that come within [debounce].
  void request() {
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(_scheduler.reschedule()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    unawaited(() async {
      await _scheduler.refreshTimeZone();
      // The background action writes through its own connection; tell the streams.
      _db.notifyUpdates({});
      await _scheduler.reschedule();
    }());
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _subscription?.cancel();
    if (_started) WidgetsBinding.instance.removeObserver(this);
  }
}
