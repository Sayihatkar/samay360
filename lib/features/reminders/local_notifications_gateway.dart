import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder_gateway.dart';

/// The real gateway, backed by Android's AlarmManager and notifications.
class LocalNotificationsGateway implements ReminderGateway {
  static const _channelId = 'task_reminders';

  /// `android/app/src/main/res/drawable/ic_stat_reminder.xml`.
  static const _icon = 'ic_stat_reminder';

  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
    );
  }

  @override
  Future<ReminderAccess> access() async => (
    notifications: await _android?.areNotificationsEnabled() ?? false,
    exactAlarms: await _android?.canScheduleExactNotifications() ?? false,
  );

  @override
  Future<void> requestNotifications() async {
    await _android?.requestNotificationsPermission();
  }

  @override
  Future<void> requestExactAlarms() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> openNotificationSettings() async {
    await _android?.openAppNotificationSettings();
  }

  @override
  Future<List<PendingReminder>> pending() async => [
    for (final request in await _plugin.pendingNotificationRequests())
      (id: request.id, payload: request.payload),
  ];

  @override
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool exact,
    required String channelName,
    required String channelDescription,
  }) async {
    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      payload: reminder.payload,
      // An absolute instant: Dart has already applied the phone's time zone.
      scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.reminder,
          styleInformation: BigTextStyleInformation(reminder.body),
        ),
      ),
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
