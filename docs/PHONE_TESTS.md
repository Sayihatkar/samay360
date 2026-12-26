# Reminder tests on a real phone

None of these has been run. Record Pass or Fail, the phone and Android version.

| # | Steps | Expected |
| --- | --- | --- |
| 1 | Profile > Test a reminder, keep the app open | Notification with sound and vibration in about 30 seconds |
| 2 | Same, then press Home | Arrives in the background |
| 3 | Same, then swipe the app away from recent apps | Arrives while closed |
| 4 | Add a task 3 minutes ahead with a note | Rings at that time with title and note |
| 5 | Add a task, move it 2 minutes later | Rings once, at the new time only |
| 6 | Add a task, delete it before its time | Nothing rings |
| 7 | Add a task, mark it done before its time | Nothing rings |
| 8 | Add a task 5 minutes ahead, restart the phone, unlock, do not open the app | Rings |
| 9 | Refuse notifications, add a timed task | Explanation, settings offer, warning on Home |
| 10 | Turn notifications on in Android settings and return | Warning disappears, reminder rings |
| 11 | Turn off "Alarms & reminders", add a task | Rings, possibly late |
| 12 | Change the time zone, open the app | Rings at the task's clock time in the new zone |
| 13 | Turn on battery saver, lock the phone for an hour | Note whether it is late or missing |
| 14 | Silent mode and Do Not Disturb | Silent: alarm still sounds. Do Not Disturb: follows its alarm setting |

Notification sound and vibration are fixed by Android when the reminder channel
is first created; change them in Android's notification settings.
