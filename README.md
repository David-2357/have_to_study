# HaveToStudy

An offline-first academic study tracker and focus timer built with Flutter and Drift (SQLite).

## Overview

HaveToStudy helps students organize their academic schedule, track study time, and manage course deliverables with zero cloud dependency. All data is stored locally on the device with backup, export, and restore capabilities.

## Features

- **Focus Sessions & LocalCast**:
  - **Pomodoro Mode**: Configurable study blocks (25 min default), short breaks (5 min), and long breaks (15 min) with audio alerts and notification support.
  - **Unbounded Session Mode**: Continuous stopwatch mode for open-ended study sessions, converting accumulated focus time into Pomodoro units using the configured focus duration.
  - **LocalCast**: Stream the active timer to any desktop browser over local Wi-Fi with remote controls and synchronized YouTube video/playlist playback (including audio-only mode and optional playback during breaks).
- **Android Home Screen Widgets**:
  - Live **Current Timer** widget (with adaptive layouts and progress ring), **This Week Stats** bar chart widget, and scrollable **Pending Activities** widget.
- **Subject & Course Management**:
  - Support for annual and semestral subjects with smart start/end date defaults (September–January / February–June / September–June), upcoming subject scheduling, and optional per-subject weekly goals (disabled by default, toggleable in settings).
  - Year-end course closure flow to classify continuing vs. passed/archived subjects, triggered manually from settings or automatically upon opening the app when subject deadlines expire.
  - Track study hours, target goals, passed/paused read-only history views, and associated assignments.
- **Academic Events & Deliverables**:
  - Track assignments, exams, and reminders with due dates, study targets (up to 99h), priority notifications, and completion status.
  - Mark deliverables completed directly from active sessions or task cards.
- **Calendar & Planning**:
  - Monthly calendar view displaying scheduled deliveries and exams with configurable week start day.
  - Dynamic indicator dots reflecting pending work for each day.
- **Statistics & Insights**:
  - Total study hours, daily goal efficiency, and Pomodoros completed across weekly, monthly, semester, and historical views.
  - Historical **Total Statistics** insights: single-day study record, most productive weekday, most studied hour, and subject ranking podium with progressive expansion.
  - Optional percentage-only relative mode for Inicio and Estadísticas: compares relative pace against previous periods, shows proximity to the daily goal, and renders 100% stacked distributions across days of the week and subjects without displaying accumulated study time.
  - Shareable summary cards for statistics views.
- **Data, Backups & Local Feedback**:
  - Local SQLite persistence powered by Drift (schema v3 with automatic migration).
  - Automated periodic local backups (configurable interval).
  - Transactional JSON export/import with system share dialog integration.
  - Local-only bug report and feedback form (`mailto:` draft generation with `share_plus` fallback and pre-filled `HTS-*` diagnostics from error alerts).

## Tech Stack

- **Framework**: Flutter (Dart ^3.12.0)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Database**: Drift (`drift`, `sqlite3_flutter_libs`)
- **Notifications & Audio**: `flutter_local_notifications`, `timezone`, `flutter_timezone`, `audioplayers`
- **File & Share**: `file_picker`, `share_plus`, `path_provider`

## Getting Started

### Prerequisites

- Flutter SDK (compatible with Dart ^3.12.0)
- Android Studio / Xcode (for device emulators or physical deployment)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/David-2357/have_to_study.git
   cd have_to_study
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run code generation (for Drift database models):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Launch the application:
   ```bash
   flutter run
   ```

## Project Structure

```text
lib/
├── app/                  # App routing and shell navigation scaffold
├── core/
│   ├── providers.dart    # Riverpod state notifiers and providers
│   ├── services/         # Local notifications, audio feedback, and backup services
│   └── theme/            # Color palettes and app themes
├── data/
│   └── database/         # Drift tables, migrations, DAOs, and database configuration
├── features/
│   ├── academic_events/  # Assignment and exam management
│   ├── calendar/         # Monthly calendar and scheduling
│   ├── feedback/         # Local in-app bug report and feedback form
│   ├── onboarding/       # Initial setup walkthrough
│   ├── pomodoro/         # Pomodoro timer and unbounded session screens
│   ├── profile/          # User profile and stats
│   ├── settings/         # Preferences, backups, and data management
│   ├── splash/           # Splash screen
│   ├── statistics/       # Study analytics and charts
│   └── subjects/         # Subjects CRUD, detail views, and course modes
├── shared/
│   ├── utils/            # Shared formatting and DST-safe time utilities
│   └── widgets/          # Reusable UI widgets (header, cards, chips, avatar)
└── main.dart             # Application entry point
```

## Testing

Run unit and widget tests:
```bash
flutter test
```

## Branching & Release Workflow

- **`development` (default branch):** Base branch for all day-to-day development. Every change is developed in a dedicated task branch created from `development`, merged back into `development` once approved, and deleted immediately after merging.
- **`main` (protected release branch):** Updated exclusively when publishing a version release by merging `development` into `main` (`--no-ff`) with the version number in the merge commit message (e.g., `🚀 release v1.0.0`). See [docs/GIT_WORKFLOW.md](docs/GIT_WORKFLOW.md) for full details.

## Release Build (Android / Google Play)

1. Generate an upload keystore and copy `android/key.properties.example` to `android/key.properties` with your signing credentials (never commit `key.properties` or `.jks` files).
2. Build the signed Android App Bundle targeting Android 16 (API 36):
   ```bash
   flutter build appbundle --release
   ```
3. Full store listing materials, privacy policy, and Play Console checklist are located in `docs/play_store/`.
