/// The public surface of the time tracking feature. The rest of the app imports
/// only this file: the three pages, the settings groups, the host that opens a
/// tapped reminder, the startup and the providers the app root overrides.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/history_provider.dart';
import 'providers/statistics_provider.dart';

export 'bootstrap.dart' show TimeTrackingBootstrap;
export 'providers/reminder_provider.dart' show reminderServiceProvider;
export 'services/reminder_service.dart' show NotificationHooks, ReminderService;
export 'providers/app_settings_bridge.dart' show timeLocaleProvider;
export 'ui/screens/history_screen.dart' show HistoryScreen;
export 'ui/screens/reminder_action_host.dart' show ReminderActionHost;
export 'ui/screens/statistics_screen.dart' show StatisticsScreen;
export 'ui/screens/time_settings_groups.dart' show TimeSettingsGroups;
export 'ui/screens/timer_screen.dart' show TimerScreen;

/// Recomputes the statistics; the shell calls it when the Statistics page is
/// opened, so the figures are never stale.
void refreshStatistics(WidgetRef ref) => ref.invalidate(statisticsProvider);

/// Puts History and Statistics back on today; the shell calls it whenever
/// either page is opened, so a day browsed earlier is not left behind.
void resetDaysToToday(WidgetRef ref) {
  ref.invalidate(selectedDayProvider);
  ref.invalidate(statisticsDateProvider);
}
