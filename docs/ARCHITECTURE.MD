# Dosebell: Architecture

## 1. Overview and principles

Dosebell is local-first. The device database is the source of truth. Reminders are produced by a deterministic pipeline from schedules to dose events to a plan to operating system alerts. The server is an optional backup and sync target for one user across devices.

| Principle | Where it lives |
|---|---|
| Deterministic, pure scheduling | `domain/`: expansion, state machine, planner |
| Reconcile, don't rebuild | `platform/notifications`: diff plan against OS alerts |
| Idempotency everywhere | Deterministic dose ids; no-op repeated transitions; idempotent replan |
| Graceful degradation | Exact alarms unavailable, permissions missing, background killed: still usable, visibly flagged |
| Observability of failure | Reminder health screen and plan hash |
| Offline reads and writes | Everything runs locally |
| Time correctness | Injected Clock, `timezone` package, wall-clock schedules |
| Queue-and-retry writes | `sync/*` (optional) |
| Error handling and resilience | Typed results, error taxonomy, boundaries |
| Privacy by default | Generic notification text, no analytics, no health data in logs |

## 2. System context

```mermaid
flowchart LR
  subgraph Phone
    UI[Screens]
    UC[Use cases]
    DOM[Domain: expand, state machine, planner, stock, adherence]
    REPO[Repositories]
    DB[(Drift SQLite)]
    SCH[Scheduler: reconciler]
    GW[Notification gateway]
    OS[OS alarms and notifications]
    BG[Background action handler]
    WM[Workmanager top-up]
    ENG[Sync engine]
    UI --> UC
    UC --> DOM
    UC --> REPO
    REPO --> DB
    UC --> SCH
    SCH --> GW
    GW --> OS
    OS -->|action taps| BG
    BG --> REPO
    BG --> SCH
    WM --> UC
    ENG --> DB
  end
  subgraph Server
    PB[PocketBase]
    HOOK[Hooks: validation, conflict guard]
    PBDB[(SQLite on server)]
    PB --- HOOK
    PB --- PBDB
  end
  ENG -->|REST push and pull| PB
```

## 3. Client architecture

Layers: **features** (widgets and Riverpod providers) call **use cases**; use cases combine **domain** (pure), **repositories** (Drift) and the **scheduler** (platform). Dependencies point downward; domain imports nothing from Flutter or plugins.

State:
- Persistent data: SQLite via Drift (streams for the UI)
- UI state: Riverpod providers (selected date, sheet state)
- Preferences: `settings` table (grace, missed window, snooze, repeat, privacy mode, timezone name used by the plan, plan hash, last top-up time)
- Secrets: `flutter_secure_storage`

Two entry points share the same use cases and repositories: the Flutter app (full Riverpod container) and the background isolate (minimal setup for notification actions and workmanager).

## 4. Local data model

Timestamps are integer milliseconds since epoch (UTC). Local dates are `YYYY-MM-DD` strings. Dose amounts and stock are integers in hundredths.

