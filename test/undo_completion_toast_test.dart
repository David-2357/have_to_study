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
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/subjects/presentation/studies_screen.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('es', null);
  });

  Future<(AppDatabase, ProviderContainer)> createEnv() async {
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

  Widget wrapStudies(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const StudiesScreen(),
      ),
    );
  }

  testWidgets(
    'Undo restores the exact completed activity instead of completing the next item',
    (tester) async {
      final (db, container) = await createEnv();
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final sub = await container.read(subjectsProvider.notifier).createSubject(
            name: 'Bases de Datos',
            code: 'BD',
            iconKey: 'desktop',
            colorValue: 0xFF4F46E5,
          );
      final evA = await container
          .read(academicEventsProvider.notifier)
          .createEvent(
            subjectId: sub.id,
            title: 'Entrega A',
            type: EventType.assignment,
            dueAt: DateTime.now().add(const Duration(days: 1)),
          );
      final evB = await container
          .read(academicEventsProvider.notifier)
          .createEvent(
            subjectId: sub.id,
            title: 'Entrega B',
            type: EventType.assignment,
            dueAt: DateTime.now().add(const Duration(days: 2)),
          );

      container.read(studiesActiveTabProvider.notifier).state = 1;
      await tester.pumpWidget(wrapStudies(container));
      await tester.pumpAndSettle();

      // Marcar Entrega A como completada
      await tester.tap(
        find.byTooltip('Marcar como completada').first,
      );
      await tester.pumpAndSettle();

      expect(
        container
            .read(academicEventsProvider)
            .firstWhere((e) => e.id == evA.id)
            .isCompleted,
        isTrue,
      );
      expect(
        container
            .read(academicEventsProvider)
            .firstWhere((e) => e.id == evB.id)
            .isCompleted,
        isFalse,
      );

      // Pulsar Deshacer en el SnackBar
      expect(find.text('Deshacer'), findsOneWidget);
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();

      // Ambas actividades deben estar pendientes otra vez y el SnackBar cerrado
      final allEvents = container.read(academicEventsProvider);
      expect(allEvents.firstWhere((e) => e.id == evA.id).isCompleted, isFalse);
      expect(allEvents.firstWhere((e) => e.id == evB.id).isCompleted, isFalse);
      expect(find.text('Deshacer'), findsNothing);
    },
  );

  testWidgets(
    'Undo on the last remaining activity does not throw StateError and SnackBar auto-dismisses after timeout',
    (tester) async {
      final (db, container) = await createEnv();
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final sub = await container.read(subjectsProvider.notifier).createSubject(
            name: 'Cálculo',
            code: 'CAL',
            iconKey: 'calculate',
            colorValue: 0xFFB74134,
          );
      final onlyEvent = await container
          .read(academicEventsProvider.notifier)
          .createEvent(
            subjectId: sub.id,
            title: 'Única Entrega',
            type: EventType.assignment,
            dueAt: DateTime.now().add(const Duration(days: 1)),
          );

      container.read(studiesActiveTabProvider.notifier).state = 1;
      await tester.pumpWidget(wrapStudies(container));
      await tester.pumpAndSettle();

      // Completar la única actividad pendiente (desmonta AcademicEventCard)
      await tester.tap(find.byTooltip('Marcar como completada'));
      await tester.pumpAndSettle();
      expect(
        container.read(academicEventsProvider).single.isCompleted,
        isTrue,
      );
      expect(find.text('Deshacer'), findsOneWidget);

      // Pulsar Deshacer tras desmontarse la tarjeta: 0 excepciones y se reabre
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        container
            .read(academicEventsProvider)
            .firstWhere((e) => e.id == onlyEvent.id)
            .isCompleted,
        isFalse,
      );
      expect(find.text('Deshacer'), findsNothing);

      // Volver a completarla y esperar > 4 s sin tocar nada: el toast desaparece solo
      await tester.tap(find.byTooltip('Marcar como completada'));
      await tester.pumpAndSettle();
      expect(find.text('Deshacer'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Deshacer'), findsNothing);
    },
  );
}
