import 'package:material_ui/material_ui.dart';

import '../../core/day.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';

/// Deleted tasks. Nothing leaves it unless the user says so.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key, required this.controller});

  final HomeController controller;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final strings = AppStrings.of(context);
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          TextButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.deleteForever),
          ),
        ],
      ),
    );
    return agreed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final localizations = MaterialLocalizations.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tasks = controller.deletedTasks();
        return Scaffold(
          appBar: AppBar(
            title: Text(strings.recycleBin),
            actions: [
              if (tasks.isNotEmpty)
                IconButton(
                  key: const Key('empty-bin'),
                  tooltip: strings.emptyBin,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () async {
                    final yes = await _confirm(
                      context,
                      title: strings.emptyBin,
                      message: strings.emptyBinBody,
                    );
                    if (yes) controller.emptyTrash();
                  },
                ),
            ],
          ),
          body: PageBody(
            children: [
              Text(strings.recycleBinNote),
              const SizedBox(height: 12),
              if (tasks.isEmpty)
                EmptyState(
                  icon: Icons.delete_outline,
                  message: strings.recycleBinEmpty,
                )
              else
                for (final task in tasks)
                  Padding(
                    key: ValueKey(task.id),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          localizations.formatMediumDate(
                            parseDay(task.dueDate),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: strings.restore,
                              icon: const Icon(Icons.restore_from_trash),
                              onPressed: () => controller.restore(task),
                            ),
                            IconButton(
                              tooltip: strings.deleteForever,
                              icon: const Icon(Icons.delete_forever_outlined),
                              onPressed: () async {
                                final yes = await _confirm(
                                  context,
                                  title: strings.deleteForever,
                                  message:
                                      '${task.title}\n\n'
                                      '${strings.deleteForeverBody}',
                                );
                                if (yes) controller.deleteForever(task);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
