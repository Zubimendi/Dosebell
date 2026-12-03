# Dosebell: Agent Context (Cursor)

Read this file, `docs/architecture.md`, `docs/prd.md` and `docs/design.md` before writing code. Work one task at a time from section 12. After each task, stop, summarize what changed, and wait for the next instruction.

## 1. Project snapshot

Dosebell is an offline-first medication reminder. Flutter, Dart. Drift (SQLite) is the source of truth. Pure domain code expands schedules into dose events, runs a dose state machine, and plans which doses get an operating system alert (cap 60). A platform scheduler reconciles the OS with the plan. Notification actions run in a background callback. An optional account syncs through a custom outbox to PocketBase. No paid services, no analytics SDKs. The app gives no medical advice.

If the Emberday repository's notification planner, scheduler, clock and sync code are available, copy and generalize them. If not, implement the design in `docs/architecture.md` sections 5 to 9.

## 2. Non-negotiable rules

1. **No medical logic.** No dose validation, interaction checks, drug lookups or advice text. User-entered strings are shown as written.
2. UI code never calls the network or the notification plugin directly. UI calls use cases through Riverpod providers.
3. UI never writes tables directly. All writes go through repositories.
4. **Domain code is pure Dart** (no Flutter imports, no plugins, no database): schedule expansion, dose state machine, planner, stock, adherence.
5. **Time comes from `Clock` (injected) and the `timezone` package.** No `DateTime.now()` outside `core/clock.dart`. Schedules store local wall-clock times; instants are computed during expansion using the active timezone. Nonexistent local times shift forward; ambiguous local times use the earlier instant.
6. Dose ids are deterministic: derived from the medication id and the scheduled UTC instant (15-character lowercase alphanumeric). Regenerating doses is idempotent.
7. Dose state transitions go only through `DoseStateMachine`; repeating a transition is a no-op; Undo is an explicit transition back to pending.
8. **The scheduler reconciles; it never "cancel all, schedule all".** It diffs the plan against the pending OS alerts (by stable notification id) and applies adds and cancels.
9. Notification action handlers are top-level functions annotated for the background entry point; they initialize the minimum (database connection with WAL and `busy_timeout`, clock, repositories), apply the transition, then reconcile. No UI, no Riverpod container assumptions.
10. Notification text is generic by default; names only if the user opted in. Never put health details into notification payloads beyond ids.
11. Never log medication names, strengths, notes or emails. Log ids, counts, error classes and timings.
12. Tokens and credentials only in `flutter_secure_storage`.
13. No new dependency without a one-line justification and my approval.
14. No raw color, spacing or text-size literals in widgets; use theme tokens.
15. No `dynamic` unless unavoidable and commented. No `// ignore:` without an explanatory comment and my approval.
16. Minimal diffs when editing existing files; do not rewrite whole files or reformat unrelated code.
17. Do not invent plugin APIs. If unsure, read the installed package source or example and say what you checked. Anything marked "verify" in the docs must be checked first.
18. No silent TODOs. State anything deferred in your summary.

## 3. Tech stack and install policy

- Flutter stable; Dart null-safe; add packages with `flutter pub add`
- State: `flutter_riverpod` (no code generation for providers)
- Navigation: `go_router`
- Data: `drift`, `drift_flutter` (or `sqlite3_flutter_libs`), `drift_dev` and `build_runner` for generated code; migrations tested
- Time: `timezone`, plus a maintained plugin to read the device timezone name (`flutter_timezone`, verify it is maintained)
- Notifications: `flutter_local_notifications` (verify current API for scheduled notifications, Android schedule modes, actions, the background response callback and the boot behavior)
- Background: `workmanager` (verify current API and Android constraints; minimum periodic interval is 15 minutes)
- Permissions and settings: the notification plugin's permission methods where available; `permission_handler` and `app_settings` only if needed (justify)
- Files and sharing: `share_plus`, `csv`; `pdf` only for P2
- App lock (P1): `local_auth`
- Network and storage: `pocketbase`, `connectivity_plus`, `flutter_secure_storage`
- IDs: 15-character lowercase alphanumeric (PocketBase-compatible)
- Tests: `flutter_test`, `mocktail`
- Lint: `flutter_lints` (strict analysis options)

## 4. Folder structure

```text
lib/
  main.dart
  app/                    router.dart, theme/, providers.dart
  core/                   clock.dart, ids.dart, result.dart, errors.dart, logger.dart
  domain/
    schedule/             schedule.dart (types), expand.dart
    dose/                 dose.dart, state_machine.dart
    plan/                 planner.dart, plan_types.dart
    stock/                stock.dart
    adherence/            adherence.dart
  data/
    db/                   database.dart (Drift), tables/, daos/
    repositories/         medications.dart, doses.dart, settings.dart, outbox.dart
  platform/
    notifications/        gateway.dart (interface), local_gateway.dart, ids.dart, actions.dart
    background/           top_up.dart, entry_points.dart
    permissions.dart, timezone.dart
  sync/                   engine, outbox, push, pull, backoff, status
  api/                    pb.dart, auth.dart, errors.dart
  features/
    today/, meds/, history/, health/, settings/, onboarding/
test/
backend/
docs/
```

