import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Subjects,
  AcademicEvents,
  FocusSessions,
  PomodoroSettingsEntries,
  PomodoroStateEntries,
  StudentProfileEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(subjects, subjects.weeklyGoalMinutes);
          await m.addColumn(academicEvents, academicEvents.targetMinutes);
          await customStatement(
            'UPDATE academic_events SET target_minutes = '
            'CASE WHEN target_pomodoros <= 20 THEN target_pomodoros * 25 ELSE target_pomodoros END',
          );
          await customStatement(
            'UPDATE academic_events SET target_pomodoros = '
            'CASE WHEN target_minutes > 0 THEN ((target_minutes + 24) / 25) ELSE 1 END',
          );
          await m.addColumn(
            pomodoroSettingsEntries,
            pomodoroSettingsEntries.priorityEventNoticeDays,
          );
          await m.addColumn(
            pomodoroStateEntries,
            pomodoroStateEntries.currentSegmentStartRemainingSeconds,
          );
        }
        if (from < 3) {
          await m.addColumn(
            pomodoroSettingsEntries,
            pomodoroSettingsEntries.usePercentageStats,
          );
          await m.addColumn(
            pomodoroSettingsEntries,
            pomodoroSettingsEntries.enableSubjectWeeklyGoal,
          );
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_academic_events_subject_due '
          'ON academic_events (subject_id, due_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_focus_sessions_completed '
          'ON focus_sessions (completed_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_focus_sessions_subject '
          'ON focus_sessions (subject_id, completed_at DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_focus_sessions_event '
          'ON focus_sessions (academic_event_id, completed_at DESC)',
        );

        final settingsCols = await customSelect(
          "PRAGMA table_info('pomodoro_settings_entries')",
        ).get();
        final hasWeeklyGoalDays = settingsCols.any(
          (r) => r.read<String>('name') == 'weekly_goal_days',
        );
        if (!hasWeeklyGoalDays) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            'ADD COLUMN weekly_goal_days INTEGER NOT NULL DEFAULT 5',
          );
        }
        final hasPersistentPomodoroNotif = settingsCols.any(
          (r) => r.read<String>('name') == 'persistent_pomodoro_notification',
        );
        if (!hasPersistentPomodoroNotif) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            'ADD COLUMN persistent_pomodoro_notification INTEGER NOT NULL DEFAULT 1',
          );
        }
        final hasLanguageCode = settingsCols.any(
          (r) => r.read<String>('name') == 'language_code',
        );
        if (!hasLanguageCode) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            'ADD COLUMN language_code TEXT NULL',
          );
        }
        final hasBreakCompletionSound = settingsCols.any(
          (r) => r.read<String>('name') == 'break_completion_sound',
        );
        if (!hasBreakCompletionSound) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            "ADD COLUMN break_completion_sound TEXT NOT NULL DEFAULT 'Tono suave'",
          );
        }
        final hasReminderNotificationHour = settingsCols.any(
          (r) => r.read<String>('name') == 'reminder_notification_hour',
        );
        if (!hasReminderNotificationHour) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            'ADD COLUMN reminder_notification_hour INTEGER NOT NULL DEFAULT 9',
          );
        }
        final hasMuteMobileSoundsLocalCast = settingsCols.any(
          (r) =>
              r.read<String>('name') == 'mute_mobile_sounds_during_local_cast',
        );
        if (!hasMuteMobileSoundsLocalCast) {
          await customStatement(
            'ALTER TABLE pomodoro_settings_entries '
            'ADD COLUMN mute_mobile_sounds_during_local_cast INTEGER NOT NULL DEFAULT 1',
          );
        }

        final eventCols = await customSelect(
          "PRAGMA table_info('academic_events')",
        ).get();
        final hasCompletedAtMs = eventCols.any(
          (r) => r.read<String>('name') == 'completed_at_ms',
        );
        if (!hasCompletedAtMs) {
          await customStatement(
            'ALTER TABLE academic_events '
            'ADD COLUMN completed_at_ms INTEGER NULL',
          );
        }
        final hasGoalCol = eventCols.any(
          (r) => r.read<String>('name') == 'has_goal',
        );
        if (!hasGoalCol) {
          await customStatement(
            'ALTER TABLE academic_events '
            'ADD COLUMN has_goal INTEGER NOT NULL DEFAULT 1',
          );
        }

        final profileCols = await customSelect(
          "PRAGMA table_info('student_profile_entries')",
        ).get();
        final hasSemesterCol = profileCols.any(
          (r) => r.read<String>('name') == 'semester',
        );
        if (hasSemesterCol) {
          await customStatement(
            'ALTER TABLE student_profile_entries DROP COLUMN semester',
          );
        }

        await customStatement(
          'CREATE TABLE IF NOT EXISTS unbounded_session_entries ('
          "id INTEGER NOT NULL PRIMARY KEY, "
          "selected_mode TEXT NOT NULL DEFAULT 'pomodoro', "
          'is_running INTEGER NOT NULL DEFAULT 0, '
          'elapsed_seconds INTEGER NOT NULL DEFAULT 0, '
          'active_subject_id TEXT NULL, '
          'active_event_id TEXT NULL, '
          'last_resumed_at_ms INTEGER NULL, '
          'elapsed_ms INTEGER NULL, '
          'session_started_at_ms INTEGER NULL'
          ')',
        );
        final unboundedCols = await customSelect(
          "PRAGMA table_info('unbounded_session_entries')",
        ).get();
        if (!unboundedCols.any((r) => r.read<String>('name') == 'elapsed_ms')) {
          await customStatement(
            'ALTER TABLE unbounded_session_entries '
            'ADD COLUMN elapsed_ms INTEGER NULL',
          );
        }
        if (!unboundedCols
            .any((r) => r.read<String>('name') == 'session_started_at_ms')) {
          await customStatement(
            'ALTER TABLE unbounded_session_entries '
            'ADD COLUMN session_started_at_ms INTEGER NULL',
          );
        }

        final pomoStateCols = await customSelect(
          "PRAGMA table_info('pomodoro_state_entries')",
        ).get();
        if (!pomoStateCols
            .any((r) => r.read<String>('name') == 'phase_started_at_ms')) {
          await customStatement(
            'ALTER TABLE pomodoro_state_entries '
            'ADD COLUMN phase_started_at_ms INTEGER NULL',
          );
        }
        if (!pomoStateCols.any(
          (r) => r.read<String>('name') == 'current_segment_started_at_ms',
        )) {
          await customStatement(
            'ALTER TABLE pomodoro_state_entries '
            'ADD COLUMN current_segment_started_at_ms INTEGER NULL',
          );
        }
        if (!pomoStateCols
            .any((r) => r.read<String>('name') == 'remaining_ms')) {
          await customStatement(
            'ALTER TABLE pomodoro_state_entries '
            'ADD COLUMN remaining_ms INTEGER NULL',
          );
        }
        if (!pomoStateCols
            .any((r) => r.read<String>('name') == 'last_resumed_at_ms')) {
          await customStatement(
            'ALTER TABLE pomodoro_state_entries '
            'ADD COLUMN last_resumed_at_ms INTEGER NULL',
          );
        }

        await customStatement(
          'CREATE TABLE IF NOT EXISTS reminders ('
          'id TEXT NOT NULL PRIMARY KEY, '
          'title TEXT NOT NULL, '
          'subject_id TEXT NULL REFERENCES subjects(id) ON DELETE SET NULL, '
          'date_ms INTEGER NOT NULL'
          ')',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_reminders_date '
          'ON reminders (date_ms)',
        );

        if (details.wasCreated) {
          await into(pomodoroSettingsEntries).insert(
            const PomodoroSettingsEntriesCompanion(
              id: Value(1),
              focusMinutes: Value(25),
              shortBreakMinutes: Value(5),
              longBreakMinutes: Value(15),
              cyclesBeforeLongBreak: Value(4),
              autoStartBreaks: Value(false),
              autoStartFocus: Value(false),
              preventScreenLock: Value(true),
              dailyGoalHours: Value(2),
              completionSound: Value('Cuenco tibetano'),
              themePreference: Value('system'),
              use24HourFormat: Value(true),
              weekStartDay: Value('Lunes'),
              notifyUnattendedSubjects: Value(false),
              unattendedDaysThreshold: Value(5),
              priorityEventNoticeDays: Value(2),
              usePercentageStats: Value(false),
              enableSubjectWeeklyGoal: Value(false),
            ),
          );

          await into(pomodoroStateEntries).insert(
            const PomodoroStateEntriesCompanion(
              id: Value(1),
              phase: Value('focus'),
              status: Value('idle'),
              remainingSeconds: Value(25 * 60),
              totalSeconds: Value(25 * 60),
              currentCycle: Value(1),
              cyclesBeforeLongBreak: Value(4),
            ),
          );

          await into(studentProfileEntries).insert(
            const StudentProfileEntriesCompanion(
              id: Value(1),
              displayName: Value('Estudiante'),
              degreeName: Value(''),
              academicPeriod: Value(''),
            ),
          );
        }
      },
    );
  }

  Future<void> clearAllData() async {
    await transaction(() async {
      await customStatement('DELETE FROM reminders');
      await delete(focusSessions).go();
      await delete(academicEvents).go();
      await delete(subjects).go();
      await (update(studentProfileEntries)..where((t) => t.id.equals(1))).write(
        const StudentProfileEntriesCompanion(
          displayName: Value('Estudiante'),
          degreeName: Value(''),
          academicPeriod: Value(''),
          avatarPath: Value(null),
        ),
      );
      await (update(pomodoroSettingsEntries)..where((t) => t.id.equals(1))).write(
        const PomodoroSettingsEntriesCompanion(
          focusMinutes: Value(25),
          shortBreakMinutes: Value(5),
          longBreakMinutes: Value(15),
          cyclesBeforeLongBreak: Value(4),
          autoStartBreaks: Value(false),
          autoStartFocus: Value(false),
          preventScreenLock: Value(true),
          dailyGoalHours: Value(2),
          completionSound: Value('Cuenco tibetano'),
          themePreference: Value('system'),
          use24HourFormat: Value(true),
          weekStartDay: Value('Lunes'),
          notifyUnattendedSubjects: Value(false),
          unattendedDaysThreshold: Value(5),
          priorityEventNoticeDays: Value(2),
          usePercentageStats: Value(false),
          enableSubjectWeeklyGoal: Value(false),
        ),
      );
      await customStatement(
        'UPDATE pomodoro_settings_entries '
        'SET weekly_goal_days = 5, persistent_pomodoro_notification = 1, mute_mobile_sounds_during_local_cast = 1, language_code = NULL, reminder_notification_hour = 9 '
        'WHERE id = 1',
      );
      await (update(pomodoroStateEntries)..where((t) => t.id.equals(1))).write(
        const PomodoroStateEntriesCompanion(
          phase: Value('focus'),
          status: Value('idle'),
          remainingSeconds: Value(25 * 60),
          totalSeconds: Value(25 * 60),
          currentCycle: Value(1),
          cyclesBeforeLongBreak: Value(4),
          activeSubjectId: Value(null),
          activeEventId: Value(null),
          currentSegmentStartRemainingSeconds: Value(null),
          lastResumedAt: Value(null),
        ),
      );
      await customStatement(
        'UPDATE pomodoro_state_entries '
        'SET phase_started_at_ms = NULL, current_segment_started_at_ms = NULL, remaining_ms = NULL, last_resumed_at_ms = NULL '
        'WHERE id = 1',
      );
      await customStatement('DELETE FROM unbounded_session_entries');
    });
  }

  Future<void> clearAndReseed() async {
    await clearAllData();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'have_to_study.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
