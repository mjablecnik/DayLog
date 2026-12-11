import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/clock.dart';
import '../../database/app_database.dart';
import '../../l10n/app_localizations.dart';
import 'energy_providers.dart';
import 'energy_service.dart';

/// Payload of every Energy_Reminder: `energy:open` or `energy:morning`.
const String energyPayloadPrefix = 'energy:';
const String energyPayloadOpen = 'energy:open';
const String energyPayloadMorning = 'energy:morning';

const String energyCategoryId = 'energy_reminder';
const String energyMorningCategoryId = 'energy_morning';
const String energyActionUnchanged = 'energy_unchanged';
const String energyActionOpen = 'energy_open';

/// Energy_Reminders use the ids base..base+12. The timer uses 1001 and the
/// Recurring_Reminders 2000 + reminderId * 100 + slot, which reaches this range
/// only with reminder number 19,999,980, so the two never collide.
const int energyNotificationIdBase = 2000000000;
const int energyMaxScheduled = 13;

/// SharedPreferences key that carries a tap across a cold start.
const String energyPendingOpenKey = 'energy_pending_open';

/// The action categories in the app language: "Beze změny" saves in the
/// background, "Zapsat" opens the App.
List<DarwinNotificationCategory> energyCategories(AppLocalizations l) => [
  DarwinNotificationCategory(
    energyCategoryId,
    actions: [
      DarwinNotificationAction.plain(energyActionUnchanged, l.energy_actionUnchanged),
      DarwinNotificationAction.plain(
        energyActionOpen,
        l.energy_actionWrite,
        options: {DarwinNotificationActionOption.foreground},
      ),
    ],
  ),
  DarwinNotificationCategory(
    energyMorningCategoryId,
    actions: [
      DarwinNotificationAction.plain(
        energyActionOpen,
        l.energy_actionWrite,
        options: {DarwinNotificationActionOption.foreground},
      ),
    ],
  ),
];

bool isEnergyResponse(NotificationResponse response) =>
    response.payload?.startsWith(energyPayloadPrefix) ?? false;

/// Handles the responses to Energy_Reminders while the App runs.
class EnergyNotificationRouter {
  EnergyNotificationRouter(this._container);

  final ProviderContainer _container;

  Future<void> handle(NotificationResponse response) async {
    if (!isEnergyResponse(response)) return;
    if (response.actionId == energyActionUnchanged) {
      await _container.read(energyServiceProvider).saveUnchanged();
      await _container.read(energySchedulerProvider).reschedule();
      return;
    }
    // A tap or "Zapsat": persisted first, so a suspended isolate does not lose it.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(energyPendingOpenKey, true);
    _container.read(pendingEnergyOpenProvider.notifier).request();
  }

  /// A tap that launched the App or was persisted by an earlier run.
  Future<void> restorePending({String? launchPayload}) async {
    final prefs = await SharedPreferences.getInstance();
    final persisted = prefs.getBool(energyPendingOpenKey) ?? false;
    if (persisted) await prefs.remove(energyPendingOpenKey);
    if (persisted || (launchPayload?.startsWith(energyPayloadPrefix) ?? false)) {
      _container.read(pendingEnergyOpenProvider.notifier).request();
    }
  }
}

/// Saves the Unchanged_Action from the background isolate, on its own database connection.
class EnergyBackgroundWriter {
  static Future<void> saveUnchanged(DateTime at) async {
    final db = AppDatabase();
    try {
      await EnergyService(db, const SystemClock()).saveUnchanged(at: at);
    } finally {
      await db.close();
    }
  }
}

/// The entry point of an Energy_Reminder response while the App is not running.
///
/// "Beze změny" writes the entry without opening the App; a tap or "Zapsat" is
/// picked up by the main isolate on the next start through the launch details.
@pragma('vm:entry-point')
Future<void> energyNotificationBackgroundHandler(NotificationResponse response) async {
  if (!isEnergyResponse(response) || response.actionId != energyActionUnchanged) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await EnergyBackgroundWriter.saveUnchanged(const SystemClock().now());
  } catch (_) {
    // Nothing is saved and nothing crashes; the reminder simply has no effect.
  }
}