## 5. Data model

Defined in `docs/architecture.md` section 4. Money-like decimals do not apply; stock and dose amounts are integers in hundredths.

## 6. Schedule and dose rules (specify exactly; see architecture section 5)

- Schedule types: `daily` (list of local times), `weekdays` (set of weekdays plus times), `everyNDays` (N and an anchor date plus times), `asNeeded` (no automatic doses), P1: `everyNHours` (anchor instant, N), `cycle` (on days and off days plus times)
- Window: expand from `now` (or the start date) to `now + 14 days`, bounded by the schedule start and end dates (end date inclusive in local time)
- Existing doses with a non-pending state are never touched by regeneration; pending doses no longer produced by the current schedule are deleted; new ones are inserted
- Dose states: `pending`, `snoozed`, `taken`, `skipped`, `missed`. Allowed transitions: pending to taken, skipped, snoozed, missed; snoozed to taken, skipped, snoozed (new time), missed; missed to taken (late); taken, skipped, missed to pending (undo)
- Missed: a dose in `pending` or `snoozed` becomes `missed` when `now > scheduled_at + missedWindow`, where `missedWindow = min(preference, time until the next dose of the same medication)`
- Snooze: sets `snoozed_until = now + snoozeLength`; the planner schedules an alert at that time
- Taken: stores `taken_at` (user-entered time cannot be in the future) and decrements stock by the dose amount (floor at zero)
- Adherence = taken / (taken + skipped + missed) over the window; as-needed and pending doses are excluded

## 7. Planner and scheduler rules

- Inputs: unresolved doses (pending or snoozed) with their alert times, preferences, now, cap (60), nag settings
- Output: ordered list of planned alerts `{notificationId, doseId, fireAt, kind: main | repeat(n), contentMode}`
- Selection: sort by `fireAt` ascending; include main alerts first by time; add repeat alerts only for the soonest 12 hours and only while the total stays under the cap; never exceed the cap; alerts in the past (within 1 minute grace) are shown immediately by the scheduler, older ones are not scheduled
- Notification ids: stable 31-bit integers derived from (doseId, kind, index) with a collision check table (`notification_map`)
- Scheduler reconcile: read pending OS alerts; cancel those not in the plan or whose `fireAt` or content changed; schedule those missing; return a summary `{added, cancelled, kept}`; record the plan hash and time in settings for Reminder health
- Triggers for replan: app start, app resume, medication create, edit, archive or delete, preference change, timezone change, notification action, workmanager top-up, permission change, test reminder
- Replan is idempotent and serialized (a mutex or single-flight guard)
- Android: use exact schedule mode only when the exact alarm permission is granted; otherwise use inexact and set a warning flag shown in Reminder health
- iOS: respect the 64 pending limit through the cap

## 8. Reminder health rules

- Checks: notifications enabled; exact alarms allowed (Android 12 and later); battery optimization status (Android; ignore when unavailable and say "unknown"); last top-up time (warn if older than 36 hours while medications exist); planned count versus pending OS alerts count (warn on mismatch); stored timezone versus current
- Each check returns `{status: ok | warn | fail | unknown, fixAction?}`
- Today shows a banner when any check is `fail`, or `warn` for the top-up or mismatch
- Test reminder: schedules a real alert through the normal gateway using a special test dose id that is not stored as a dose

## 9. Sync rules (only when signed in; P1)

- Entities: medication (including schedule JSON and stock), dose (only doses with a recorded outcome: taken, skipped, missed, with `taken_at`), settings are not synced
- Pending generated doses are derived locally and deterministic, so they are not synced; a pulled medication triggers local regeneration
- Outbox: coalesce before drain (create+updates becomes one create; create+delete for an unsynced entity drops both; updates+delete becomes delete). Order: medications before doses.
- Retryable (network, timeout, 5xx, 429): backoff base 2 s, factor 2, jitter plus or minus 20%, cap 5 minutes; stop the drain to preserve order. Permanent (400, 403, 422): park the op and continue. 401: refresh once, then flag "needs sign-in", keep local use intact. 409 `stale_write`: fetch the server record, apply, drop the op. Duplicate create: GET and treat as success. Delete 404: success.
- Pull `updated >= cursor`, sorted `updated,id`, 200 per page, idempotent apply, skip entities with pending outbox ops; after applying medications, regenerate doses and replan
- Conflicts: single LWW timestamp per record
- Account guard: store `sync_owner_id`; signing in as a different user prompts "Replace local data or cancel"
- Start the engine after the first interactive frame, never at app construction

## 10. Error handling rules

- Use a `Result<T, AppError>` type in repositories, use cases and API wrappers.
- Error classes: `network`, `transient`, `auth`, `forbidden`, `validation`, `conflict`, `notFound`, `local`, `platform` (with subtypes: `permissionDenied`, `exactAlarmUnavailable`, `schedulerFailed`), `unknown`.
- UI never shows raw error strings; use microcopy from `docs/design.md`.
- A scheduler failure never blocks recording a dose; it sets the Reminder health warning and retries on the next trigger.
- A database failure shows a recovery screen with Retry; never auto-delete data.

