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
import 'package:have_to_study/data/demo/demo_data_seeder.dart';
import 'package:have_to_study/features/academic_events/presentation/create_event_sheet.dart';
import 'package:have_to_study/features/calendar/presentation/calendar_screen.dart';
import 'package:have_to_study/features/onboarding/presentation/onboarding_screen.dart';
import 'package:have_to_study/features/pomodoro/presentation/active_session_screen.dart';
import 'package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart';
import 'package:have_to_study/features/pomodoro/presentation/widgets/pomodoro_quick_settings_sheet.dart';
import 'package:have_to_study/features/profile/presentation/profile_screen.dart';
import 'package:have_to_study/features/settings/presentation/settings_screen.dart';
import 'package:have_to_study/features/statistics/presentation/statistics_screen.dart';
import 'package:have_to_study/features/subjects/presentation/course_closure_screen.dart';
import 'package:have_to_study/features/subjects/presentation/create_subject_screen.dart';
import 'package:have_to_study/features/subjects/presentation/studies_screen.dart';
import 'package:have_to_study/features/subjects/presentation/subject_detail_screen.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('es', null);
  });

  Future<(AppDatabase, ProviderContainer)> createSeededEnv() async {
    final db = AppDatabase(NativeDatabase.memory());
    await DemoDataSeeder.seedDatabase(db);

    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    final subjects = await subjectsDao.getAllSubjects();
    final events = await eventsDao.getAllEvents();
    final sessions = await sessionsDao.getAllSessions();
    final settings = await pomodoroDao.getSettings();
    final pomoState = await pomodoroDao.getStateWithDeterministicRecovery();
    final profile = await profileDao.getProfile();

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        subjectsProvider.overrideWith(
          (ref) => SubjectsNotifier(subjectsDao, subjects, ref),
        ),
        academicEventsProvider.overrideWith(
          (ref) => AcademicEventsNotifier(eventsDao, events, ref),
        ),
        focusSessionsProvider.overrideWith(
          (ref) => FocusSessionsNotifier(sessionsDao, sessions, ref),
        ),
        pomodoroProvider.overrideWith(
          (ref) => PomodoroNotifier(pomodoroDao, ref, pomoState),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(pomodoroDao, settings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, profile),
        ),
      ],
    );
    return (db, container);
  }

  Widget wrap(
    ProviderContainer container,
    Widget child, {
    double textScale = 1.0,
    bool dark = false,
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, appChild) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: appChild!,
        ),
        home: child,
      ),
    );
  }

  Future<void> pumpAndScrollWithoutOverflow(
    WidgetTester tester,
    ProviderContainer container,
    Widget screen, {
    required Size size,
    required List<String> failures,
    double textScale = 1.0,
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    final prevOnError = FlutterError.onError;
    final detailLogs = <String>[];
    FlutterError.onError = (details) {
      detailLogs.add(details.toString());
    };

    void drainExceptions(String stage) {
      while (tester.takeException() != null) {}
      if (detailLogs.isNotEmpty) {
        failures.add(
          '${screen.runtimeType} ($size, scale=$textScale, $stage):\n${detailLogs.join('\n')}',
        );
        detailLogs.clear();
      }
    }

    try {
      await tester.pumpWidget(
        wrap(container, screen, textScale: textScale, dark: dark),
      );
      await tester.pumpAndSettle();
      drainExceptions('initial');

      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -900));
        await tester.pumpAndSettle();
        drainExceptions('scroll-1');
        await tester.drag(scrollables.first, const Offset(0, -900));
        await tester.pumpAndSettle();
        drainExceptions('scroll-2');
      }
    } finally {
      FlutterError.onError = prevOnError;
    }
  }

  testWidgets(
    'All screens and sheets render without overflow on narrow 320dp and 360dp phones (including 1.15x text scale)',
    (tester) async {
      final (db, container) = await createSeededEnv();
      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        container.dispose();
        await db.close();
      });

      final screens = <Widget>[
        const SettingsScreen(),
        const PomodoroScreen(),
        const ActiveSessionScreen(),
        const StudiesScreen(),
        const CalendarScreen(),
        const StatisticsScreen(),
        const ProfileScreen(),
        const CourseClosureScreen(),
        const CreateSubjectScreen(),
        const SubjectDetailScreen(subjectId: 'demo-sub-eda'),
        const OnboardingScreen(),
        const Scaffold(body: CreateEventSheet()),
        const Scaffold(body: PomodoroQuickSettingsSheet()),
      ];

      final failures = <String>[];

      for (final screen in screens) {
        await pumpAndScrollWithoutOverflow(
          tester,
          container,
          screen,
          size: const Size(320, 640),
          textScale: 1.15,
          failures: failures,
        );
        await pumpAndScrollWithoutOverflow(
          tester,
          container,
          screen,
          size: const Size(360, 740),
          textScale: 1.0,
          dark: true,
          failures: failures,
        );
      }

      // Verificar también la pestaña Actividades en Estudios a 320dp
      container.read(studiesActiveTabProvider.notifier).state = 1;
      await pumpAndScrollWithoutOverflow(
        tester,
        container,
        const StudiesScreen(),
        size: const Size(320, 640),
        textScale: 1.15,
        failures: failures,
      );

      // Verificar vista detalle en modo consulta (asignatura aprobada y en pausa)
      await container.read(subjectsProvider.notifier).togglePassed('demo-sub-eda');
      await pumpAndScrollWithoutOverflow(
        tester,
        container,
        const SubjectDetailScreen(subjectId: 'demo-sub-eda'),
        size: const Size(320, 640),
        textScale: 1.15,
        failures: failures,
      );

      // Verificar modo estadísticas en porcentajes y meta semanal activada en 320dp
      await container.read(settingsProvider.notifier).updateSettings(
            container.read(settingsProvider).copyWith(
                  usePercentageStats: true,
                  enableSubjectWeeklyGoal: true,
                ),
          );
      await pumpAndScrollWithoutOverflow(
        tester,
        container,
        const PomodoroScreen(),
        size: const Size(320, 640),
        textScale: 1.15,
        failures: failures,
      );
      await pumpAndScrollWithoutOverflow(
        tester,
        container,
        const StatisticsScreen(),
        size: const Size(320, 640),
        textScale: 1.15,
        failures: failures,
      );

      expect(failures, isEmpty, reason: failures.join('\n---\n'));
    },
  );
}
