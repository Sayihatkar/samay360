import 'package:material_ui/material_ui.dart';

import '../../data/database/task.dart';
import '../../data/database/task_repository.dart';

/// The tasks shared by all screens. Every change reloads from the database.
class HomeController extends ChangeNotifier {
  HomeController(this._repository);

  final TaskRepository _repository;
  List<Task> _tasks = const [];

  List<Task> get tasks => _tasks;
  DateTime get now => _repository.now();

  List<Task> deletedTasks() => _repository.deleted();

  void deleteForever(Task task) {
    _repository.deleteForever(task.id);
    load();
  }

  void emptyTrash() {
    _repository.emptyTrash();
    load();
  }

  void load() {
    _tasks = _repository.all();
    notifyListeners();
  }

  void add({
    required String title,
    required String dueDate,
    String? dueTime,
    TaskCategory category = TaskCategory.personal,
    bool isImportant = false,
    String? notes,
    Repeat repeat = Repeat.none,
  }) {
    _repository.add(
      title: title,
      dueDate: dueDate,
      dueTime: dueTime,
      category: category,
      isImportant: isImportant,
      notes: notes,
      repeat: repeat,
    );
    load();
  }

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
    _repository.update(
      id,
      title: title,
      dueDate: dueDate,
      dueTime: dueTime,
      category: category,
      isImportant: isImportant,
      notes: notes,
      repeat: repeat,
    );
    load();
  }

  void toggle(Task task) {
    _repository.setCompleted(task.id, completed: !task.isCompleted);
    load();
  }

  void delete(Task task) {
    _repository.delete(task.id);
    load();
  }

  void restore(Task task) {
    _repository.restore(task.id);
    load();
  }
}
