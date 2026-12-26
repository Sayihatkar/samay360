import 'package:material_ui/material_ui.dart';

import '../../core/day.dart';
import '../../core/task_views.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import '../tasks/task_actions.dart';

enum _Filter { all, pending, completed }

/// Tasks day by day, with a week strip.
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({
    super.key,
    required this.controller,
    required this.onDayChanged,
  });

  final HomeController controller;

  /// Tells the shell which day a new task should start with.
  final ValueChanged<DateTime?> onDayChanged;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  /// Null follows today, even when the date changes.
  DateTime? _picked;
  _Filter _filter = _Filter.all;

  void _select(DateTime day) {
    final today = DateUtils.dateOnly(widget.controller.now);
    setState(() => _picked = DateUtils.isSameDay(day, today) ? null : day);
    widget.onDayChanged(_picked);
  }

  Future<void> _pickDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) _select(picked);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final localizations = MaterialLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final now = widget.controller.now;
        final today = DateUtils.dateOnly(now);
        final selected = _picked ?? today;
        final weekStart = addDays(selected, 1 - selected.weekday);
        final overdue = DateUtils.isSameDay(selected, today)
            ? overdueTasks(widget.controller.tasks, now)
            : null;
        final tasks = tasksOn(widget.controller.tasks, selected)
            .where(
              (t) => switch (_filter) {
                _Filter.all => true,
                _Filter.pending => !t.isCompleted,
                _Filter.completed => t.isCompleted,
              },
            )
            .toList();
        final busy = {
          for (final t in widget.controller.tasks)
            if (!t.isCompleted) t.dueDate,
        };
        return Scaffold(
          appBar: AppBar(
            title: Text(strings.navPlanner),
            actions: [
              IconButton(
                tooltip: strings.today,
                icon: const Icon(Icons.today),
                onPressed: () => _select(today),
              ),
              IconButton(
                tooltip: strings.pickDate,
                icon: const Icon(Icons.calendar_month),
                onPressed: () => _pickDate(selected),
              ),
            ],
          ),
          body: PageBody(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: strings.previousWeek,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _select(addDays(selected, -7)),
                  ),
                  Expanded(
                    child: Text(
                      localizations.formatMonthYear(selected),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.nextWeek,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _select(addDays(selected, 7)),
                  ),
                ],
              ),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: _DayCell(
                        day: addDays(weekStart, i),
                        selected: selected,
                        today: today,
                        hasTasks: busy.contains(dayKey(addDays(weekStart, i))),
                        onTap: _select,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (filter, label) in [
                    (_Filter.all, strings.all),
                    (_Filter.pending, strings.pending),
                    (_Filter.completed, strings.completed),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              if (overdue != null &&
                  overdue.isNotEmpty &&
                  _filter != _Filter.completed) ...[
                SectionTitle(strings.overdue),
                for (final task in overdue)
                  taskTile(context, widget.controller, task),
              ],
              SectionTitle(localizations.formatFullDate(selected)),
              if (tasks.isEmpty)
                EmptyState(
                  icon: Icons.event_note_outlined,
                  message: strings.noTasksOnDay,
                )
              else
                for (final task in tasks)
                  taskTile(context, widget.controller, task),
            ],
          ),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.hasTasks,
    required this.onTap,
  });

  final DateTime day;
  final DateTime selected;
  final DateTime today;
  final bool hasTasks;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final isSelected = DateUtils.isSameDay(day, selected);
    final foreground = isSelected ? colors.onPrimary : colors.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: localizations.formatFullDate(day),
        excludeSemantics: true,
        onTap: () => onTap(day),
        child: Material(
          color: isSelected ? colors.primary : colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: DateUtils.isSameDay(day, today)
                  ? colors.primary
                  : colors.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('day-${dayKey(day)}'),
            onTap: () => onTap(day),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      localizations.narrowWeekdays[day.weekday % 7],
                      style: TextStyle(color: foreground, fontSize: 12),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.circle,
                    size: 6,
                    color: hasTasks ? foreground : Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
