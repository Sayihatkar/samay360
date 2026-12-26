import 'package:flutter_test/flutter_test.dart';
import 'package:samay360/data/database/task.dart';
import 'package:samay360/features/reminders/reminder_gateway.dart';
import 'package:samay360/features/reminders/reminder_scheduler.dart';

import 'fake_reminder_gateway.dart';

void main() {
  final now = DateTime(2026, 12, 26, 10);
  late FakeReminderGateway gateway;
  late ReminderScheduler scheduler;

  setUp(() {
    gateway = FakeReminderGateway();
    scheduler = ReminderScheduler(gateway);
  });

  Task task(
    String id, {
    String date = '2026-12-26',
    String? time = '11:00',
    bool done = false,
    String title = 'Pay bill',
  }) => Task(
    id: id.padRight(32, '0'),
    title: title,
    dueDate: date,
    dueTime: time,
    isCompleted: done,
  );

  Future<void> sync(List<Task> tasks, {DateTime? at, bool exact = true}) =>
      scheduler.sync(
        tasks,
        now: at ?? now,
        exact: exact,
        body: (t) => 'at ${t.dueTime}',
        channelName: 'Reminders',
        channelDescription: 'Task alerts',
      );

  test('schedules a future timed task with its title and details', () async {
    await sync([task('a1')]);

    final reminder = gateway.scheduled.values.single;
    expect(reminder.at, DateTime(2026, 12, 26, 11));
    expect(reminder.title, 'Pay bill');
    expect(reminder.body, 'at 11:00');
    expect(gateway.lastExact, isTrue);
  });

  test('ignores tasks without a time, completed or in the past', () async {
    await sync([
      task('a1', time: null),
      task('a2', done: true),
      task('a3', time: '09:00'),
    ]);

    expect(gateway.scheduled, isEmpty);
  });

  test('never duplicates when run again', () async {
    await sync([task('a1'), task('a2')]);
    await sync([task('a1'), task('a2')]);

    expect(gateway.scheduled.length, 2);
  });

  test('an edit moves the reminder', () async {
    await sync([task('a1')]);
    await sync([task('a1', date: '2026-12-28', time: '08:15', title: 'New')]);

    final reminder = gateway.scheduled.values.single;
    expect(reminder.at, DateTime(2026, 12, 28, 8, 15));
    expect(reminder.title, 'New');
  });

  test('completing, deleting or removing the time cancels', () async {
    for (final after in [
      [task('a1', done: true)],
      <Task>[],
      [task('a1', time: null)],
      [task('a1', time: '09:00')],
    ]) {
      await sync([task('a1')]);
      expect(gateway.scheduled.length, 1);

      await sync(after);
      expect(gateway.scheduled, isEmpty);
    }
  });

  test('cancels reminders left from before the app restarted', () async {
    await sync([task('a1')]);

    scheduler = ReminderScheduler(gateway);
    await sync([]);

    expect(gateway.scheduled, isEmpty);
  });

  test('leaves a just-due reminder that may still be on its way', () async {
    await sync([task('a1')]);

    scheduler = ReminderScheduler(gateway);
    await sync([task('a1')], at: DateTime(2026, 12, 26, 11, 5));

    expect(gateway.scheduled.length, 1);
    expect(gateway.cancelled, isEmpty);
  });

  test('clears a shown notification when its task is completed', () async {
    await sync([task('a1')]);
    gateway.scheduled.clear(); // Android delivered it.
    final later = DateTime(2026, 12, 26, 11, 5);
    await sync([task('a1')], at: later);

    await sync([task('a1', done: true)], at: later);

    expect(gateway.cancelled, [ReminderScheduler.idFor(task('a1'))]);
  });

  test('passes on approximate timing and keeps the test reminder', () async {
    gateway.scheduled[ReminderScheduler.testId] = PlannedReminder(
      id: ReminderScheduler.testId,
      at: now,
      title: 't',
      body: 'b',
      payload: 'test',
    );

    await sync([task('a1')], exact: false);

    expect(gateway.lastExact, isFalse);
    expect(gateway.scheduled.length, 2);
  });

  test('schedules only the nearest reminders', () async {
    final many = [
      for (var i = 0; i < 150; i++)
        task((i + 1).toRadixString(16).padLeft(7, '0'), date: '2027-01-02'),
    ];

    await sync(many);

    expect(gateway.scheduled.length, ReminderScheduler.maxScheduled);
  });

  test('one refused reminder does not stop the others', () async {
    gateway.refuse = 'Bad';

    await expectLater(
      sync([task('a1', title: 'Bad'), task('a2', time: '12:00')]),
      throwsStateError,
    );

    expect(gateway.scheduled.values.single.title, 'Pay bill');
  });

  test('a failure does not block later updates', () async {
    gateway.fail = true;
    await expectLater(sync([task('a1')]), throwsStateError);

    gateway.fail = false;
    await sync([task('a1')]);

    expect(gateway.scheduled.length, 1);
  });
}
