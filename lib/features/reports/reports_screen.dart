import 'package:material_ui/material_ui.dart';

import '../../core/task_views.dart';
import '../../data/database/task.dart';
import '../../design/category_style.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import '../home/widgets/stat_tile.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.controller});

  final HomeController controller;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.navReports)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final report = Report(
            widget.controller.tasks,
            widget.controller.now,
            days: _days,
          );
          Widget pair(Widget left, Widget right) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: left),
                const SizedBox(width: 12),
                Expanded(child: right),
              ],
            ),
          );
          return PageBody(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(strings.last7Days),
                    selected: _days == 7,
                    onSelected: (_) => setState(() => _days = 7),
                  ),
                  ChoiceChip(
                    key: const Key('report-30'),
                    label: Text(strings.last30Days),
                    selected: _days == 30,
                    onSelected: (_) => setState(() => _days = 30),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              pair(
                StatTile(
                  key: const Key('report-rate'),
                  icon: Icons.percent,
                  value: '${report.percent}%',
                  label: strings.completionRate,
                ),
                StatTile(
                  key: const Key('report-completed'),
                  icon: Icons.task_alt,
                  value: '${report.completed}',
                  label: strings.completed,
                ),
              ),
              const SizedBox(height: 12),
              pair(
                StatTile(
                  key: const Key('report-pending'),
                  icon: Icons.pending_actions,
                  value: '${report.pending}',
                  label: strings.pending,
                  color: colors.tertiary,
                ),
                StatTile(
                  key: const Key('report-overdue'),
                  icon: Icons.error_outline,
                  value: '${report.overdue}',
                  label: strings.overdueNow,
                  color: colors.error,
                ),
              ),
              SectionTitle(strings.completedChart),
              _WeekChart(days: report.lastSevenDays),
              SectionTitle(strings.byCategory),
              if (report.total == 0)
                EmptyState(
                  icon: Icons.insights_outlined,
                  message: strings.noReportData,
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (final category in TaskCategory.values)
                          if (report.byCategory[category] case final count?)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        category.icon,
                                        color: category.color(theme.brightness),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(category.label(strings)),
                                      ),
                                      Text('$count'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(
                                    value: count / report.total,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(4),
                                    color: category.color(theme.brightness),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A plain bar chart of tasks completed on each of the last seven days.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});

  final List<({DateTime day, int completed})> days;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    var highest = 1;
    for (final entry in days) {
      if (entry.completed > highest) highest = entry.completed;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
        child: Row(
          children: [
            for (final entry in days)
              Expanded(
                child: Semantics(
                  label:
                      '${localizations.formatFullDate(entry.day)}: '
                      '${entry.completed}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('${entry.completed}'),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 96,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 18,
                            height: 4 + 92 * entry.completed / highest,
                            decoration: BoxDecoration(
                              color: entry.completed == 0
                                  ? colors.outlineVariant
                                  : colors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          localizations.narrowWeekdays[entry.day.weekday % 7],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
