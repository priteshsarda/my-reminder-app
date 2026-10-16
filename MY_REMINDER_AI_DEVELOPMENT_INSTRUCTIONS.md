# MY REMINDER — AI DEVELOPMENT MASTER INSTRUCTIONS

## 0. Role and operating rules
You are a senior Flutter / Android engineer, mobile product designer, and QA engineer. Build a production-minded, **100% offline Android personal reminder app** named **My Reminder**. Follow the approved purple/white mobile design mockups in the conversation as a visual reference, but implement real native-feeling Flutter UI, not static screenshots.

**Important workflow:** First inspect the existing project and report its current structure, Flutter/Dart versions, available devices, and any build problems. **Do not overwrite existing working code or run destructive commands.** Implement in small, verifiable phases. After each phase, report files changed, commands run, test results, issues, and the next phase. Do not claim a feature works unless it has been run/tested or clearly say it is unverified. Prefer implementing the feature over asking generic questions; ask only for truly blocking product decisions. Use English for code, UI, documentation, and reports.

## 1. Product vision
A private single-user reminder and task tracker that works without internet, accounts, subscriptions, Firebase, or a Laravel backend. The user can create one-time and repeating tasks, get phone notifications at scheduled times, snooze reminders, complete tasks, view tasks on a calendar, track progress, and export/restore data to a file.

**Platform:** Android first, Flutter + Dart. Target the Android SDK and Flutter versions actually supported by the installed toolchain; do not blindly hardcode versions. Use current stable packages compatible with the environment and check their official documentation before implementation.

## 2. Non-negotiable requirements
1. **No email, sign-up, online login, Google sign-in, internet permission, remote API, analytics, tracking SDK, or cloud synchronization.**
2. First launch: welcome/onboarding, **local display name**, optional profile picture, optional 4- or 6-digit app PIN. The setup does not require any email.
3. Subsequent launch: open dashboard directly when lock is disabled; otherwise show an offline PIN unlock screen. Offer biometric unlock only on supported phones after explicit opt-in, with secure fallback.
4. App data is local; tasks must persist after application restarts and offline use.
5. Scheduled notifications, recurring reminders, snooze, Done action, and reboot/timezone handling must be carefully implemented and tested for supported Android versions.
6. No invented claims of perfectly exact delivery: Android Doze, battery restrictions, permission settings, and exact alarm policy can delay notifications.
7. Simple, accessible, responsive Flutter interface consistent with approved mockups. All screens must actually navigate and work.
8. Provide a usable offline backup/export and restore flow, with confirmation for any destructive replacement.

## 3. Design system
Use the latest approved visual mockup: polished light interface, white surfaces, lavender/purple gradients, indigo primary action buttons, rounded white task cards, pastel category icons, compact clean typography, comfortable touch targets, consistent bottom navigation, and a floating Add Task action. App name and identity: **My Reminder**, bell icon, tagline **Plan • Focus • Get Things Done**.

Implement light theme first, then dark/system theme. Responsive Android phones of different sizes. Material 3 patterns where practical. Avoid overly dense screens. Use sensible blank, error, loading, and permission-denied states. Do not hardcode the example dates or demo task content from the image as actual user data.

### Mandatory design reference
- **Canonical visual reference:** `my-reminder-app-design`. Before designing or changing any screen, locate and inspect this design asset in the repository. If it is unavailable, report that limitation rather than claiming visual fidelity.
- Use the reference to guide layout, hierarchy, shapes, and component treatment. The following hex codes are **proposed design tokens**, not colors verified by sampling the reference image. When visual reference and tokens disagree, flag the difference and obtain approval before changing the palette.

### Brand palette — light theme
| Token | Hex | Usage |
|---|---|---|
| `primary` | `#6C4DFF` | Primary buttons, active tabs, focused controls |
| `primaryDark` | `#5036D5` | Pressed actions, gradient endpoint |
| `primaryLight` | `#F3EFFF` | Selected chips and subtle purple surfaces |
| `background` | `#F8F9FD` | Screen background |
| `surface` | `#FFFFFF` | Cards, sheets, forms |
| `textPrimary` | `#20243A` | Headings, main body |
| `textSecondary` | `#85899B` | Captions, hints, timestamps |
| `success` | `#27AE60` | Completed states |
| `warning` | `#F5A623` | Upcoming / medium-priority indicator |
| `error` | `#EF5350` | Errors, destructive actions, overdue |
| `border` | `#E9E8F2` | Subtle dividers and input strokes |

