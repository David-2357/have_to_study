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
import 'package:have_to_study/features/academic_events/presentation/create_event_sheet.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';
import 'package:have_to_study/features/subjects/presentation/create_subject_screen.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('en', null);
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

  test('AcademicEventModel defaults hasGoal and isPriority by EventType', () {
    final due = DateTime(2026, 12, 15, 10, 0);
    final exam = AcademicEventModel(
      id: '1',
      subjectId: 'sub',
      title: 'Exam',
      type: EventType.exam,
      dueAt: due,
    );
    final assignment = AcademicEventModel(
      id: '2',
      subjectId: 'sub',
      title: 'Project',
      type: EventType.assignment,
      dueAt: due,
    );
    final homework = AcademicEventModel(
      id: '3',
      subjectId: 'sub',
      title: 'Homework',
      type: EventType.academicActivity,
      dueAt: due,
    );

    expect(exam.hasGoal, isTrue);
    expect(exam.isPriority, isTrue);
    expect(exam.targetMinutes, 100);

    expect(assignment.hasGoal, isFalse);
    expect(assignment.isPriority, isTrue);
    expect(assignment.targetMinutes, 100);

    expect(homework.hasGoal, isFalse);
    expect(homework.isPriority, isFalse);
  });

  test(
    'hasGoal persists in SQLite and disables auto-completion from study time',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now();
      await SubjectsDao(db).insertSubject(
        SubjectModel(
          id: 'sub-1',
          name: 'Math',
          period: '1st Semester',
          iconKey: 'math',
          colorValue: 0xFFB74134,
          startDate: now.subtract(const Duration(days: 10)),
          endDate: now.add(const Duration(days: 60)),
        ),
      );

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      final homework = await container
          .read(academicEventsProvider.notifier)
          .createEvent(
            subjectId: 'sub-1',
            title: 'Exercises',
            type: EventType.academicActivity,
            dueAt: now.add(const Duration(days: 1)),
            targetMinutes: 20,
          );

      expect(homework.hasGoal, isFalse);
      expect(homework.isPriority, isFalse);

      final persisted = await AcademicEventsDao(db).getEventById(homework.id);
      expect(persisted?.hasGoal, isFalse);
      expect(persisted?.isPriority, isFalse);

      await FocusSessionsDao(db).insertSession(
        FocusSessionModel(
          id: 'sess-1',
          subjectId: 'sub-1',
          academicEventId: homework.id,
          startedAt: now.subtract(const Duration(minutes: 30)),
          completedAt: now,
          durationSeconds: 1800,
        ),
      );

      await container
          .read(academicEventsProvider.notifier)
          .recordEventStudyTime(homework.id, 1800);

      final afterStudy =
          await AcademicEventsDao(db).getEventById(homework.id);
      expect(afterStudy?.isCompleted, isFalse);
      expect(container.read(goalAchievedPromptsProvider), isEmpty);

      // With hasGoal enabled, reaching targetMinutes does not auto-complete,
      // and instead enqueues a goal-achieved confirmation prompt.
      final exam = await container
          .read(academicEventsProvider.notifier)
          .createEvent(
            subjectId: 'sub-1',
            title: 'Calculus Exam',
            type: EventType.exam,
            dueAt: now.add(const Duration(days: 3)),
            targetMinutes: 25,
          );
      await FocusSessionsDao(db).insertSession(
        FocusSessionModel(
          id: 'sess-exam-1',
          subjectId: 'sub-1',
          academicEventId: exam.id,
          startedAt: now.subtract(const Duration(minutes: 25)),
          completedAt: now,
          durationSeconds: 1500,
        ),
      );
      await container
          .read(academicEventsProvider.notifier)
          .recordEventStudyTime(exam.id, 1500);

      final examAfterGoal = await AcademicEventsDao(db).getEventById(exam.id);
      expect(examAfterGoal?.isCompleted, isFalse);
      final prompts = container.read(goalAchievedPromptsProvider);
      expect(prompts.length, 1);
      expect(prompts.single.eventId, exam.id);
    },
  );

  testWidgets(
    'CreateEventSheet defaults to 4 Pomodoros, steps by 10 min, and updates Goal/Priority defaults for Homework',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now();
      await SubjectsDao(db).insertSubject(
        SubjectModel(
          id: 'sub-1',
          name: 'Algorithms',
          period: '1st Semester',
          iconKey: 'code',
          colorValue: 0xFFB74134,
          startDate: now.subtract(const Duration(days: 10)),
          endDate: now.add(const Duration(days: 60)),
        ),
      );

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        wrap(container, const Scaffold(body: CreateEventSheet())),
      );
      await tester.pumpAndSettle();

      // Default is Exam: 4 Pomodoros (100 min = 1h 40m), goal & priority enabled.
      expect(find.text('1h 40m'), findsOneWidget);

      // Increment by 10 minutes -> 1h 50m, then decrement -> 1h 40m.
      final addIcon = find.byIcon(Icons.add_rounded);
      await tester.ensureVisible(addIcon.first);
      await tester.tap(addIcon.first);
      await tester.pumpAndSettle();
      expect(find.text('1h 50m'), findsOneWidget);

      final removeIcon = find.byIcon(Icons.remove_rounded);
      await tester.tap(removeIcon.first);
      await tester.pumpAndSettle();
      expect(find.text('1h 40m'), findsOneWidget);

      // Switch type to Homework: goal & priority become disabled.
      await tester.ensureVisible(find.text('Homework'));
      await tester.tap(find.text('Homework'));
      await tester.pumpAndSettle();

      expect(find.text('No study time goal'), findsOneWidget);
      expect(find.text('1h 40m'), findsNothing);
    },
  );

  testWidgets(
    'CreateSubjectScreen increments and decrements weekly goal by 20 minutes',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      await container.read(settingsProvider.notifier).updateSettings(
            container.read(settingsProvider).copyWith(
                  enableSubjectWeeklyGoal: true,
                ),
          );

      await tester.pumpWidget(wrap(container, const CreateSubjectScreen()));
      await tester.pumpAndSettle();

      // Default weekly goal is 120 min = 2h.
      final incrementBtn = find.byIcon(Icons.add_rounded).first;
      await tester.ensureVisible(incrementBtn);
      await tester.tap(incrementBtn);
      await tester.pumpAndSettle();
      expect(find.text('2h 20m'), findsOneWidget);

      final decrementBtn = find.byIcon(Icons.remove_rounded).first;
      await tester.tap(decrementBtn);
      await tester.pumpAndSettle();
      expect(find.text('2h'), findsWidgets);
    },
  );
}
