import 'package:material_ui/material_ui.dart';

import '../../core/day.dart';
import '../../data/database/task.dart';
import '../../data/database/task_repository.dart';
import '../../design/category_style.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';

enum EditorResult { saved, deleted }

/// The form for adding or changing a task.
class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({
    super.key,
    required this.controller,
    this.task,
    this.day,
  });

  final HomeController controller;

  /// The task to change, or null to add a new one.
  final Task? task;

  /// The date a new task starts with. Today when null.
  final DateTime? day;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late DateTime _date;
  TimeOfDay? _time;
  late TaskCategory _category;
  late bool _important;
  late Repeat _repeat;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title);
    _notes = TextEditingController(text: task?.notes);
    _date = task != null
        ? parseDay(task.dueDate)
        : DateUtils.dateOnly(widget.day ?? widget.controller.now);
    final time = task?.dueTime;
    _time = time == null
        ? null
        : TimeOfDay(
            hour: int.parse(time.substring(0, 2)),
            minute: int.parse(time.substring(3)),
          );
    _category = task?.category ?? TaskCategory.personal;
    _important = task?.isImportant ?? false;
    _repeat = task?.repeat ?? Repeat.none;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  String _reminderNote(AppStrings strings) {
    final time = _time;
    if (time == null) return strings.reminderNeedsTime;
    final at = DateTime(
      _date.year,
      _date.month,
      _date.day,
      time.hour,
      time.minute,
    );
    return _repeat != Repeat.none || at.isAfter(widget.controller.now)
        ? strings.reminderWillRing
        : strings.reminderPast;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final time = _time;
    final dueTime = time == null ? null : timeKey(time.hour, time.minute);
    final task = widget.task;
    if (task == null) {
      widget.controller.add(
        title: _title.text,
        dueDate: dayKey(_date),
        dueTime: dueTime,
        category: _category,
        isImportant: _important,
        notes: _notes.text,
        repeat: _repeat,
      );
    } else {
      widget.controller.update(
        task.id,
        title: _title.text,
        dueDate: dayKey(_date),
        dueTime: dueTime,
        category: _category,
        isImportant: _important,
        notes: _notes.text,
        repeat: _repeat,
      );
    }
    Navigator.of(context).pop(EditorResult.saved);
  }

  void _delete() {
    widget.controller.delete(widget.task!);
    Navigator.of(context).pop(EditorResult.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(widget.controller.now);
    final tomorrow = addDays(today, 1);
    final isOtherDay =
        !DateUtils.isSameDay(_date, today) &&
        !DateUtils.isSameDay(_date, tomorrow);
    final time = _time;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? strings.addTask : strings.editTask),
        actions: [
          if (widget.task != null)
            IconButton(
              tooltip: strings.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        // A Column keeps every field alive, so typed text is never lost while
        // scrolling and the whole form is validated.
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('task-title'),
                      controller: _title,
                      autofocus: widget.task == null,
                      maxLength: TaskRepository.maxTitleLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(labelText: strings.taskTitle),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? strings.titleRequired
                          : null,
                    ),
                    SectionTitle(strings.date),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(strings.today),
                          selected: DateUtils.isSameDay(_date, today),
                          onSelected: (_) => setState(() => _date = today),
                        ),
                        ChoiceChip(
                          label: Text(strings.tomorrow),
                          selected: DateUtils.isSameDay(_date, tomorrow),
                          onSelected: (_) => setState(() => _date = tomorrow),
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.calendar_month, size: 18),
                          showCheckmark: false,
                          label: Text(
                            isOtherDay
                                ? localizations.formatMediumDate(_date)
                                : strings.pickDate,
                          ),
                          selected: isOtherDay,
                          onSelected: (_) => _pickDate(),
                        ),
                      ],
                    ),
                    SectionTitle(strings.time),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.schedule),
                          label: Text(
                            time == null
                                ? strings.addTime
                                : localizations.formatTimeOfDay(time),
                          ),
                          onPressed: _pickTime,
                        ),
                        if (time != null)
                          IconButton(
                            tooltip: strings.removeTime,
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => _time = null),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _reminderNote(strings),
                      style: theme.textTheme.bodySmall,
                    ),
                    SectionTitle(strings.repeat),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final repeat in Repeat.values)
                          ChoiceChip(
                            key: ValueKey('repeat-${repeat.name}'),
                            label: Text(repeat.label(strings)),
                            selected: _repeat == repeat,
                            onSelected: (_) => setState(() => _repeat = repeat),
                          ),
                      ],
                    ),
                    if (_repeat != Repeat.none) ...[
                      const SizedBox(height: 4),
                      Text(
                        strings.repeatNote,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    SectionTitle(strings.category),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in TaskCategory.values)
                          ChoiceChip(
                            avatar: Icon(
                              category.icon,
                              size: 18,
                              color: category.color(theme.brightness),
                            ),
                            showCheckmark: false,
                            label: Text(category.label(strings)),
                            selected: _category == category,
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.flag_outlined),
                      title: Text(strings.important),
                      value: _important,
                      onChanged: (value) => setState(() => _important = value),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('task-notes'),
                      controller: _notes,
                      maxLength: TaskRepository.maxNotesLength,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(labelText: strings.notes),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('task-save'),
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(strings.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