### Colors and combinations
- Primary CTA: `#6C4DFF` fill + white text; disabled CTA: muted lavender + subdued text.
- Hero / highlighted banner: optional gradient `#6C4DFF` → `#5036D5`, with white text.
- Main page: `#F8F9FD` behind `#FFFFFF` cards; main text `#20243A` and secondary text `#85899B`.
- Selected navigation: purple icon/text with soft lavender indicator; unselected uses secondary text color.
- Category colors: coherent pastel-tinted surfaces with legible foreground icons; keep mapping stable across screens.
- Status should never rely solely on color: include labels/icons for Done, Pending, Overdue and Priority.
- Ensure WCAG AA contrast for normal-sized text and accessible tap targets; adjust palette variants when necessary.

### Typography
- **Preferred display / headings:** Poppins, weights 500/600/700.
- **Preferred UI / body:** Inter, weights 400/500/600.
- If exact font assets are not present, use a licensed package or system fallback; do not claim the fonts are applied until loaded and tested.
- Suggested type scale: screen title 24sp/700; section header 18sp/600; card title 16sp/600; body 14–16sp/400; labels 13sp/500; captions 12sp/400.
- Respect Android font scaling and avoid clipping/truncation; use consistent letter spacing and line heights.

### Component tokens
- Spacing scale: 4, 8, 12, 16, 20, 24, 32dp; default screen horizontal padding 16–20dp.
- Corner radii: inputs/chips 12dp, cards 16dp, modal sheets 20dp, key CTA 14dp.
- Minimum interactive area: 48×48dp; consistent icon sizes 20–24dp.
- Soft, restrained shadow only where it clarifies elevation; no heavy glow or arbitrary gradients.
- Keep all colors, TextThemes, dimensions and component styles centralized in the Flutter theme/design-token files; avoid raw hardcoded hex values in screen widgets.
- Define a coordinated dark palette and test contrast rather than merely inverting the light palette.

### Primary bottom navigation
Home | Calendar | Tasks | Stats | Profile. An Add Task floating button should be reachable from appropriate screens. Settings are accessible via Profile.

### S01 & S02 — Three Swipeable Onboarding Screens
Implemented using Flutter `PageView` with a `PageController` containing three unified screens:
- **Screen 1 — Splash / Welcome:** 3D app logo, title ("My Reminder"), tagline ("Plan • Focus • Get Things Done"), 3D sitting person illustration enlarged by 30–40% visible size with soft purple/lavender halo backdrop.
- **Screen 2 — Stay Organized:** 3D calendar & tasks illustration with soft lavender halo backdrop, title ("Stay Organized"), and subtitle.
- **Screen 3 — Plan Your Day:** 3D calendar & notification bell illustration with soft lavender halo backdrop, title ("Plan Your Day"), subtitle, centered pagination dots, and one purple circular right-arrow button leading to Initial Setup.

**Decorative Background System (Approved):**
- Main background base: `#F8F9FD` gradient to `#F3EFFF` and `#EDE7FC`.
- Large translucent lavender shape (`#E5DCFF` / `#F3EFFF`) extending beyond top-right screen edge.
- Secondary overlapping accent circle for visual depth at top-right.
- Translucent curved shape extending beyond top-left screen edge.
- Central ambient soft purple radial glow (`#E5DCFF` / `#6C4DFF`).
- Grounding bottom curved wave shape (`#F3EFFF` / `#E5DCFF` with elliptical border radius).
- Subtle floating ambient accent dots.
- Dedicated soft purple/lavender halo discs behind each illustration for depth and visual grounding.

