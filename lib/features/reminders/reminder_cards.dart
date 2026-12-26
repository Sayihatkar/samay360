import 'package:material_ui/material_ui.dart';

import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import 'reminder_coordinator.dart';
import 'reminder_prompts.dart';

/// Shown on Home only while a reminder is waiting but cannot be shown.
class RemindersOffBanner extends StatelessWidget {
  const RemindersOffBanner({super.key, required this.reminders});

  final ReminderCoordinator reminders;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: reminders,
      builder: (context, _) {
        if (!reminders.isReady ||
            reminders.notificationsAllowed ||
            !reminders.hasUpcomingReminders) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            color: colors.errorContainer,
            child: ListTile(
              key: const Key('reminders-off'),
              leading: const Icon(Icons.notifications_off_outlined),
              title: Text(strings.remindersOff),
              subtitle: Text(strings.remindersOffBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => askForNotifications(context, reminders),
            ),
          ),
        );
      },
    );
  }
}

/// The Reminders section of the Profile screen.
class ReminderSettings extends StatelessWidget {
  const ReminderSettings({super.key, required this.reminders});

  final ReminderCoordinator reminders;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ListenableBuilder(
      listenable: reminders,
      builder: (context, _) {
        Widget status({
          required IconData icon,
          required String label,
          required bool allowed,
          required VoidCallback onAllow,
        }) => ListTile(
          leading: Icon(icon),
          title: Text(label),
          subtitle: Text(allowed ? strings.allowed : strings.notAllowed),
          trailing: allowed
              ? const Icon(Icons.check_circle_outline)
              : TextButton(onPressed: onAllow, child: Text(strings.allow)),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(strings.reminders),
            Card(
              child: Column(
                children: [
                  status(
                    icon: Icons.notifications_outlined,
                    label: strings.notifications,
                    allowed: reminders.notificationsAllowed,
                    onAllow: () => askForNotifications(context, reminders),
                  ),
                  status(
                    icon: Icons.alarm,
                    label: strings.onTimeAlarms,
                    allowed: reminders.exactAllowed,
                    onAllow: () => askForExactAlarms(context, reminders),
                  ),
                  ListTile(
                    leading: const Icon(Icons.volume_up_outlined),
                    title: Text(strings.soundSettings),
                    subtitle: Text(strings.soundNote),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: reminders.openNotificationSettings,
                  ),
                  ListTile(
                    leading: const Icon(Icons.notification_add_outlined),
                    title: Text(strings.testReminder),
                    subtitle: Text(strings.testReminderHint),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      if (!reminders.notificationsAllowed) {
                        await askForNotifications(context, reminders);
                        if (!reminders.notificationsAllowed) return;
                      }
                      await reminders.scheduleTest();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            reminders.hasFailed
                                ? strings.reminderFailed
                                : strings.testScheduled,
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.battery_alert_outlined),
                    title: Text(strings.batteryTitle),
                    subtitle: Text(strings.batteryNote),
                  ),
                  if (reminders.hasFailed)
                    ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Text(strings.reminderFailed),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
