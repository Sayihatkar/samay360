import 'package:material_ui/material_ui.dart';

import '../../core/day.dart';
import '../../data/database/task.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import '../home/widgets/task_tile.dart';
import 'task_editor_screen.dart';

/// Opens the editor to add a task, or to change [task].
Future<void> openTaskEditor(
  BuildContext context,
  HomeController controller, {
  Task? task,
  DateTime? day,
}) async {
  final strings = AppStrings.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final result = await Navigator.of(context).push<EditorResult>(
    MaterialPageRoute(
      builder: (_) =>
          TaskEditorScreen(controller: controller, task: task, day: day),
    ),
  );
  if (result == null) return;
  messenger.hideCurrentSnackBar();
  if (result == EditorResult.deleted && task != null) {
    _showUndo(messenger, strings, controller, task);
  } else {
    messenger.showSnackBar(SnackBar(content: Text(strings.taskSaved)));
  }
}

void _showUndo(
  ScaffoldMessengerState messenger,
  AppStrings strings,
  HomeController controller,
  Task task,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(strings.taskDeleted),
        persist: false,
        action: SnackBarAction(
          label: strings.undo,
          onPressed: () => controller.restore(task),
        ),
      ),
    );
}

/// A [TaskTile] wired to complete, edit and delete.
Widget taskTile(BuildContext context, HomeController controller, Task task) {
  return TaskTile(
    key: ValueKey(task.id),
    task: task,
    today: dayKey(controller.now),
    onToggle: () => controller.toggle(task),
    onOpen: () => openTaskEditor(context, controller, task: task),
    onDelete: () {
      final messenger = ScaffoldMessenger.of(context);
      final strings = AppStrings.of(context);
      controller.delete(task);
      _showUndo(messenger, strings, controller, task);
    },
  );
}
