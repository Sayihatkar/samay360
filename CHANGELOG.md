# Changelog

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
