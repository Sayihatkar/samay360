/// The kinds of task. The name is what is stored in the database.
enum TaskCategory {
  personal,
  work,
  home,
  health,
  money;

  static TaskCategory fromName(String? name) =>
      TaskCategory.values.asNameMap()[name] ?? TaskCategory.personal;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.isCompleted,
    this.dueTime,
    this.category = TaskCategory.personal,
    this.isImportant = false,
    this.notes,
    this.completedDay,
  });

  final String id;
  final String title;

  /// `yyyy-MM-dd`.
  final String dueDate;

  /// `HH:mm`, or null for any time of day.
  final String? dueTime;
  final TaskCategory category;
  final bool isImportant;
  final String? notes;
  final bool isCompleted;

  /// `yyyy-MM-dd` on which the task was completed.
  final String? completedDay;
}
