import '../data/database/task.dart';
import 'day.dart';

/// Pending first, then by date, important ones, and time of day.
int compareTasks(Task a, Task b) {
  if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
  final byDate = a.dueDate.compareTo(b.dueDate);
  if (byDate != 0) return byDate;
  if (a.isImportant != b.isImportant) return a.isImportant ? -1 : 1;
  // Tasks without a time come after timed ones.
  return (a.dueTime ?? '99:99').compareTo(b.dueTime ?? '99:99');
}

List<Task> _sorted(Iterable<Task> tasks) => tasks.toList()..sort(compareTasks);

/// Due today, unfinished from earlier days, or completed today.
List<Task> todayTasks(List<Task> tasks, DateTime now) {
  final today = dayKey(now);
  return _sorted(
    tasks.where(
      (t) =>
          t.dueDate == today ||
          (!t.isCompleted && t.dueDate.compareTo(today) < 0) ||
          t.completedDay == today,
    ),
  );
}

/// Unfinished tasks after today, nearest first.
List<Task> upcomingTasks(List<Task> tasks, DateTime now) {
  final today = dayKey(now);
  return _sorted(
    tasks.where((t) => !t.isCompleted && t.dueDate.compareTo(today) > 0),
  );
}

List<Task> tasksOn(List<Task> tasks, DateTime day) {
  final key = dayKey(day);
  return _sorted(tasks.where((t) => t.dueDate == key));
}

/// Unfinished tasks whose date has passed.
List<Task> overdueTasks(List<Task> tasks, DateTime now) {
  final today = dayKey(now);
  return _sorted(
    tasks.where((t) => !t.isCompleted && t.dueDate.compareTo(today) < 0),
  );
}

/// Figures for the Reports screen over the [days] ending today.
class Report {
  Report(List<Task> tasks, DateTime now, {required int days}) {
    final last = dayKey(now);
    final first = dayKey(addDays(now, 1 - days));
    final due = tasks.where(
      (t) => t.dueDate.compareTo(first) >= 0 && t.dueDate.compareTo(last) <= 0,
    );
    for (final task in due) {
      total++;
      if (task.isCompleted) completed++;
      byCategory[task.category] = (byCategory[task.category] ?? 0) + 1;
    }
    overdue = overdueTasks(tasks, now).length;
    for (var back = 6; back >= 0; back--) {
      final day = addDays(now, -back);
      final key = dayKey(day);
      lastSevenDays.add((
        day: day,
        completed: tasks.where((t) => t.completedDay == key).length,
      ));
    }
  }

  int total = 0;
  int completed = 0;
  int overdue = 0;
  final Map<TaskCategory, int> byCategory = {};
  final List<({DateTime day, int completed})> lastSevenDays = [];

  int get pending => total - completed;
  int get percent => total == 0 ? 0 : (completed * 100 / total).round();
}
