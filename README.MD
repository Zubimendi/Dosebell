# Dosebell

![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter)
![Database](https://img.shields.io/badge/local-Drift%20(SQLite)-003B57)
![Tests](https://img.shields.io/badge/Tests-Passing-brightgreen)
![License](https://img.shields.io/badge/license-MIT-green)

A local-first medication reminder and dose log built around deterministic scheduling, reconciliation, and honest operating-system reliability limits.

## Architectural Core

Dosebell separates four concerns:

1. **Pure domain logic** expands schedules, applies dose transitions, computes stock/adherence, and builds a capped alert plan.
2. **Drift/SQLite** is the durable source of truth for medications, doses, settings, and notification mappings.
3. **The reconciler** diffs desired alerts against OS-pending alerts instead of cancelling every notification.
4. **Background entry points** apply idempotent actions and keep the database usable when the app is closed.

## System Architecture

```mermaid
flowchart LR
  UI[Flutter UI] --> UC[Use cases]
  UC --> DOM[Pure domain]
  UC --> REPO[Drift repositories]
  REPO --> DB[(SQLite)]
  UC --> PLAN[Pure planner]
  PLAN --> REC[Reconciler]
  REC --> GW[Notification gateway]
  GW --> OS[Android / iOS alerts]
  OS --> BG[Background action handler]
  BG --> REPO
```

## Implemented

- Daily, weekday, every-N-days, and as-needed schedule types
- 14-day materialization foundation
- Deterministic 15-character dose IDs
- Dose state machine with Undo and idempotent transitions
- 60-alert pure planner
- Notification gateway/reconciler interfaces with fake tests
- Drift schema and migration baseline
- Background action use case
- Today, medication, history, and settings app shell
- Seeded reliability simulation
- Postman collection for optional PocketBase sync

## Project Structure

```text
lib/
  app/                 router, theme, base widgets
  core/                clock, IDs, result, errors
  domain/              pure schedule, dose, planner, stock, adherence
  data/                Drift database and repositories
  platform/            notification and background adapters
  features/            Today, medications, history, settings
  sync/                reserved for optional PocketBase sync
test/                  unit, widget, reconciler, and simulation tests
docs/                  architecture, PRD, design, demo, story, verification
```

## Getting Started

### Prerequisites

- Flutter stable 3.38 or compatible
- Android Studio or Xcode
- A real Android device for notification reliability verification

### Run

```bash
flutter pub get
flutter run
```

### Development

```bash
flutter analyze
flutter test
dart run build_runner build --delete-conflicting-outputs
flutter build apk --split-per-abi
```

## Test Evidence

- Schedule expansion and DST cases
- Dose state machine transitions and idempotence
- Planner cap, ordering, repeat, and resolved-dose behavior
- Stock and adherence calculations
- Drift database creation
- Idempotent 14-day materialization
- Fake gateway reconciliation
- Idempotent background action database update
- 200 seeded 30-day simulation runs

The complete verification record is in [`docs/VERIFY.MD`](docs/VERIFY.MD).

## API/Postman

The optional sync contract is documented in [`docs/dosebell.postman_collection.json`](docs/dosebell.postman_collection.json). It should be run against an implemented PocketBase backend and does not claim sync is complete while this is only a collection artifact.

## Known Limitations

- No real notification delivery has been verified without an attached device.
- Exact alarm, battery optimization, reboot, force-stop, and timezone behavior remain device findings pending verification.
- Workmanager top-up and real Android/iOS gateway implementation are not complete.
- PocketBase sync is not complete.
- The app gives no medical advice.

## Roadmap

- Real notification gateway and device reliability lab
- Workmanager top-up
- Every-N-hours and cycle schedules
- CSV export and app lock
- Optional PocketBase sync
- Home screen widget and caregiver sharing
- Localization and PDF summaries

## Documentation

| Doc | Purpose |
|---|---|
| [`docs/PRD.MD`](docs/PRD.MD) | Product scope and acceptance |
| [`docs/ARCHITECTURE.MD`](docs/ARCHITECTURE.MD) | Technical specification |
| [`docs/DESIGN.MD`](docs/DESIGN.MD) | UI and interaction specification |
| [`docs/STORY.MD`](docs/STORY.MD) | Engineering narrative and interview material |
| [`docs/DEMO.MD`](docs/DEMO.MD) | Demonstration script |
| [`docs/IMPLEMENTATION_PLAN.MD`](docs/IMPLEMENTATION_PLAN.MD) | Implementation sequence |
| [`docs/VERIFY.MD`](docs/VERIFY.MD) | Evidence and deferred device checks |

## License

MIT