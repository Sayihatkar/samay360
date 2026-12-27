import 'dart:math';

import 'package:characters/characters.dart';

import '../../core/day.dart';
import '../../core/recurrence.dart';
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

  List<Task> _select(String condition, [List<Object?> values = const []]) {
    final rows = _database.raw.select(
      'SELECT id, title, due_date, due_time, category, priority, notes, '
      'status, completed_at, repeat, series_id, series_index, series_start '
      'FROM tasks WHERE $condition',
      values,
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
          repeat: Repeat.fromName(row['repeat'] as String?),
          seriesId: row['series_id'] as String?,
          seriesIndex: row['series_index'] as int,
          seriesStart: row['series_start'] as String?,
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
    Repeat repeat = Repeat.none,
  }) {
    final cleanTitle = _cleanTitle(title);
    final cleanNotes = _cleanNotes(notes);
    final stamp = now().toIso8601String();
    final id = _newId();
    final repeats = repeat != Repeat.none;
    _database.raw.execute(
      'INSERT INTO tasks (id, title, due_date, due_time, category, priority, '
      'notes, created_at, updated_at, repeat, series_id, series_start) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        cleanTitle,
        dueDate,
        dueTime,
        category.name,
        isImportant ? 1 : 0,
        cleanNotes,
        stamp,
        stamp,
        repeat.name,
        repeats ? id : null,
        repeats ? dueDate : null,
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
    Repeat repeat = Repeat.none,
  }) {
    final old = _select('id = ?', [id]).firstOrNull;
    if (old == null) return;
    // A new date or rule starts a new series from this task.
    final restart =
        old.seriesId == null || old.repeat != repeat || old.dueDate != dueDate;
    final repeats = repeat != Repeat.none;
    final seriesId = !repeats ? null : (restart ? _newId() : old.seriesId);
    final seriesIndex = !repeats || restart ? 0 : old.seriesIndex;
    final seriesStart = !repeats ? null : (restart ? dueDate : old.seriesStart);
    _database.raw.execute(
      'UPDATE tasks SET title = ?, due_date = ?, due_time = ?, category = ?, '
      'priority = ?, notes = ?, updated_at = ?, repeat = ?, series_id = ?, '
      'series_index = ?, series_start = ? WHERE id = ?',
      [
        _cleanTitle(title),
        dueDate,
        dueTime,
        category.name,
        isImportant ? 1 : 0,
        _cleanNotes(notes),
        now().toIso8601String(),
        repeat.name,
        seriesId,
        seriesIndex,
        seriesStart,
        id,
      ],
    );
  }

  /// Completing a repeating task also creates its next occurrence.
  void setCompleted(String id, {required bool completed}) {
    final time = now();
    final stamp = time.toIso8601String();
    _database.raw.execute('BEGIN IMMEDIATE');
    try {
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
      final task = _select('id = ?', [id]).firstOrNull;
      if (task != null && task.seriesId != null) {
        completed ? _addNext(task, time) : _removeNext(task);
      }
      _database.raw.execute('COMMIT');
    } catch (_) {
      _database.raw.execute('ROLLBACK');
      rethrow;
    }
  }

  void _addNext(Task task, DateTime time) {
    // Includes deleted ones, so a stopped series stays stopped.
    final exists = _database.raw.select(
      'SELECT 1 FROM tasks WHERE series_id = ? AND series_index > ? LIMIT 1',
      [task.seriesId, task.seriesIndex],
    );
    if (exists.isNotEmpty) return;
    final today = dayKey(time);
    final start = task.seriesStart!;
    var index = task.seriesIndex + 1;
    var date = occurrenceDate(start, task.repeat, index);
    // Days that were missed are not piled up.
    while (date.compareTo(today) < 0) {
      date = occurrenceDate(start, task.repeat, ++index);
    }
    final stamp = time.toIso8601String();
    _database.raw.execute(
      'INSERT INTO tasks (id, title, due_date, due_time, category, priority, '
      'notes, created_at, updated_at, repeat, series_id, series_index, '
      'series_start) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        _newId(),
        task.title,
        date,
        task.dueTime,
        task.category.name,
        task.isImportant ? 1 : 0,
        task.notes,
        stamp,
        stamp,
        task.repeat.name,
        task.seriesId,
        index,
        start,
      ],
    );
  }

  /// Takes back the next occurrence, unless the user has changed it.
  void _removeNext(Task task) => _database.raw.execute(
    'DELETE FROM tasks WHERE series_id = ? AND series_index > ? '
    "AND status = 'pending' AND deleted_at IS NULL "
    'AND created_at = updated_at',
    [task.seriesId, task.seriesIndex],
  );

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