**Layout and Spacing Scale:**
- Illustration → Title: ~12–16 logical pixels (14 px default).
- Title → Description: ~8–12 logical pixels (10 px default).
- Description → Pagination: ~16–20 logical pixels (18 px default).
- Pagination → Arrow button: ~16–20 logical pixels (18 px default).
- Pagination dots: horizontally centered directly below description. Active dot `#6C4DFF` (20×8dp), inactive dots `#DDD7F8` (8×8dp).
- Responsive layout preventing RenderFlex overflows on all device sizes while maintaining `BoxFit.contain`.

**Navigation & Interaction Rules:**
- Splash Screen 1: Show only pagination dots. No arrow or Next button.
- Splash Screen 2: Show only pagination dots. No arrow or Next button.
- Splash Screen 3: Show pagination dots and one purple circular right-arrow button (opens Initial Profile Setup).
- No top Back button on any onboarding screen.
- Skip button at top-right (opens Initial Profile Setup).
- Bi-directional horizontal swipe gestures enabled (Screen 1 ↔ Screen 2 ↔ Screen 3).
- Auto-advance every 5 seconds when the user is idle until Screen 3.
- Pause/restart the auto-slide timer when the user touches or swipes.
- Do not auto-loop from Screen 3 back to Screen 1.
- Do not auto-navigate to Initial Setup from Screen 3; navigate only when the user taps the circular arrow button (or Skip on the top bar).
- Properly dispose timers and PageController to prevent memory leaks or duplicate navigation.
- No artificial loading animations.

### S03 — First-Time Profile Setup
Keep only:
- Profile avatar (optional)
- Name field (required, validated not empty)
- Continue button

Do not show:
- App color selection (completely removed)
- PIN setup, App Lock, biometric, email, or passwords

**After Continue:**
- Validate that the name is not empty.
- Save user profile locally to offline preferences.
- Mark Initial Setup complete only after successful local save.
- Navigate directly to **Dashboard** (`AppRoutes.main`) using route replacement. No intermediate screen between Setup and Dashboard.

### S04 — Set PIN / Unlock
Enter and confirm a 4- or 6-digit PIN. Subsequent unlock uses numeric keypad, masked dots, proper failure feedback, throttled retry attempts, and biometric option only after supported/enabled. **Do not store a plaintext PIN.** Do not expose the PIN in logs or backup. Do not create an unprotected “Forgot PIN” bypass. Define a secure, explicit reset-data recovery policy if a PIN is lost.

### S05 — Home Dashboard
Greeting with profile name, local current date, summary cards for Today/Pending/Completed/Upcoming, upcoming tasks list ordered by next occurrence, completion toggles, notification/settings shortcut, Add Task floating button. Counts must derive from real persisted task data.

### S06 — Calendar
Month navigation, selected day, indicators for scheduled tasks, list of task occurrences for selected date, tap to open details. Dates must reflect actual task recurrence, not only the original creation date.

### S07 — Task List
Grouped Today/Tomorrow/Later or a selectable filter; All/Pending/Completed/Overdue tabs; search; sort (time, priority, category); tap for details; mark complete; edit and delete with confirmation. Handle repeating occurrences correctly.

### S08 — Add/Edit Task
Required title; optional description/notes; due date; time; category (Work, Personal, Health, Study, Shopping, Finance, Home, Travel, Birthdays, Custom); priority Low/Medium/High; repeat Never/Daily/Weekly/Monthly/Yearly/Custom; advance reminder offset optional; allow notification enabled toggle. Validate inputs, including invalid past schedules and recurrence settings. Save changes locally and schedule/cancel notifications correctly.

### S09 — Task Details
Read task title, description, next date/time, repeat rule, category, priority, occurrence status. Actions: Mark Done, Snooze, Edit, Duplicate, Delete. For recurring tasks, clarify whether action affects **this occurrence** or **the entire series**.

### S10 — Reminder Notification
Local device notification with task title/time; actions Done and Snooze (e.g. 10/30 min), subject to platform support. Notification taps route to relevant task. Actions must update persisted status/snooze state and future schedule correctly even if app was backgrounded. Handle permission denied and disabled notifications with user-friendly guidance.

### S11 — Stats & History
Today/week/month completed and pending metrics, streak only if meaningfully defined, completed history and overdue list. Use persisted occurrence records, not fabricated metrics.

### S12 — Profile
Avatar/name edit, app lock toggle and PIN change, theme, settings and About. No email or account logout. Optional **Lock Now** is more appropriate than Logout.

