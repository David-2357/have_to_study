import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:have_to_study/app/router.dart';
import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/main.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es', null);
  });

  Future<Widget> buildTestApp(AppDatabase db) async {
    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    final initialSubjects = await subjectsDao.getAllSubjects();
    final initialEvents = await eventsDao.getAllEvents();
    final initialSessions = await sessionsDao.getAllSessions();
    final initialPomodoroState =
        await pomodoroDao.getStateWithDeterministicRecovery();
    final initialSettings = await pomodoroDao.getSettings();
    final initialProfile = await profileDao.getProfile();

    final router = createAppRouter(initialLocation: '/pomodoro');

    return ProviderScope(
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
          (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoroState),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, initialProfile),
        ),
      ],
      child: HaveToStudyApp(router: router),
    );
  }

  testWidgets(
    'App renders Material 3 NavigationBar on compact phone width and navigates main tabs',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      await tester.pumpWidget(await buildTestApp(db));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Have to study'), findsWidgets);
      expect(find.text('LISTO PARA INICIAR'), findsOneWidget);

      await tester.tap(find.text('Estudios'));
      await tester.pumpAndSettle();
      expect(find.text('Asignaturas'), findsOneWidget);

      await tester.tap(find.text('Calendario'));
      await tester.pumpAndSettle();
      expect(find.text('Calendario académico'), findsOneWidget);

      await tester.tap(find.text('Estadísticas'));
      await tester.pumpAndSettle();
      expect(find.text('Rendimiento y constancia'), findsOneWidget);
    },
  );

  testWidgets(
    'App adapts to NavigationRail on expanded tablet/landscape widths',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      await tester.pumpWidget(await buildTestApp(db));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('LISTO PARA INICIAR'), findsOneWidget);
    },
  );
}
