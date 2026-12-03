# Dosebell: Product Requirements Document

| Field | Value |
|---|---|
| Owner | Francis Offiong |
| Status | Draft v1 |
| Track | Mobile portfolio, Week 4, Project 7 |
| Stack | Flutter |
| Build window | Thu 3 Dec to Fri 4 Dec 2026 (dates to confirm) |
| Target ship | Fri 4 Dec 2026, 11 PM (hard stop) |

## 1. Summary

Dosebell is an offline-first medication reminder and dose log. Users define medications and schedules, get reliable local notifications with Taken, Snooze and Skip actions, track stock and refills, review history, and check the health of the reminder system. An optional account syncs data. It gives no medical advice.

## 2. Problem

Medication is easy to forget, and reminder apps fail silently because of operating system limits, battery managers and force-stops. Users need dependable reminders and honest information when reliability is at risk. (Validate with 3 people who take regular medication.)

## 3. Users

| Persona | Needs |
|---|---|
| Daily-medication user | A quiet, dependable reminder; one-tap logging; confidence it will ring |
| Course or refill manager | End dates, stock count and a refill warning |

## 4. Goals and non-goals

**Goals**
- G1. Every upcoming dose in the next 14 days has a planned operating system alert (within the cap), with no duplicates and no stale alerts
- G2. Notification actions (Taken, Snooze, Skip) work with the app closed
- G3. Schedules are time zone and daylight saving correct
- G4. Users can see and fix what would stop reminders (Reminder health)
- G5. Stock and refill warnings prevent running out
- G6. Privacy by default: generic lock-screen text, no analytics
- G7. Smooth on a low-end Android phone

**Non-goals**
- Medical advice, dose recommendations, interaction or allergy checks, drug databases
- Prescription management or pharmacy integration
- Caregiver sharing, family accounts
- Guaranteeing delivery on every device
- Encryption at rest
- Apple Watch or Wear OS apps

## 5. Scope and priorities

| Priority | Items |
|---|---|
| **P0** (must ship) | Onboarding with disclaimer and privacy choice; add, edit and archive medications; schedules (daily times, certain weekdays, every N days, as needed) with start and end dates; dose materialization for 14 days; Today screen with Taken, Snooze, Skip and Taken-at-time; undo; notifications with actions and generic text; planner (cap 60) and reconciler; replan triggers (app start and resume, edits, timezone change, notification actions, periodic background top-up); missed-dose logic; history calendar and adherence; stock tracking and refill warning; Reminder health screen with test reminder; reminder preferences; empty and error states; accessibility; docs |
| **P1** (should ship) | Every-N-hours and on/off cycle schedules; repeat reminders; dark theme; CSV export; app lock; per-medication color and icon polish; optional account with outbox sync and sync chip |
| **P2** (if time allows) | PDF export; home screen widget; as-needed minimum gap hints; localization; caregiver sharing |

**Cut order if behind schedule:** P2 items, then sync (ship local-only and say so), then PDF export, then app lock, then dark theme, then on/off cycles, then every-N-hours. Never cut: the planner and reconciler with tests, notification actions, the missed-dose logic, the Reminder health screen, stock tracking.

## 6. User stories and acceptance criteria