### S13 — Settings
Notifications and permission explanation; app lock; repeat defaults; categories; appearance (Light/Dark/System); data management; about/version; optional Clear All Data with multi-step confirmation.

### S14 — Backup, Export & Restore
Manual export/import using Android's user-selected file picker/share sheet; JSON with a documented versioned schema, optionally encrypted backup as a later enhancement. Include name/preferences/categories/tasks/occurrences/repeat rules, but **never include PIN credentials or OS biometric secrets**. Validate schema on import; preview counts; choose merge or replace with confirmation; transactionally import; reschedule notifications after restore. Explain that offline files must be saved somewhere safe by the user and are not automatically cloud backed up.

## 5. Local architecture
Use clean, maintainable feature-first Dart folders. Suggested structure:

```text
my_reminder/
  android/
  assets/icons/
  assets/images/
  lib/
    main.dart
    app.dart
    core/
      theme/
      router/
      utils/
      constants/
    data/
      database/
      models/
      repositories/
    features/
      onboarding/
      profile/
      app_lock/
      dashboard/
      tasks/
      calendar/
      stats/
      settings/
      backup/
    services/
      notification_service.dart
      reminder_scheduler.dart
      permission_service.dart
      clock_time_service.dart
    shared/widgets/
  test/
  integration_test/
  pubspec.yaml
  README.md
```

Recommended: Riverpod or another consistent, testable state-management approach; SQLite via a supported Flutter package (e.g., Drift/sqflite); `flutter_local_notifications`, `timezone`, secure key storage for PIN-derived verification, `local_auth` if biometric opt-in is implemented, and Android system picker/share tooling for backups. Confirm package compatibility and platform configuration with current official docs. Avoid unnecessary packages.

## 6. Data model (minimum)
**profile:** id, display_name, avatar_local_path?, theme, onboarding_complete, lock_enabled, created_at, updated_at.
**tasks:** id (UUID), title, description, category_id, priority, is_active, start_local_datetime, timezone_id, repeat_type, repeat_rule_json, reminder_offset_minutes?, notification_enabled, created_at, updated_at, archived_at?.
**occurrences:** id, task_id, scheduled_at_utc, occurrence_local_date, status (pending/completed/skipped), completed_at_utc?, snoozed_until_utc?, note?, unique(task_id, scheduled_at_utc).
**categories:** id, name, icon, color, is_default.
**notification_registry:** stable notification_id, task_id, occurrence_id?, schedule_at_utc, action/state as needed.
**settings:** default_snooze_minutes, reminder_preferences and configurable defaults.

Store timestamps consistently and convert with actual timezone rules. Avoid generating an unbounded number of future occurrence rows. Create occurrence instances lazily or within a rolling scheduling horizon. Document recurrence semantics such as monthly dates that do not exist in a shorter month, DST transitions, missed reminders, and editing an ongoing series.

## 7. Scheduling and task-state rules
- Single task: one scheduled due occurrence; upon Done, mark completed and cancel related alerts.
- Repeating task: completing today's occurrence **does not cancel the entire series**; next occurrence remains scheduled.
- Snooze: applies to a specific occurrence, persists the snoozed due time and reschedules the alert; must not create duplicates.
- Overdue: a pending occurrence whose expected time has passed, unless it has an active snooze. Skipped/completed have separate history.
- Editing/deleting tasks must update all impacted pending notifications and preserve completed history where appropriate.
- On app start, device restart, clock/timezone change, permission change, and restore: reconcile reminder schedules from saved truth; do not blindly duplicate notifications.
- Android 13+ notification permission; exact alarm capability/policy on relevant Android versions; reboot receiver and notification background callbacks configured as required. Use exact alarms only when permitted and genuinely required; otherwise surface possible delay and use a compliant fallback. Never direct user to bypass OS restrictions deceptively.
- Because scheduled notification capacity can be limited, use a bounded future horizon and replenish it responsibly. Test on an actual device, not only emulator.

