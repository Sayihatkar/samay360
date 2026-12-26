import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:samay360/app/app_info.dart';
import 'package:samay360/core/task_views.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/open_app_database.dart';
import 'package:samay360/data/database/settings_repository.dart';
import 'package:samay360/data/database/task.dart';
import 'package:samay360/data/database/task_repository.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late AppDatabase database;
  var now = DateTime(2026, 12, 24, 10);
  late TaskRepository tasks;

  setUp(() {
    now = DateTime(2026, 12, 24, 10);
    database = AppDatabase.inMemory();
    tasks = TaskRepository(database, clock: () => now);
  });
  tearDown(() => database.close());

  test('adds a trimmed task with its details and completes it', () {
    tasks.add(
      title: '  Pay bill  ',
      dueDate: '2026-12-24',
      dueTime: '18:30',
      category: TaskCategory.money,
      isImportant: true,
      notes: '  Electricity  ',
    );
    var task = tasks.all().single;
    expect(task.title, 'Pay bill');
    expect(task.dueTime, '18:30');
    expect(task.category, TaskCategory.money);
    expect(task.isImportant, isTrue);
    expect(task.notes, 'Electricity');

    tasks.setCompleted(task.id, completed: true);
    task = tasks.all().single;
    expect(task.isCompleted, isTrue);
    expect(task.completedDay, '2026-12-24');
  });

  test('changes a task and keeps it completed', () {
    tasks.add(title: 'Old', dueDate: '2026-12-24', dueTime: '09:00');
    final id = tasks.all().single.id;
    tasks.setCompleted(id, completed: true);

    tasks.update(id, title: 'New', dueDate: '2026-12-26');

    final task = tasks.all().single;
    expect(task.title, 'New');
    expect(task.dueDate, '2026-12-26');
    expect(task.dueTime, isNull);
    expect(task.isCompleted, isTrue);
  });

  test('rejects empty and over-long titles', () {
    expect(
      () => tasks.add(title: '   ', dueDate: '2026-12-24'),
      throwsArgumentError,
    );
    expect(
      () => tasks.add(title: 'a' * 201, dueDate: '2026-12-24'),
      throwsArgumentError,
    );
    expect(tasks.all(), isEmpty);
  });

  test('counts visible characters, not code units, in Devanagari', () {
    // Each cluster is one visible character made of two code units.
    final title = '\u0915\u093f' * TaskRepository.maxTitleLength;

    tasks.add(title: title, dueDate: '2026-12-24');

    expect(tasks.all().single.title, title);
  });

  test('delete can be undone', () {
    tasks.add(title: 'Call home', dueDate: '2026-12-24');
    final id = tasks.all().single.id;

    tasks.delete(id);
    expect(tasks.all(), isEmpty);

    tasks.restore(id);
    expect(tasks.all().single.title, 'Call home');
  });

  test('sorts tasks into today, upcoming, overdue and a report', () {
    tasks.add(title: 'late', dueDate: '2026-12-20');
    tasks.add(title: 'today', dueDate: '2026-12-24');
    tasks.add(title: 'timed', dueDate: '2026-12-24', dueTime: '08:00');
    tasks.add(title: 'later', dueDate: '2026-12-30');
    tasks.add(
      title: 'done',
      dueDate: '2026-12-24',
      category: TaskCategory.work,
    );
    tasks.setCompleted(tasks.all().last.id, completed: true);
    final all = tasks.all();

    expect(todayTasks(all, now).map((t) => t.title), [
      'late',
      'timed',
      'today',
      'done',
    ]);
    expect(upcomingTasks(all, now).map((t) => t.title), ['later']);
    expect(overdueTasks(all, now).map((t) => t.title), ['late']);

    final report = Report(all, now, days: 7);
    expect(report.total, 4);
    expect(report.completed, 1);
    expect(report.pending, 3);
    expect(report.percent, 25);
    expect(report.overdue, 1);
    expect(report.byCategory[TaskCategory.work], 1);
    expect(report.lastSevenDays.length, 7);
    expect(report.lastSevenDays.last.completed, 1);
  });

  test('upgrading from version 1 keeps tasks and settings', () {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    AppDatabase.migrate(raw, target: 1);
    raw.execute(
      'INSERT INTO tasks (id, title, due_date, created_at, updated_at) '
      "VALUES ('1', 'पाणी भरा', '2026-12-24', 'x', 'x')",
    );
    raw.execute("INSERT INTO settings VALUES ('language', 'mr')");

    AppDatabase.migrate(raw);

    expect(raw.userVersion, AppDatabase.schemaVersion);
    final row = raw.select('SELECT * FROM tasks').single;
    expect(row['title'], 'पाणी भरा');
    expect(row['category'], 'personal');
    expect(row['priority'], 0);
    expect(row['due_time'], isNull);
    expect(raw.select('SELECT value FROM settings').single['value'], 'mr');
  });

  test('settings are saved, replaced and removed', () {
    final settings = SettingsRepository(database);
    settings.write('language', 'mr');
    settings.write('language', 'hi');
    expect(settings.read('language'), 'hi');

    settings.write('language', null);
    expect(settings.read('language'), isNull);
  });

  test('database file is encrypted, persists and rejects a wrong key', () {
    final folder = Directory.systemTemp.createTempSync('samay360_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/test.db';
    final key = generateDatabaseKey();

    final first = AppDatabase.open(path, hexKey: key);
    TaskRepository(first).add(title: 'Secret title', dueDate: '2026-12-24');
    first.close();

    final bytes = String.fromCharCodes(File(path).readAsBytesSync());
    expect(bytes, isNot(contains('Secret title')));
    expect(bytes, isNot(startsWith('SQLite format 3')));

    final second = AppDatabase.open(path, hexKey: key);
    expect(TaskRepository(second).all().single.title, 'Secret title');
    second.close();

    expect(
      () => AppDatabase.open(path, hexKey: generateDatabaseKey()),
      throwsA(anything),
    );
  });

  test('refuses data written by a newer app version', () {
    final folder = Directory.systemTemp.createTempSync('samay360_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/test.db';
    final key = generateDatabaseKey();
    final newer = AppDatabase.open(path, hexKey: key);
    newer.raw.userVersion = AppDatabase.schemaVersion + 1;
    newer.close();

    expect(
      () => AppDatabase.open(path, hexKey: key),
      throwsA(isA<DatabaseOpenException>()),
    );
  });

  test('the shown version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+'));
  });
}
