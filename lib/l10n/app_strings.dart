import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'strings_en.dart';
import 'strings_hi.dart';
import 'strings_mr.dart';

/// Every user-visible text. A language that misses one fails to compile.
abstract class AppStrings {
  const AppStrings();

  static const supportedLocales = [Locale('en'), Locale('hi'), Locale('mr')];
  static const LocalizationsDelegate<AppStrings> delegate = _Delegate();

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  static AppStrings forLanguage(String code) => switch (code) {
    'hi' => const StringsHi(),
    'mr' => const StringsMr(),
    _ => const StringsEn(),
  };

  String get reminders;
  String get reminder;
  String get channelDescription;
  String get reminderNeedsTime;
  String get reminderWillRing;
  String get reminderPast;
  String get remindersOff;
  String get remindersOffBody;
  String get allowNotificationsTitle;
  String get allowNotificationsBody;
  String get openSettingsBody;
  String get exactTitle;
  String get exactBody;
  String get allow;
  String get notNow;
  String get openSettings;
  String get notifications;
  String get onTimeAlarms;
  String get allowed;
  String get notAllowed;
  String get soundSettings;
  String get soundNote;
  String get testReminder;
  String get testReminderHint;
  String get testScheduled;
  String get testReminderTitle;
  String get testReminderBody;
  String get batteryTitle;
  String get batteryNote;
  String get reminderFailed;
  String get search;
  String get searchHint;
  String get noResults;
  String get sortBy;
  String get sortDate;
  String get sortTitle;
  String get sortNewest;
  String get recycleBin;
  String get recycleBinEmpty;
  String get recycleBinNote;
  String get restore;
  String get deleteForever;
  String get deleteForeverBody;
  String get emptyBin;
  String get emptyBinBody;
  String get repeat;
  String get repeatNone;
  String get repeatDaily;
  String get repeatWeekly;
  String get repeatMonthly;
  String get repeatYearly;
  String get repeatNote;
  String get goodMorning;
  String get goodAfternoon;
  String get goodEvening;
  String get todaysProgress;
  String get progressNone;
  String get progressGoing;
  String get progressDone;
  String get todaysTasks;
  String get noTasks;
  String get upcoming;
  String get noUpcoming;
  String get openPlanner;
  String get noTasksOnDay;
  String get navHome;
  String get navPlanner;
  String get navAdd;
  String get navReports;
  String get navProfile;
  String get addTask;
  String get editTask;
  String get taskTitle;
  String get titleRequired;
  String get date;
  String get today;
  String get tomorrow;
  String get pickDate;
  String get time;
  String get addTime;
  String get removeTime;
  String get category;
  String get categoryPersonal;
  String get categoryWork;
  String get categoryHome;
  String get categoryHealth;
  String get categoryMoney;
  String get important;
  String get notes;
  String get save;
  String get cancel;
  String get delete;
  String get undo;
  String get taskSaved;
  String get taskDeleted;
  String get overdue;
  String get overdueNow;
  String get all;
  String get pending;
  String get completed;
  String get previousWeek;
  String get nextWeek;
  String get last7Days;
  String get last30Days;
  String get completionRate;
  String get completedChart;
  String get byCategory;
  String get noReportData;
  String get settings;
  String get yourName;
  String get addYourName;
  String get nameHint;
  String get language;
  String get theme;
  String get systemDefault;
  String get lightTheme;
  String get darkTheme;
  String get about;
  String get privacyTitle;
  String get privacyText;
  String get licences;
  String get version;
  String get startupError;
  String get retry;
}

class _Delegate extends LocalizationsDelegate<AppStrings> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) =>
      const ['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings.forLanguage(locale.languageCode));

  @override
  bool shouldReload(_Delegate old) => false;
}
