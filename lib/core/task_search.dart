import '../data/database/task.dart';
import 'day.dart';

enum StatusFilter { all, pending, completed, overdue }

enum TaskSort { date, importance, title, newest }

/// Tasks matching every given condition. [tasks] is expected oldest first.
///
/// Each word of [query] must appear in the title or the notes.
List<Task> searchTasks(
  List<Task> tasks, {
  required DateTime now,
  String query = '',
  StatusFilter status = StatusFilter.all,
  TaskCategory? category,
  TaskSort sort = TaskSort.date,
}) {
  final today = dayKey(now);
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  final found = tasks.where((task) {
    final matchesStatus = switch (status) {
      StatusFilter.all => true,
      StatusFilter.pending => !task.isCompleted,
      StatusFilter.completed => task.isCompleted,
      StatusFilter.overdue =>
        !task.isCompleted && task.dueDate.compareTo(today) < 0,
    };
    if (!matchesStatus) return false;
    if (category != null && task.category != category) return false;
    final text = '${task.title}\n${task.notes ?? ''}'.toLowerCase();
    return words.every(text.contains);
  }).toList();

  int byDate(Task a, Task b) => '${a.dueDate} ${a.dueTime ?? '99:99'}'
      .compareTo('${b.dueDate} ${b.dueTime ?? '99:99'}');

  switch (sort) {
    case TaskSort.date:
      found.sort(byDate);
    case TaskSort.importance:
      found.sort((a, b) {
        if (a.isImportant != b.isImportant) return a.isImportant ? -1 : 1;
        return byDate(a, b);
      });
    case TaskSort.title:
      found.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case TaskSort.newest:
      return found.reversed.toList();
  }
  return found;
}
