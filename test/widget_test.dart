import 'package:drift/native.dart';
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

  testWidgets('App initializes with Drift/SQLite and navigates main tabs', (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
    });

    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    final initialSubjects = await subjectsDao.getAllSubjects();
    final initialEvents = await eventsDao.getAllEvents();
    final initialSessions = await sessionsDao.getAllSessions();
    final initialPomodoroState = await pomodoroDao.getStateWithDeterministicRecovery();
    final initialSettings = await pomodoroDao.getSettings();
    final initialProfile = await profileDao.getProfile();

    final router = createAppRouter(initialLocation: '/pomodoro');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          subjectsProvider.overrideWith((ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref)),
          academicEventsProvider.overrideWith((ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref)),
          focusSessionsProvider.overrideWith((ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref)),
          pomodoroProvider.overrideWith((ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoroState)),
          settingsProvider.overrideWith((ref) => SettingsNotifier(pomodoroDao, initialSettings, ref)),
          profileProvider.overrideWith((ref) => ProfileNotifier(profileDao, initialProfile)),
        ],
        child: HaveToStudyApp(router: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Have to study'), findsWidgets);
    expect(find.text('LISTO PARA INICIAR'), findsOneWidget);
    expect(find.text('Estudios'), findsOneWidget);
    expect(find.text('Calendario'), findsOneWidget);
    expect(find.text('Estadísticas'), findsOneWidget);

    await tester.tap(find.text('Estudios'));
    await tester.pumpAndSettle();
    expect(find.text('Estudios'), findsWidgets);

    await tester.tap(find.text('Calendario'));
    await tester.pumpAndSettle();
    expect(find.text('Calendario'), findsWidgets);

    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Estadísticas'), findsWidgets);
  });
}
