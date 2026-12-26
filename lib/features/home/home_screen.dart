import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../core/task_views.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../reminders/reminder_cards.dart';
import '../reminders/reminder_coordinator.dart';
import '../search/search_screen.dart';
import '../tasks/task_actions.dart';
import 'home_controller.dart';
import 'widgets/greeting_header.dart';
import 'widgets/stat_tile.dart';
import 'widgets/summary_card.dart';

/// The dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.settings,
    required this.onOpenPlanner,
    this.reminders,
  });

  static const _upcomingShown = 5;

  final HomeController controller;
  final AppSettings settings;
  final VoidCallback onOpenPlanner;
  final ReminderCoordinator? reminders;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SAMAY360'),
        actions: [
          IconButton(
            key: const Key('open-search'),
            tooltip: strings.search,
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SearchScreen(controller: controller),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([controller, settings]),
        builder: (context, _) {
          final today = todayTasks(controller.tasks, controller.now);
          final upcoming = upcomingTasks(controller.tasks, controller.now);
          final completed = today.where((t) => t.isCompleted).length;
          return PageBody(
            children: [
              GreetingHeader(now: controller.now, userName: settings.userName),
              const SizedBox(height: 16),
              if (reminders case final reminders?)
                RemindersOffBanner(reminders: reminders),
              SummaryCard(completed: completed, total: today.length),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatTile(
                        key: const Key('stat-pending'),
                        icon: Icons.pending_actions,
                        value: '${today.length - completed}',
                        label: strings.pending,
                        color: colors.tertiary,
                        onTap: onOpenPlanner,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        key: const Key('stat-completed'),
                        icon: Icons.task_alt,
                        value: '$completed',
                        label: strings.completed,
                        onTap: onOpenPlanner,
                      ),
                    ),
                  ],
                ),
              ),
              SectionTitle(strings.todaysTasks),
              if (today.isEmpty)
                EmptyState(icon: Icons.task_alt, message: strings.noTasks)
              else
                for (final task in today) taskTile(context, controller, task),
              SectionTitle(
                strings.upcoming,
                action: TextButton(
                  key: const Key('see-all'),
                  onPressed: onOpenPlanner,
                  child: Text(strings.openPlanner),
                ),
              ),
              if (upcoming.isEmpty)
                EmptyState(
                  icon: Icons.event_available_outlined,
                  message: strings.noUpcoming,
                )
              else
                for (final task in upcoming.take(_upcomingShown))
                  taskTile(context, controller, task),
            ],
          );
        },
      ),
    );
  }
}