## 8. Security and privacy
No INTERNET permission unless a future, explicitly approved scope change requires it. Store PIN verification material using appropriate secure KDF/salt and Android Keystore-backed secret storage where feasible, not reversible plaintext. Avoid storing sensitive tokens in logs or exports. Biometric unlock must use OS-backed authentication, not custom fingerprint capture. Screen lock is a local privacy feature; it is not server authentication. For backup, highlight that unencrypted JSON may expose personal task text; offer an encrypted export option before calling the backup feature private or secure.

## 9. Development phases — follow in order
### Phase 1 — Foundation & UI
Audit toolchain; create Flutter Android project; set packages/theme/router; implement navigable screens with a few clearly labeled *demo-only* mock tasks; support responsive layout. No claim that reminders work yet.
### Phase 2 — Persistence & local profile
Implement SQLite schema/migrations, repository tests, profile creation/edit, onboarding state, task CRUD, categories, task list, actual dashboard counts, details, calendar display.
### Phase 3 — PIN app lock
Secure PIN setup/change/unlock, local session lock, retry throttle; optional biometric integration. No email, sign-up or logout.
### Phase 4 — Reminder engine
Recurrence generator, timezone correctness, notification scheduling/canceling, snooze, notification actions, permissions, reboot recovery, rolling horizon.
### Phase 5 — Task tracking & analytics
Occurrence status, completed/overdue behavior, filtering/search, stats/history, recurring-series editing.
### Phase 6 — Backup & settings
Export/import with validation/merge/replace/rescheduling, appearance, preferences, security settings, comprehensive empty/error states.
### Phase 7 — Release QA
Unit/widget/integration tests; Android 13+ permissions; physical-device notification verification; release build; README and installation instructions.

## 10. Definition of Done / acceptance tests
1. Clean install opens onboarding/profile setup, no email field.
2. Name is retained between launches; without lock, app opens Home.
3. With PIN enabled, reopening from a truly locked state requires PIN; wrong PIN fails safely.
4. Adding task persists across kill/restart; edit/delete work.
5. Today/Upcoming/Completed/Pending counters match actual data.
6. Daily and weekly tasks appear on correct future calendar dates.
7. Completing one repeat occurrence leaves subsequent occurrence intact.
8. Snooze updates stored occurrence and sends no duplicate alert.
9. Notification when app backgrounded works on a supported test phone after permission grant (record exact test device/OS/results).
10. Denied notification permission does not crash app; UI gives settings guidance.
11. Device reboot causes schedules to be rebuilt where supported and authorized.
12. Offline mode/airplane mode allows full task CRUD and local reminder behavior.
13. Export creates a readable, versioned backup; import validates and restores tasks, and future reminders are reconciled.
14. No sign-in, email, backend, or internet dependency.
15. `flutter analyze` and relevant automated tests pass; release APK builds, or failures are stated precisely.

## 11. Commands and reporting for Windows PowerShell
When setting up a new project, use:

```powershell
cd C:\xampp\htdocs
mkdir personal-apps -ErrorAction SilentlyContinue
cd personal-apps
flutter create --platforms=android my_reminder
cd my_reminder
code .
flutter doctor
flutter devices
flutter pub get
flutter analyze
flutter test
flutter run
```

When modifying an existing repository, do **not** run `flutter create` over it. At the end of each phase provide:

```text
PHASE: ...
IMPLEMENTED: ...
FILES CHANGED: ...
COMMANDS EXECUTED: ...
TEST RESULTS: ...
MANUAL TEST STEPS: ...
KNOWN LIMITATIONS: ...
NEXT PHASE: ...
```

## 12. Scope discipline
Do not add Laravel, Firebase, Google sign-in, web login, email, push-server dependency, ads, payments, analytics, sync or subscriptions. Do not silently replace local alerts with internet-driven push notifications. Do not confuse a mockup with implementation. If an Android API limitation blocks a feature, explain it and offer a compliant alternative.

## 13. Your immediate task
**Start Phase 1 only:** examine the repository; produce a concise implementation plan; scaffold the Flutter UI architecture with working navigation for all planned screens; create clean app theme, reusable task card and empty-state widgets; include a few demo tasks labeled as mock; run analyzer/tests and, if a device is available, launch the app. Stop with a Phase 1 report and await the next development request before integrating real notification scheduling or persistent credentials.
