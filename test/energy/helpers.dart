import 'package:daylog/energy/data/energy_models.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// A stored-looking Entry for domain tests.
EnergyEntry fakeEntry({
  int id = 1,
  EntryKind kind = EntryKind.check,
  required DateTime at,
  int? energy,
  int? mood,
  int? focus,
  String? note,
  Set<String> tags = const {},
  SleepRecord? sleep,
}) {
  final hasValues = kind != EntryKind.note;
  return EnergyEntry(
    id: id,
    kind: kind,
    recordedAt: at,
    utcOffsetMinutes: at.timeZoneOffset.inMinutes,
    energy: hasValues ? (energy ?? 50) : null,
    mood: hasValues ? (mood ?? 3) : null,
    focus: hasValues ? focus : null,
    note: note,
    tagKeys: tags,
    sleep: sleep,
    createdAt: at,
    updatedAt: at,
  );
}

/// What the scheduler asked of the plugin.
class ScheduledNotification {
  ScheduledNotification(this.id, this.at, this.title, this.body, this.payload, this.details);

  final int id;
  final DateTime at;
  final String? title;
  final String? body;
  final String? payload;
  final NotificationDetails details;

  DarwinNotificationDetails get ios => details.iOS!;
}

/// Records what the scheduler asks of the notification plugin.
class FakeNotificationPlugin implements FlutterLocalNotificationsPlugin {
  final List<ScheduledNotification> scheduled = [];
  final List<int> cancelled = [];

  @override
  Future<void> cancel({required int id, String? tag}) async {
    cancelled.add(id);
    scheduled.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    scheduled.add(ScheduledNotification(id, DateTime.fromMillisecondsSinceEpoch(scheduledDate.millisecondsSinceEpoch), title, body, payload, notificationDetails));
  }

  @override
  T? resolvePlatformSpecificImplementation<T extends FlutterLocalNotificationsPlatform>() => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

