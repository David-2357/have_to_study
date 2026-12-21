import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';
import 'package:have_to_study/shared/utils/time_utils.dart';

void main() {
  group('[C-01] AcademicEvent targetMinutes persistence & v1->v2 SQL migration', () {
    test('persists 5, 10, 15, and 20 minute targets without multiplying by 25', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final subjectsDao = SubjectsDao(db);
      final eventsDao = AcademicEventsDao(db);

      await subjectsDao.insertSubject(
        SubjectModel(
          id: 'sub-1',
          name: 'Cálculo',
          code: 'CAL-1',
          colorValue: 0xFF2563EB,
        ),
      );

      for (final minutes in [5, 10, 15, 20, 45]) {
        await eventsDao.insertEvent(
          AcademicEventModel(
            id: 'evt-$minutes',
            subjectId: 'sub-1',
            title: 'Meta $minutes min',
            type: EventType.academicActivity,
            dueAt: DateTime(2026, 12, 1),
            targetMinutes: minutes,
          ),
        );
      }

      final reloaded = await eventsDao.getAllEvents();
      final byId = {for (final e in reloaded) e.id: e.targetMinutes};

      expect(byId['evt-5'], 5);
      expect(byId['evt-10'], 10);
      expect(byId['evt-15'], 15);
      expect(byId['evt-20'], 20);
      expect(byId['evt-45'], 45);
    });

    test('migrates a real schema v1 database to v2 preserving data and converting legacy pomodoro counts', () async {
      final migratedDb = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
        CREATE TABLE subjects (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          code TEXT NOT NULL DEFAULT '',
          period TEXT NOT NULL DEFAULT '',
          icon_key TEXT NOT NULL DEFAULT 'book',
          color_value INTEGER NOT NULL,
          is_archived INTEGER NOT NULL DEFAULT 0,
          is_passed INTEGER NOT NULL DEFAULT 0,
          is_annual INTEGER NOT NULL DEFAULT 0,
          start_date INTEGER NULL,
          end_date INTEGER NULL,
          total_study_seconds INTEGER NOT NULL DEFAULT 0,
          completed_pomodoros INTEGER NOT NULL DEFAULT 0,
          last_studied_at INTEGER NULL,
          created_at INTEGER NOT NULL DEFAULT 1764547200,
          updated_at INTEGER NOT NULL DEFAULT 1764547200
        );
        CREATE TABLE academic_events (
          id TEXT NOT NULL PRIMARY KEY,
          subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          type TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '',
          due_at INTEGER NOT NULL,
          has_due_time INTEGER NOT NULL DEFAULT 1,
          is_completed INTEGER NOT NULL DEFAULT 0,
          target_pomodoros INTEGER NOT NULL DEFAULT 4,
          completed_pomodoros INTEGER NOT NULL DEFAULT 0,
          academic_weight INTEGER NOT NULL DEFAULT 0,
          is_priority INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL DEFAULT 1764547200,
          updated_at INTEGER NOT NULL DEFAULT 1764547200
        );
        CREATE TABLE focus_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          subject_id TEXT NULL REFERENCES subjects(id) ON DELETE SET NULL,
          academic_event_id TEXT NULL REFERENCES academic_events(id) ON DELETE SET NULL,
          started_at INTEGER NOT NULL,
          completed_at INTEGER NOT NULL,
          duration_seconds INTEGER NOT NULL,
          status TEXT NOT NULL DEFAULT 'completed',
          created_at INTEGER NOT NULL DEFAULT 1764547200
        );
        CREATE TABLE pomodoro_settings_entries (
          id INTEGER NOT NULL PRIMARY KEY,
          focus_minutes INTEGER NOT NULL DEFAULT 25,
          short_break_minutes INTEGER NOT NULL DEFAULT 5,
          long_break_minutes INTEGER NOT NULL DEFAULT 15,
          cycles_before_long_break INTEGER NOT NULL DEFAULT 4,
          auto_start_breaks INTEGER NOT NULL DEFAULT 0,
          auto_start_focus INTEGER NOT NULL DEFAULT 0,
          prevent_screen_lock INTEGER NOT NULL DEFAULT 1,
          daily_goal_hours INTEGER NOT NULL DEFAULT 3,
          completion_sound TEXT NOT NULL DEFAULT 'Campana zen',
          theme_preference TEXT NOT NULL DEFAULT 'system',
          use24_hour_format INTEGER NOT NULL DEFAULT 1,
          week_start_day TEXT NOT NULL DEFAULT 'Lunes',
          notify_unattended_subjects INTEGER NOT NULL DEFAULT 1,
          unattended_days_threshold INTEGER NOT NULL DEFAULT 3
        );
        CREATE TABLE pomodoro_state_entries (
          id INTEGER NOT NULL PRIMARY KEY,
          phase TEXT NOT NULL DEFAULT 'focus',
          status TEXT NOT NULL DEFAULT 'idle',
          remaining_seconds INTEGER NOT NULL DEFAULT 1500,
          total_seconds INTEGER NOT NULL DEFAULT 1500,
          current_cycle INTEGER NOT NULL DEFAULT 1,
          cycles_before_long_break INTEGER NOT NULL DEFAULT 4,
          active_subject_id TEXT NULL,
          active_event_id TEXT NULL,
          last_resumed_at INTEGER NULL
        );
        CREATE TABLE student_profile_entries (
          id INTEGER NOT NULL PRIMARY KEY,
          display_name TEXT NOT NULL DEFAULT '',
          degree_name TEXT NOT NULL DEFAULT '',
          academic_period TEXT NOT NULL DEFAULT '',
          semester TEXT NOT NULL DEFAULT '',
          avatar_path TEXT NULL
        );
        PRAGMA user_version = 1;
      ''');

            rawDb.execute('''
        INSERT INTO subjects (id, name, code, color_value) VALUES ('s1', 'Redes', 'RED-1', 123456);
        INSERT INTO academic_events (id, subject_id, title, type, due_at, target_pomodoros)
        VALUES ('e-legacy', 's1', 'Examen Redes', 'exam', 1764547200, 4),
               ('e-minutes', 's1', 'Proyecto Redes', 'assignment', 1764547200, 75);
      ''');
          },
        ),
      );
      addTearDown(() async => migratedDb.close());

      final subjects = await SubjectsDao(migratedDb).getAllSubjects();
      expect(subjects.single.weeklyGoalMinutes, 120);

      final events = await AcademicEventsDao(migratedDb).getAllEvents();
      final byId = {for (final e in events) e.id: e.targetMinutes};
      // Legacy 4 pomodoros -> 100 minutes; already-minutes 75 -> preserved as 75
      expect(byId['e-legacy'], 100);
      expect(byId['e-minutes'], 75);
    });
  });

  group('[C-02] Background-expired Pomodoro session recording', () {
    test('records FocusSession and credits subject when timer expires while app is closed', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final subjectsDao = SubjectsDao(db);
      final sessionsDao = FocusSessionsDao(db);
      final pomodoroDao = PomodoroDao(db);

      final sub = SubjectModel(
        id: 'sub-bg',
        name: 'Sistemas Operativos',
        code: 'SO-201',
        colorValue: 0xFF0D9488,
      );
      await subjectsDao.insertSubject(sub);

      final resumedAt = DateTime.now().subtract(const Duration(minutes: 30));
      await pomodoroDao.persistState(
        state: PomodoroStateModel(
          phase: PomodoroPhase.focus,
          status: PomodoroStatus.running,
          remainingSeconds: 1500,
          totalSeconds: 1500,
          currentCycle: 1,
          cyclesBeforeLongBreak: 4,
          activeSubjectId: 'sub-bg',
          currentSegmentStartRemainingSeconds: 1500,
        ),
        lastResumedAt: resumedAt,
      );

      final recovered = await pomodoroDao.getStateWithDeterministicRecovery();
      expect(recovered.status, PomodoroStatus.idle);
      expect(recovered.remainingSeconds, 0);
      expect(recovered.expiredInBackgroundAt, isNotNull);

      final initialSubjects = await subjectsDao.getAllSubjects();
      final initialSessions = await sessionsDao.getAllSessions();
      final initialSettings = await pomodoroDao.getSettings();

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          subjectsProvider.overrideWith((ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref)),
          focusSessionsProvider.overrideWith((ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref)),
          settingsProvider.overrideWith((ref) => SettingsNotifier(pomodoroDao, initialSettings, ref)),
          pomodoroProvider.overrideWith((ref) => PomodoroNotifier(pomodoroDao, ref, recovered)),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      // Trigger provider creation & allow microtask bootstrap to complete
      container.read(pomodoroProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final sessions = await sessionsDao.getAllSessions();
      expect(sessions.length, 1);
      expect(sessions.single.durationSeconds, 1500);
      expect(sessions.single.subjectId, 'sub-bg');

      final expectedCompletedAt = resumedAt.add(const Duration(seconds: 1500));
      expect(
        sessions.single.completedAt.difference(expectedCompletedAt).inSeconds.abs(),
        lessThanOrEqualTo(2),
      );

      final updatedSubject = container.read(subjectsProvider).single;
      expect(updatedSubject.totalStudySeconds, 1500);
      expect(updatedSubject.completedPomodoros, 1);
      expect(container.read(pomodoroProvider).phase, PomodoroPhase.shortBreak);
    });
  });

  group('[C-03] & [H-05] UnboundedSession, cascade deletion & subject stats sync', () {
    test('UnboundedSession clears nullable subject/event and discards <60s sessions honestly', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final sub = await container.read(subjectsProvider.notifier).createSubject(
        name: 'Compiladores',
        code: 'CMP-1',
        iconKey: 'code',
        colorValue: 0xFF7C3AED,
      );

      final notifier = container.read(unboundedSessionProvider.notifier);
      await notifier.selectSubjectAndEvent(sub.id, null);
      expect(container.read(unboundedSessionProvider).activeSubjectId, sub.id);

      // Clearing back to general free session must actually null activeSubjectId
      await notifier.selectSubjectAndEvent(null, null);
      expect(container.read(unboundedSessionProvider).activeSubjectId, isNull);

      // Under 60s returns 0 secondsSaved and records nothing
      notifier.start();
      final result = await notifier.finishAndSave();
      expect(result.secondsSaved, 0);
      expect(result.pomodorosEarned, 0);
      expect(await container.read(focusSessionsDaoProvider).getAllSessions(), isEmpty);
    });

    test('deleteSubject cascades events, nulls session subjectId, and syncSubjectStats resets zeroed subject', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final sub = await container.read(subjectsProvider.notifier).createSubject(
        name: 'Bases de Datos',
        code: 'BD-101',
        iconKey: 'storage',
        colorValue: 0xFFEA580C,
      );
      final evt = await container.read(academicEventsProvider.notifier).createEvent(
        subjectId: sub.id,
        title: 'Normalización',
        type: EventType.assignment,
        dueAt: DateTime(2026, 12, 10),
      );

      await container.read(pomodoroProvider.notifier).selectSubjectAndEvent(sub.id, evt.id);

      final session = FocusSessionModel(
        id: 'ses-1',
        subjectId: sub.id,
        academicEventId: evt.id,
        startedAt: DateTime.now().subtract(const Duration(minutes: 25)),
        completedAt: DateTime.now(),
        durationSeconds: 1500,
      );
      await container.read(focusSessionsDaoProvider).insertSession(session);
      await container.read(focusSessionsProvider.notifier).reload();
      await container.read(subjectsProvider.notifier).syncSubjectStats(sub.id);

      final syncedSub = container.read(subjectsProvider).singleWhere((s) => s.id == sub.id);
      expect(syncedSub.totalStudySeconds, 1500);
      expect(syncedSub.completedPomodoros, 1);
      expect(syncedSub.lastStudiedAt, isNotNull);

      // Delete session -> syncSubjectStats must reset totalStudySeconds, completedPomodoros AND lastStudiedAt
      await container.read(focusSessionsProvider.notifier).deleteSession('ses-1');
      final clearedSub = container.read(subjectsProvider).singleWhere((s) => s.id == sub.id);
      expect(clearedSub.totalStudySeconds, 0);
      expect(clearedSub.completedPomodoros, 0);
      expect(clearedSub.lastStudiedAt, isNull);

      // Re-insert a session and delete the subject -> event deleted, session kept with null subjectId, active refs cleared
      await container.read(focusSessionsDaoProvider).insertSession(session);
      await container.read(focusSessionsProvider.notifier).reload();

      await container.read(subjectsProvider.notifier).deleteSubject(sub.id);

      expect(container.read(subjectsProvider), isEmpty);
      expect(container.read(academicEventsProvider), isEmpty);
      expect(container.read(pomodoroProvider).activeSubjectId, isNull);
      expect(container.read(pomodoroProvider).activeEventId, isNull);

      final remainingSessions = container.read(focusSessionsProvider);
      expect(remainingSessions.length, 1);
      expect(remainingSessions.single.subjectId, isNull);
    });

    test('deactivating a subject clears timer selection and blocks event creation', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final sub = await container.read(subjectsProvider.notifier).createSubject(
        name: 'Cálculo',
        code: 'CAL',
        iconKey: 'math',
        colorValue: 0xFFB74134,
      );
      await container.read(pomodoroProvider.notifier).selectSubject(sub.id);
      await container.read(unboundedSessionProvider.notifier).selectSubjectAndEvent(sub.id, null);

      await container.read(subjectsProvider.notifier).togglePassed(sub.id);
      expect(container.read(pomodoroProvider).activeSubjectId, isNull);
      expect(container.read(unboundedSessionProvider).activeSubjectId, isNull);

      await expectLater(
        container.read(academicEventsProvider.notifier).createEvent(
          subjectId: sub.id,
          title: 'Blocked',
          type: EventType.exam,
          dueAt: DateTime.now().add(const Duration(days: 5)),
        ),
        throwsStateError,
      );
    });
  });

  group('[C-05], [C-06], [C-07], [M-01], [M-02] Domain & utility edge cases', () {
    test('StudentProfileModel.initials handles consecutive spaces, single names, and empty names', () {
      expect(
        StudentProfileModel(displayName: 'Juan   Pérez').initials,
        'JP',
      );
      expect(
        StudentProfileModel(displayName: '   Ada   ').initials,
        'A',
      );
      expect(
        StudentProfileModel(displayName: '   ').initials,
        'HS',
      );
    });

    test('SubjectModel normalizes Onboarding icon keys and evaluates isExpired by calendar day', () {
      expect(SubjectModel.iconForKey('math'), Icons.functions);
      expect(SubjectModel.iconForKey('rocket'), Icons.rocket_launch_rounded);
      expect(SubjectModel.iconForKey('science'), Icons.science_rounded);
      expect(SubjectModel.iconForKey('calculate'), Icons.calculate_rounded);
      expect(SubjectModel.iconForKey('pencil'), Icons.edit_rounded);

      final now = DateTime.now();
      final todayMidnight = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);

      final endingToday = SubjectModel(
        id: 's-today',
        name: 'Hoy',
        colorValue: 0xFF000000,
        endDate: todayMidnight,
      );
      final endedYesterday = SubjectModel(
        id: 's-yesterday',
        name: 'Ayer',
        colorValue: 0xFF000000,
        endDate: yesterday,
      );

      expect(endingToday.isExpired, isFalse);
      expect(endedYesterday.isExpired, isTrue);
    });

    test('PomodoroSettingsModel clamps out-of-range durations to safe positive bounds', () {
      final clamped = PomodoroSettingsModel(
        focusMinutes: 0,
        shortBreakMinutes: -5,
        longBreakMinutes: 999,
        cyclesBeforeLongBreak: 0,
        dailyGoalHours: 0,
        unattendedDaysThreshold: 0,
        priorityEventNoticeDays: 0,
      );

      expect(clamped.focusMinutes, 5);
      expect(clamped.shortBreakMinutes, 1);
      expect(clamped.longBreakMinutes, 120);
      expect(clamped.cyclesBeforeLongBreak, 1);
      expect(clamped.dailyGoalHours, 1);
      expect(clamped.unattendedDaysThreshold, 1);
      expect(clamped.priorityEventNoticeDays, 1);
    });

    test('TimeUtils.calendarDaysBetween and startOfWeek are DST-safe and honor weekStartDay', () {
      // Last Sunday of October (25-hour day in Europe/Madrid)
      final oct24 = DateTime(2026, 10, 24, 23, 30);
      final oct26 = DateTime(2026, 10, 26, 0, 30);
      expect(TimeUtils.calendarDaysBetween(oct24, oct26), 2);

      // Wednesday 2026-11-25
      final wed = DateTime(2026, 11, 25, 15, 45);
      final mondayStart = TimeUtils.startOfWeek(wed, weekStartDay: 'Lunes');
      final sundayStart = TimeUtils.startOfWeek(wed, weekStartDay: 'Domingo');

      expect(mondayStart, DateTime(2026, 11, 23));
      expect(sundayStart, DateTime(2026, 11, 22));
    });

    test('Localization preference persists, clears on System Default, and falls back to English', () async {
      const supported = AppLocalizations.supportedLocales;
      expect(
        resolveSupportedAppLocale(const [Locale('es', 'MX')], supported),
        const Locale('es'),
      );
      expect(
        resolveSupportedAppLocale(const [Locale('fr', 'FR')], supported),
        const Locale('en'),
      );
      expect(
        resolveSupportedAppLocale(null, supported),
        const Locale('en'),
      );

      final db = AppDatabase(NativeDatabase.memory());
      final dao = PomodoroDao(db);
      final initial = await dao.getSettings();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(dao, initial, ref),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      expect(container.read(selectedLocaleProvider), isNull);

      await container
          .read(settingsProvider.notifier)
          .setLanguagePreference(AppLanguagePreference.es);
      expect(container.read(selectedLocaleProvider), const Locale('es'));
      expect((await dao.getSettings()).languageCode, 'es');

      await container
          .read(settingsProvider.notifier)
          .setLanguagePreference(AppLanguagePreference.system);
      expect(container.read(selectedLocaleProvider), isNull);
      expect((await dao.getSettings()).languageCode, isNull);
    });

    test('Academic period selector sequence, tolerance matching, and Custom stepping', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final refDec = DateTime(2026, 12, 8); // 1st semester of 2026-2027

      // Semester sequence from 1st semester
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 0,
          referenceDate: refDec,
        ),
        'Current semester',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 1,
          referenceDate: refDec,
        ),
        'Second semester of this academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 2,
          referenceDate: refDec,
        ),
        'First semester of next academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 3,
          referenceDate: refDec,
        ),
        'Second semester of next academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 4,
          referenceDate: refDec,
        ),
        'First semester 2028',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 5,
          referenceDate: refDec,
        ),
        'Second semester 2029',
      );

      // Semester sequence when today is in 2nd semester (March 2027)
      final refMar = DateTime(2027, 3, 15);
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 0,
          referenceDate: refMar,
        ),
        'Current semester',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 1,
          referenceDate: refMar,
        ),
        'First semester of next academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 2,
          referenceDate: refMar,
        ),
        'Second semester of next academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: false,
          offset: 3,
          referenceDate: refMar,
        ),
        'First semester 2028',
      );

      // Yearly sequence
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: true,
          offset: 0,
          referenceDate: refDec,
        ),
        'This academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: true,
          offset: 1,
          referenceDate: refDec,
        ),
        'Next academic year',
      );
      expect(
        TimeUtils.localizedAcademicPeriodLabel(
          l10n: en,
          isAnnual: true,
          offset: 2,
          referenceDate: refDec,
        ),
        'Academic year 2028',
      );

      // Close manual tweak (Sep 15 – Jan 20) still matches offset 0
      final closeMatch = TimeUtils.matchAcademicPeriod(
        isAnnual: false,
        startDate: DateTime(2026, 9, 15),
        endDate: DateTime(2027, 1, 20),
        referenceDate: refDec,
      );
      expect(closeMatch.matchedOffset, 0);

      // Significantly different range (Nov 15 – Apr 15) shows Custom and navigates cleanly
      final customMatch = TimeUtils.matchAcademicPeriod(
        isAnnual: false,
        startDate: DateTime(2026, 11, 15),
        endDate: DateTime(2027, 4, 15),
        referenceDate: refDec,
      );
      expect(customMatch.matchedOffset, isNull);
      expect(
        TimeUtils.stepAcademicPeriodOffset(
          isAnnual: false,
          startDate: DateTime(2026, 11, 15),
          endDate: DateTime(2027, 4, 15),
          delta: -1,
          referenceDate: refDec,
        ),
        0, // First semester 2026-2027
      );
      expect(
        TimeUtils.stepAcademicPeriodOffset(
          isAnnual: false,
          startDate: DateTime(2026, 11, 15),
          endDate: DateTime(2027, 4, 15),
          delta: 1,
          referenceDate: refDec,
        ),
        1, // Second semester 2026-2027
      );
    });
  });

  group('Pomodoro & Unbounded accurate wall-clock timestamps across pauses', () {
    test(
      'preserves original startedAt when a Pomodoro session is paused, resumed, and completed naturally or via background recovery',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        final subjectsDao = SubjectsDao(db);
        final sessionsDao = FocusSessionsDao(db);
        final pomodoroDao = PomodoroDao(db);

        await subjectsDao.insertSubject(
          SubjectModel(
            id: 'sub-timing',
            name: 'Arquitectura',
            code: 'ARQ-1',
            colorValue: 0xFF2563EB,
          ),
        );

        // Simulate a 25-min Pomodoro originally started 45 minutes ago, paused for
        // 20 minutes in the middle, and resumed 15 minutes ago with 10 minutes left
        // (so it finished 5 minutes ago: 45m span, 25m duration, 20m pause).
        final now = DateTime.now();
        final originalStart = now.subtract(const Duration(minutes: 45));
        final resumedAt = now.subtract(const Duration(minutes: 15));

        await pomodoroDao.persistState(
          state: PomodoroStateModel(
            phase: PomodoroPhase.focus,
            status: PomodoroStatus.running,
            remainingSeconds: 10 * 60,
            totalSeconds: 25 * 60,
            remainingMilliseconds: 10 * 60 * 1000,
            currentCycle: 1,
            cyclesBeforeLongBreak: 4,
            activeSubjectId: 'sub-timing',
            currentSegmentStartRemainingSeconds: 25 * 60,
            phaseStartedAt: originalStart,
            currentSegmentStartedAt: originalStart,
          ),
          lastResumedAt: resumedAt,
          remainingMilliseconds: 10 * 60 * 1000,
        );

        final recovered =
            await pomodoroDao.getStateWithDeterministicRecovery();
        expect(recovered.expiredInBackgroundAt, isNotNull);
        expect(
          recovered.phaseStartedAt!
              .difference(originalStart)
              .inMilliseconds
              .abs(),
          lessThanOrEqualTo(5),
        );

        final initialSubjects = await subjectsDao.getAllSubjects();
        final initialSessions = await sessionsDao.getAllSessions();
        final initialSettings = await pomodoroDao.getSettings();

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            subjectsProvider.overrideWith(
              (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
            ),
            focusSessionsProvider.overrideWith(
              (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
            ),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
            ),
            pomodoroProvider.overrideWith(
              (ref) => PomodoroNotifier(pomodoroDao, ref, recovered),
            ),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        container.read(pomodoroProvider);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final sessions = await sessionsDao.getAllSessions();
        expect(sessions.length, 1);
        final recorded = sessions.single;
        expect(recorded.durationSeconds, 25 * 60);

        // startedAt must match the original start (45m ago), NOT completedAt - 25m (30m ago)
        expect(
          recorded.startedAt.difference(originalStart).inSeconds.abs(),
          lessThanOrEqualTo(1),
        );
        final expectedCompletedAt =
            resumedAt.add(const Duration(minutes: 10));
        expect(
          recorded.completedAt.difference(expectedCompletedAt).inSeconds.abs(),
          lessThanOrEqualTo(1),
        );
      },
    );

    test(
      'preserves original sessionStartedAt in Unbounded mode across pauses and SQLite reload',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        final sessionsDao = FocusSessionsDao(db);
        final pomodoroDao = PomodoroDao(db);

        final now = DateTime.now();
        final originalStart = now.subtract(const Duration(minutes: 40));

        // Paused unbounded session that originally started 40m ago with 15m of active study
        await pomodoroDao.persistUnboundedState(
          state: UnboundedSessionState(
            elapsedSeconds: 15 * 60,
            elapsedMilliseconds: 15 * 60 * 1000,
            sessionStartedAt: originalStart,
            isRunning: false,
            selectedMode: ActiveSessionMode.unbounded,
          ),
          elapsedMilliseconds: 15 * 60 * 1000,
        );

        final initialUnbounded =
            await pomodoroDao.getUnboundedStateWithRecovery();
        expect(
          initialUnbounded.sessionStartedAt!
              .difference(originalStart)
              .inMilliseconds
              .abs(),
          lessThanOrEqualTo(5),
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            unboundedSessionProvider.overrideWith(
              (ref) => UnboundedSessionNotifier(
                ref,
                dao: pomodoroDao,
                initial: initialUnbounded,
              ),
            ),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        final notifier = container.read(unboundedSessionProvider.notifier);
        final res = await notifier.finishAndSave();
        expect(res.secondsSaved, 15 * 60);

        final sessions = await sessionsDao.getAllSessions();
        expect(sessions.length, 1);
        expect(
          sessions.single.startedAt.difference(originalStart).inSeconds.abs(),
          lessThanOrEqualTo(1),
        );
        expect(sessions.single.durationSeconds, 15 * 60);
      },
    );
  });
}
