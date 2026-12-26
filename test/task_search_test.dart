import 'package:flutter_test/flutter_test.dart';
import 'package:samay360/core/task_search.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/task.dart';
import 'package:samay360/data/database/task_repository.dart';

void main() {
  final now = DateTime(2026, 12, 26, 10);
  late AppDatabase database;
  late TaskRepository repository;

  setUp(() {
    database = AppDatabase.inMemory();
    repository = TaskRepository(database, clock: () => now);
    repository.add(title: 'Zebra report', dueDate: '2026-12-20');
    repository.add(
      title: 'वीज बिल भरा',
      dueDate: '2026-12-27',
      category: TaskCategory.money,
      isImportant: true,
    );
    repository.add(
      title: 'apple',
      dueDate: '2026-12-26',
      notes: 'Buy from market',
    );
  });
  tearDown(() => database.close());

  List<String> titles(List<Task> tasks) => [for (final t in tasks) t.title];

  List<String> search({
    String query = '',
    StatusFilter status = StatusFilter.all,
    TaskCategory? category,
    TaskSort sort = TaskSort.date,
  }) => titles(
    searchTasks(
      repository.all(),
      now: now,
      query: query,
      status: status,
      category: category,
      sort: sort,
    ),
  );

  test('finds words in titles and notes, in any script', () {
    expect(search(query: 'MARKET buy'), ['apple']);
    expect(search(query: 'बिल'), ['वीज बिल भरा']);
    expect(search(query: 'nothing'), isEmpty);
  });

  test('filters by status and category', () {
    expect(search(status: StatusFilter.overdue), ['Zebra report']);
    expect(search(category: TaskCategory.money), ['वीज बिल भरा']);
    expect(search(status: StatusFilter.completed), isEmpty);
  });

  test('sorts by date, importance, title and newest', () {
    expect(search(), ['Zebra report', 'apple', 'वीज बिल भरा']);
    expect(search(sort: TaskSort.importance).first, 'वीज बिल भरा');
    expect(search(sort: TaskSort.title).first, 'apple');
    expect(search(sort: TaskSort.newest).first, 'apple');
  });

  test('deleted tasks can be listed and restored', () {
    final task = repository.all().first;
    repository.delete(task.id);

    expect(titles(repository.deleted()), [task.title]);
    repository.restore(task.id);
    expect(repository.deleted(), isEmpty);
    expect(repository.all().length, 3);
  });

  test('permanent delete works only on tasks already in the bin', () {
    final tasks = repository.all();
    repository.deleteForever(tasks[0].id);
    expect(repository.all().length, 3);

    repository.delete(tasks[0].id);
    repository.delete(tasks[1].id);
    repository.deleteForever(tasks[0].id);
    expect(titles(repository.deleted()), [tasks[1].title]);

    repository.emptyTrash();
    expect(repository.deleted(), isEmpty);
    expect(titles(repository.all()), ['apple']);
  });
}
