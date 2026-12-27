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

/// How often a task comes back. The name is what is stored in the database.
enum Repeat {
  none,
  daily,
  weekly,
  monthly,
  yearly;

  static Repeat fromName(String? name) =>
      Repeat.values.asNameMap()[name] ?? Repeat.none;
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
    this.repeat = Repeat.none,
    this.seriesId,
    this.seriesIndex = 0,
    this.seriesStart,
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

  final Repeat repeat;

  /// Shared by every occurrence of one repeating task. Null if it never
  /// repeats.
  final String? seriesId;

  /// This occurrence's number, counted from [seriesStart].
  final int seriesIndex;

  /// `yyyy-MM-dd` of occurrence 0.
  final String? seriesStart;
}
