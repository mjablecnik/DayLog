import 'package:daylog/core/clock_provider.dart';
import 'package:daylog/database/app_database.dart';
import 'package:daylog/database/providers.dart';
import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_notifications.dart';
import 'package:daylog/energy/services/energy_providers.dart';
import 'package:daylog/energy/services/energy_reminder_scheduler.dart';
import 'package:daylog/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/fixed_clock.dart';
import '../helpers.dart';
import '../../helpers/test_database.dart';

void main() {
  tz_data.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Europe/Prague'));

  late AppDatabase db;
  late FixedClock clock;
  late FakeNotificationPlugin plugin;
  late ProviderContainer container;
  late EnergyReminderScheduler scheduler;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = createTestDatabase();
    clock = FixedClock(DateTime(2026, 12, 11, 17, 32));
    plugin = FakeNotificationPlugin();
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock),
      energyNotificationPluginProvider.overrideWithValue(plugin),
      energyL10nLoaderProvider.overrideWithValue(() async => lookupAppLocalizations(const Locale('en'))),
    ]);
    scheduler = container.read(energySchedulerProvider);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> check(DateTime at, {int energy = 66, int mood = 4}) => container
      .read(energyServiceProvider)
      .create(EntryDraft(kind: EntryKind.check, recordedAt: at, energy: energy, mood: mood));

  test('plans hourly slots with the Energy sound, thread and morning category when the day has no entry', () async {
    await scheduler.reschedule();
    expect(plugin.scheduled, hasLength(13));
    expect(plugin.scheduled.map((s) => s.id), [for (var i = 0; i < 13; i++) energyNotificationIdBase + i]);
    final first = plugin.scheduled.first;
    expect(first.at, DateTime(2026, 12, 11, 18));
    expect(first.title, 'Good morning');
    expect(first.body, 'How did you sleep? Add a morning entry.');
    expect(first.payload, energyPayloadMorning);
    expect(first.ios.sound, 'energy_reminder.wav');
    expect(first.ios.threadIdentifier, 'energy');
    expect(first.ios.categoryIdentifier, energyMorningCategoryId);
    expect(plugin.scheduled.map((s) => s.at.hour).take(5), [18, 19, 20, 21, 8]);
  });

  test('with an entry today the reminder asks how it changed and offers both actions', () async {
    await check(DateTime(2026, 12, 11, 17, 0));
    await scheduler.reschedule();
    final first = plugin.scheduled.first;
    expect(first.title, 'How do you feel now?');
    expect(first.body, 'Last 66 % (17:00). What changed?');
    expect(first.payload, energyPayloadOpen);
    expect(first.ios.categoryIdentifier, energyCategoryId);
    // The next morning has no entry yet.
    final tomorrow = plugin.scheduled.firstWhere((s) => s.at.day == 12);
    expect(tomorrow.ios.categoryIdentifier, energyMorningCategoryId);
  });

  test('a reminder 10 minutes after an entry is dropped', () async {
    clock.set(DateTime(2026, 12, 11, 17, 55));
    await check(DateTime(2026, 12, 11, 17, 55));
    await scheduler.reschedule();
    expect(plugin.scheduled.first.at, DateTime(2026, 12, 11, 19));
  });

  test('nothing is scheduled while reminders are off, and the old ones are cancelled', () async {
    await scheduler.reschedule();
    expect(plugin.scheduled, isNotEmpty);
    final service = container.read(energyServiceProvider);
    await service.updateSettings(EnergySettings.defaults.copyWith(remindersEnabled: false));
    await scheduler.reschedule();
    expect(plugin.scheduled, isEmpty);
    expect(plugin.cancelled.toSet(), {for (var i = 0; i < 13; i++) energyNotificationIdBase + i});
  });

  test('an open sleep silences the evening: the first reminder is at the window start, morning variant', () async {
    await container.read(energyServiceProvider).goToSleep(DateTime(2026, 12, 11, 17, 20));
    await scheduler.reschedule();
    expect(plugin.scheduled.first.at, DateTime(2026, 12, 12, 8));
    expect(plugin.scheduled.first.ios.categoryIdentifier, energyMorningCategoryId);
    expect(await scheduler.nextReminder(), DateTime(2026, 12, 12, 8));
  });

  test('a timed Calendar event drops the slot inside it, an all-day one does not', () async {
    await db.customStatement(
      "INSERT INTO calendar_events(name,event_type,start_date,end_date,start_minute,end_minute,created_at,updated_at) VALUES ('Meeting','meeting','2026-12-11','2026-12-11',1110,1170,0,0), ('Holiday','publicHoliday','2026-12-11','2026-12-11',NULL,NULL,0,0)",
    );
    await scheduler.reschedule();
    final hours = plugin.scheduled.where((s) => s.at.day == 11).map((s) => s.at.hour).toList();
    // 18:30-19:30 swallows 19:00 only.
    expect(hours, [18, 20, 21]);
    final service = container.read(energyServiceProvider);
    await service.updateSettings(EnergySettings.defaults.copyWith(respectMeetings: false));
    await scheduler.reschedule();
    expect(plugin.scheduled.where((s) => s.at.day == 11).map((s) => s.at.hour), [18, 19, 20, 21]);
  });

  test('the notification ids stay in their own range, away from the timer and the recurring reminders', () async {
    await scheduler.reschedule();
    for (final s in plugin.scheduled) {
      expect(s.id, inInclusiveRange(energyNotificationIdBase, energyNotificationIdBase + 12));
      expect(s.id, isNot(1001));
      // The highest id a thousand Recurring_Reminders with 100 slots each could reach.
      expect(s.id, greaterThan(2000 + 1000 * 100 + 99));
    }
  });

  test('an entry, a setting and a Calendar change reschedule once after the debounce', () async {
    final triggers = EnergyReminderTriggers(db, scheduler, debounce: const Duration(milliseconds: 20));
    await triggers.start();
    expect(plugin.scheduled.first.at, DateTime(2026, 12, 11, 18));
    clock.set(DateTime(2026, 12, 11, 17, 56));
    await check(DateTime(2026, 12, 11, 17, 56));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(plugin.scheduled.first.at, DateTime(2026, 12, 11, 19));
    await container.read(energyServiceProvider).updateSettings(EnergySettings.defaults.copyWith(intervalMinutes: 30));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(plugin.scheduled.take(3).map((s) => s.at), [DateTime(2026, 12, 11, 18, 30), DateTime(2026, 12, 11, 19), DateTime(2026, 12, 11, 19, 30)].skip(0));
    await triggers.dispose();
  });

  group('notification router', () {
    NotificationResponse response({String? actionId, String payload = energyPayloadOpen}) => NotificationResponse(
      notificationResponseType: actionId == null ? NotificationResponseType.selectedNotification : NotificationResponseType.selectedNotificationAction,
      actionId: actionId,
      payload: payload,
    );

    test('Beze změny saves a check with the last values and the time of the action', () async {
      await check(DateTime(2026, 12, 11, 12));
      clock.set(DateTime(2026, 12, 11, 17, 40));
      await EnergyNotificationRouter(container).handle(response(actionId: energyActionUnchanged));
      final entries = await container.read(energyServiceProvider).allEntries();
      expect(entries, hasLength(2));
      expect((entries.last.energy, entries.last.mood), (66, 4));
      expect(entries.last.recordedAt, clock.now());
      expect(container.read(pendingEnergyOpenProvider), isFalse);
    });

    test('a tap or Zapsat creates no entry and asks the Shell to open the form, also across a restart', () async {
      for (final actionId in [null, energyActionOpen]) {
        container.read(pendingEnergyOpenProvider.notifier).clear();
        await EnergyNotificationRouter(container).handle(response(actionId: actionId));
        expect(container.read(pendingEnergyOpenProvider), isTrue);
      }
      expect(await container.read(energyServiceProvider).allEntries(), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(energyPendingOpenKey), isTrue);
      container.read(pendingEnergyOpenProvider.notifier).clear();
      await EnergyNotificationRouter(container).restorePending();
      expect(container.read(pendingEnergyOpenProvider), isTrue);
      expect(prefs.getBool(energyPendingOpenKey), isNull);
    });

    test('a response of another feature is ignored', () async {
      await EnergyNotificationRouter(container).handle(response(payload: 'recurring_reminder:3'));
      expect(container.read(pendingEnergyOpenProvider), isFalse);
      expect(await container.read(energyServiceProvider).allEntries(), isEmpty);
    });

    test('Beze změny without any history saves nothing', () async {
      await EnergyNotificationRouter(container).handle(response(actionId: energyActionUnchanged));
      expect(await container.read(energyServiceProvider).allEntries(), isEmpty);
    });

    test('the categories offer Beze změny and Zapsat, or only Zapsat in the morning', () {
      final categories = energyCategories(lookupAppLocalizations(const Locale('cs')));
      final normal = categories.firstWhere((c) => c.identifier == energyCategoryId);
      final morning = categories.firstWhere((c) => c.identifier == energyMorningCategoryId);
      expect(normal.actions.map((a) => a.title), ['Beze změny', 'Zapsat']);
      expect(morning.actions.map((a) => a.title), ['Zapsat']);
      expect(normal.actions.first.options, isNot(contains(DarwinNotificationActionOption.foreground)));
      expect(normal.actions.last.options, contains(DarwinNotificationActionOption.foreground));
    });
  });
}
