import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/notification_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/data/demo/demo_data_seeder.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('es', null);
  });

  test(
    'debugStartCountdownAtSeconds starts short countdown without polluting focus history',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final pomodoroDao = PomodoroDao(db);
      final sessionsDao = FocusSessionsDao(db);
      final subjectsDao = SubjectsDao(db);
      final eventsDao = AcademicEventsDao(db);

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
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(
              pomodoroDao,
              PomodoroSettingsModel(autoStartBreaks: false),
              ref,
            ),
          ),
          pomodoroProvider.overrideWith(
            (ref) => PomodoroNotifier(pomodoroDao, ref, PomodoroStateModel()),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final notifier = container.read(pomodoroProvider.notifier);
      await notifier.debugStartCountdownAtSeconds(
        seconds: 2,
        phase: PomodoroPhase.focus,
      );

      final runningState = container.read(pomodoroProvider);
      expect(runningState.isRunning, isTrue);
      expect(runningState.phase, PomodoroPhase.focus);
      expect(runningState.remainingSeconds, 2);
      expect(runningState.currentSegmentStartRemainingSeconds, 2);

      // Cancelar tras la prueba no registra sesión falsa (< 60s)
      notifier.cancelSession();
      final savedSessions = await sessionsDao.getAllSessions();
      expect(savedSessions, isEmpty);
    },
  );

  test('NotificationService debug alert helpers execute safely in test environment', () async {
    final service = NotificationService();
    final sampleEvent = AcademicEventModel(
      id: 'dbg-evt',
      subjectId: 'dbg-sub',
      title: 'Entrega SQL',
      type: EventType.assignment,
      dueAt: DateTime.now().add(const Duration(days: 2)),
      isPriority: true,
    );

    await service.debugTriggerPomodoroAlert(
      phase: PomodoroPhase.focus,
      subjectName: 'Bases de Datos',
    );
    await service.debugTriggerPomodoroAlert(phase: PomodoroPhase.shortBreak);
    await service.debugTriggerPomodoroAlert(phase: PomodoroPhase.longBreak);
    await service.debugTriggerUnattendedSubjectAlert(
      subjectName: 'Cálculo Numérico',
      thresholdDays: 3,
      hasPreviousSessions: true,
    );
    await service.debugTriggerUnattendedSubjectAlert(
      subjectName: 'Cálculo Numérico',
      thresholdDays: 3,
      hasPreviousSessions: false,
    );
    await service.debugTriggerPriorityEventAlert(
      event: sampleEvent,
      subjectName: 'Bases de Datos',
      noticeDays: 2,
      isUnlocked: true,
    );
  });

  test('[DEBUG] profile name unlocks debug features and preserves token on demo seed', () async {
    SharedPreferences.setMockInitialValues({});
    expect(StudentProfileModel(displayName: '[DEBUG]').hasDebugUnlockName, isTrue);
    expect(StudentProfileModel(displayName: ' [DEBUG] ').hasDebugUnlockName, isTrue);
    expect(StudentProfileModel(displayName: '[DEBUG]').initials, 'DB');
    expect(StudentProfileModel(displayName: 'debug').hasDebugUnlockName, isFalse);
    expect(StudentProfileModel(displayName: 'Estudiante').hasDebugUnlockName, isFalse);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    await DemoDataSeeder.seedDatabase(
      db,
      isUnlocked: true,
      preserveDebugName: true,
    );
    final profile = await ProfileDao(db).getProfile();
    expect(profile.displayName, '[DEBUG]');
    expect(profile.hasDebugUnlockName, isTrue);
  });
}
