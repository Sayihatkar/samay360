import 'package:flutter_test/flutter_test.dart';
import 'package:samay360/core/recurrence.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/task.dart';
import 'package:samay360/data/database/task_repository.dart';
import 'package:samay360/features/reminders/reminder_scheduler.dart';

import 'fake_reminder_gateway.dart';

void main() {
  var now = DateTime(2026, 12, 26, 8);
  late AppDatabase database;
  late TaskRepository repository;
  late FakeReminderGateway gateway;
  late ReminderScheduler scheduler;

  setUp(() {
    now = DateTime(2026, 12, 26, 8);
    database = AppDatabase.inMemory();
    repository = TaskRepository(database, clock: () => now);
    gateway = FakeReminderGateway();
    scheduler = ReminderScheduler(gateway);
  });
  tearDown(() => database.close());

  void addMedicine({
    String date = '2026-12-26',
    Repeat repeat = Repeat.daily,
  }) => repository.add(
    title: 'Medicine',
    dueDate: date,
    dueTime: '09:00',
    repeat: repeat,
  );

  List<String> dates() => [for (final t in repository.all()) t.dueDate];

  Task pending() => repository.all().singleWhere((t) => !t.isCompleted);

  Future<void> sync() => scheduler.sync(
    repository.all(),
    now: now,
    exact: true,
    body: (t) => 'body',
    channelName: 'c',
    channelDescription: 'd',
  );

  List<DateTime> ringing() =>
      [for (final r in gateway.scheduled.values) r.at]..sort();

  test('works out dates, keeping the day of the month', () {
    expect(occurrenceDate('2026-12-31', Repeat.daily, 1), '2027-01-01');
    expect(occurrenceDate('2026-12-26', Repeat.weekly, 2), '2027-01-09');
    expect(occurrenceDate('2027-01-31', Repeat.monthly, 1), '2027-02-28');
    expect(occurrenceDate('2027-01-31', Repeat.monthly, 2), '2027-03-31');
    expect(occurrenceDate('2028-02-29', Repeat.yearly, 1), '2029-02-28');
    expect(occurrenceDate('2028-02-29', Repeat.yearly, 4), '2032-02-29');
  });

  test('completing creates the next one, once', () {
    addMedicine();
    final first = pending();

    repository.setCompleted(first.id, completed: true);
    repository.setCompleted(first.id, completed: true);

    expect(dates(), ['2026-12-26', '2026-12-27']);
    expect(pending().repeat, Repeat.daily);
  });

  test('undoing completion removes the untouched next one', () {
    addMedicine();
    final first = pending();
    repository.setCompleted(first.id, completed: true);
    now = now.add(const Duration(seconds: 5));

    repository.setCompleted(first.id, completed: false);

    expect(dates(), ['2026-12-26']);
  });

  test('a late completion skips the days that were missed', () {
    addMedicine(date: '2026-12-20');

    repository.setCompleted(pending().id, completed: true);

    expect(pending().dueDate, '2026-12-26');
  });

  test('deleting the waiting one stops the repeat', () {
    addMedicine();
    final first = pending();
    repository.setCompleted(first.id, completed: true);
    repository.delete(pending().id);

    repository.setCompleted(first.id, completed: true);

    expect(dates(), ['2026-12-26']);
  });

  test('changing the date starts the series again from it', () {
    addMedicine(date: '2027-01-31', repeat: Repeat.monthly);

    repository.update(
      pending().id,
      title: 'Bill',
      dueDate: '2027-02-05',
      repeat: Repeat.monthly,
    );
    repository.setCompleted(pending().id, completed: true);

    expect(pending().dueDate, '2027-03-05');
  });

  test('keeps ringing on later days while the app stays closed', () async {
    addMedicine();

    await sync();

    final times = ringing();
    expect(times.length, ReminderScheduler.repeatsAhead + 1);
    expect(times[0], DateTime(2026, 12, 26, 9));
    expect(times[1], DateTime(2026, 12, 27, 9));
  });

  test('completing never leaves two reminders for one time', () async {
    addMedicine();
    await sync();

    repository.setCompleted(pending().id, completed: true);
    await sync();

    final times = ringing();
    expect(times.first, DateTime(2026, 12, 27, 9));
    expect(times.toSet().length, times.length);
  });

  test('deleting cancels every future repeat', () async {
    addMedicine();
    await sync();

    repository.delete(pending().id);
    await sync();

    expect(gateway.scheduled, isEmpty);
  });

  test('upgrading from version 2 keeps tasks, without repeat', () {
    final old = AppDatabase.inMemory();
    addTearDown(old.close);
    old.raw.execute('DROP TABLE tasks');
    old.raw.userVersion = 0;
    old.raw.execute('DROP TABLE settings');
    AppDatabase.migrate(old.raw, target: 2);
    old.raw.execute(
      'INSERT INTO tasks (id, title, due_date, created_at, updated_at) '
      "VALUES ('abcdef0123', 'Old', '2026-12-26', 'x', 'x')",
    );

    AppDatabase.migrate(old.raw);

    final task = TaskRepository(old).all().single;
    expect(task.title, 'Old');
    expect(task.repeat, Repeat.none);
  });
}
