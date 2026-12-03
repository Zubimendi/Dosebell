# Dosebell

**A medication reminder that rings when it should, works with no data, and tells you honestly when your phone might stop it.**

![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter)
![Database](https://img.shields.io/badge/local-Drift%20(SQLite)-003B57)
![Backend](https://img.shields.io/badge/backend-PocketBase-B8DBE4)
![License](https://img.shields.io/badge/license-MIT-green)

<!-- Add after build: docs/media/demo.gif and 4 screenshots (today, add medication, reminder health, history) -->

## Why this exists

Missing a dose is easy: a busy day, a phone restart, a battery saver that quietly kills the app. Many reminder apps promise alerts and then fail without telling you.

Dosebell plans every upcoming dose on the phone, schedules the alerts with the operating system, lets you mark each dose Taken, Snoozed or Skipped straight from the notification, tracks your pill count and warns you before you run out. A "Reminder health" screen checks the things that make alerts fail and shows you how to fix them.

**Dosebell is a reminder and logging tool. It does not give medical advice.** Follow your doctor's or pharmacist's instructions.

## Features

- Add medications with a schedule: daily times, certain weekdays, every N days, or as needed
- Today screen: each dose with Taken, Snooze and Skip, and "I took it earlier" with a time picker
- Notifications with action buttons (Taken, Snooze, Skip) that work even when the app is closed
- Gentle repeat reminders for doses you have not confirmed
- Missed-dose detection with a grace window you control
- Pill count with a refill warning ("about 5 days left")
- History calendar with taken, skipped and missed doses, and an adherence summary
- Reminder health check: notification permission, exact alarm permission, battery optimization, last background top-up, scheduled alert count, and a test reminder
- Privacy by default: generic lock-screen text, names shown only if you choose
- Optional account for backup and multi-device sync
- Light and dark themes, large touch targets, screen reader support

## How it works

1. Each medication has a schedule. A pure function expands schedules into **dose events** for the next 14 days and stores them in SQLite.
2. A **planner** (pure) picks which upcoming doses get an operating system alert, within a cap of 60. A **scheduler** (platform) reconciles the OS with that plan: add the missing ones, cancel the extra ones.
3. The plan is rebuilt whenever something changes: app start, edit, timezone change, a notification action, and a periodic background top-up.
4. Notification actions write to the same database from a background callback.
5. If you sign in, an outbox syncs medications and recorded dose outcomes to PocketBase.

Full detail: [docs/architecture.md](docs/architecture.md).

## Tech stack

| Layer | Choice |
|---|---|
| App | Flutter (stable), Dart null-safe |
| State | Riverpod (no code generation) |
| Navigation | go_router |
| Local data | Drift (SQLite) |
| Time | `timezone` package, injected Clock |
| Notifications | flutter_local_notifications |
| Background | workmanager (periodic top-up) |
| Permissions and settings | permission_handler or the notification plugin's own requests, app_settings (verify) |
| Files and sharing | share_plus, csv (P1: pdf) |
| App lock (P1) | local_auth |
| Backend | PocketBase with hooks |
| Network and storage | pocketbase (Dart SDK), connectivity_plus, flutter_secure_storage |
| Errors | sentry_flutter pointed at self-hosted GlitchTip (optional, no health data) |
| Tests | flutter_test, mocktail |

Everything is free and self-hostable. No analytics SDKs.

## Architecture

```mermaid
flowchart LR
  UI[Flutter UI] --> UC[Use cases]
  UC --> DOM[Domain: schedule expansion, dose state machine, planner, stock, adherence]
  UC --> REPO[Repositories]
  REPO --> DB[(Drift / SQLite)]
  UC --> SCH[Scheduler: reconcile OS alerts with the plan]
  SCH --> OS[Android alarms / iOS notifications]
  OS -->|action taps| BG[Background handler] --> REPO
  WM[Workmanager top-up] --> UC
  SYNC[Sync engine] --> DB
  SYNC --> PB[PocketBase]
```

## Getting started

### Prerequisites

- Flutter SDK (stable) and Android Studio or Xcode
- A **real Android phone** for notification testing (emulators are unreliable for alarms and battery behavior)
- A PocketBase binary (pinned in `backend/PB_VERSION`), only for the optional sync

### Run the app (local-only)

```bash
flutter pub get
cp .env.example .env
flutter run
```

### Run the backend (optional)

```bash
cd backend
./pocketbase superuser create you@example.com 'choose-a-strong-password'
./pocketbase serve --http=0.0.0.0:8090
```

(On older PocketBase versions the command is `admin create`.) Set `API_URL` in `.env`:

| Device | URL |
|---|---|
| Android emulator | `http://10.0.2.2:8090` |
| Phone on the same Wi-Fi | `http://<your-computer-LAN-IP>:8090` |
| Phone over USB (after `adb reverse tcp:8090 tcp:8090`) | `http://localhost:8090` |

Use HTTPS beyond local demos.

### Commands

| Command | Purpose |
|---|---|
| `flutter test` | Unit and widget tests |
| `flutter analyze` | Static analysis |
| `dart run build_runner build` | Generate Drift code |
| `dart format .` | Format |

## Project structure

```text
dosebell/
  lib/
    app/                 router, theme tokens, providers wiring
    core/                clock, ids, result and error types, logger
    domain/              schedule expansion, dose state machine, planner, stock, adherence (pure Dart)
    data/                Drift database, DAOs, repositories
    platform/            notification gateway, permissions, background tasks, timezone
    sync/                outbox, engine, push, pull, backoff
    api/                 PocketBase client, auth, error mapping
    features/            screens and widgets by feature (today, meds, history, health, settings)
  test/                  unit, widget and simulation tests
  backend/
    pb_hooks/            validation and conflict guard hooks
    pb_migrations/       collections and API rules as code
  docs/                  design, story, demo, prd, cursorcontext, architecture
```

## Testing

`flutter test` covers schedule expansion (table cases including month ends, weekdays, every-N-days, end dates and daylight saving changes), the dose state machine, the planner (cap, priority, nag budget), the reconciler against a fake notification gateway, a 30-day simulation with random events that checks scheduling invariants, stock and refill math, adherence calculation, CSV export, and the sync engine against a fake server. The device matrix (reboot, force-stop, battery saver, timezone change) is in [docs/architecture.md](docs/architecture.md#14-testing-strategy).

## Known limitations

- Reminders depend on the phone. Force-stopping the app clears Android alarms until you open it again; some phone makers kill background apps. The Reminder health screen shows what it can detect.
- No medical content: no dose checking, no interaction warnings, no advice
- Doses are scheduled as local wall-clock times; when you travel, they stay at the same clock time in the new zone
- iOS limits an app to 64 pending notifications, so the plan is capped (the app tops it up whenever it runs)
- Last-write-wins sync per record
- The local database is not encrypted at rest

## Roadmap

- Home screen widget
- Caregiver sharing
- Tapering schedules
- Backend move to Go or Python with Postgres using the same protocol

## Documentation

| Doc | Contents |
|---|---|
| [prd.md](docs/prd.md) | Problem, scope, user stories, acceptance criteria |
| [design.md](docs/design.md) | UI/UX, tokens, screens, patterns replicated |
| [architecture.md](docs/architecture.md) | Data model, schedule engine, planner, scheduling reliability, sync |
| [story.md](docs/story.md) | The narrative and interview talking points |
| [demo.md](docs/demo.md) | Demo script and recording guide |
| [cursorcontext.md](docs/cursorcontext.md) | Instructions for the AI coding agent |

## License

MIT