# SAMAY360

Your Life. Your Time. Your Assistant.

An offline-first Android app in Marathi, Hindi and English.

## What version 0.5.0 does

- **Home:** greeting, date, today's progress, pending and completed counts,
  today's tasks and upcoming tasks.
- **Planner:** week view, any date, filters and overdue tasks.
- **Add:** title, date, time, category, importance and notes. Tap a task to edit.
- **Reports:** last 7 or 30 days, a 7-day chart and totals by category.
- **Profile:** your name, language, theme, privacy note, licences and version.

- **Search and Recycle Bin:** search from Home; the bin is in Profile.
- **Repeat:** daily, weekly, monthly or yearly.
- **Reminders:** a notification at the time set on a task. See
  `docs/PHONE_TESTS.md`.

Works offline with an encrypted database on the phone. Not included yet: voice,
backup and ads.

## Reminder limits

- Delivery cannot be guaranteed: battery savers, some phone makers and force stop
  can delay or block reminders.
- Without "Alarms & reminders" access they may be late.
- After a time-zone change, open the app once so reminders move to the new zone.
- The title and notes of upcoming reminders are also stored unencrypted in the
  app's private storage, so Android can show them.
- Only the nearest 100 reminders are scheduled at a time.
- Tapping a notification opens the app, not the individual task.

## Upload to an existing GitHub repository (from a computer)

Uploading replaces files with the same name but **does not delete** other files.
Old files can break the build, so first check the repository for these and delete
them: `android/build.gradle`, `android/settings.gradle`,
`android/app/build.gradle` (without `.kts`), `pubspec.lock`, old `.dart` files
under `lib/` or `test/`, and other workflows in `.github/workflows/`.
If the repository has anything you want to keep, upload to a new branch.

1. Unzip `samay360.zip`.
2. Show hidden files. Windows: View > Show > Hidden items. Mac: Cmd+Shift+.
3. In the repository select **Add file > Upload files**.
4. Open the unzipped `samay360` folder, select everything **inside** it and drag
   it onto the page. `pubspec.yaml` must end up at the top level.
5. Select **Commit changes**.
6. Open `.github/workflows/build-apk.yml` and check that it has the new content.
   If it is missing, use **Add file > Create new file** with that full path.

## Get the APK

1. Open the **Actions** tab, then **Build Android APK**.
2. If no run has started, select **Run workflow**.
3. When the run shows a green tick, open it and download **samay360-apk**.
4. Unzip it, copy `app-release.apk` to an Android 7.0 or newer phone, open it and
   allow installation from that source.

The APK is built and uploaded only when analysis, tests and the build all pass.
If a run fails, there is no APK. Open the red step and copy the error lines.

## Test builds are temporary

The APK is signed with a throwaway debug key that differs between builds. Android
will refuse to install a newer build over an older one. Uninstalling first
**deletes the app's data**, and backup does not exist yet, so do not keep
important information in this version. A private upload key stored in GitHub
Secrets is needed before real use. Never commit a key file.

## Files

```
.github/workflows/build-apk.yml   analyzes, tests, builds the APK
android/                          Android project
lib/app/ core/ data/ design/ l10n/
lib/features/  shell, home, planner, tasks, reports, profile
test/                             data and screen tests
```
