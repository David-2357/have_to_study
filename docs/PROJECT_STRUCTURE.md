# Project Structure

This document serves as the single reference for the project's directory and file organization.

## Root Directory Organization

```text
have_to_study/
├── android/              # Android platform configuration and build scripts
├── assets/               # Application static assets (icons, images)
│   └── icon/             # Launcher and application branding icons
├── docs/                 # Project documentation
│   ├── play_store/                # Google Play Store listing, privacy policy, and graphic assets
│   ├── ERROR_CODES.md             # Diagnostic error code catalog (HTS-*) and developer lookup guide
│   ├── GIT_WORKFLOW.md            # Branching model, main release protection, and branch cleanup rules
│   ├── PROJECT_STRUCTURE.md       # Directory organization and module responsibilities
│   ├── TECHNICAL_REQUIREMENTS.md  # Technical inventory, dependencies, and versions
│   └── THEME_GUIDELINES.md        # Semantic theme color tokens and UI role usage guide
├── ios/                  # iOS platform configuration and build scripts
├── lib/                  # Dart/Flutter source code
├── test/                 # Unit, migration, backup, and widget test suite
├── AGENTS.md             # Development, commit, and documentation rules
├── analysis_options.yaml # Dart and Flutter static analysis configuration
├── build.yaml            # Drift code generation target configuration
├── l10n.yaml             # Flutter gen_l10n localization generation configuration
├── pubspec.yaml          # Project metadata and dependencies manifest
├── pubspec.lock          # Locked package dependency versions
└── README.md             # General project overview and getting started guide
```

## Source Code Organization (`lib/`)

The application follows a feature-first architecture separated into top-level layers:

```text
lib/
├── app/                  # Application initialization and navigation scaffolding
├── core/                 # Core cross-cutting infrastructure and global state
├── data/                 # Local persistence layer (Drift/SQLite)
├── features/             # Feature-specific business logic and presentation
├── l10n/                 # ARB localization bundles and generated AppLocalizations
├── shared/               # Reusable widgets and utilities shared across features
└── main.dart             # Application entry point
```

### 1. `lib/app/`
Application bootstrap and global navigation.
- `main_navigation_scaffold.dart`: Root shell scaffold with bottom navigation bar.
- `router.dart`: GoRouter declarative routing configuration and path declarations.

### 2. `lib/core/`
Foundational services, error classification, state notifiers, and design system definitions.
- `errors/`:
  - `app_error_models.dart`: Structured error catalog (`AppErrorCode`), module origin tags (`AppErrorOrigin`), typed exceptions, and deterministic `HTS-*` code generator.
- `providers.dart`: Riverpod state notifiers managing global application state (timer, database notifiers, user profile, settings).
- `services/`:
  - `audio_feedback_service.dart`: Sound effect generation and playback for timer events.
  - `backup_service.dart`: Automated local backups and transactional JSON export, restore, and file sharing.
  - `error_reporter_service.dart`: Global error capture, modal deduplication, and persistent local diagnostic history for beta support.
  - `feedback_service.dart`: Local-only feedback delivery preparing RFC-6068 `mailto:` drafts with `share_plus` and clipboard fallbacks.
  - `notification_service.dart`: Scheduled and immediate local device notifications for Pomodoro, priority deliverables, and unattended subjects.
- `theme/`:
  - `app_colors.dart`: Static brand tokens, status colors, and event milestone palettes.
  - `app_color_theme.dart`: Reactive ThemeExtension with dynamic surface and typography tokens.
  - `app_theme.dart`: ThemeData configurations registering extensions for light and dark modes.

### 3. `lib/data/`
Local data persistence using Drift and SQLite, plus debug-only development fixtures.
- `demo/`:
  - `demo_data_seeder.dart`: Curated demo dataset seeder available in debug builds (`kDebugMode`) or when unlocked via the `[DEBUG]` profile token.
- `database/`:
  - `app_database.dart`: Database configuration, schema v2 migration, SQLite index creation, and transactional reset logic.
  - `app_database.g.dart`: Generated Drift query code and table data classes.
  - `tables/`: Schema definitions for SQLite tables (`Subjects`, `AcademicEvents`, `FocusSessions`, `PomodoroSettingsEntries`, `PomodoroStateEntries`, `StudentProfileEntries`).
  - `daos/`: Data Access Objects encapsulating domain-specific database queries.

### 4. `lib/features/`
Autonomous feature modules grouped by business capability. Each feature directory contains its domain models and presentation screens/widgets:
- `academic_events/`: Management of homework, deliverables, and exams (`create_event_sheet.dart`).
- `calendar/`: Monthly calendar view with scheduled activity indicators (`calendar_screen.dart`).
- `feedback/`: Local bug reporting and feedback form (`feedback_models.dart`, `feedback_screen.dart`).
- `onboarding/`: First-run tutorial and student profile setup flow (`onboarding_screen.dart`).
- `pomodoro/`: Focus tracking timers, including standard Pomodoro and continuous Unbounded sessions (`active_session_screen.dart`, `pomodoro_screen.dart`, `pomodoro_quick_settings_sheet.dart`).
- `profile/`: Student profile details, avatar selector, and academic status (`profile_screen.dart`).
- `settings/`: Application preferences, timer defaults, and backup management (`settings_screen.dart`).
- `splash/`: Application launch screen with database initialization check (`splash_screen.dart`).
- `statistics/`: Visual charts, focus metrics, and subject time distribution (`statistics_screen.dart`).
- `subjects/`: Course management with smart deadlines, course modes, and year-end closure classification (`studies_screen.dart`, `create_subject_screen.dart`, `subject_detail_screen.dart`, `course_closure_screen.dart`).

### 5. `lib/shared/`
Reusable components, widgets, and utilities shared across multiple features. Feature-agnostic by design.
- `utils/`:
  - `time_utils.dart`: Reusable time formatting, countdown calculations, and date display helpers.
- `widgets/`:
  - `academic_event_card.dart`: Reusable expandable card for academic deadlines, exams, and deliverables used across Calendar and Studies.
  - `app_chip.dart`: Centralized semantic chip/tag/pill component supporting icons, labels, custom content, and theme variants.
  - `app_empty_state.dart`: Consistent empty and no-results state component with optional primary or outlined CTA.
  - `app_error_modal.dart`: Reusable error modal and global listener displaying actionable recovery steps and copyable `HTS-*` support codes.
  - `app_header.dart`: Common header displaying screen title, logo, optional quick action, settings shortcut, and user avatar.
  - `app_segmented_control.dart`: Accessible, reduce-motion aware segmented control shared across multi-view screens.
  - `app_stepper.dart`: Accessible numeric stepper with 40dp touch targets, disabled bounds, and tabular numerals.
  - `event_completion_snackbar.dart`: Shared undoable completion SnackBar helper (`persist: false`) safe across widget disposal.
  - `responsive_content.dart`: Viewport-aware container constraining readable width on tablets, landscape, and desktop.
  - `stat_card.dart`: Reusable KPI metric card used across Pomodoro, Statistics, and Profile screens.
  - `student_avatar.dart`: Reusable avatar widget rendering custom presets, local user images, or initials.

## Placement Guidelines

1. **Feature-specific code**: Place inside `lib/features/<feature_name>/` (e.g. `domain/` for entities, `presentation/` for UI).
2. **Shared cross-feature code**: Place reusable UI components and helper utilities in `lib/shared/`.
3. **Core infrastructure**: Place database access in `lib/data/` and global state/services in `lib/core/`.
