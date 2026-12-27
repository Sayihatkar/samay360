import '../../core/day.dart';
import '../../core/recurrence.dart';
import '../../data/database/task.dart';
import 'reminder_gateway.dart';

/// Keeps Android's scheduled notifications equal to the unfinished tasks
/// that have a time.
class ReminderScheduler {
  ReminderScheduler(this._gateway);

  /// Only the nearest reminders are scheduled. Some phones refuse more than
  /// 500 alarms; the rest are added as earlier ones pass.
  static const maxScheduled = 100;

  /// How many later repeats are set in advance, so a repeating task keeps
  /// ringing when the app is not opened.
  static const repeatsAhead = 14;

  /// Used by the "test reminder" button. Task ids are always smaller.
  static const testId = 0x7FFFFFF0;

  final ReminderGateway _gateway;
  Set<int> _active = {};
  Future<void> _queue = Future<void>.value();

  /// A stable notification id. A repeat set in advance and the task later
  /// created for it get the same id, so it can never ring twice.
  static int idFor(Task task) => task.seriesId == null
      ? int.parse(task.id.substring(0, 7), radix: 16)
      : _seriesAlarmId(task.seriesId!, task.seriesIndex);

  static int _seriesAlarmId(String seriesId, int index) {
    var hash = 0x811c9dc5;
    for (final unit in '$seriesId:$index'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    // Stays below [testId].
    return hash % 0x7FFFFFF0;
  }

  /// The task itself and, if it repeats, its coming occurrences.
  static List<({Task task, int id, DateTime at, String payload})> _alarmsFor(
    Task task,
    DateTime now,
  ) {
    final first = timeFor(task);
    if (first == null) return const [];
    final alarms = [
      (task: task, id: idFor(task), at: first, payload: payloadFor(task)),
    ];
    final seriesId = task.seriesId;
    if (seriesId == null) return alarms;
    var ahead = 0;
    for (var n = 1; ahead < repeatsAhead && n <= 1000; n++) {
      final index = task.seriesIndex + n;
      final date = occurrenceDate(task.seriesStart!, task.repeat, index);
      final day = parseDay(date);
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        first.hour,
        first.minute,
      );
      if (at.isAfter(now)) ahead++;
      alarms.add((
        task: task,
        id: _seriesAlarmId(seriesId, index),
        at: at,
        payload: '${task.id}|$date ${task.dueTime}',
      ));
    }
    return alarms;
  }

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
      final timed = [for (final task in snapshot) ..._alarmsFor(task, now)];
      final future = timed.where((e) => e.at.isAfter(now)).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      final wanted = future.take(maxScheduled).toList();
      final wantedIds = {for (final e in wanted) e.id};

      // A reminder whose time has just passed may not have been delivered
      // yet (approximate alarms can be late), so it is left alone.
      final stillDue = {
        for (final e in timed)
          if (!e.at.isAfter(now)) e.id: e.payload,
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
              id: e.id,
              at: e.at,
              title: e.task.title,
              body: body(e.task),
              payload: e.payload,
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
