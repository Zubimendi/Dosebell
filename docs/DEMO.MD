# Dosebell: Demo Guide

## Goals

- A 90 to 120 second recorded demo for the README and portfolio
- A 5 minute live version for interviews
- Prove three things: the reminder arrives with the app closed, actions work from the notification, and the app tells the truth about reliability

## Setup (the evening before)

| Item | Detail |
|---|---|
| Device | A real Android phone (physical device only; emulators are unreliable for alarms) with Dosebell installed as a release or profile build |
| Demo data | Fictional medications only ("Demo Tablet A", "Demo Vitamin"); never real medication names; a dev-only "Load demo data" action creates 3 medications and 14 days of history |
| Dev tools | A debug-only "Reliability lab" screen: schedule a test dose in 1 or 2 minutes, list the pending OS alerts, show the plan |
| Backend | PocketBase running, only for the sync segment |
| Recording | Android built-in recorder or `adb shell screenrecord`; a second device or camera to film the lock screen |
| Cleanup | Do Not Disturb off, battery above 50%, volume up |

## 90 second script

| Time | Screen | Action | Voiceover |
|---|---|---|---|
| 0:00 | Today | Show the Today screen | "Dosebell is a medication reminder built around reliability." |
| 0:08 | Add medication | Create a demo medication with a dose 2 minutes from now | "Add a medication, choose times, and it plans every upcoming dose." |
| 0:20 | Reminder health | Open Reminder health | "This screen checks what makes reminders fail: permissions, exact alarms, battery optimization, and how many alerts are planned." |
| 0:32 | Phone | Swipe the app away from recents; lock the screen | "I've closed the app and locked the phone." |
| 0:40 | Lock screen | Wait for the notification (cut or speed up the wait) | "The alert still arrives, with generic text for privacy." |
| 0:50 | Notification | Tap Taken from the notification | "I can mark it taken without opening the app." |
| 0:58 | Today | Open the app; the dose shows Taken | "It's already recorded." |
| 1:05 | Medications | Show stock decreasing and the refill warning | "Stock counts down and warns before I run out." |
| 1:15 | History | Show the calendar and adherence | "History and adherence, with the formula shown." |
| 1:25 | Close | Show the repo and architecture doc | "Pure planner, reconciler, simulation tests." |

## Reliability demos (live version)

1. **App closed:** schedule a dose 2 minutes ahead, close the app, wait, show the alert and tap an action.
2. **Reboot:** schedule a dose 5 minutes ahead, restart the phone, wait, show the alert (the plan is restored when the system sends the boot event or when the background task runs; record what actually happens on the test device).
3. **Force-stop:** force-stop the app, show that no alert arrives, open the app, and show the Reminder health warning explaining it. This demonstrates honesty, not failure.
4. **Timezone change:** change the phone's time zone, return to the app, show the "time zone changed" banner and the updated plan.
5. **Permission revoked:** turn off exact alarms or notifications, show the red banner on Today and the Fix button.
6. **Reliability lab:** show the pending OS alerts list matching the plan, and the cap.

## Simulation segment (live version)

1. Open the simulation test file.
2. Run the 30-day simulation and show the invariants it asserts (cap, one alert per near-term dose, no stale alerts).
3. Show a daylight saving table test.

## Sync segment (optional)

1. Sign in on device A, add a medication, mark a dose Taken.
2. Sign in on device B and see the medication and the recorded dose.

## Shots to capture for the README

1. Today screen with a due dose
2. Add medication with the schedule preview
3. Reminder health with all checks
4. History calendar and adherence
5. The notification with actions (photographed or screenshotted)
6. Dark theme Today

## Turning the recording into a GIF

```bash
ffmpeg -i demo.mp4 -vf "fps=12,scale=360:-1:flags=lanczos" -loop 0 demo.gif
```

Keep the GIF under about 8 MB; keep the full MP4 for the portfolio site.

## Pre-demo checklist

- [ ] Demo data loaded (fictional only)
- [ ] Notification and exact alarm permissions granted
- [ ] Battery optimization setting checked
- [ ] Test reminder works with the app closed
- [ ] Do Not Disturb off, volume up
- [ ] Second camera or device ready for the lock screen
- [ ] 10 second test recording done
- [ ] Fallback video ready

## If something breaks live

Open the Reliability lab, show the pending alerts list, and explain what the plan says versus what the OS delivered. If an alert does not arrive, show the Reminder health screen and the force-stop explanation, then switch to the recorded demo.