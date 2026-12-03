# Dosebell: Design

## 1. Design goals

1. **One thumb, glance and done.** The most common action (marking a dose Taken) takes one tap, from the notification or from the Today screen.
2. **Calm, never alarming.** Health apps should feel steady. Urgency is shown with clarity, not red panic.
3. **Honest about reliability.** The app says what might stop reminders and how to fix it.
4. **Private by default.** Lock-screen text is generic unless the user chooses otherwise.
5. **Readable for everyone.** Large text, high contrast, clear icons, works for older users and busy hands.

## 2. Patterns replicated from top apps

| Pattern | Seen in | How Dosebell uses it | Why it works |
|---|---|---|---|
| Today timeline with big actions | Medisafe, Apple Health | Doses grouped by time of day with a Taken button on each | The daily job is a checklist |
| Actions inside the notification | WhatsApp, Gmail | Taken, Snooze and Skip buttons on the alert | No need to open the app |
| Permission asked in context | Top consumer apps | Notification and exact alarm permissions requested with an explanation at the right moment | Higher grant rates, less distrust |
| Setup checklist with live status | Banking apps, VPN apps | "Reminder health" screen with pass or fix for each item | Turns invisible failure into something fixable |
| Undo snackbar instead of confirm | Gmail | "Marked Taken. Undo" | Fast and recoverable |
| Streak-free adherence view | Apple Health | Weekly summary and calendar dots, no streak guilt | Encourages without shaming |
| Pill count with low-stock warning | Medisafe | Remaining count and "about 5 days left" | Prevents the silent failure of running out |
| Time picker with sensible defaults | Alarm apps | Quick time chips (Morning, Noon, Evening, Bedtime) plus a picker | Fast entry |
| Color and shape for each medication | Pill reminder apps | A color and icon per medication | Recognition without reading |
| Skeleton-free local reads | Instagram offline mode | All data is local; no spinners | Instant screens |

## 3. Design tokens

All colors are targets; confirm contrast with a checker before release.

### Color (light)

| Token | Hex | Use | Approx. contrast |
|---|---|---|---|
| `bg` | `#F6FAF9` | Screen background | n/a |
| `surface` | `#FFFFFF` | Cards, sheets | n/a |
| `text` | `#172321` | Primary text | about 15:1 on bg |
| `textSecondary` | `#4F615E` | Secondary text | about 6:1 on bg |
| `primary` | `#0F6B6B` | Buttons, active states | about 6.3:1 with white text |
| `primaryPressed` | `#0B5555` | Pressed | higher |
| `success` | `#1F7A3D` | Taken | about 5.4:1 on white |
| `due` | `#B45309` | Due now, snoozed | about 5:1 on white |
| `danger` | `#B3261E` | Missed, destructive | about 6.6:1 on white |
| `border` | `#D9E4E1` | Dividers | decorative |

### Color (dark)

| Token | Hex |
|---|---|
| `bg` | `#0F1514` |
| `surface` | `#172120` |
| `text` | `#EAF3F1` |
| `textSecondary` | `#A9BDB9` |
| `primary` | `#6FD0CC` (use `#0F1514` text on it) |
| `success` | `#7BD493` |
| `due` | `#F2B35E` |
| `danger` | `#F2867D` |
| `border` | `#26332F` |

### Typography (system font, Material 3 scale)

| Style | Size / line height | Weight |
|---|---|---|
| Display (time on Today header) | 32 / 40 | Bold |
| Title | 22 / 28 | Semibold |
| Body | 16 / 24 | Regular |
| Label | 14 / 20 | Medium |
| Caption | 12 / 16 | Regular |
| Dose name | 18 / 24 | Semibold |

Layout must hold at 200% text scale.

### Spacing, shape, motion

| Token | Value |
|---|---|
| Spacing scale | 4, 8, 12, 16, 24, 32 |
| Screen horizontal padding | 16 |
| Minimum touch target | 48 x 48 (Taken button 56 high) |
| Radius | 16 (cards), 12 (inputs), full (chips) |
| Motion | 120 ms taps, 200 ms layout, 250 ms sheets, ease-out |

