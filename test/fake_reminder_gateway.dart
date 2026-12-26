import 'package:samay360/features/reminders/reminder_gateway.dart';

/// Records what the app asks of Android.
class FakeReminderGateway implements ReminderGateway {
  FakeReminderGateway({this.notifications = true, this.exactAlarms = true});

  bool notifications;
  bool exactAlarms;

  /// Whether the user agrees when asked for notification access.
  bool grantOnRequest = false;
  bool fail = false;

  /// A title Android refuses to schedule.
  String? refuse;
  bool? lastExact;
  int requests = 0;
  int settingsOpened = 0;
  final Map<int, PlannedReminder> scheduled = {};
  final List<int> cancelled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<ReminderAccess> access() async =>
      (notifications: notifications, exactAlarms: exactAlarms);

  @override
  Future<void> requestNotifications() async {
    requests++;
    if (grantOnRequest) notifications = true;
  }

  @override
  Future<void> requestExactAlarms() async => exactAlarms = true;

  @override
  Future<void> openNotificationSettings() async => settingsOpened++;

  @override
  Future<List<PendingReminder>> pending() async {
    if (fail) throw StateError('unavailable');
    return [for (final r in scheduled.values) (id: r.id, payload: r.payload)];
  }

  @override
  Future<void> schedule(
    PlannedReminder reminder, {
    required bool exact,
    required String channelName,
    required String channelDescription,
  }) async {
    if (reminder.title == refuse) throw StateError('refused');
    lastExact = exact;
    scheduled[reminder.id] = reminder;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }
}