```sql
CREATE TABLE medications (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  strength_text TEXT,
  form TEXT NOT NULL DEFAULT 'tablet',
  color INTEGER NOT NULL,
  icon TEXT NOT NULL DEFAULT 'pill',
  instructions TEXT,
  schedule TEXT NOT NULL,                -- JSON, see 4.1
  schedule_version INTEGER NOT NULL DEFAULT 1,
  dose_amount INTEGER NOT NULL DEFAULT 100,   -- hundredths of a unit per intake
  start_date TEXT NOT NULL,
  end_date TEXT,
  stock_amount INTEGER,                  -- hundredths; null when not tracked
  refill_days INTEGER NOT NULL DEFAULT 5,
  min_gap_minutes INTEGER,               -- optional, as-needed only, user-entered
  repeat_override INTEGER,               -- null inherits default
  archived_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);

CREATE TABLE doses (
  id TEXT PRIMARY KEY,                   -- deterministic, see 5.3
  medication_id TEXT NOT NULL REFERENCES medications(id),
  scheduled_at INTEGER NOT NULL,         -- UTC instant
  scheduled_local TEXT NOT NULL,         -- 'YYYY-MM-DDTHH:mm' wall clock at planning time
  tz TEXT NOT NULL,                      -- IANA zone used for expansion
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','snoozed','taken','skipped','missed')),
  snoozed_until INTEGER,
  taken_at INTEGER,
  amount INTEGER NOT NULL,               -- hundredths, copied from the medication at generation
  source TEXT NOT NULL DEFAULT 'scheduled' CHECK (source IN ('scheduled','as_needed')),
  note TEXT,
  schedule_version INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE INDEX idx_doses_time ON doses(scheduled_at);
CREATE INDEX idx_doses_med ON doses(medication_id, scheduled_at);
CREATE INDEX idx_doses_open ON doses(status, scheduled_at);

CREATE TABLE stock_events (
  id TEXT PRIMARY KEY,
  medication_id TEXT NOT NULL REFERENCES medications(id),
  kind TEXT NOT NULL CHECK (kind IN ('refill','adjust')),
  delta INTEGER NOT NULL,                -- hundredths
  at INTEGER NOT NULL,
  note TEXT
);

CREATE TABLE notification_map (
  notification_id INTEGER PRIMARY KEY,   -- stable 31-bit id
  dose_id TEXT NOT NULL,
  kind TEXT NOT NULL,                    -- 'main' or 'repeat:1'..'repeat:3' or 'snooze'
  fire_at INTEGER NOT NULL
);
CREATE UNIQUE INDEX idx_notif_dose ON notification_map(dose_id, kind);

CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE outbox (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  entity TEXT NOT NULL CHECK (entity IN ('medication','dose')),
  entity_id TEXT NOT NULL,
  op TEXT NOT NULL CHECK (op IN ('create','update','delete')),
  payload TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','parked')),
  last_error TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE sync_state (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

### 4.1 Schedule JSON

```text
{ "type": "daily",      "times": ["08:00","20:00"] }
{ "type": "weekdays",   "days": [1,3,5], "times": ["09:00"] }           // 1 = Monday ... 7 = Sunday
{ "type": "everyNDays", "n": 2, "anchor": "2026-12-01", "times": ["07:30"] }
{ "type": "asNeeded" }
// P1
{ "type": "everyNHours","n": 8, "anchor_utc": 1764000000000 }
{ "type": "cycle", "on": 21, "off": 7, "anchor": "2026-12-01", "times": ["08:00"] }
```

Notes:
- Foreign keys on; Drift migrations tested from each schema version
- Dose rows are a materialized view of the schedule for roughly the next 14 days plus all history
- Enable WAL and set `busy_timeout` when opening the database in both the app and the background handler

## 5. Domain logic (the specification)

### 5.1 Schedule expansion

`expand(schedule, startDate, endDate?, from, to, tz) -> List<PlannedDose>`

1. Determine candidate local dates in `[from, to]` (in `tz`), clipped to `[startDate, endDate]` (end inclusive)
2. By type: daily uses every date; weekdays filters by ISO weekday; everyNDays uses `(date - anchor) mod n == 0`; cycle uses `(date - anchor) mod (on + off) < on`; asNeeded returns nothing; everyNHours steps from `anchor_utc` by n hours in absolute time
3. For each date and time, build the local date-time in `tz`. If the local time does not exist (spring forward), use the first valid instant after the gap. If the local time occurs twice (fall back), use the earlier instant
4. Drop instants before `from` (strictly earlier than `now` minus the late window for the current day) and after `to`
5. Return sorted by instant, de-duplicated by instant

### 5.2 Dose state machine

```text
pending  -> taken | skipped | snoozed | missed
snoozed  -> taken | skipped | snoozed (new time) | missed
missed   -> taken (late) | pending (undo)
taken    -> pending (undo)
skipped  -> pending (undo)
```

Rules: repeating the current transition is a no-op; invalid transitions return a typed error and change nothing; `taken` requires `taken_at <= now` and sets stock accordingly; undo of taken restores the stock amount through a compensating stock event.

### 5.3 Dose identity and regeneration

- `doseId = base36(sha256(medicationId + "|" + scheduledUtcMillis))` truncated to 15 lowercase alphanumeric characters
- `regenerate(medication, now)`: expand for 14 days; insert missing doses; delete pending doses (no outcome, not snoozed) that the current schedule no longer produces; never modify doses with an outcome or a snooze
- Editing a schedule increments `schedule_version`; regenerate runs in one transaction with the medication update (and the outbox row when signed in)
- As-needed doses are created only when the user logs one (`source = as_needed`, deterministic id from medication id and the logged time)

### 5.4 Missed logic

`missedWindow = min(prefMissedWindow, timeUntilNextDoseOfSameMedication)`; a dose in `pending` or `snoozed` with `now > scheduled_at + missedWindow` (or `now > snoozed_until + missedWindow` for snoozed) becomes `missed`. Evaluated on app start and resume, on every replan, and in background runs, inside one transaction.

### 5.5 Stock

`stock_amount` changes through stock events and Taken transitions. Forecast days = `stock_amount / dailyUsage`, where `dailyUsage` is computed from the schedule's average daily doses times the dose amount (as-needed uses the last 14 days of logged use, or no forecast if none). Refill banner when `forecastDays <= refill_days`.

### 5.6 Adherence

`adherence = taken / (taken + skipped + missed)` over the window (7 or 30 days), excluding pending, snoozed, as-needed and doses of archived medications created after archive. Displayed with counts and the formula.

## 6. Planner (pure)

`plan(unresolvedDoses, prefs, now, cap) -> List<PlannedAlert>`

1. Alert time for each dose: `scheduled_at` for pending; `snoozed_until` for snoozed
2. Discard alerts older than `now - 60 s` (they are handled by the missed logic and shown on Today); alerts due within the next 60 seconds or the last 60 seconds are kept
3. Sort main alerts by time; take them until the cap is reached
4. If repeat reminders are enabled and capacity remains, add repeat alerts (10 minutes apart, up to the configured count) for doses in the next 12 hours, in time order, never exceeding the cap
5. Assign stable notification ids from `notification_map` (create if missing, with a collision check)
6. Content mode comes from the privacy setting (generic or names)

Properties tested: output size at most the cap; deterministic; main alerts have priority over repeats; a resolved dose has no alerts.

## 7. Scheduler (platform) and reconciliation

`reconcile(plan)`:

1. `pending = gateway.pendingAlerts()` (ids and fire times)
2. `toCancel` = pending ids not in the plan, or whose fire time or content version differ
3. `toAdd` = plan alerts not in `pending` (or changed)
4. Apply cancels, then adds; each failure is recorded and does not stop the others
5. Persist `plan_hash`, `planned_count`, `reconciled_at` and `tz` in settings

Gateway details (verify against the installed plugin version):
- Android: schedule with exact, allow-while-idle mode when exact alarms are permitted; otherwise inexact with a warning flag; one high-importance channel; actions Taken, Snooze, Skip; the notification payload holds only `doseId` and `kind`
- iOS: notification category with the same actions; the 64-notification limit is respected by the cap
- Tapping the body opens the dose detail route; tapping an action calls the background handler

Replan single-flight: a mutex ensures only one replan runs at a time; triggers arriving during a run set a "dirty" flag that causes one more run.

### 7.1 Replan triggers

App start, app resume, medication create, edit, archive or delete, preference change, timezone change (detected on resume by comparing the stored zone name and by a platform broadcast where available), notification action, permission change, background top-up, test reminder.

## 8. Notification actions and background work

- Action handler (top-level, background entry point): open the database (WAL, busy timeout), parse `doseId` and action, apply the transition through the state machine, cancel the dose's alerts, run replan (lightweight), close the database
- Race handling: transitions are idempotent; if the database is busy beyond the timeout, the handler records the action in a small append-only queue file and the app applies it on the next start (fallback; verify whether needed)
- Workmanager periodic task (about every 12 hours, subject to OS constraints): regenerate doses, run missed logic, replan, record `last_top_up_at`. It is best-effort; the health screen shows the last run
- Boot and timezone: use the plugin's boot behavior if it restores alerts (verify); otherwise the next background run or app open replans. The app records what it observed on the test device in `story.md`

## 9. Reminder health model

| Check | Source | Status rules |
|---|---|---|
| Notifications | Plugin or OS permission query | fail if denied |
| Exact alarms (Android 12+) | Plugin or OS query | fail if not allowed (alerts may be late); not applicable below Android 12 |
| Battery optimization (Android) | Permission or settings query | warn if the app is restricted; unknown if not detectable |
| Background top-up | `last_top_up_at` | warn if older than 36 hours while medications exist |
| Plan versus OS | `planned_count` versus `pendingAlerts().length` | warn on mismatch, then a repair button runs reconcile |
| Timezone | stored `tz` versus device zone | warn on mismatch, then replan |
| Force-stop | cannot be detected directly | explain; inferred when alerts are missing and the top-up is stale |

## 10. Sync (optional, only when signed in; P1)

- **Account model:** not signed in means no outbox rows and no network calls; signed in means every write also inserts an outbox row in the same transaction; `sync_owner_id` guards against mixing accounts
- **What syncs:** medications (schedule JSON, stock) and doses that have an outcome. Pending doses are derived locally and are not synced
- **Idempotency:** deterministic dose ids mean two devices that record the same dose converge on one record
- **Coalescing:** create+updates becomes one create; create+delete for an unsynced entity drops both; updates+delete becomes delete
- **Drain:** by `seq`, medications before doses; backoff min(300 s, 2 s * 2^attempts) with plus or minus 20% jitter; stop on retryable errors; park permanent errors
- **Pull:** cursor per collection, `updated >= cursor`, sorted `updated,id`, 200 per page, skip entities with pending ops, apply tombstones; after medications arrive, regenerate and replan
- **Conflicts:** single LWW timestamp per record; server clamps timestamps more than 5 minutes ahead and returns 409 `stale_write` for older writes
- **Status:** Offline, Syncing, Issue, Pending, Up to date (only when signed in)

## 11. Backend (PocketBase)

Pin the version in `backend/PB_VERSION` and read that version's docs before writing hooks. Verify field, rule and hook syntax and the behavior of client-supplied IDs.

### 11.1 Collections

All collections carry `owner` (relation to `users`), `client_updated_at` (number) and optional `deleted_at` (number). PocketBase `updated` is the pull cursor.

| Collection | Fields |
|---|---|
| `medications` | `name`, `strength_text`, `form`, `color`, `icon`, `instructions`, `schedule` (JSON), `schedule_version`, `dose_amount`, `start_date`, `end_date`, `stock_amount`, `refill_days`, `min_gap_minutes`, `archived_at` |
| `doses` | `medication` (text id), `scheduled_at`, `status`, `snoozed_until`, `taken_at`, `amount`, `source`, `note`, `tz` |

### 11.2 API rules (starting point; test in the Admin UI rule tester)

| Operation | Rule |
|---|---|
| List and view | `@request.auth.id != "" && owner = @request.auth.id` |
| Create | `@request.auth.id != "" && @request.body.owner = @request.auth.id` |
| Update | `@request.auth.id != "" && owner = @request.auth.id && @request.body.owner:isset = false` |
| Delete | none (soft delete only) |

### 11.3 Hooks

- Validate: name 1 to 120 chars, text lengths, schedule JSON shape and size, status values, numeric ranges
- Conflict guard on update: clamp `client_updated_at` to server now if more than 5 minutes ahead; if older than the stored value, respond 409 `stale_write` with the current record
- Duplicate create returns the existing-record error that the client treats as success after a GET (verify)

### 11.4 Operations

Run locally with `./pocketbase serve --http=0.0.0.0:8090`, commit `pb_migrations`, use PocketBase backups for hosted instances, HTTPS beyond local demos.

## 12. Error handling

| Class | Examples | Retry | User sees | Log |
|---|---|---|---|---|
| network | request failed, offline | Sync: yes, backoff | Chip: Offline (signed in) | breadcrumb |
| transient | 5xx, 429 | Yes, backoff | Chip: Pending | warn |
| auth | 401 | Refresh once, then park and prompt | Banner: "Sign in again to resume backup" | info |
| forbidden | 403 | No, park | Sync center entry | error |
| validation | 400, 422 | No | Field message | error (ids only) |
| conflict | 409 `stale_write` | Resolved by applying server record | Nothing | info |
| notFound | 404 on delete | Treated as success | Nothing | debug |
| platform.permissionDenied | Notifications or exact alarms denied | No | Reminder health fail row and Today banner | info |
| platform.schedulerFailed | Plugin exception | Yes, on the next trigger | Reminder health warn | error (class only) |
| local | SQLite failure | No | Recovery screen with Retry | error |
| unknown | Dart exceptions | n/a | Error boundary widget | error |

Rules: never show raw error text; never log medication names or notes; recording a dose never fails because of the scheduler; never clear local data because of a network or auth error.

## 13. Performance plan

| Concern | Approach |
|---|---|
| Expansion | Pure, 14 days, small; memoize per schedule version |
| Planner | O(n log n) over unresolved doses; 60 cap |
| Reconcile | One pending-alerts read; diff by id; only changed alerts are touched |
| Today and History | Drift queries by date range with indexes; streams limited to the visible range |
| Startup | Open the DB and render; replan and sync boot run after the first frame |
| Background | Minimal initialization in the isolate; close the DB when done |
| Measurement | Release build on a low-end device; cold start via `adb shell am start -W`; frame timings with DevTools; APK size per ABI |

Budgets: cold start under 2 s, plan 14 days for 20 medications under 50 ms, reconcile under 500 ms, 60 fps, APK under 30 MB.

## 14. Testing strategy

**Unit:** expansion table (40+ cases, including DST in a DST zone and a no-DST zone), state machine, missed window, planner, stock, adherence, id derivation (stable across runs), CSV, backoff, outbox coalescing.

**Reconciler:** fake gateway with injectable failures.

**Simulation:** seeded 30-day random run with a fake clock and fake gateway; invariants asserted after every step (see `cursorcontext.md` section 12); at least 200 seeds in CI.

**Concurrency:** two database connections, one holding a write; the action handler applies once.

**Sync:** engine against a fake server with injected failures.

**Manual device matrix:**

| # | Scenario | Expected |
|---|---|---|
| 1 | Alert 2 minutes ahead, app swiped from recents, screen locked | Alert arrives |
| 2 | Tap Taken from the notification | Dose is Taken in the app; stock decremented; no leftover alerts |
| 3 | Snooze from the notification | New alert at the snooze time |
| 4 | Reboot with an alert 5 minutes ahead | Record the observed behavior; health screen consistent |
| 5 | Force-stop, wait past an alert time, reopen | No alert delivered; Reminder health explains; plan rebuilt on open |
| 6 | Battery saver on, screen off 30+ minutes | Record whether alerts arrive; document per device |
| 7 | Change device timezone | Banner and replan on return |
| 8 | Revoke notification permission | Today banner and Fix button |
| 9 | Revoke exact alarms | Health shows fail; inexact fallback warning |
| 10 | Create a medication with 8 daily times for 30 days | Plan stays within the cap and fills as time passes |
| 11 | Edit the schedule | Old pending alerts cancelled; new ones scheduled |
| 12 | Archive a medication | Its alerts disappear |
| 13 | Stock reaches the threshold | Refill banner |
| 14 | Do not open the app for 3 days (device test) | Background run keeps the plan filled, or health shows the stale top-up |
| 15 | Sign in on two devices (P1) | Records converge; no duplicate doses |
| 16 | Kill the app mid-sync (P1) | Resumes; no loss or duplicates |
| 17 | Cross-account API request (P1) | Rejected |

## 15. Security and privacy

- Notification text is generic by default; payloads contain ids only
- No analytics SDKs; no health data in logs or error reports
- Tokens in `flutter_secure_storage`
- Owner-scoped API rules verified by a manual cross-account test
- Account guard prevents merging two people's data on one phone
- Export files are unencrypted by design and the UI says so; temp files are deleted after sharing
- The local database is not encrypted at rest (documented limitation; see Lockleaf for an encrypted design)
- HTTPS beyond local demos; no secrets in the repo
- No medical claims anywhere in the app or docs

## 16. Architecture decision records

| ADR | Decision | Alternatives | Why |
|---|---|---|---|
| 1 | Materialize 14 days of dose events | Compute on the fly | Concrete rows for UI, history and planning; idempotent regeneration |
| 2 | Deterministic dose ids | Random ids | Idempotent regeneration and conflict-free cross-device records |
| 3 | Pure planner plus platform reconciler | Schedule directly from the UI | Testable core; safe to rerun |
| 4 | Reconcile by stable ids | Cancel all and reschedule | Fewer gaps and races |
| 5 | Cap of 60 | Use all platform capacity | iOS limit with headroom; consistent behavior |
| 6 | Wall-clock schedules | Fixed UTC instants | Matches user intent across DST and travel |
| 7 | Periodic top-up plus replan on open | Rely on repeating notifications | Plan never runs dry; edits and snoozes stay correct |
| 8 | Action handler writes to the DB directly (queue fallback) | Always queue actions | One tap, immediate consistency; fallback if contention appears |
| 9 | Reminder health screen | Silent best effort | Makes failure visible and fixable |
| 10 | Generic notification text by default | Names by default | Lock-screen privacy |
| 11 | No medical logic | Interaction checks, dose validation | Avoids false authority and liability |
| 12 | LWW per record, derived pending doses not synced | Sync everything | Less data, fewer conflicts |
| 13 | Optional account | Mandatory signup | Time to value and privacy |

## 17. Scaling limits and upgrade path

PocketBase is a single node with SQLite: fine for personal data at portfolio scale. To scale, reimplement the push, pull and cursor protocol in Go or Python on Postgres with per-owner row-level security. The client's domain, repositories, scheduler and outbox stay the same; only the API adapter and the server-side guard change. A server-side push notification fallback (a second delivery path) would improve reliability but adds third-party push infrastructure, so it is out of scope for the free, self-hosted constraint.

## 18. Open questions

- Which exact alarm approach is acceptable under current Play policy for a medication reminder, and what does the installed plugin require?
- Does the installed notification plugin restore alerts after reboot and after timezone changes, or does the app need its own receiver?
- Can the action callback share the database safely with the foreground app, or is the queue fallback needed?
- What is the real wake-up reliability of workmanager on the test device under battery saver?
- Is the default missed window (4 hours or until the next dose) appropriate for most users? (Make it configurable.)

## Appendix A. Expansion test starters

| Schedule | Window | Zone | Expected |
|---|---|---|---|
| daily 08:00, 20:00 | 3 days | Africa/Lagos | 6 instants, 08:00 and 20:00 local each day |
| weekdays Mon, Wed, Fri at 09:00 | 14 days | Africa/Lagos | Only those weekdays |
| everyNDays n=3, anchor 2026-12-01, 07:30 | 14 days | Africa/Lagos | Dec 1, 4, 7, 10, 13 (those inside the window) |
| daily 02:30 | the spring forward day | America/New_York | The first valid instant after the gap (03:30 local), one dose |
| daily 01:30 | the fall back day | America/New_York | The earlier occurrence only, one dose |
| daily 08:00 with end date 2026-12-05 | 14 days | Africa/Lagos | No doses after Dec 5 local |
| daily 23:30 | across month end | Africa/Lagos | Correct dates through Dec 31 and Jan 1 |
| asNeeded | 14 days | Africa/Lagos | No doses |

## Appendix B. Planner test starters

| Scenario | Expected |
|---|---|
| 100 unresolved doses, cap 60 | 60 main alerts, earliest first |
| 50 doses, repeats on, cap 60 | 50 main alerts and at most 10 repeats for the soonest doses |
| A snoozed dose | Alert at `snoozed_until`, not the scheduled time |
| A dose resolved after planning | Next plan has no alert for it |
| A dose 5 minutes in the past | Not scheduled (handled by missed logic) |
| Same inputs twice | Identical output and identical notification ids |