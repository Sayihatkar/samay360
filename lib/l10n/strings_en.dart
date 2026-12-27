import 'app_strings.dart';

class StringsEn extends AppStrings {
  const StringsEn();

  @override
  String get repeat => 'Repeat';
  @override
  String get repeatNone => 'Never';
  @override
  String get repeatDaily => 'Daily';
  @override
  String get repeatWeekly => 'Weekly';
  @override
  String get repeatMonthly => 'Monthly';
  @override
  String get repeatYearly => 'Yearly';
  @override
  String get repeatNote =>
      'Marking it done creates the next one. Deleting the waiting one stops the repeat.';
  @override
  String get search => 'Search';
  @override
  String get searchHint => 'Search titles and notes';
  @override
  String get noResults => 'No matching tasks';
  @override
  String get sortBy => 'Sort';
  @override
  String get sortDate => 'Date';
  @override
  String get sortTitle => 'Title';
  @override
  String get sortNewest => 'Newest first';
  @override
  String get recycleBin => 'Recycle Bin';
  @override
  String get recycleBinEmpty => 'The Recycle Bin is empty';
  @override
  String get recycleBinNote => 'Deleted tasks stay here until you remove them.';
  @override
  String get restore => 'Restore';
  @override
  String get deleteForever => 'Delete for ever';
  @override
  String get deleteForeverBody => 'This cannot be undone.';
  @override
  String get emptyBin => 'Empty the bin';
  @override
  String get emptyBinBody =>
      'Every task in the Recycle Bin will be deleted. This cannot be undone.';
  @override
  String get reminders => 'Reminders';
  @override
  String get reminder => 'Reminder';
  @override
  String get channelDescription => 'Alerts for tasks that have a time';
  @override
  String get reminderNeedsTime => 'Add a time to get a reminder.';
  @override
  String get reminderWillRing => 'A reminder will be set for this time.';
  @override
  String get reminderPast =>
      'This time has passed, so there will be no reminder.';
  @override
  String get remindersOff => 'Reminders are off';
  @override
  String get remindersOffBody => 'Tap to allow notifications.';
  @override
  String get allowNotificationsTitle => 'Allow notifications?';
  @override
  String get allowNotificationsBody =>
      'SAMAY360 needs this to remind you of tasks. Reminders are made on your phone and need no internet.';
  @override
  String get openSettingsBody =>
      'Turn notifications on for SAMAY360 in Android settings.';
  @override
  String get exactTitle => 'Ring on time?';
  @override
  String get exactBody =>
      'Allow "Alarms & reminders" for SAMAY360. Without it, a reminder may arrive late.';
  @override
  String get allow => 'Allow';
  @override
  String get notNow => 'Not now';
  @override
  String get openSettings => 'Open settings';
  @override
  String get notifications => 'Notifications';
  @override
  String get onTimeAlarms => 'On-time alarms';
  @override
  String get allowed => 'Allowed';
  @override
  String get notAllowed => 'Not allowed';
  @override
  String get soundSettings => 'Sound and vibration';
  @override
  String get soundNote =>
      'Rings like an alarm, at alarm volume, until you respond. Do Not Disturb settings still apply.';
  @override
  String get testReminder => 'Test a reminder';
  @override
  String get testReminderHint =>
      'Rings in about 30 seconds. You can close the app.';
  @override
  String get testScheduled => 'Test reminder set';
  @override
  String get testReminderTitle => 'SAMAY360 test';
  @override
  String get testReminderBody => 'Reminders are working on this phone.';
  @override
  String get batteryTitle => 'If reminders are late or missing';
  @override
  String get batteryNote =>
      "Allow SAMAY360 to run in the background in your phone's battery settings. After a force stop, open the app once.";
  @override
  String get reminderFailed => 'Could not set reminders on this phone';
  @override
  String get goodMorning => 'Good morning';
  @override
  String get goodAfternoon => 'Good afternoon';
  @override
  String get goodEvening => 'Good evening';
  @override
  String get todaysProgress => "Today's progress";
  @override
  String get progressNone => 'Add a task to start your day.';
  @override
  String get progressGoing => 'Keep going, one task at a time.';
  @override
  String get progressDone => 'All done for today!';
  @override
  String get todaysTasks => "Today's tasks";
  @override
  String get noTasks => 'No tasks yet. Add your first task for today.';
  @override
  String get upcoming => 'Upcoming';
  @override
  String get noUpcoming => 'Nothing planned for the coming days.';
  @override
  String get openPlanner => 'Open planner';
  @override
  String get noTasksOnDay => 'No tasks for this day.';
  @override
  String get navHome => 'Home';
  @override
  String get navPlanner => 'Planner';
  @override
  String get navAdd => 'Add';
  @override
  String get navReports => 'Reports';
  @override
  String get navProfile => 'Profile';
  @override
  String get addTask => 'Add task';
  @override
  String get editTask => 'Edit task';
  @override
  String get taskTitle => 'What do you need to do?';
  @override
  String get titleRequired => 'Please enter a task';
  @override
  String get date => 'Date';
  @override
  String get today => 'Today';
  @override
  String get tomorrow => 'Tomorrow';
  @override
  String get pickDate => 'Pick a date';
  @override
  String get time => 'Time';
  @override
  String get addTime => 'Add a time';
  @override
  String get removeTime => 'Remove time';
  @override
  String get category => 'Category';
  @override
  String get categoryPersonal => 'Personal';
  @override
  String get categoryWork => 'Work';
  @override
  String get categoryHome => 'Home';
  @override
  String get categoryHealth => 'Health';
  @override
  String get categoryMoney => 'Money';
  @override
  String get important => 'Important';
  @override
  String get notes => 'Notes (optional)';
  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get undo => 'Undo';
  @override
  String get taskSaved => 'Task saved';
  @override
  String get taskDeleted => 'Task deleted';
  @override
  String get overdue => 'Overdue';
  @override
  String get overdueNow => 'Overdue now';
  @override
  String get all => 'All';
  @override
  String get pending => 'Pending';
  @override
  String get completed => 'Completed';
  @override
  String get previousWeek => 'Previous week';
  @override
  String get nextWeek => 'Next week';
  @override
  String get last7Days => 'Last 7 days';
  @override
  String get last30Days => 'Last 30 days';
  @override
  String get completionRate => 'Completion rate';
  @override
  String get completedChart => 'Completed in the last 7 days';
  @override
  String get byCategory => 'Tasks by category';
  @override
  String get noReportData => 'No tasks in this period yet.';
  @override
  String get settings => 'Settings';
  @override
  String get yourName => 'Your name';
  @override
  String get addYourName => 'Add your name';
  @override
  String get nameHint => 'Used only in your greeting';
  @override
  String get language => 'Language';
  @override
  String get theme => 'Theme';
  @override
  String get systemDefault => 'Phone default';
  @override
  String get lightTheme => 'Light';
  @override
  String get darkTheme => 'Dark';
  @override
  String get about => 'About';
  @override
  String get privacyTitle => 'Your data stays on this phone';
  @override
  String get privacyText =>
      'Works offline. The database is encrypted; text of upcoming reminders is also kept by the app so Android can show it. Uninstalling deletes your data.';
  @override
  String get licences => 'Open-source licences';
  @override
  String get version => 'Version';
  @override
  String get startupError =>
      'SAMAY360 could not open its data. Nothing has been deleted.';
  @override
  String get retry => 'Try again';
}
