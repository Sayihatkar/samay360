import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/app_settings.dart';
import '../../data/database/task.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import 'reminder_gateway.dart';
import 'reminder_scheduler.dart';

/// Connects tasks, language and Android permissions to the scheduler.
class ReminderCoordinator extends ChangeNotifier {
  ReminderCoordinator({
    required ReminderGateway gateway,
    required this.controller,
    required this.settings,
  }) : _gateway = gateway,
       _scheduler = ReminderScheduler(gateway);

  final ReminderGateway _gateway;
  final ReminderScheduler _scheduler;
  final HomeController controller;
  final AppSettings settings;

  ReminderAccess _access = (notifications: false, exactAlarms: false);
  bool _ready = false;
  bool _failed = false;
  bool _disposed = false;

  /// True once Android has answered.
  bool get isReady => _ready;

  /// True when the last attempt to talk to Android failed.
  bool get hasFailed => _failed;
  bool get notificationsAllowed => _access.notifications;
  bool get exactAllowed => _access.exactAlarms;

  /// Whether any unfinished task has a reminder time still to come.
  bool get hasUpcomingReminders => controller.tasks.any((task) {
    final at = ReminderScheduler.timeFor(task);
    return at != null && at.isAfter(controller.now);
  });

  AppStrings get _strings => AppStrings.forLanguage(
    settings.languageCode ?? PlatformDispatcher.instance.locale.languageCode,
  );

  Future<void> start() async {
    await _guard(_gateway.initialize);
    if (_disposed) return;
    controller.addListener(_onChange);
    settings.addListener(_onChange);
    await refresh();
  }

  /// Rechecks permissions and sets every reminder again. Called at start and
  /// whenever the app returns to the screen.
  Future<void> refresh() async {
    await _guard(() async {
      _access = await _gateway.access();
      _ready = true;
    });
    await _sync();
  }

  Future<void> requestNotifications() async {
    await _guard(_gateway.requestNotifications);
    await refresh();
  }

  Future<void> requestExactAlarms() async {
    await _guard(_gateway.requestExactAlarms);
    await refresh();
  }

  Future<void> openNotificationSettings() =>
      _guard(_gateway.openNotificationSettings);

  /// Rings once, [delay] from now, so the phone's behaviour can be checked.
  Future<void> scheduleTest({
    Duration delay = const Duration(seconds: 30),
  }) async {
    final strings = _strings;
    await _guard(
      () => _gateway.schedule(
        PlannedReminder(
          id: ReminderScheduler.testId,
          at: DateTime.now().add(delay),
          title: strings.testReminderTitle,
          body: strings.testReminderBody,
          payload: 'test',
        ),
        exact: _access.exactAlarms,
        channelName: strings.reminders,
        channelDescription: strings.channelDescription,
      ),
    );
    _notify();
  }

  void _onChange() => unawaited(_sync());

  Future<void> _sync() async {
    if (_disposed) return;
    final strings = _strings;
    await _guard(
      () => _scheduler.sync(
        controller.tasks,
        now: controller.now,
        exact: _access.exactAlarms,
        body: (Task task) =>
            task.notes ?? '${strings.reminder} ${task.dueTime}',
        channelName: strings.reminders,
        channelDescription: strings.channelDescription,
      ),
    );
    _notify();
  }

  // A notification problem must never stop the rest of the app.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
      _failed = false;
    } catch (error, stack) {
      _failed = true;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    controller.removeListener(_onChange);
    settings.removeListener(_onChange);
    super.dispose();
  }
}