## 11. UI rules

- Follow `docs/design.md`: tokens, 48 dp targets, Taken button 56 high, status by icon and text as well as color.
- Every interactive widget gets semantics labels. Respect reduced motion.
- Use `ListView.builder` and `const` widgets; keep widgets small.
- System fonts and Material 3 only.

## 12. Testing rules

- Pure modules first, with tests before use: schedule expansion (40+ table cases: daily, weekdays, every N days, start and end dates, month and year ends, leap day, DST spring forward and fall back in a zone that has DST such as America/New_York and a zone without such as Africa/Lagos, timezone change), dose state machine (all transitions, idempotence), missed-window calculation, planner (cap, ordering, repeats, snoozes, past alerts), stock and forecast, adherence, CSV export, backoff, outbox coalescing.
- Reconciler tests with a fake notification gateway (adds, cancels, kept, changed content, failure handling).
- **Simulation test:** seeded random sequences over 30 simulated days (create, edit, archive medications; take, skip, snooze doses; clock jumps; timezone changes; reboots that clear the fake OS alerts; background top-ups). After every step assert: planned count is at most 60; every unresolved dose within the horizon that fits the cap has exactly one main alert; no alert exists for a resolved or archived dose; ids are unique; replanning twice changes nothing.
- Action handler test: simulate an action with a fresh database connection while another connection holds a write; assert the transition is applied once.
- Sync integration test with a fake server (network, 500, 429, 401, 409, duplicate create, crash between success and outbox delete).
- Run `flutter analyze` and `flutter test` before declaring a task done.

## 13. Build order

Each task is done only when its acceptance check passes.

| Task | Work | Acceptance |
|---|---|---|
| T1 | Scaffold Flutter app, strict lints, router, theme; real-device throwaway: schedule a notification in 1 minute with the app closed; report exact alarm and battery findings | Alert fires on the phone; findings reported |
| T2 | Theme tokens and base widgets | Light and dark render; no raw literals |
| T3 | `Clock`, timezone setup, ids | Tests pass |
| T4 | Schedule types and `expand` with the 40+ case table | Tests pass |
| T5 | Dose model, `DoseStateMachine`, missed-window logic | Tests pass |
| T6 | Planner with notification id mapping | Tests pass |
| T7 | Stock and adherence | Tests pass |
| T8 | Drift schema, migrations, repositories | DB created; migration test passes |
| T9 | Dose materializer use case (regenerate for 14 days) | Idempotence test passes |
| T10 | Notification gateway interface, fake and real implementations; permissions flow | Fake passes; real alert works |
| T11 | Reconciler and replan use case with triggers and single-flight guard | Reconciler tests pass |
| T12 | Notification actions background handler | Taken from the notification updates the DB with the app closed |
| T13 | Onboarding and add and edit medication with schedule preview | Medication saved; doses and alerts created |
| T14 | Today screen with actions, undo, taken-at time | All actions work |
| T15 | Missed marking on resume and background run; snooze | Tests and device check pass |
| T16 | Workmanager top-up and timezone change handling | Plan rebuilt on the next run (device check) |
| T17 | Medications list, detail, archive, stock and refill banner | Stock updates; banner appears |
| T18 | History calendar and adherence | Counts match tests |
| T19 | Reminder health screen and test reminder | Checks reflect real state |
| T20 | Reminder preferences and lock-screen privacy | Notification text follows the setting |
| T21 | Simulation test | 200 seeded runs pass |
| T22 | Error boundaries, empty states, accessibility pass | Screen reader and 200% text checks pass |
| T23 | Dark theme (P1) | Applies instantly |
| T24 | Every-N-hours and on/off cycles (P1) | Table tests pass |
| T25 | CSV export (P1), app lock (P1) | File opens; lock works |
| T26 | Backend: collections, rules, hooks, migrations (P1) | Cross-user access rejected (manual) |
| T27 | Auth, owner guard, outbox, push, pull, sync chip (P1) | Second device shows the same data |
| T28 | Demo data and Reliability lab (dev-only), performance pass, README, docs sync | Budgets recorded in `story.md`; new clone runs from the README |

## 14. Definition of done (every task)

- Acceptance check passes
- `flutter analyze` and `flutter test` green
- No new dependency without approval
- No raw literals in UI; semantics labels present
- No logging of health data (search the diff)
- Summary lists files changed, decisions made and anything deferred

## 15. Stop and ask when

- A plugin behaves differently from its documentation on the real device
- Exact alarm or boot behavior conflicts with the design
- The action callback cannot safely share the database
- A new dependency seems necessary
- The data model would need to change

## 16. Starter prompts

> "Read cursorcontext.md, architecture.md, prd.md and design.md. Do T1 only. Stop when its acceptance check passes and summarize, including exact alarm and battery findings."

> "Do T4. First write the full table of expansion test cases (schedule, window, timezone, expected instants), show it to me, then implement `expand` to pass it."