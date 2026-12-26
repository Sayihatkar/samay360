# Road to SAMAY360 1.0.0

Status as of version 0.4.0. "Built" means the code exists. Nothing is "verified"
until the GitHub build passes and it has been tried on a phone.

## Progress against the 32 sections

| # | Section | Status | Still to do |
| --- | --- | --- | --- |
| 1 | Identity | Partly | Ads |
| 2 | UI and themes | Partly | Review on a real phone |
| 3 | Three languages | Built for current screens | Native-speaker review |
| 4 | Dashboard | Partly | Progress ring details, important and overdue cards, quick add |
| 5 | Tasks | Partly | Description, 3 priorities, location, subtasks, archive, history |
| 6 | Reminders | Partly | Several intervals, snooze, action buttons, own settings |
| 7 | Recurring tasks | Not started | |
| 8 | Planner | Partly (day and week) | Month view, events |
| 9 | Voice | Not started | |
| 10 | Habits | Not started | |
| 11 | Focus | Not started | |
| 12 | Family | Not started | |
| 13 | Business | Not started | |
| 14 | Money | Not started | |
| 15 | Documents | Not started | |
| 16 | Reports | Partly | Monthly, yearly, habits, focus, money |
| 17 | Global search | Tasks only | Other modules, search history |
| 18 | Quick Add | Tasks only | Other item types |
| 19 | Widgets | Not started | |
| 20 | Export | Not started | |
| 21 | Recycle Bin | Tasks only | Events and notes when they exist |
| 22 | Custom categories | Not started | |
| 23 | Update checker | Not started | Needs your manifest address |
| 24 | Backup and restore | Not started | |
| 25 | App lock and privacy | Encrypted database only | PIN, biometrics, clear data |
| 26 | AdMob | Not started | Needs your AdMob IDs for release |
| 27 | Settings | Partly | Week start, date and time formats, defaults |
| 28 | Quality | Ongoing | |
| 29 | Tests | Partly | Each module as it is built |
| 30 | Delivery | Partly | Backup guide when backup exists |
| 31 | Acceptance | Not started | After all modules |
| 32 | Method | Ongoing | |

## Order of work

Each stage ends with a passing build and a phone check.

1. **0.4.x** Search and Recycle Bin (done in code).
2. **0.5** Full tasks: database version 3, priorities, subtasks, custom categories,
   archive, history.
3. **0.6** Backup and restore. It comes early so later changes cannot cost data.
4. **0.7** Recurring tasks, events, month calendar, snooze and several reminders.
5. **0.8** Money, habits, focus.
6. **0.9** Documents, family, business, global search, quick add, reports.
7. **0.10** Export, app lock, widgets, voice.
8. **1.0** AdMob, update checker, full testing.

## Risks found

- **Nothing since the first build is confirmed.** Adding modules on top of an
  unbuilt version makes faults harder to find.
- **Signing key.** Each build is signed with a new temporary key, so updates do
  not install over the old app and uninstalling deletes data. A permanent key is
  needed before real use.
- **Marathi and Hindi PDFs.** The common Dart PDF library does not shape
  Devanagari correctly. Export must use Android's own text drawing.
- **Ads against offline and privacy.** AdMob adds internet access and data
  collection by Google. The privacy text and policy must change with it.
- **Voice.** Uses the phone's recognizer. Offline support differs by phone.
- **App lock.** Biometrics need a change to the Android main screen class.
- **Widgets.** Need native Android layouts and code, testable only on a phone.
- **Notification buttons.** They run while the app is closed and must open the
  encrypted database safely.
- **Recurring tasks.** Need separate series and occurrence records so that
  repeats are never generated twice.
- **Priorities.** The stored `priority` column now means "important"; three
  priorities need a migration that keeps it.
- **Money.** Amounts must be stored as whole paise, never decimals.
- **Family.** One phone only. No syncing between phones.
