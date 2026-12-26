/// One notification to be delivered at [at].
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// The task and time this was made for. See [reminderPayload].
  final String payload;
}

/// A notification Android has been asked to deliver later.
typedef PendingReminder = ({int id, String? payload});

/// What Android currently lets the app do.
typedef ReminderAccess = ({bool notifications, bool exactAlarms});

/// The notification features the app needs. Tests use a fake.
abstract class ReminderGateway {
  Future<void> initialize();
  Future<ReminderAccess> access();
  Future<void> requestNotifications();

  /// Opens Android's "Alarms & reminders" screen where needed.
  Future<void> requestExactAlarms();
  Future<void> openNotificationSettings();
  Future<List<PendingReminder>> pending();

  /// Scheduling an id that already exists replaces it.
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool exact,
    required String channelName,
    required String channelDescription,
  });

  /// Removes the scheduled alarm and any notification already shown.
  Future<void> cancel(int id);
}
