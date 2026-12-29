import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/pomodoro/presentation/active_session_screen.dart';
import 'package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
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
    final initialPomodoro = await pomodoroDao.getStateWithDeterministicRecovery();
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
        locale: const Locale('es', 'ES'),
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
      '[Bug 1] Unbounded mode paused state and mode persist across app close and reopen',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    final container1 = await createContainerFromDb(db);
    final subject = await container1.read(subjectsProvider.notifier).createSubject(
          name: 'Sistemas Operativos',
          code: 'SSO',
          iconKey: 'code',
          colorValue: 0xFF2563EB,
        );
    final event = await container1.read(academicEventsProvider.notifier).createEvent(
          subjectId: subject.id,
          title: 'Práctica Planificador',
          type: EventType.assignment,
          dueAt: DateTime.now().add(const Duration(days: 4)),
          targetMinutes: 90,
        );

    await container1
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(subject.id, event.id);
    container1
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.unbounded);

    // Snapshot persisted when the user pauses the stopwatch at 02:05 and closes the app
    const savedElapsed = 125;
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await PomodoroDao(db).persistUnboundedState(
        state: UnboundedSessionState(
          elapsedSeconds: savedElapsed,
          isRunning: false,
          activeSubjectId: subject.id,
          activeEventId: event.id,
          selectedMode: ActiveSessionMode.unbounded,
        ),
      );
    });

    // Simulate closing the app completely and launching a fresh ProviderContainer from SQLite
    container1.dispose();
    final container2 = await createContainerFromDb(db);
    addTearDown(container2.dispose);

    final restored = container2.read(unboundedSessionProvider);
    expect(restored.selectedMode, ActiveSessionMode.unbounded);
    expect(restored.isRunning, isFalse);
    expect(restored.isPaused, isTrue);
    expect(restored.elapsedSeconds, savedElapsed);
    expect(restored.activeSubjectId, subject.id);
    expect(restored.activeEventId, event.id);

    // Home mini-card opens showing paused Sin límites instead of normal Pomodoro
    await tester.pumpWidget(wrap(container2, const PomodoroScreen()));
    await tester.pumpAndSettle();
    expect(find.text('EN PAUSA · SIN LÍMITES'), findsOneWidget);
    expect(find.text('Reanudar'), findsOneWidget);

    // ActiveSessionScreen opens directly in Sin límites tab at 02:05 paused
    await tester.pumpWidget(wrap(container2, const ActiveSessionScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Reanudar'), findsOneWidget);
    expect(find.text('Guardar sesión'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
    expect(find.text('Práctica Planificador'), findsOneWidget);
  });

  test(
      '[Bug 2] Completing the active activity in Pomodoro advances automatically to the next nearest pending activity',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    final container = await createContainerFromDb(db);
    addTearDown(container.dispose);

    final subA = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Redes',
          code: 'RED',
          iconKey: 'code',
          colorValue: 0xFF4F46E5,
        );
    final subB = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Física',
          code: 'FIS',
          iconKey: 'science',
          colorValue: 0xFF0D9488,
        );

    final now = DateTime.now();
    final evCurrent = await container.read(academicEventsProvider.notifier).createEvent(
          subjectId: subA.id,
          title: 'Entrega Hoy',
          type: EventType.assignment,
          dueAt: now.add(const Duration(days: 1)),
          targetMinutes: 50,
        );
    final evLater = await container.read(academicEventsProvider.notifier).createEvent(
          subjectId: subA.id,
          title: 'Examen Lejano',
          type: EventType.exam,
          dueAt: now.add(const Duration(days: 10)),
          targetMinutes: 120,
        );
    final evNearestNext =
        await container.read(academicEventsProvider.notifier).createEvent(
              subjectId: subB.id,
              title: 'Práctica Próxima',
              type: EventType.academicActivity,
              dueAt: now.add(const Duration(days: 3)),
              targetMinutes: 60,
            );

    await container
        .read(pomodoroProvider.notifier)
        .selectSubjectAndEvent(subA.id, evCurrent.id);
    await container
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(subA.id, evCurrent.id);

    // Complete evCurrent -> both timers advance to evNearestNext (due in 3d, closer than 10d)
    await container
        .read(academicEventsProvider.notifier)
        .setCompleted(evCurrent.id, true);

    expect(container.read(pomodoroProvider).activeEventId, evNearestNext.id);
    expect(container.read(pomodoroProvider).activeSubjectId, subB.id);
    expect(
      container.read(unboundedSessionProvider).activeEventId,
      evNearestNext.id,
    );

    // Complete evNearestNext -> advances to evLater
    await container
        .read(academicEventsProvider.notifier)
        .setCompleted(evNearestNext.id, true);

    expect(container.read(pomodoroProvider).activeEventId, evLater.id);
    expect(container.read(pomodoroProvider).activeSubjectId, subA.id);

    // Complete evLater (last pending activity) -> clears activeEventId cleanly
    await container
        .read(academicEventsProvider.notifier)
        .setCompleted(evLater.id, true);

    expect(container.read(pomodoroProvider).activeEventId, isNull);
    expect(container.read(pomodoroProvider).activeSubjectId, subA.id);
  });

  testWidgets(
      '[Bug 3] Tapping Iniciar descanso starts the break countdown instead of restarting the previous focus cycle',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    final container = await createContainerFromDb(db);
    addTearDown(container.dispose);

    // Transition from Focus cycle 1 to Short Break (autoStartBreaks defaults to false -> idle on shortBreak)
    container.read(pomodoroProvider.notifier).startFocus();
    expect(container.read(pomodoroProvider).phase, PomodoroPhase.focus);
    expect(container.read(pomodoroProvider).currentCycle, 1);

    container.read(pomodoroProvider.notifier).skipToNextPhase();
    await tester.pump();

    final breakIdle = container.read(pomodoroProvider);
    expect(breakIdle.phase, PomodoroPhase.shortBreak);
    expect(breakIdle.status, PomodoroStatus.idle);
    expect(breakIdle.remainingSeconds, 5 * 60);

    await tester.pumpWidget(wrap(container, const ActiveSessionScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar descanso'), findsOneWidget);

    await tester.tap(find.text('Iniciar descanso'));
    await tester.pump();

    final breakRunning = container.read(pomodoroProvider);
    expect(breakRunning.phase, PomodoroPhase.shortBreak);
    expect(breakRunning.status, PomodoroStatus.running);
    expect(breakRunning.remainingSeconds, 5 * 60);
    expect(breakRunning.currentCycle, 1);

    // Stop timer cleanly before teardown
    container.read(pomodoroProvider.notifier).pause();
  });

  testWidgets(
      '[Bug 4] Home card prioritizes running timer, Sin límites tab over paused Pomodoro, and last selected tab when both paused',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    final container = await createContainerFromDb(db);
    addTearDown(container.dispose);

    // 1. Starting Sin límites from ActiveSessionScreen must NOT mark idle Pomodoro as paused,
    //    and exiting ActiveSessionScreen from the Pomodoro tab syncs selectedMode back to Sin límites.
    final router = GoRouter(
      initialLocation: '/pomodoro',
      routes: [
        GoRoute(
          path: '/pomodoro',
          builder: (_, _) => const PomodoroScreen(),
        ),
        GoRoute(
          path: '/session',
          builder: (_, _) => const ActiveSessionScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('es', 'ES'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.push('/session');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sin límites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar cronómetro'));
    await tester.pump();

    expect(container.read(pomodoroProvider).status, PomodoroStatus.idle);
    expect(container.read(unboundedSessionProvider).isRunning, isTrue);

    // Switch to Pomodoro tab while Sin límites is running, then press Back to Home
    await tester.tap(find.text('Pomodoro'));
    await tester.pump();
    expect(
      container.read(unboundedSessionProvider).selectedMode,
      ActiveSessionMode.pomodoro,
    );

    await tester.tap(find.byTooltip('Volver'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(
      container.read(unboundedSessionProvider).selectedMode,
      ActiveSessionMode.unbounded,
    );
    expect(find.text('CRONÓMETRO EN MARCHA'), findsOneWidget);

    // Even if selectedMode were out of sync while running, pausing on Home locks Sin límites
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await PomodoroDao(db).persistUnboundedState(
        state: const UnboundedSessionState(
          elapsedSeconds: 45,
          isRunning: true,
          selectedMode: ActiveSessionMode.pomodoro,
        ),
        lastResumedAt: DateTime.now(),
      );
      await container.read(unboundedSessionProvider.notifier).reload();
    });
    await tester.pump();
    expect(find.text('CRONÓMETRO EN MARCHA'), findsOneWidget);

    await tester.tap(find.text('Pausar'));
    await tester.pump();
    expect(
      container.read(unboundedSessionProvider).selectedMode,
      ActiveSessionMode.unbounded,
    );
    expect(find.text('EN PAUSA · SIN LÍMITES'), findsOneWidget);

    // 2. Normal Pomodoro is paused and Sin límites is idle, but user selects Sin límites tab -> Home shows SIN LÍMITES
    container.read(unboundedSessionProvider.notifier).reset();
    container.read(pomodoroProvider.notifier).startFocus();
    container.read(pomodoroProvider.notifier).pause();
    expect(container.read(pomodoroProvider).isPaused, isTrue);

    container
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.unbounded);
    await tester.pump();
    expect(find.text('SIN LÍMITES'), findsOneWidget);

    // 3. Both timers paused -> Home shows whichever tab the user last opened
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await PomodoroDao(db).persistUnboundedState(
        state: const UnboundedSessionState(
          elapsedSeconds: 95,
          isRunning: false,
          selectedMode: ActiveSessionMode.unbounded,
        ),
      );
      await container.read(unboundedSessionProvider.notifier).reload();
    });
    await tester.pump();

    expect(container.read(pomodoroProvider).isPaused, isTrue);
    expect(container.read(unboundedSessionProvider).isPaused, isTrue);
    expect(find.text('EN PAUSA · SIN LÍMITES'), findsOneWidget);

    // User switches tab back to Pomodoro while both remain paused -> Home shows normal Pomodoro EN PAUSA
    container
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    await tester.pump();
    expect(find.text('EN PAUSA'), findsOneWidget);
  });

  testWidgets(
    'ActiveSessionScreen displays estimated completion time and updates label across idle, running, and paused states',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container, const ActiveSessionScreen()));
      await tester.pumpAndSettle();

      final estPillFinder =
          find.byKey(const ValueKey('pomodoro_estimated_finish_pill'));
      expect(estPillFinder, findsOneWidget);
      expect(find.textContaining('si empiezas ahora'), findsOneWidget);

      // Start focus -> shows running estimated finish time matching targetEndAt
      container.read(pomodoroProvider.notifier).startFocus();
      await tester.pump();

      final targetEnd = container.read(pomodoroProvider.notifier).targetEndAt;
      expect(targetEnd, isNotNull);
      expect(find.textContaining('Termina a las '), findsOneWidget);
      expect(find.textContaining('si empiezas ahora'), findsNothing);

      // Pause focus -> switches to paused resume estimate
      container.read(pomodoroProvider.notifier).pause();
      await tester.pump();
      expect(find.textContaining('si reanudas ahora'), findsOneWidget);
    },
  );

  test(
    'Updating Pomodoro duration updates unstarted post-break paused phase without requiring reset, while preserving mid-session pauses',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final container = await createContainerFromDb(db);
      addTearDown(container.dispose);

      // Simulate a break that just finished naturally -> Focus is paused at full 25:00
      await PomodoroDao(db).persistState(
        state: PomodoroStateModel(
          phase: PomodoroPhase.shortBreak,
          status: PomodoroStatus.running,
          remainingSeconds: 5 * 60,
          totalSeconds: 5 * 60,
          currentCycle: 1,
          cyclesBeforeLongBreak: 4,
        ),
        lastResumedAt: DateTime.now().subtract(
          const Duration(minutes: 5, seconds: 2),
        ),
      );
      await container.read(pomodoroProvider.notifier).reload();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final afterBreak = container.read(pomodoroProvider);
      expect(afterBreak.phase, PomodoroPhase.focus);
      expect(afterBreak.status, PomodoroStatus.paused);
      expect(afterBreak.remainingSeconds, 25 * 60);
      expect(afterBreak.totalSeconds, 25 * 60);

      // Changing focusMinutes to 40 immediately updates the unstarted 25:00 phase
      final settings = container.read(settingsProvider);
      await container
          .read(settingsProvider.notifier)
          .updateSettings(settings.copyWith(focusMinutes: 40));

      final updated = container.read(pomodoroProvider);
      expect(updated.remainingSeconds, 40 * 60);
      expect(updated.totalSeconds, 40 * 60);
      expect(
        container.read(pomodoroProvider.notifier).liveRemainingMilliseconds,
        40 * 60 * 1000,
      );

      // Mid-session paused timer (e.g. 20:00 of 40:00) must NOT be overwritten
      await PomodoroDao(db).persistState(
        state: PomodoroStateModel(
          phase: PomodoroPhase.focus,
          status: PomodoroStatus.paused,
          remainingSeconds: 20 * 60,
          totalSeconds: 40 * 60,
          currentCycle: 2,
          cyclesBeforeLongBreak: 4,
        ),
      );
      await container.read(pomodoroProvider.notifier).reload();
      await container
          .read(settingsProvider.notifier)
          .updateSettings(settings.copyWith(focusMinutes: 50));

      final midPaused = container.read(pomodoroProvider);
      expect(midPaused.remainingSeconds, 20 * 60);
      expect(midPaused.totalSeconds, 40 * 60);
    },
  );
}