## 4. Information architecture

```text
Onboarding (disclaimer, first medication, permissions)
Main (bottom navigation)
  Today
    Dose detail sheet (Taken at a different time, Skip, Snooze, notes)
  Medications
    Medication detail (schedule, stock, history)
    Add and edit medication
    Refill (update stock)
  History
    Day detail
  Settings
    Reminder health
    Reminder preferences (grace window, snooze length, repeat reminders, lock-screen privacy)
    Data: export (P1), account and sync (P1)
    App lock (P1), theme
```

Rules: four destinations, any screen within 3 taps, back always pops one level.

## 5. Screen specifications

### S1. Onboarding
- Screen 1: pitch and the notice: "Dosebell helps you remember. It does not give medical advice."
- Screen 2: lock-screen privacy choice: "Show medication names in notifications?" (default: No)
- Screen 3: add the first medication (shortcut into S6) or skip
- Permission requests happen when the first reminder is created, with a short explanation before the system dialog

### S2. Today
- Header: date, greeting-free, a compact summary ("3 of 5 taken")
- Sections: Overdue (if any), Now, Later today, Done
- Dose card: color dot and icon, medication name, strength text, instruction line ("with food"), scheduled time, status chip; actions: **Taken** (primary, 56 high), Snooze, Skip; overflow: "I took it earlier"
- As-needed medications: a compact "Log a dose" row per medication with the time of the last dose
- Empty: "No doses today." with Add medication
- Low stock banner at the top when a refill is due
- Reminder health warning banner when something is failing ("Reminders may not ring. Fix now")

```text
+------------------------------------------+
| Thu 3 Dec                     3 of 5 taken|
| [!] Reminders may not ring.      Fix now  |
+------------------------------------------+
| NOW                                       |
| (o) Metformin 500 mg      8:00 AM  Due    |
|     with food                             |
|     [        Taken        ] Snooze  Skip  |
| LATER                                     |
| (o) Vitamin D            1:00 PM          |
+------------------------------------------+
|  Today   Medications   History   Settings |
+------------------------------------------+
```

(Example names are illustrative only.)

### S3. Dose detail sheet
- Scheduled time, status, actions: Taken now, Taken at... (time picker, cannot be in the future), Skip, Snooze (10, 30, 60 min), note field, Undo for done doses

### S4. Medications
- List with color, name, schedule summary ("Daily at 8:00 AM, 8:00 PM"), stock chip ("12 left"), archived section
- FAB: Add medication

### S5. Medication detail
- Header with color and name; schedule summary; stock with Refill button; next 7 days preview; recent history; Edit, Archive

### S6. Add and edit medication
- Name (required), strength (free text, optional), form (tablet, capsule, liquid, injection, drops, other), color and icon, instructions (free text or chips: with food, empty stomach, with water)
- Schedule type selector: Daily times, Certain days, Every N days, As needed (P1: Every N hours, On and off cycle)
- Times (chips plus picker, up to 8), start date (default today), optional end date
- Dose amount per intake (default 1, steps of 0.5)
- Stock (optional): amount now, "remind me when about N days remain" (default 5)
- Repeat reminders toggle (inherits default)
- Preview card: "Next doses: Thu 8:00 AM, Thu 8:00 PM, Fri 8:00 AM..."
- Validation inline; times in the past today are simply skipped for today

### S7. Refill
- Current stock, add pills (steps), "I picked up a refill" shortcut with the typical amount, updated forecast

### S8. History
- Month calendar with a dot per day (all taken, some missed) and a weekly summary strip
- Day detail: list of doses with status and the time taken
- Adherence summary: taken, skipped, missed counts and a percentage for 7 and 30 days with the formula stated plainly

