import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import 'reminder_coordinator.dart';

Future<bool> _explain(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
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
          child: Text(strings.notNow),
        ),
        TextButton(
          key: const Key('permission-continue'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return agreed ?? false;
}

/// Asks for notification access, explaining first. If Android will not ask
/// again, offers its settings screen.
Future<void> askForNotifications(
  BuildContext context,
  ReminderCoordinator reminders,
) async {
  final strings = AppStrings.of(context);
  final agreed = await _explain(
    context,
    title: strings.allowNotificationsTitle,
    message: strings.allowNotificationsBody,
    action: strings.allow,
  );
  if (!agreed) return;
  await reminders.requestNotifications();
  if (reminders.notificationsAllowed || !context.mounted) return;
  final open = await _explain(
    context,
    title: strings.remindersOff,
    message: strings.openSettingsBody,
    action: strings.openSettings,
  );
  if (open) await reminders.openNotificationSettings();
}

/// Explains exact alarms before opening Android's screen for them.
Future<void> askForExactAlarms(
  BuildContext context,
  ReminderCoordinator reminders,
) async {
  final strings = AppStrings.of(context);
  final agreed = await _explain(
    context,
    title: strings.exactTitle,
    message: strings.exactBody,
    action: strings.openSettings,
  );
  if (agreed) await reminders.requestExactAlarms();
}
