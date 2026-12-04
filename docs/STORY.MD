# Dosebell: Story

## The problem

People forget medication for ordinary reasons: a busy day, a late night, a phone restart. The apps meant to help often fail in the worst way: they stay silent. Phone makers add battery savers that kill background apps, Android cancels alarms when an app is force-stopped, and iOS limits an app to 64 pending alerts. The user finds out only after the missed dose.

A reminder app is only as good as its worst silent failure.

## Who it's for

- **The daily-medication user:** takes one or more medicines on a routine and wants a quiet, dependable nudge.
- **The person managing a course or a refill:** antibiotics with an end date, or monthly prescriptions that must not run out.

(Validation note, fill in after talking to 3 people who take regular medication: what has made them miss a dose, which apps they tried and why they stopped.)

## Honest framing

Medication reminders are a crowded category (Medisafe, MyTherapy and others). Dosebell does not compete on features or on medical content, and it gives no medical advice. It is a vehicle for demonstrating hard mobile engineering: dependable local scheduling under real operating system limits, time zone correct schedule expansion, a tested planner and reconciler, notification actions from a background callback, and a user-facing reliability check. I say that plainly in interviews. Health data is sensitive, so the app is also a lesson in defaults: generic notification text and no analytics.

## What I set out to prove

1. I can design scheduling as a pure, deterministic pipeline: schedules expand into dose events, a planner chooses what to alert for within the OS cap, and a scheduler reconciles the OS with the plan.
2. I can prove invariants with a simulation (never over the cap, every near-term pending dose has exactly one alert, no stale alerts for resolved doses).
3. I can handle time correctly: local wall-clock schedules, daylight saving shifts, timezone changes, and an injected clock.
4. I can make notification actions work from a background callback without corrupting the database.
5. I can recover from the real world: reboots, time changes, the app not being opened for days, and Android battery managers, using periodic top-up and a health screen.
6. I can be honest in the product about what cannot be guaranteed.

## Key decisions

| Decision | Why |
|---|---|
| Materialize dose events for the next 14 days | Gives the UI, history and planner a concrete, queryable set; regenerated deterministically |
| Deterministic dose ids from medication id and scheduled instant | Idempotent regeneration and cross-device sync without duplicates |
| Planner (pure) separate from scheduler (platform) | The planner is testable with no OS; the scheduler is a thin reconciler |
| Reconcile instead of "cancel all and reschedule" | Fewer gaps and races; safe to run any time, any number of times |
| Cap of 60 planned alerts | Fits iOS's 64 limit with headroom, and keeps Android behavior consistent |
| Local wall-clock times | "8:00 AM" should stay 8:00 AM; instants are computed at planning time |
| Periodic background top-up and replan on every app open | The plan never runs dry, even if the user does not open the app for days |
| Reminder health screen | Turns invisible failure into something the user can see and fix |
| Generic lock-screen text by default | A medication name can reveal a health condition |
| Notification actions through a background handler writing to the same database | One tap, no app launch |
| Stock tracking and refill warnings | A common real-world failure is simply running out |
| No medical logic | Avoids false authority and liability |
| Optional account and sync | Time to value first; same pattern as earlier projects |

## What happened (fill in after the build)

- Built in: __ hours over about a day and a half
- Device(s) tested: __ (model, Android version, battery saver state)
- Reliability tests: reboot __, swipe from recents __, force-stop __ (expected: reminders stop; health screen warns), timezone change __, battery saver __, Doze (screen off 30+ minutes) __
- Simulation: __ random events over __ simulated days, __ invariant violations found and fixed (write the best one)
- Best bug or surprise: (action callback race, DST, exact alarm permission, etc.)
- What I would change: (honest list)

## What I'd do next

A home screen widget, caregiver sharing, tapering schedules, and a backend on Go or Python with Postgres.

## Interview pitch (2 minutes)

"Dosebell is an offline-first medication reminder. Schedules expand into dose events for the next 14 days with deterministic ids. A pure planner picks which doses get an operating system alert within a cap of 60, and a platform scheduler reconciles the OS with the plan, so it is safe to run any time. The plan is rebuilt on app open, on edits, on timezone changes, after notification actions, and by a periodic background job. Notification actions (Taken, Snooze, Skip) run from a background callback that writes to the same database. I tested the invariants with a 30-day simulation using a fake clock and a fake notification gateway. Because reminders cannot be guaranteed on every phone, there's a health screen that checks permissions, exact alarms, battery optimization and the plan, and it explains force-stop behavior. Lock-screen text is generic by default because a medication name is sensitive."

## Likely deep-dive questions

| Question | Short answer |
|---|---|
| Why not just schedule repeating notifications? | Repeats cannot express changing schedules, snoozes, resolved doses or end dates, and cancelling or editing them is fragile. A plan plus reconcile is explicit and testable. |
| What is the iOS 64 notification limit? | iOS keeps only the soonest 64 pending local notifications. I plan up to 60 and top up whenever the app runs. |
| What happens if the user never opens the app? | A periodic background task replans. It is best-effort, so the health screen shows when it last ran and explains the limits. |
| How do you handle daylight saving and travel? | Schedules store wall-clock times and a timezone is applied at expansion. Nonexistent times shift forward; ambiguous times use the first occurrence. A timezone change triggers a replan. |
| How do notification actions work when the app is closed? | A top-level background callback receives the action, opens the database with a busy timeout, applies the state transition, and cancels related alerts. |
| What if the action callback and the UI write at once? | SQLite in WAL mode with a busy timeout, and the state machine makes transitions idempotent (marking Taken twice is a no-op). Fallback design: an action queue drained on app start. |
| Can reminders be guaranteed? | No. Force-stop clears Android alarms, and some phone makers kill apps. I detect what I can and tell the user honestly. |
| How is adherence defined? | Taken divided by taken plus skipped plus missed over the window; as-needed doses are excluded. The formula is shown in the app. |
| How do you test a scheduler? | A fake clock, a fake notification gateway and a seeded random simulation that asserts invariants after every step. |
| Why generic notification text? | Lock screens can be seen by anyone. Names are opt-in. |

## Implementation status

Pure scheduling, deterministic IDs, dose state transitions, missed-window logic, planning, reconciliation, Drift persistence, dose materialization, and a P0 UI shell are implemented and covered by automated tests. A real Android device was not attached, so closed-app notification delivery and platform battery behavior remain deferred.

### Medium tags

`Flutter` `Mobile Development` `SQLite` `Offline First` `Software Engineering` `Android` `System Design` `DST`

### LinkedIn tags

`#Flutter #Dart #MobileEngineering #OfflineFirst #SQLite #AndroidDev #SystemDesign #SoftwareReliability #MedicationReminder`