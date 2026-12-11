import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'calendar/data/calendar_filter_store.dart';
import 'energy/services/energy_notifications.dart';
import 'energy/services/energy_providers.dart';
import 'energy/services/energy_reminder_scheduler.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'calendar/services/calendar_providers.dart';
import 'core/clock.dart';
import 'core/clock_provider.dart';
import 'core/ui_preferences.dart';
import 'database/app_database.dart';
import 'database/import/database_importer.dart';
import 'database/import/import_providers.dart';
import 'database/import/preferences_writer.dart';
import 'database/providers.dart';
import 'settings/settings_loader.dart';
import 'settings/ui_providers.dart';
import 'shell/deep_link.dart';
import 'time_tracking/time_tracking.dart';

/// Starts the time tracking feature: it gets the container and a function that
/// completes once the app settings are loaded.
typedef TimeTrackingStarter = Future<void> Function(
  ProviderContainer container,
  Future<void> Function() settingsReady,
);

/// Starts the Energy module: the notification router and the reminder
/// planning. It runs after time tracking, which initializes the shared plugin.
typedef EnergyStarter = Future<void> Function(ProviderContainer container);

/// The one background entry point of notification responses: the plugin takes
/// a single callback, so it hands each response to the feature it belongs to.
@pragma('vm:entry-point')
Future<void> appNotificationBackgroundHandler(NotificationResponse response) =>
    energyNotificationBackgroundHandler(response);

NotificationHooks _notificationHooks(ProviderContainer container) {
  final router = EnergyNotificationRouter(container);
  return NotificationHooks(
    extraCategories: () async => energyCategories(
      lookupAppLocalizations(container.read(effectiveLocaleProvider)),
    ),
    onOtherResponse: (response) => router.handle(response),
    backgroundHandler: appNotificationBackgroundHandler,
  );
}

Future<void> _startTimeTracking(
  ProviderContainer container,
  Future<void> Function() settingsReady,
) => TimeTrackingBootstrap(
  container,
  hooks: _notificationHooks(container),
).start(settingsReady: settingsReady);

Future<void> _startEnergy(ProviderContainer container) async {
  final reminders = container.read(reminderServiceProvider);
  await EnergyNotificationRouter(container).restorePending(
    launchPayload: await reminders.getLaunchPayload(),
  );
  final triggers = EnergyReminderTriggers(
    container.read(databaseProvider),
    container.read(energySchedulerProvider),
  );
  await triggers.start();
}

/// Everything the app does before the first frame, with the parts that touch
/// the device passed in: the Database, the folder of the app files, the deep
/// links and the time tracking startup. `main` passes the real ones, the
/// startup test passes fakes. Returns the root widget for `runApp`.
Future<Widget> buildApp({
  required AppDatabase database,
  required Directory documentsDirectory,
  required Stream<Uri> deepLinks,
  TimeTrackingStarter startTimeTracking = _startTimeTracking,
  EnergyStarter startEnergy = _startEnergy,
  UiPreferencesStore? uiPreferencesStore,
}) async {
  final preferencesStore =
      uiPreferencesStore ??
      SharedPrefsUiPreferencesStore(await SharedPreferences.getInstance());
  final uiPreferences = await preferencesStore.load();
  final calendarFilterStore = FileCalendarFilterStore(
    File(p.join(documentsDirectory.path, 'calendar_filter.txt')),
  );
  final calendarFilter = await calendarFilterStore.load();
  late final ProviderContainer container;
  container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(database),
      uiPreferencesStoreProvider.overrideWithValue(preferencesStore),
      initialUiPreferencesProvider.overrideWithValue(uiPreferences),
      clockProvider.overrideWithValue(const SystemClock()),
      calendarFilterStoreProvider.overrideWithValue(calendarFilterStore),
      initialCalendarFilterProvider.overrideWithValue(calendarFilter),
      deepLinksProvider.overrideWithValue(deepLinks),
      // The Energy module shares the notification plugin of time tracking and
      // reads its texts in the app language; it imports neither itself.
      energyNotificationPluginProvider.overrideWith(
        (ref) => ref.watch(reminderServiceProvider).plugin,
      ),
      energyL10nLoaderProvider.overrideWith(
        (ref) =>
            () async => lookupAppLocalizations(ref.read(effectiveLocaleProvider)),
      ),
      // One language for the whole app: the notification texts of the time
      // tracking feature follow the setting, they do not keep their own.
      timeLocaleProvider.overrideWith(
        (ref) => ref.watch(effectiveLocaleProvider),
      ),
      // What an import does beyond the tables: write the preferences, then let
      // the time tracking feature read them and re-schedule its notifications.
      importHooksProvider.overrideWithValue(
        ImportHooks(
          writePreferences: (Map<String, Object?> values) async =>
              writePreferences(await SharedPreferences.getInstance(), values),
          afterImport: () async {
            await TimeTrackingBootstrap(container).refreshAfterImport();
            await container.read(energySchedulerProvider).reschedule();
          },
        ),
      ),
    ],
  );
  try {
    await startTimeTracking(container, () => loadSettings(container));
  } catch (error, stack) {
    // A failing reminder or notification setup must not keep the rest of the
    // app (quests, calendar, notes) from starting.
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'time tracking startup',
      ),
    );
  }
  try {
    await startEnergy(container);
  } catch (error, stack) {
    // Like time tracking: a failing reminder setup must not keep the app from starting.
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'energy startup',
      ),
    );
  }
  return UncontrolledProviderScope(
    container: container,
    child: const DayLogApp(),
  );
}
