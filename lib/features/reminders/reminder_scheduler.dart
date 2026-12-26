import '../../core/day.dart';
import '../../data/database/task.dart';
import 'reminder_gateway.dart';

/// Keeps Android's scheduled notifications equal to the unfinished tasks
/// that have a time.
class ReminderScheduler {
  ReminderScheduler(this._gateway);

  /// Only the nearest reminders are scheduled. Some phones refuse more than
  /// 500 alarms; the rest are added as earlier ones pass.
  static const maxScheduled = 100;

  /// Used by the "test reminder" button. Task ids are always smaller.
  static const testId = 0x7FFFFFF0;

  final ReminderGateway _gateway;
  Set<int> _active = {};
  Future<void> _queue = Future<void>.value();

  /// A stable notification id made from the task's random id.
  static int idFor(Task task) => int.parse(task.id.substring(0, 7), radix: 16);

  static String payloadFor(Task task) =>
      '${task.id}|${task.dueDate} ${task.dueTime}';

  /// When the reminder should ring, in the phone's current time zone. Null
  /// when the task needs none.
  static DateTime? timeFor(Task task) {
    final time = task.dueTime;
    if (task.isCompleted || time == null) return null;
    final day = parseDay(task.dueDate);
    return DateTime(
      day.year,
      day.month,
      day.day,
      int.parse(time.substring(0, 2)),
      int.parse(time.substring(3)),
    );
  }

  /// Calls run one after another, so quick changes cannot overlap.
  Future<void> sync(
    List<Task> tasks, {
    required DateTime now,
    required bool exact,
    required String Function(Task) body,
    required String channelName,
    required String channelDescription,
  }) {
    final snapshot = List<Task>.of(tasks);
    final result = _queue.then((_) async {
      final timed = [
        for (final task in snapshot)
          if (timeFor(task) case final at?) (task: task, at: at),
      ];
      final future = timed.where((e) => e.at.isAfter(now)).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      final wanted = future.take(maxScheduled).toList();
      final wantedIds = {for (final e in wanted) idFor(e.task)};

      // A reminder whose time has just passed may not have been delivered
      // yet (approximate alarms can be late), so it is left alone.
      final stillDue = {
        for (final e in timed)
          if (!e.at.isAfter(now)) idFor(e.task): payloadFor(e.task),
      };
      final pending = await _gateway.pending();
      final stale = {
        for (final p in pending)
          if (p.id != testId &&
              !wantedIds.contains(p.id) &&
              (stillDue[p.id] == null || stillDue[p.id] != p.payload))
            p.id,
        // Also clears a notification already on screen for a task that was
        // completed, deleted or moved.
        ..._active.difference(wantedIds).difference(stillDue.keys.toSet()),
      };
      for (final id in stale) {
        await _gateway.cancel(id);
      }
      // Every wanted reminder is set again. The same id replaces the old
      // alarm, so this cannot duplicate, and it repairs alarms that Android
      // dropped.
      // One refused reminder must not stop the others.
      (Object, StackTrace)? failure;
      for (final e in wanted) {
        try {
          await _gateway.schedule(
            PlannedReminder(
              id: idFor(e.task),
              at: e.at,
              title: e.task.title,
              body: body(e.task),
              payload: payloadFor(e.task),
            ),
            exact: exact,
            channelName: channelName,
            channelDescription: channelDescription,
          );
        } catch (error, stack) {
          failure ??= (error, stack);
        }
      }
      _active = {...wantedIds, ...stillDue.keys};
      if (failure case (final error, final stack)) {
        Error.throwWithStackTrace(error, stack);
      }
    });
    // A failure is reported to this caller but does not block later calls.
    _queue = result.catchError((Object _) {});
    return result;
  }
}
