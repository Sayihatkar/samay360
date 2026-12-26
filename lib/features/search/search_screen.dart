import 'package:material_ui/material_ui.dart';

import '../../core/task_search.dart';
import '../../data/database/task.dart';
import '../../design/category_style.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import '../tasks/task_actions.dart';

/// Finds tasks by words, status and category.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.controller});

  final HomeController controller;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  StatusFilter _status = StatusFilter.all;
  TaskCategory? _category;
  TaskSort _sort = TaskSort.date;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final statuses = {
      StatusFilter.all: strings.all,
      StatusFilter.pending: strings.pending,
      StatusFilter.completed: strings.completed,
      StatusFilter.overdue: strings.overdue,
    };
    final sorts = {
      TaskSort.date: strings.sortDate,
      TaskSort.importance: strings.important,
      TaskSort.title: strings.sortTitle,
      TaskSort.newest: strings.sortNewest,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.search),
        actions: [
          PopupMenuButton<TaskSort>(
            key: const Key('sort'),
            tooltip: strings.sortBy,
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (context) => [
              for (final entry in sorts.entries)
                CheckedPopupMenuItem(
                  value: entry.key,
                  checked: _sort == entry.key,
                  child: Text(entry.value),
                ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final results = searchTasks(
            widget.controller.tasks,
            now: widget.controller.now,
            query: _query.text,
            status: _status,
            category: _category,
            sort: _sort,
          );
          return PageBody(
            children: [
              TextField(
                key: const Key('search-field'),
                controller: _query,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: strings.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .deleteButtonTooltip,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_query.clear),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in statuses.entries)
                    ChoiceChip(
                      key: ValueKey('status-${entry.key.name}'),
                      label: Text(entry.value),
                      selected: _status == entry.key,
                      onSelected: (_) => setState(() => _status = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in TaskCategory.values)
                    FilterChip(
                      label: Text(category.label(strings)),
                      selected: _category == category,
                      onSelected: (on) =>
                          setState(() => _category = on ? category : null),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (results.isEmpty)
                EmptyState(icon: Icons.search_off, message: strings.noResults)
              else
                for (final task in results)
                  taskTile(context, widget.controller, task),
            ],
          );
        },
      ),
    );
  }
}
