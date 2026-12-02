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
import 'package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/subjects/presentation/studies_screen.dart';
import 'package:have_to_study/features/subjects/presentation/subject_detail_screen.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('es', null);
  });

  Future<(AppDatabase, ProviderContainer)> createTestEnv() async {
    final db = AppDatabase(NativeDatabase.memory());
    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        subjectsProvider.overrideWith(
          (ref) => SubjectsNotifier(subjectsDao, const [], ref),
        ),
        academicEventsProvider.overrideWith(
          (ref) => AcademicEventsNotifier(eventsDao, const [], ref),
        ),
        focusSessionsProvider.overrideWith(
          (ref) => FocusSessionsNotifier(sessionsDao, const [], ref),
        ),
        pomodoroProvider.overrideWith(
          (ref) => PomodoroNotifier(pomodoroDao, ref, PomodoroStateModel()),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(
            pomodoroDao,
            PomodoroSettingsModel(),
            ref,
          ),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, StudentProfileModel()),
        ),
      ],
    );
    return (db, container);
  }

  test('deactivating a subject clears timer selection and blocks event creation', () async {
    final (db, container) = await createTestEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final activeSub = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Cálculo',
          code: 'CAL',
          iconKey: 'math',
          colorValue: 0xFFB74134,
        );
    await container.read(pomodoroProvider.notifier).selectSubject(activeSub.id);
    await container
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(activeSub.id, null);

    expect(container.read(pomodoroProvider).activeSubjectId, activeSub.id);
    expect(container.read(unboundedSessionProvider).activeSubjectId, activeSub.id);

    // Al marcar como aprobada deja de estar activa y se deselecciona automáticamente
    await container.read(subjectsProvider.notifier).togglePassed(activeSub.id);

    expect(container.read(pomodoroProvider).activeSubjectId, isNull);
    expect(container.read(unboundedSessionProvider).activeSubjectId, isNull);

    // No permite crear actividades sobre una asignatura no activa
    await expectLater(
      container.read(academicEventsProvider.notifier).createEvent(
            subjectId: activeSub.id,
            title: 'Examen prohibido',
            type: EventType.exam,
            dueAt: DateTime.now().add(const Duration(days: 5)),
          ),
      throwsStateError,
    );
  });

  testWidgets('CreateEventSheet filters out inactive subjects and blocks creation when none are active', (tester) async {
    final (db, container) = await createTestEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final now = DateTime.now();
    // Asignatura pendiente de empezar (futura -> !isActive)
    await container.read(subjectsProvider.notifier).createSubject(
          name: 'Física Futura',
          code: 'FIS',
          iconKey: 'science',
          colorValue: 0xFF16A085,
          startDate: now.add(const Duration(days: 30)),
          endDate: now.add(const Duration(days: 120)),
        );
    // Asignatura aprobada (!isActive)
    final passedSub = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Historia Aprobada',
          code: 'HIS',
          iconKey: 'book',
          colorValue: 0xFFE67E22,
        );
    await container.read(subjectsProvider.notifier).togglePassed(passedSub.id);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: CreateEventSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Sin asignaturas activas: bloquea el formulario y muestra estado claro
    expect(find.text('Necesitas una asignatura activa'), findsOneWidget);
    expect(find.text('Guardar actividad'), findsNothing);
    expect(find.textContaining('Física Futura'), findsNothing);
    expect(find.textContaining('Historia Aprobada'), findsNothing);

    // Ahora añadimos una asignatura activa y verificamos que SOLO aparezca la activa
    await container.read(subjectsProvider.notifier).createSubject(
          name: 'Programación Activa',
          code: 'PRG',
          iconKey: 'code',
          colorValue: 0xFF4F46E5,
          startDate: now.subtract(const Duration(days: 5)),
          endDate: now.add(const Duration(days: 60)),
        );
    await tester.pumpAndSettle();

    expect(find.text('Programación Activa (PRG)'), findsOneWidget);
    expect(find.textContaining('Física Futura'), findsNothing);
    expect(find.textContaining('Historia Aprobada'), findsNothing);
    expect(find.text('Guardar actividad'), findsOneWidget);
  });

  testWidgets('StudiesScreen shows clear empty state + CTA when no subjects are active and disables Nueva on Actividades tab', (tester) async {
    final (db, container) = await createTestEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final now = DateTime.now();
    // Solo existe una asignatura próxima y una aprobada (0 activas)
    await container.read(subjectsProvider.notifier).createSubject(
          name: 'Química Próxima',
          code: 'QUI',
          iconKey: 'science',
          colorValue: 0xFF27AE60,
          startDate: now.add(const Duration(days: 20)),
          endDate: now.add(const Duration(days: 90)),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          home: const StudiesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // En la pestaña Asignaturas aparece el aviso claro y el botón para crear aunque haya próximas
    expect(find.text('No tienes asignaturas activas'), findsOneWidget);
    expect(find.text('Crear asignatura'), findsOneWidget);

    // Al cambiar a Actividades sin materias activas, se oculta el FAB de crear actividad
    await tester.tap(find.text('Actividades'));
    await tester.pumpAndSettle();

    expect(find.text('No tienes asignaturas activas'), findsOneWidget);
    expect(find.text('Nueva actividad'), findsNothing);

    // Al añadir una asignatura activa sin actividades, se muestra una única CTA "Nueva actividad"
    final activeSub = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Álgebra Activa',
          code: 'ALG',
          iconKey: 'math',
          colorValue: 0xFF4F46E5,
        );
    await tester.pumpAndSettle();
    expect(find.text('Nueva actividad'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // Al existir al menos una actividad pendiente, aparece el FAB contextual "Nueva actividad"
    await container.read(academicEventsProvider.notifier).createEvent(
          subjectId: activeSub.id,
          title: 'Parcial Álgebra',
          type: EventType.exam,
          dueAt: now.add(const Duration(days: 7)),
        );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Nueva actividad'), findsOneWidget);
  });

  testWidgets('SelectActivitySheet allows creating and auto-linking a new activity from Pomodoro', (tester) async {
    final (db, container) = await createTestEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final subject = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Redes',
          code: 'RED',
          iconKey: 'code',
          colorValue: 0xFF2563EB,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          home: const PomodoroScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cambiar'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva actividad'), findsOneWidget);
    await tester.tap(find.text('Nueva actividad'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Práctica TCP/IP');
    await tester.ensureVisible(find.text('Guardar actividad'));
    await tester.tap(find.text('Guardar actividad'));
    await tester.pumpAndSettle();

    expect(container.read(pomodoroProvider).activeSubjectId, subject.id);
    expect(container.read(pomodoroProvider).activeEventId, isNotNull);
    expect(container.read(unboundedSessionProvider).activeEventId, isNotNull);
  });

  testWidgets('Passed and paused subjects open SubjectDetailScreen in read-only mode with stats, completed events, and history', (tester) async {
    final (db, container) = await createTestEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final subject = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Sistemas Operativos',
          code: 'SSO',
          iconKey: 'code',
          colorValue: 0xFF0D9488,
        );
    final createdEvent = await container.read(academicEventsProvider.notifier).createEvent(
          subjectId: subject.id,
          title: 'Proyecto Kernel',
          type: EventType.assignment,
          dueAt: DateTime.now().add(const Duration(days: 2)),
        );
    await container
        .read(academicEventsProvider.notifier)
        .setCompleted(createdEvent.id, true);
    await FocusSessionsDao(db).insertSession(
      FocusSessionModel(
        id: 'sess-sso-1',
        subjectId: subject.id,
        academicEventId: createdEvent.id,
        startedAt: DateTime.now().subtract(const Duration(minutes: 25)),
        completedAt: DateTime.now(),
        durationSeconds: 1500,
      ),
    );
    await container.read(focusSessionsProvider.notifier).reload();
    await container.read(subjectsProvider.notifier).addStudyTime(subject.id, 1500, 1);

    // Marcar como aprobada (!isActive)
    await container.read(subjectsProvider.notifier).togglePassed(subject.id);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          home: SubjectDetailScreen(subjectId: subject.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asignatura aprobada · Modo consulta'), findsOneWidget);
    expect(find.text('COMPLETADAS'), findsOneWidget);
    expect(find.text('Proyecto Kernel'), findsOneWidget);
    expect(find.text('Añadir actividad'), findsNothing);
    expect(find.textContaining('Estudiar Sistemas Operativos'), findsNothing);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Sesión de estudio completada'), findsOneWidget);
  });
}
