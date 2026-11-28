# Technical Requirements

## Environment & SDKs

| Component | Required Version / Constraint | Source File |
|---|---|---|
| Dart SDK | `^3.12.0` | `pubspec.yaml` |
| Flutter SDK | Flutter 3.x (compatible with Dart ^3.12.0) | `pubspec.yaml` |
| Java / JVM Target | Java 17 (`JavaVersion.VERSION_17` / `JVM_17`) | `android/app/build.gradle.kts` |

## Platform Compatibility

### Android
| Component | Value / Constraint | Source File |
|---|---|---|
| Application ID / Namespace | `com.havetostudy.have_to_study` | `android/app/build.gradle.kts` |
| Compile SDK | `37` | `android/app/build.gradle.kts` |
| Minimum SDK | `24` (Android 7.0 Nougat) | `android/app/build.gradle.kts` |
| Target SDK | `36` (Android 16 — Google Play compliant) | `android/app/build.gradle.kts` |
| Native Page Alignment | `16 KB` (`ndkVersion = flutter.ndkVersion`, `useLegacyPackaging = false`) | `android/app/build.gradle.kts` |
| Release Shrinking / R8 | `isMinifyEnabled = true`, `isShrinkResources = true` | `android/app/build.gradle.kts`, `android/app/proguard-rules.pro` |
| Core Library Desugaring | `com.android.tools:desugar_jdk_libs:2.1.4` | `android/app/build.gradle.kts` |
| Android Gradle Plugin (AGP) | `9.1.0` | `android/settings.gradle.kts` |
| Kotlin Gradle Plugin | `2.3.20` | `android/settings.gradle.kts` |
| Gradle Distribution | `9.3.1-bin` | `android/gradle/wrapper/gradle-wrapper.properties` |

### iOS
| Component | Value / Constraint | Source File |
|---|---|---|
| Minimum Deployment Target | iOS `13.0` (`IPHONEOS_DEPLOYMENT_TARGET = 13.0`) | `ios/Runner.xcodeproj/project.pbxproj` |

## Frameworks & Direct Runtime Dependencies

| Package | Version Constraint | Category / Purpose |
|---|---|---|
| `flutter` | `sdk: flutter` | Core UI SDK |
| `flutter_riverpod` | `^2.6.1` | State management runtime |
| `drift` | `^2.22.1` | SQLite persistence ORM (schema v2) |
| `sqlite3_flutter_libs` | `^0.5.28` | Native SQLite libraries for Flutter platforms |
| `path_provider` | `^2.1.5` | Platform-specific file system directories |
| `path` | `^1.9.1` | Path manipulation utilities |
| `go_router` | `^14.8.1` | Declarative routing |
| `table_calendar` | `^3.1.3` | Calendar UI component |
| `fl_chart` | `^0.70.2` | Data visualization charts |
| `intl` | `^0.19.0` | Date formatting and localization |
| `uuid` | `^4.5.1` | UUID generation |
| `wakelock_plus` | `^1.2.10` | Screen wake-lock for active sessions |
| `audioplayers` | `^6.1.0` | Audio playback for notifications and timer alerts |
| `shared_preferences` | `^2.3.4` | Key-value persistent storage |
| `share_plus` | `^13.3.1` | System share dialog integration |
| `file_picker` | `^13.3.3` | Native file picker for JSON backups and local avatars |
| `flutter_local_notifications` | `^23.0.2` | Local scheduled device notifications for background alerts |
| `flutter_timezone` | `^5.1.1` | Native device timezone lookup for notification scheduling |
| `timezone` | `^0.11.0` | IANA timezone database and `TZDateTime` scheduling |

## Development & Code Generation Tools

| Package / Tool | Version Constraint | Purpose |
|---|---|---|
| `flutter_test` | `sdk: flutter` | Unit and widget test framework |
| `flutter_lints` | `^6.0.0` | Dart and Flutter static analysis rules |
| `build_runner` | `^2.4.14` | Code generation orchestration tool |
| `drift_dev` | `^2.22.1` | Code generator for Drift SQLite tables and DAOs |

## Relevant Transitive & Native Dependencies

| Dependency | Required By | Role |
|---|---|---|
| `sqlite3` | `drift`, `sqlite3_flutter_libs` | Native C SQLite bindings |
| `audioplayers_android` | `audioplayers` | Android native audio engine |
| `audioplayers_darwin` | `audioplayers` | iOS / macOS native audio engine |
| `audioplayers_linux` | `audioplayers` | Linux native audio engine |
| `audioplayers_windows` | `audioplayers` | Windows native audio engine |
| `audioplayers_web` | `audioplayers` | Web audio player implementation |
| `android_file_picker` | `file_picker` | Android native file selection handler |

## Build & Code Generation Configuration

### Code Generation (`build.yaml`)
- **Active Builders**:
  - `drift_dev`: Targets `lib/data/database/**`
