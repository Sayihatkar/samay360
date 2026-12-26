import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_strings.dart';

class GreetingHeader extends StatelessWidget {
  const GreetingHeader({super.key, required this.now, this.userName = ''});

  final DateTime now;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final greeting = switch (now.hour) {
      >= 5 && < 12 => strings.goodMorning,
      >= 12 && < 17 => strings.goodAfternoon,
      _ => strings.goodEvening,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          userName.isEmpty ? greeting : '$greeting, $userName',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          MaterialLocalizations.of(context).formatFullDate(now),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
