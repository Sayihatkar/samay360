import 'package:material_ui/material_ui.dart';

import '../../../core/day.dart';
import '../../../data/database/task.dart';
import '../../../design/category_style.dart';
import '../../../l10n/app_strings.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.today,
    required this.onToggle,
    required this.onOpen,
    required this.onDelete,
  });

  final Task task;

  /// `yyyy-MM-dd`, used to mark overdue tasks.
  final String today;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final categoryColor = task.category.color(theme.brightness);
    final isOverdue = !task.isCompleted && task.dueDate.compareTo(today) < 0;
    final time = task.dueTime;

    Widget detail(IconData icon, String text, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onOpen,
          contentPadding: const EdgeInsets.only(left: 6, right: 4),
          leading: Checkbox(
            value: task.isCompleted,
            shape: const CircleBorder(),
            onChanged: (_) => onToggle(),
            semanticLabel: task.title,
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? colors.onSurfaceVariant : null,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              children: [
                detail(
                  task.category.icon,
                  task.category.label(strings),
                  categoryColor,
                ),
                if (task.dueDate != today)
                  detail(
                    Icons.event_outlined,
                    localizations.formatShortMonthDay(parseDay(task.dueDate)),
                    colors.onSurfaceVariant,
                  ),
                if (time != null)
                  detail(
                    Icons.schedule,
                    localizations.formatTimeOfDay(
                      TimeOfDay(
                        hour: int.parse(time.substring(0, 2)),
                        minute: int.parse(time.substring(3)),
                      ),
                    ),
                    colors.onSurfaceVariant,
                  ),
                if (task.repeat != Repeat.none)
                  detail(
                    Icons.repeat,
                    task.repeat.label(strings),
                    colors.onSurfaceVariant,
                  ),
                if (task.isImportant)
                  detail(Icons.flag, strings.important, colors.error),
                if (isOverdue)
                  detail(Icons.error_outline, strings.overdue, colors.error),
              ],
            ),
          ),
          trailing: IconButton(
            tooltip: strings.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
