import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/theme/app_theme.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';
import 'package:have_to_study/shared/utils/time_utils.dart';
import 'package:have_to_study/shared/widgets/academic_event_card.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('en', null);
    await initializeDateFormatting('es', null);
  });

  Future<ProviderContainer> createContainerFromDb(AppDatabase db) async {
    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    final initialSubjects = await subjectsDao.getAllSubjects();
    final initialEvents = await eventsDao.getAllEvents();
    final initialSessions = await sessionsDao.getAllSessions();
    final initialPomodoro =
        await pomodoroDao.getStateWithDeterministicRecovery();
    final initialUnbounded = await pomodoroDao.getUnboundedStateWithRecovery();
    final initialSettings = await pomodoroDao.getSettings();
    final initialProfile = await profileDao.getProfile();

    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        subjectsProvider.overrideWith(
          (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
        ),
        academicEventsProvider.overrideWith(
          (ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref),
        ),
        focusSessionsProvider.overrideWith(
          (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
        ),
        pomodoroProvider.overrideWith(
          (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoro),
        ),
        unboundedSessionProvider.overrideWith(
          (ref) => UnboundedSessionNotifier(
            ref,
            dao: pomodoroDao,
            initial: initialUnbounded,
          ),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, initialProfile),
        ),
      ],
    );
  }

  Widget wrap(ProviderContainer container, Widget home) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en', 'US'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.lightTheme,
        home: home,
      ),
    );
  }

  testWidgets(
    'Home screen hides Completed today when empty and displays it below Today\'s activity when completed today',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now();
      final subject = SubjectModel(
        id: 'sub-1',
        name: 'Linear Algebra',
        code: 'ALG-101',
        period: '1st Semester',
        iconKey: 'math',
        colorValue: 0xFFB74134,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 60)),
      );
      await SubjectsDao(db).insertSubject(subject);

      final pendingToday = AcademicEventModel(
        id: 'evt-today',
        subjectId: subject.id,
        title: 'Matrix Decomposition Homework',
        type: EventType.academicActivity,
        dueAt: now.add(const Duration(hours: 4)),
      );
      final completedYesterday = AcademicEventModel(
        id: 'evt-yesterday',
        subjectId: subject.id,
        title: 'Vector Spaces Quiz',
        type: EventType.exam,
        dueAt: now.subtract(const Duration(days: 1)),
        isCompleted: true,
        completedAt: now.subtract(const Duration(days: 1)),
      );
      await AcademicEventsDao(db).insertEvent(pendingToday);
      await AcademicEventsDao(db).insertEvent(completedYesterday);

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container, const PomodoroScreen()));
      await tester.pumpAndSettle();

      // Hidden when no activities were completed today (yesterday's completed item does not trigger it).
      expect(find.text('Completed today'), findsNothing);
      expect(find.text('Vector Spaces Quiz'), findsNothing);
      expect(find.text('Matrix Decomposition Homework'), findsOneWidget);

      // Complete the pending activity today.
      await container
          .read(academicEventsProvider.notifier)
          .setCompleted(pendingToday.id, true);
      await tester.pumpAndSettle();

      // Persisted completedAt in SQLite.
      final persisted =
          await AcademicEventsDao(db).getEventById(pendingToday.id);
      expect(persisted?.isCompleted, isTrue);
      expect(persisted?.completedAt, isNotNull);

      // Section now appears below "Today's activity" and above "Upcoming activities".
      final todayActivityFinder = find.text("Today's activity");
      final completedTodayFinder = find.text('Completed today');
      final upcomingFinder = find.text('Upcoming activities');

      expect(todayActivityFinder, findsOneWidget);
      expect(completedTodayFinder, findsOneWidget);
      expect(upcomingFinder, findsOneWidget);

      final todayActivityDy = tester.getTopLeft(todayActivityFinder).dy;
      final completedTodayDy = tester.getTopLeft(completedTodayFinder).dy;
      final upcomingDy = tester.getTopLeft(upcomingFinder).dy;

      expect(completedTodayDy, greaterThan(todayActivityDy));
      expect(upcomingDy, greaterThan(completedTodayDy));
      expect(
        find.byKey(const ValueKey('completed-today-evt-today')),
        findsOneWidget,
      );

      // Reopening the activity clears completedAt and hides the section again.
      await container
          .read(academicEventsProvider.notifier)
          .setCompleted(pendingToday.id, false);
      await tester.pumpAndSettle();

      expect(find.text('Completed today'), findsNothing);
      final reopened =
          await AcademicEventsDao(db).getEventById(pendingToday.id);
      expect(reopened?.isCompleted, isFalse);
      expect(reopened?.completedAt, isNull);
    },
  );

  testWidgets(
    'AcademicEventCard shows completion date without time only when completed',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now();
      final completedTimestamp = DateTime(now.year, now.month, now.day, 14, 37);
      final subject = SubjectModel(
        id: 'sub-card',
        name: 'Physics',
        code: 'PHY-101',
        period: '1st Semester',
        iconKey: 'physics',
        colorValue: 0xFF4F46E5,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 60)),
      );
      await SubjectsDao(db).insertSubject(subject);

      final pendingEvent = AcademicEventModel(
        id: 'evt-pending-card',
        subjectId: subject.id,
        title: 'Lab Report',
        type: EventType.assignment,
        dueAt: now.add(const Duration(days: 2)),
      );
      final completedEvent = AcademicEventModel(
        id: 'evt-completed-card',
        subjectId: subject.id,
        title: 'Kinematics Quiz',
        type: EventType.exam,
        dueAt: now.subtract(const Duration(days: 1)),
        isCompleted: true,
        completedAt: completedTimestamp,
      );
      await AcademicEventsDao(db).insertEvent(pendingEvent);
      await AcademicEventsDao(db).insertEvent(completedEvent);

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        wrap(
          container,
          Scaffold(
            body: ListView(
              children: [
                AcademicEventCard(event: pendingEvent, subject: subject),
                AcademicEventCard(event: completedEvent, subject: subject),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dateOnly = TimeUtils.formatEventDate(
        completedTimestamp,
        includeTime: false,
        locale: 'en',
      );
      expect(find.text('Completed $dateOnly'), findsOneWidget);
      expect(find.textContaining('14:37'), findsNothing);
    },
  );
}