### S9. Reminder health
- Checklist rows with Pass or Fix:
  1. Notifications allowed
  2. Exact alarms allowed (Android 12 and later)
  3. Battery optimization not restricting Dosebell (Android)
  4. Background refresh last ran (time) and next scheduled alerts count (for example "47 alerts planned through Sun 7 Dec")
  5. Time zone matches the plan
- Buttons: Fix (opens the right system setting), "Send a test reminder in 1 minute", "Why might reminders fail?" (explains force-stop, battery savers and phone-maker settings in plain language)

### S10. Reminder preferences
- Grace window before a dose counts as late (default 60 min), missed after (default 4 hours or until the next dose, whichever is sooner), snooze length, repeat reminders (off, every 10 min up to 3 times), lock-screen privacy (generic or names), sound and vibration (system channel settings link)

### S11. Account and sync (P1)
- Optional sign in or sign up; "Optional. Your data stays on this phone unless you sign in."; sync chip; sync center; different-account prompt

### S12. Export (P1)
- Choose a date range and medications; CSV or PDF summary for sharing with a doctor; share sheet; a note that the file is not encrypted

## 6. Notification design

| Element | Rule |
|---|---|
| Channel | One high-importance channel "Dose reminders" |
| Title | "Time for your medication" (generic default) or the name if the user opted in |
| Body | Scheduled time and a short instruction line only if names are enabled |
| Actions | Taken, Snooze, Skip (Android up to 3 actions; iOS notification category) |
| Repeat reminders | Same text with "Reminder 2 of 3", cancelled automatically when the dose is resolved |
| Tap | Opens the dose detail sheet |
| Group | One summary when several doses share a time |
| Lock screen | Generic text by default |

## 7. Component inventory

`DoseCard`, `DoseActions`, `StatusChip`, `MedicationTile`, `ColorIconPicker`, `ScheduleEditor`, `TimeChips`, `WeekdayPicker`, `StockBadge`, `RefillBanner`, `HealthRow`, `AdherenceStrip`, `CalendarMonth`, `PermissionExplainer`, `Snackbar` (with Undo), `EmptyState`, `Button`, `TextField`, `ErrorFallback`. Tokens only; no raw colors or magic numbers.

## 8. Motion and haptics

- Taken: 200 ms check animation and a light haptic; card moves to Done
- Missed doses fade to a quiet danger tone; no flashing
- Respect reduce motion (disable animations, keep state changes)

## 9. Accessibility

- Semantics labels on every control; dose cards read as "Metformin, 8:00 AM, due. Double tap for actions" (name reading respects the privacy setting only in notifications, not in the app)
- Status never by color alone (icon and text)
- Targets at least 48 dp; contrast at least 4.5:1
- Layout holds at 200% text scale
- Notification actions have clear labels for screen readers

## 10. Microcopy

| Situation | Copy |
|---|---|
| First-run notice | "Dosebell helps you remember. It does not give medical advice. Follow your doctor's or pharmacist's instructions." |
| Notification permission | "To remind you on time, Dosebell needs to send notifications." |
| Exact alarm permission | "Android needs your permission to ring reminders at the exact minute." |
| Taken | "Marked taken. Undo" |
| Skipped | "Skipped. Undo" |
| Missed | "Missed" |
| Reminder health warning | "Reminders may not ring. Fix now" |
| Force-stop note | "If you force-stop Dosebell, Android cancels reminders until you open it again." |
| Low stock | "About 5 days left. Time to refill?" |
| As-needed spacing | "You logged this 3 hours ago." (shown only if the user set a minimum gap) |
| Timezone change | "Your time zone changed. Dosebell updated your reminders." |
| Different account | "This phone has data from another account. Replace it with this account's data, or cancel?" |

Tone: short, calm, plain. No exclamation marks, no medical claims.

## 11. Low-end device considerations

- Drift queries return only the visible day or month; indexes on `scheduled_at`
- Planning and expansion run off the UI thread when large (up to 14 days of events is small)
- Use `const` widgets and `ListView.builder`; no heavy animations
- Test on a phone with 3 GB RAM or less and an aggressive battery saver enabled