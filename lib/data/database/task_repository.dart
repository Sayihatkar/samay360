import 'dart:math';

import 'package:characters/characters.dart';

import 'app_database.dart';
import 'task.dart';

class TaskRepository {
  TaskRepository(this._database, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;

  static const maxTitleLength = 200;
  static const maxNotesLength = 500;

  final AppDatabase _database;
  final DateTime Function() now;
  final Random _random = Random.secure();

  /// Every task that has not been deleted, oldest first.
  List<Task> all() => _select('deleted_at IS NULL ORDER BY created_at, rowid');

  /// The Recycle Bin, most recently deleted first.
  List<Task> deleted() =>
      _select('deleted_at IS NOT NULL ORDER BY deleted_at DESC, rowid DESC');

  /// Removes a task in the Recycle Bin for good. Other tasks are not touched.
  void deleteForever(String id) => _database.raw.execute(
    'DELETE FROM tasks WHERE id = ? AND deleted_at IS NOT NULL',
    [id],
  );

  void emptyTrash() =>
      _database.raw.execute('DELETE FROM tasks WHERE deleted_at IS NOT NULL');

  List<Task> _select(String condition) {
    final rows = _database.raw.select(
      'SELECT id, title, due_date, due_time, category, priority, notes, '
      'status, completed_at FROM tasks WHERE $condition',
    );
    return [
      for (final row in rows)
        Task(
          id: row['id'] as String,
          title: row['title'] as String,
          dueDate: row['due_date'] as String,
          dueTime: row['due_time'] as String?,
          category: TaskCategory.fromName(row['category'] as String?),
          isImportant: row['priority'] == 1,
          notes: row['notes'] as String?,
          isCompleted: row['status'] == 'completed',
          completedDay: (row['completed_at'] as String?)?.substring(0, 10),
        ),
    ];
  }

  /// Throws [ArgumentError] for an invalid title or note.
  void add({
    required String title,
    required String dueDate,
    String? dueTime,
    TaskCategory category = TaskCategory.personal,
    bool isImportant = false,
    String? notes,
  }) {
    final cleanTitle = _cleanTitle(title);
    final cleanNotes = _cleanNotes(notes);
    final stamp = now().toIso8601String();
    _database.raw.execute(
      'INSERT INTO tasks (id, title, due_date, due_time, category, priority, '
      'notes, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        _newId(),
        cleanTitle,
        dueDate,
        dueTime,
        category.name,
        isImportant ? 1 : 0,
        cleanNotes,
        stamp,
        stamp,
      ],
    );
  }

  /// Changes the details of a task. Its completion is left as it is.
  void update(
    String id, {
    required String title,
    required String dueDate,
    String? dueTime,
    TaskCategory category = TaskCategory.personal,
    bool isImportant = false,
    String? notes,
  }) {
    _database.raw.execute(
      'UPDATE tasks SET title = ?, due_date = ?, due_time = ?, category = ?, '
      'priority = ?, notes = ?, updated_at = ? WHERE id = ?',
      [
        _cleanTitle(title),
        dueDate,
        dueTime,
        category.name,
        isImportant ? 1 : 0,
        _cleanNotes(notes),
        now().toIso8601String(),
        id,
      ],
    );
  }

  void setCompleted(String id, {required bool completed}) {
    final stamp = now().toIso8601String();
    _database.raw.execute(
      'UPDATE tasks SET status = ?, completed_at = ?, updated_at = ? '
      'WHERE id = ?',
      [
        completed ? 'completed' : 'pending',
        completed ? stamp : null,
        stamp,
        id,
      ],
    );
  }

  /// Soft delete, so that it can be undone.
  void delete(String id) => _setDeletedAt(id, now().toIso8601String());

  void restore(String id) => _setDeletedAt(id, null);

  void _setDeletedAt(String id, String? value) {
    _database.raw.execute(
      'UPDATE tasks SET deleted_at = ?, updated_at = ? WHERE id = ?',
      [value, now().toIso8601String(), id],
    );
  }

  // Lengths count visible characters, as the text fields do. Counting code
  // units would reject valid Devanagari and emoji text.
  String _cleanTitle(String title) {
    final clean = title.trim();
    if (clean.isEmpty || clean.characters.length > maxTitleLength) {
      throw ArgumentError.value(title, 'title', 'must be 1-200 characters');
    }
    return clean;
  }

  String? _cleanNotes(String? notes) {
    final clean = notes?.trim() ?? '';
    if (clean.characters.length > maxNotesLength) {
      throw ArgumentError.value(notes, 'notes', 'must be at most 500');
    }
    return clean.isEmpty ? null : clean;
  }

  String _newId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
