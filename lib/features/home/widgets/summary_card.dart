import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_strings.dart';

/// Today's progress on a brand-coloured card.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = total == 0 ? 0.0 : completed / total;
    final message = total == 0
        ? strings.progressNone
        : completed == total
        ? strings.progressDone
        : strings.progressGoing;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.tertiary],
        ),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 84,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  color: colors.onPrimary,
                  backgroundColor: colors.onPrimary.withValues(alpha: 0.25),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: FittedBox(
                    child: Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.todaysProgress,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(message, style: TextStyle(color: colors.onPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