| ID | Story | Acceptance criteria | Pri |
|---|---|---|---|
| US-01 | As a new user, I understand what the app is and is not | First-run notice states it gives no medical advice; shown once and available in Settings | P0 |
| US-02 | I can add a medication | Name, strength text, form, color, instructions, schedule, start and optional end date, dose amount | P0 |
| US-03 | I can set a schedule | Daily times (up to 8), certain weekdays, every N days, or as needed; preview of the next doses | P0 |
| US-04 | I see today's doses | Sections for overdue, now, later, done; as-needed shown separately | P0 |
| US-05 | I can mark a dose Taken | One tap; records the time; decrements stock; Undo snackbar | P0 |
| US-06 | I can record a dose I took earlier | Time picker cannot select the future; the recorded time is stored | P0 |
| US-07 | I can skip or snooze | Skip is recorded; snooze choices 10, 30, 60 minutes; snoozed doses re-alert | P0 |
| US-08 | I get reminders on time | A notification at each scheduled time with the app closed; generic text by default | P0 |
| US-09 | I can act from the notification | Taken, Snooze, Skip work without opening the app; state is updated in the database | P0 |
| US-10 | Resolved doses stop alerting | After any action or manual change, pending alerts and repeats for that dose are cancelled | P0 |
| US-11 | The plan stays full | The planner keeps up to 60 upcoming alerts; the plan is rebuilt on app start and resume, edits, timezone changes, notification actions and at least daily by a background job | P0 |
| US-12 | Missed doses are detected | Doses past the missed window are marked Missed (on app open, and on background run); the window is configurable | P0 |
| US-13 | Schedules survive restarts and time changes | After reboot or timezone change, the plan is rebuilt on the next app or background run; Reminder health shows the timestamp | P0 |
| US-14 | I can track stock | Stock decrements on Taken (by dose amount) and increments on refill; forecast in days; refill banner at the threshold | P0 |
| US-15 | I can review history | Month calendar, day detail, counts for taken, skipped, missed, and an adherence percentage with the formula shown | P0 |
| US-16 | I can see why reminders might fail | Reminder health checks notifications, exact alarms, battery optimization, last background run, planned alert count; Fix buttons open the right settings | P0 |
| US-17 | I can test reminders | "Send a test reminder in 1 minute" schedules a real alert through the same path | P0 |
| US-18 | I control privacy | Lock-screen text is generic unless names are enabled | P0 |
| US-19 | I can edit and archive | Editing regenerates future pending doses; history is kept; archived medications stop alerting | P0 |
| US-20 | I can set preferences | Grace window, missed window, snooze length, repeat reminders (P1 repeats) | P0 |
| US-21 | Every-N-hours and on/off cycles | Schedules expand correctly with tests | P1 |
| US-22 | I can use dark theme | System, light, dark | P1 |
| US-23 | I can export | CSV of doses for a date range; share sheet; warning that it is unencrypted | P1 |
| US-24 | I can lock the app | Biometric or device credential on open and resume | P1 |
| US-25 | I can sync | Optional; medications and recorded dose outcomes upload; chip shows state; the app is fully usable without it | P1 |
| US-26 | Sync is safe | Killing the app mid-sync loses nothing; retries use backoff; no duplicates because dose ids are deterministic | P1 |
| US-27 | Accounts never mix silently | A different account than the local data's owner prompts to replace or cancel | P1 |
| US-28 | The app is accessible | Labels, 48 dp targets, 200% text scale, status not by color alone | P0 |

## 7. Functional requirements

- FR-1. Every read comes from local SQLite; no screen blocks on the network
- FR-2. Dose ids are deterministic from medication id and scheduled instant; regeneration is idempotent
- FR-3. Dose state changes follow the state machine; invalid transitions are rejected; repeating a transition is a no-op
- FR-4. All time comes from an injected Clock and the `timezone` database; no direct `DateTime.now()` in domain code
- FR-5. The planner is pure and deterministic given (doses, preferences, now, tz, cap)
- FR-6. The scheduler reconciles OS alerts with the plan by stable notification ids and never cancels all alerts as a strategy
- FR-7. Notification action callbacks are top-level functions that open the database with WAL and a busy timeout, apply the transition and reconcile
- FR-8. Money-like precision does not apply; stock uses decimal quantities stored as integers in hundredths
- FR-9. No health data in logs or error reports; log ids, counts and error classes only
- FR-10. IDs generated on the client; soft deletes

## 8. Non-functional requirements

