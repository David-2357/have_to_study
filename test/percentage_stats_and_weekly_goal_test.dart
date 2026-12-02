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
import 'package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/settings/presentation/settings_screen.dart';
import 'package:have_to_study/features/statistics/presentation/statistics_screen.dart';
import 'package:have_to_study/features/subjects/presentation/create_subject_screen.dart';
import 'package:have_to_study/features/subjects/presentation/studies_screen.dart';
import 'package:have_to_study/features/subjects/presentation/subject_detail_screen.dart';
import 'package:have_to_study/shared/utils/time_utils.dart';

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
    final settings = await pomodoroDao.getSettings();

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
          (ref) => SettingsNotifier(pomodoroDao, settings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, StudentProfileModel()),
        ),
      ],
    );
    return (db, container);
  }

  Widget wrap(ProviderContainer container, Widget home) {
    return UncontrolledProviderScope(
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
        home: home,
      ),
    );
  }

  test('Fresh database and v2->v3 migration default subject weekly goal to false and percentage stats to false', () async {
    // 1. Fresh DB defaults
    final (freshDb, container) = await createEnv();
    expect(container.read(settingsProvider).enableSubjectWeeklyGoal, isFalse);
    expect(container.read(settingsProvider).usePercentageStats, isFalse);
    container.dispose();
    await freshDb.close();

    // 2. Real v2 -> v3 SQLite upgrade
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
        total_study_seconds INTEGER NOT NULL DEFAULT 0,
        last_studied_at INTEGER NULL,
        completed_pomodoros INTEGER NOT NULL DEFAULT 0,
        weekly_goal_minutes INTEGER NOT NULL DEFAULT 120,
        created_at INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE academic_events (
        id TEXT NOT NULL PRIMARY KEY,
        subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        due_at INTEGER NOT NULL,
        has_due_time INTEGER NOT NULL DEFAULT 1,
        target_pomodoros INTEGER NOT NULL DEFAULT 4,
        target_minutes INTEGER NOT NULL DEFAULT 100,
        completed_pomodoros INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        academic_weight INTEGER NOT NULL DEFAULT 0,
        is_priority INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE focus_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        subject_id TEXT NULL REFERENCES subjects(id) ON DELETE SET NULL,
        academic_event_id TEXT NULL REFERENCES academic_events(id) ON DELETE SET NULL,
        started_at INTEGER NOT NULL,
        completed_at INTEGER NOT NULL,
        duration_seconds INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'completed',
        created_at INTEGER NOT NULL DEFAULT 0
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
        unattended_days_threshold INTEGER NOT NULL DEFAULT 3,
        priority_event_notice_days INTEGER NOT NULL DEFAULT 2,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE pomodoro_state_entries (
        id INTEGER NOT NULL PRIMARY KEY,
        phase TEXT NOT NULL DEFAULT 'focus',
        status TEXT NOT NULL DEFAULT 'idle',
        active_subject_id TEXT NULL,
        active_event_id TEXT NULL,
        remaining_seconds INTEGER NOT NULL DEFAULT 1500,
        total_seconds INTEGER NOT NULL DEFAULT 1500,
        current_cycle INTEGER NOT NULL DEFAULT 1,
        cycles_before_long_break INTEGER NOT NULL DEFAULT 4,
        current_segment_start_remaining_seconds INTEGER NULL,
        last_resumed_at INTEGER NULL,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE student_profile_entries (
        id INTEGER NOT NULL PRIMARY KEY,
        display_name TEXT NOT NULL DEFAULT 'Estudiante',
        degree_name TEXT NOT NULL DEFAULT '',
        academic_period TEXT NOT NULL DEFAULT '',
        semester TEXT NOT NULL DEFAULT '',
        avatar_path TEXT NULL,
        updated_at INTEGER NOT NULL DEFAULT 0
      );
      INSERT INTO pomodoro_settings_entries (id, daily_goal_hours) VALUES (1, 4);
      PRAGMA user_version = 2;
    ''');
        },
      ),
    );
    final migratedSettings = await PomodoroDao(migratedDb).getSettings();
    expect(migratedSettings.dailyGoalHours, 4);
    expect(migratedSettings.enableSubjectWeeklyGoal, isFalse);
    expect(migratedSettings.usePercentageStats, isFalse);
    await migratedDb.close();
  });

  testWidgets('Subject weekly goal is hidden everywhere by default and visible when enabled in settings', (tester) async {
    final (db, container) = await createEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final subject = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Cálculo Diferencial',
          code: 'CAL',
          iconKey: 'math',
          colorValue: 0xFF4F46E5,
          weeklyGoalMinutes: 180,
        );

    // 1. StudiesScreen: sin Meta semanal por defecto
    await tester.pumpWidget(wrap(container, const StudiesScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Meta semanal:'), findsNothing);

    // 2. SubjectDetailScreen: sin "sem." ni "Meta sem:" por defecto
    await tester.pumpWidget(
      wrap(container, SubjectDetailScreen(subjectId: subject.id)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Meta sem:'), findsNothing);
    expect(find.textContaining('/ 3h sem.'), findsNothing);

    // 3. CreateSubjectScreen: sin sección "Meta semanal" por defecto
    await tester.pumpWidget(wrap(container, const CreateSubjectScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Meta semanal'), findsNothing);
    expect(find.text('Periodo lectivo'), findsOneWidget);

    // 4. Activar desde Ajustes y verificar que vuelve a aparecer en los 3 sitios
    await tester.pumpWidget(wrap(container, const SettingsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Meta semanal por asignatura'), findsOneWidget);

    await container.read(settingsProvider.notifier).updateSettings(
          PomodoroSettingsModel(enableSubjectWeeklyGoal: true),
        );

    await tester.pumpWidget(wrap(container, const StudiesScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Meta semanal:'), findsOneWidget);

    await tester.pumpWidget(wrap(container, const CreateSubjectScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Meta semanal'), findsOneWidget);
  });

  testWidgets('Percentage stats mode shows relative comparisons, 100% weekly/subject distributions, and hides accumulated times on Home and Stats', (tester) async {
    final (db, container) = await createEnv();
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final subA = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Algoritmia',
          code: 'ALG',
          iconKey: 'code',
          colorValue: 0xFFB74134,
        );
    final subB = await container.read(subjectsProvider.notifier).createSubject(
          name: 'Bases de Datos',
          code: 'BDD',
          iconKey: 'book',
          colorValue: 0xFF16A085,
        );
    final ev = await container.read(academicEventsProvider.notifier).createEvent(
          subjectId: subA.id,
          title: 'Entrega Grafos',
          type: EventType.assignment,
          dueAt: DateTime.now().add(const Duration(days: 3)),
          targetMinutes: 100,
        );

    final now = DateTime.now();
    final weekStart = TimeUtils.startOfWeek(now, weekStartDay: 'Lunes');
    // Primer día (lunes) de la semana anterior: siempre dentro del corte equivalente hasta hoy
    final lastWeekMonday = DateTime(weekStart.year, weekStart.month, weekStart.day - 7, 10);
    final thisWeekDay = DateTime(now.year, now.month, now.day, 9);

    // Semana anterior (lunes): 60 min (3600s). Esta semana (hoy): 90 min (5400s) -> +50% más que la semana anterior
    final sessionsDao = FocusSessionsDao(db);
    await sessionsDao.insertSession(
      FocusSessionModel(
        id: 'prev-week-1',
        subjectId: subA.id,
        startedAt: lastWeekMonday.subtract(const Duration(minutes: 60)),
        completedAt: lastWeekMonday,
        durationSeconds: 3600,
      ),
    );
    // Si hoy no es domingo, una sesión del domingo pasado NO debe penalizar la variación parcial de esta semana
    final todayOffset = TimeUtils.calendarDaysBetween(
      weekStart,
      DateTime(now.year, now.month, now.day),
    ).clamp(0, 6);
    if (todayOffset < 6) {
      final lastWeekSunday = DateTime(weekStart.year, weekStart.month, weekStart.day - 1, 18);
      await sessionsDao.insertSession(
        FocusSessionModel(
          id: 'prev-week-late-sunday',
          subjectId: subB.id,
          startedAt: lastWeekSunday.subtract(const Duration(hours: 3)),
          completedAt: lastWeekSunday,
          durationSeconds: 10800,
        ),
      );
    }
    await sessionsDao.insertSession(
      FocusSessionModel(
        id: 'this-week-1',
        subjectId: subA.id,
        academicEventId: ev.id,
        startedAt: thisWeekDay.subtract(const Duration(minutes: 60)),
        completedAt: thisWeekDay,
        durationSeconds: 3600,
      ),
    );
    await sessionsDao.insertSession(
      FocusSessionModel(
        id: 'this-week-2',
        subjectId: subB.id,
        startedAt: thisWeekDay.subtract(const Duration(minutes: 30)),
        completedAt: thisWeekDay,
        durationSeconds: 1800,
      ),
    );
    await container.read(focusSessionsProvider.notifier).reload();

    // Activar modo porcentajes (meta diaria = 3h -> 90 min hoy = 50% de la meta diaria)
    await container.read(settingsProvider.notifier).updateSettings(
          PomodoroSettingsModel(
            dailyGoalHours: 3,
            usePercentageStats: true,
          ),
        );

    // 1. Pantalla de Inicio (PomodoroScreen): muestra META DIARIA (50%), RITMO RELATIVO y oculta TIEMPO DE HOY / horas acumuladas
    await tester.pumpWidget(wrap(container, const PomodoroScreen()));
    await tester.pumpAndSettle();

    expect(find.text('META DIARIA'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('RITMO RELATIVO'), findsOneWidget);
    expect(find.text('TIEMPO DE HOY'), findsNothing);
    expect(find.text('1h 30m'), findsNothing);
    expect(find.text('· Preparación: 60%'), findsOneWidget);

    // 2. Pantalla de Estadísticas: muestra "+50%", frase relativa, barra 100% semanal y por asignatura, y cero tiempos acumulados
    await tester.pumpWidget(wrap(container, const StatisticsScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('Has estudiado un 50% más que la semana anterior.'),
      findsOneWidget,
    );
    expect(find.text('+50%'), findsOneWidget);
    expect(find.text('DÍAS EN META'), findsNothing);
    expect(find.text('DÍAS ACTIVOS'), findsNothing);
    expect(find.text('Análisis diario (100% semanal)'), findsOneWidget);
    expect(
      find.text('Proporción del 100% dividida por asignatura'),
      findsOneWidget,
    );
    expect(find.text('67%'), findsWidgets);
    expect(find.text('33%'), findsWidgets);
    expect(find.text('TIEMPO TOTAL'), findsNothing);
    expect(find.text('1h 30m'), findsNothing);
    expect(find.text('1h 0m'), findsNothing);

    // 3. Al cambiar a "Este mes" (últimos 30 días) y "Global" (últimos 10 meses), el gráfico cambia dinámicamente
    await tester.tap(find.text('Este mes'));
    await tester.pumpAndSettle();
    expect(find.text('Análisis por semanas (últ. 30 días)'), findsOneWidget);

    await tester.tap(find.text('Global'));
    await tester.pumpAndSettle();
    expect(find.text('Análisis mensual (últ. 10 meses)'), findsOneWidget);
  });
}
