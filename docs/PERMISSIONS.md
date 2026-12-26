# Android permissions

| Permission | Why | If refused |
| --- | --- | --- |
| POST_NOTIFICATIONS | Show reminders (Android 13+) | No reminders are shown |
| SCHEDULE_EXACT_ALARM | Ring at the exact time | Reminders may be late |
| RECEIVE_BOOT_COMPLETED | Set reminders again after restart | Not asked of the user |
| VIBRATE | Vibrate with a reminder | Not asked of the user |

The release app does not request internet access. Libraries can add entries to
the final manifest; check the built APK before publishing.