| Area | Requirement (targets, measure on a release build on a low-end Android phone) |
|---|---|
| Startup | Cold start to interactive under 2 s |
| Planning | Expand and plan 14 days for 20 medications under 50 ms |
| Reconcile | Under 500 ms for 60 alerts |
| Scrolling | 60 fps on Today and History |
| Size | Release APK under 30 MB (split by ABI) |
| Correctness | Expansion table, state machine, planner and simulation invariants pass |
| Reliability | Alerts fire with the app closed; recovers after reboot (when the plugin and the OS allow) or on the next background run; failures are visible in Reminder health |
| Security and privacy | Generic lock-screen text by default; no analytics; tokens in secure storage; owner-scoped server rules |
| Accessibility | WCAG AA contrast targets; semantics labels; 200% text scale |

## 9. Success criteria

- [ ] Schedule expansion passes at least 40 table cases including DST and month ends
- [ ] The 30-day simulation passes with zero invariant violations over at least 200 seeded runs
- [ ] An alert fires with the app swiped away and the screen locked, on a real device
- [ ] Taken from the notification updates the database and Today screen
- [ ] Reminder health detects at least notification, exact alarm and battery states on the test device
- [ ] Stock and adherence tests pass
- [ ] Performance budgets measured and recorded
- [ ] All seven docs complete; demo recorded

## 10. Schedule

| When | Work | Done when |
|---|---|---|
| Thu midday | Docs complete; Flutter scaffold; verify notification, exact alarm and workmanager behavior on the real phone with a throwaway test (fire a notification in 1 minute with the app closed) | Real-device alert works; findings noted |
| Thu PM | Domain: time, schedule expansion, dose state machine, planner, stock, adherence with tests; Drift schema and repositories | T1 to T10 pass |
| Thu evening | Scheduler (reconciler), notification gateway, actions callback, replan triggers; Today screen and add medication | An alert fires with the app closed and Taken works from it |
| Fri AM | Missed logic, history, stock and refill, Reminder health, preferences, workmanager top-up | All P0 stories pass |
| Fri midday | Simulation test, edge cases (timezone, reboot, snooze), accessibility pass | Invariants hold |
| Fri PM | P1 per the cut order (dark theme, export, cycles, sync as time allows); measurements; docs sync; demo recording | Everything recorded |
| Fri 11 PM | **Hard stop.** Unfinished items go to Known limitations | Shipped |

The weekend is not a buffer; Wayfold follows. Waiting for real alerts is the slow part of this project, so start the real-device test on Thursday midday and keep it running.

## 11. Risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Exact alarm permission flow or Play policy differs from expectations | Alerts delayed or the app is rejected from the store later | Check the installed plugin docs and current Play policy; fall back to inexact alerts with a visible warning; portfolio build only |
| Phone maker battery managers kill the app | Silent failure | Reminder health, user guidance, periodic top-up; honest limits in docs |
| Action callback races with the UI on the database | Corrupt or lost state | WAL, busy timeout, idempotent transitions; fallback action queue |
| Timezone and DST bugs | Wrong alert times | Table tests; `timezone` package; replan on change |
| Plugin API changes | Lost hours | Pin versions; read the installed version's docs and example app |
| Scope too large for a day and a half | Misses the ship date | Strict P0; cut order; local-only ships alone |
| Perceived medical authority | User harm | Disclaimer in app, README and PRD; no dose logic |
| Real-device waiting time | Slow feedback | Reliability lab with 1 minute test alerts; start early |

## 12. Assumptions and open questions

- Assumption: up to 30 active medications and 8 dose times each
- Assumption: Android is the primary test platform; iOS behavior is verified as time allows
- Question: is `USE_EXACT_ALARM` appropriate for a medication reminder under current Play policy, or should the app use the user-granted `SCHEDULE_EXACT_ALARM` flow only? (MVP: user-granted flow; verify policy)
- Question: does the notification plugin restore scheduled alerts after reboot for the version installed, and for timezone changes? (Verify on a device)
- Question: default missed window (MVP: 4 hours or until the next dose, whichever is sooner)

## 13. Future

Home screen widget, caregiver sharing, tapering schedules, localization, backend move to Go or Python with Postgres.