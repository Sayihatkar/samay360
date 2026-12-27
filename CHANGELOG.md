# Changelog

## 0.5.0

- Repeat a task daily, weekly, monthly or yearly.
- The next 14 repeats have reminders even if the app is not opened.
- Database version 3. Existing tasks are kept and do not repeat.

## 0.4.1

- Reminders ring like an alarm: the phone's alarm tone and vibration repeat until
  you respond.
- With "Alarms & reminders" allowed, reminders are set as alarm clocks.

## 0.4.0

- Search tasks by title and notes, with status and category filters and sorting.
- Recycle Bin: restore, delete for ever, or empty it, always with confirmation.
- The build now also checks code formatting. No database change.

## 0.3.0

- Reminders for tasks with a time, with sound and vibration, set again after a
  restart and updated on edit, complete and delete.
- Permission explanations, a warning on Home and a Reminders section in Profile.
- Android compile level 37. No database change.

## 0.2.0

- Bottom navigation: Home, Planner, Add, Reports, Profile.
- New dashboard, Planner, Reports and Profile screens.
- Tasks now have a date, optional time, category, importance and notes, and can
  be edited.
- Database schema 2. Version 1 data is upgraded without loss.

## 0.1.0

- Project setup for Android (`com.samay360.app`).
- Home screen: greeting, date, today's progress and today's tasks.
- Add, complete, delete and undo tasks. Unfinished tasks carry over.
- Marathi, Hindi and English. Light, dark and phone-default themes.
- Encrypted local SQLite database (schema version 1).
- GitHub Actions workflow that analyzes, tests and builds an APK.
- Fixed before first build: long Marathi, Hindi or emoji titles accepted by the
  text field could be rejected when saving.
