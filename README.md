<p align="center">
  <img src="docs/assets/readme_banner.jpg" alt="Have to Study — Planifica tus exámenes. Estudia sin distracciones." width="100%" />
</p>

# Have to Study

An offline-first academic study organizer, Pomodoro timer, and analytics app built with Flutter and Drift (SQLite).

All data stays locally on the device with zero cloud dependency, supporting automated local backups, JSON export/import, English and Spanish localization, and native Android widgets.

---

## Features

### Focus Sessions & LocalCast
- **Pomodoro Mode:** Configurable focus blocks (25 min default), short breaks (5 min), and long breaks (15 min) with estimated finish-time indicator, audio cues, and persistent ongoing notification controls.
- **Unbounded Mode:** Open-ended stopwatch with start-time indicator, swipe switching between Pomodoro and Unbounded modes, and automatic conversion into Pomodoro units.
- **Session History:** Day-grouped timeline showing active duration, total paused time, and full editing or deletion with undo.
- **LocalCast:** Stream the active timer to any desktop browser over local Wi-Fi with 3-digit PIN pairing, remote controls, and synchronized YouTube video/playlist playback (including audio-only mode, loop support, and optional playback during breaks).

### Android Home Screen Widgets
- **Current Timer:** Responsive 3-tier layout (compact, medium, large) with a native vector progress ring and live countdown/stopwatch sync.
- **This Week Stats:** Weekly study pace bar chart against your daily goal.
- **Pending Activities:** Scrollable list of upcoming activities with type icons, subject indicators, due urgency, and goal progress bars.

### Subjects, Activities & Reminders
- **Subject & Term Management:** Annual and semestral subjects with smart term date defaults, upcoming scheduling, optional per-subject weekly goals, read-only passed/inactive history views, and a year-end course closure flow.
- **Academic Activities:** Track exams, assignments, and homework with due dates/times, optional study goals (up to 99h), priority alerts, and goal-completion prompts.
- **Reminders:** Calendar reminders with full-card colorized Android notifications (day-before and same-day alerts) synced automatically across edits, completions, and restarts.

### Calendar & Statistics
- **Monthly Calendar:** Configurable week start day with daily pending work indicators and quick activity/reminder creation.
- **Analytics:** Weekly, monthly, semester, and **Total Statistics** views featuring single-day study record, most and least productive weekdays, most studied hour, and a progressive subject ranking podium.
- **Percentage-Only Mode & Sharing:** Optional relative-pace view (without raw hour totals) and shareable summary cards.

### Data, Localization & Diagnostics
- **Local Storage & Backups:** Drift SQLite database with automatic migrations, configurable periodic local backups, and transactional JSON export/import.
- **Localization & Themes:** Full English and Spanish UI with in-app language switching and light/dark themes.
- **In-App Feedback:** Local-only bug report and feedback form with `HTS-*` diagnostic codes (`mailto:` with system share fallback).

---

## Tech Stack

- **Framework:** Flutter (Dart `^3.12.0`)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Routing:** `go_router`
- **Database:** Drift (`drift`, `sqlite3_flutter_libs`)
- **Notifications & Audio:** `flutter_local_notifications`, `timezone`, `flutter_timezone`, `audioplayers`, native Android foreground services & AppWidgets (Kotlin)
- **Charts & Calendar:** `fl_chart`, `table_calendar`
- **Localization & Files:** `flutter_localizations`, `intl`, `file_picker`, `share_plus`, `path_provider`

---

## Getting Started

### Prerequisites
- Flutter SDK compatible with Dart `^3.12.0`
- Android Studio / Android SDK (or Xcode for Apple targets)

### Installation

```bash
git clone https://github.com/David-2357/have_to_study.git
cd have_to_study
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Verification

```bash
dart analyze
flutter test
```

---

## Project Structure

```text
lib/
├── app/                  # GoRouter configuration and main navigation shell
├── core/
│   ├── errors/           # HTS-* diagnostic error models and reporting
│   ├── providers.dart    # Riverpod notifiers and state orchestration
│   ├── services/         # Notifications, audio feedback, backups, widget sync
│   └── theme/            # Semantic light/dark theme tokens and palettes
├── data/
│   ├── database/         # Drift tables, migrations, and DAOs
│   └── demo/             # Localized debug demo data seeder
├── features/
│   ├── academic_events/  # Exams, assignments, and homework CRUD
│   ├── calendar/         # Monthly calendar and scheduling
│   ├── feedback/         # Local bug report and feedback form
│   ├── local_cast/       # Local Wi-Fi timer server & YouTube sync
│   ├── onboarding/       # First-run setup walkthrough
│   ├── pomodoro/         # Pomodoro, Unbounded, and session history UI
│   ├── profile/          # Student profile and summary
│   ├── reminders/        # Calendar reminders and alerts
│   ├── settings/         # Preferences, backups, diagnostics, debug tools
│   ├── splash/           # Launch screen
│   ├── statistics/       # Period analytics, charts, and Total insights
│   └── subjects/         # Subject CRUD, detail views, and course closure
├── l10n/                 # ARB translation files (EN/ES) and generated l10n
├── shared/
│   ├── utils/            # DST-safe time and formatting utilities
│   └── widgets/          # Shared cards, chips, steppers, and dialogs
└── main.dart             # Application entry point
```

Native Android widgets, ongoing timer notification service, and reminder notification services live in `android/app/src/main/kotlin/com/havetostudy/have_to_study/`.

---

## Documentation

| Document | Description |
| --- | --- |
| [docs/PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md) | Detailed module layout and responsibilities |
| [docs/TECHNICAL_REQUIREMENTS.md](docs/TECHNICAL_REQUIREMENTS.md) | Dependencies, SDK versions, and environment requirements |
| [docs/GIT_WORKFLOW.md](docs/GIT_WORKFLOW.md) | Branching model (`development` / `main`) and release rules |
| [docs/THEME_GUIDELINES.md](docs/THEME_GUIDELINES.md) | Semantic color and interaction state guidelines |
| [docs/ERROR_CODES.md](docs/ERROR_CODES.md) | `HTS-*` diagnostic error code catalog |

---

## Release Build (Android / Google Play)

1. Generate an upload keystore and copy `android/key.properties.example` to `android/key.properties` with your signing credentials (never commit `key.properties` or `.jks` files).
2. Build the signed Android App Bundle:
   ```bash
   flutter build appbundle --release
   ```
3. Store listing materials, privacy policy, and Play Console checklist are located in `docs/play_store/`.

---

## Credits

- **Pescalerag** ([design.pescalerag.com](https://design.pescalerag.com/)) — Design and visual presentation of the Google Play Store screenshots and promotional banner.
