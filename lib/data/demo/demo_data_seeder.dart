import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/notification_service.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/profile/domain/profile_model.dart';
import '../../features/settings/domain/settings_models.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../database/app_database.dart';
import '../database/daos/academic_events_dao.dart';
import '../database/daos/focus_sessions_dao.dart';
import '../database/daos/pomodoro_dao.dart';
import '../database/daos/profile_dao.dart';
import '../database/daos/subjects_dao.dart';

/// Generador de datos de demostración para desarrollo (`kDebugMode` o perfil `[DEBUG]`).
class DemoDataSeeder {
  DemoDataSeeder._();

  static Future<void> seedDatabase(
    AppDatabase db, {
    bool isUnlocked = false,
    bool preserveDebugName = false,
  }) async {
    if (!kDebugMode && !isUnlocked) {
      throw UnsupportedError(
        'DemoDataSeeder solo está disponible en modo desarrollo o con perfil [DEBUG].',
      );
    }

    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final profileDao = ProfileDao(db);
    final pomodoroDao = PomodoroDao(db);

    // Respaldar datos previos en copia local si había asignaturas guardadas
    try {
      final existing = await subjectsDao.getAllSubjects();
      if (existing.isNotEmpty) {
        final backupJson = await BackupService.exportDatabaseToJson(db);
        final appDir = await getApplicationDocumentsDirectory();
        final backupFile =
            File(p.join(appDir.path, BackupService.localBackupFileName));
        await backupFile.writeAsString(backupJson);
      }
    } catch (_) {}

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final periodStart = DateTime(now.year, now.month - 2, 1);
    final periodEnd = DateTime(now.year, now.month + 3, 28);

    // 1. Asignaturas realistas y equilibradas
    final demoSubjects = <SubjectModel>[
      SubjectModel(
        id: 'demo-sub-eda',
        name: 'Estructura de Datos',
        code: 'EDA-201',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'code',
        colorValue: 0xFFB74134,
        startDate: periodStart,
        endDate: periodEnd,
        weeklyGoalMinutes: 200,
        totalStudySeconds: 14 * 3600 + 35 * 60,
        completedPomodoros: 35,
        lastStudiedAt: now.subtract(const Duration(hours: 1, minutes: 20)),
      ),
      SubjectModel(
        id: 'demo-sub-bdr',
        name: 'Bases de Datos',
        code: 'BDR-204',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'desktop',
        colorValue: 0xFF4F46E5,
        startDate: periodStart,
        endDate: periodEnd,
        weeklyGoalMinutes: 150,
        totalStudySeconds: 11 * 3600 + 40 * 60,
        completedPomodoros: 28,
        lastStudiedAt: now.subtract(const Duration(hours: 4)),
      ),
      SubjectModel(
        id: 'demo-sub-cmn',
        name: 'Cálculo Numérico',
        code: 'CMN-105',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'calculate',
        colorValue: 0xFF16A085,
        startDate: periodStart,
        endDate: periodEnd,
        weeklyGoalMinutes: 180,
        totalStudySeconds: 9 * 3600 + 10 * 60,
        completedPomodoros: 22,
        lastStudiedAt: today.subtract(const Duration(days: 1)).add(
              const Duration(hours: 18),
            ),
      ),
      SubjectModel(
        id: 'demo-sub-arc',
        name: 'Arquitectura de Computadores',
        code: 'ARC-202',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'architecture',
        colorValue: 0xFF8E44AD,
        startDate: periodStart,
        endDate: periodEnd,
        weeklyGoalMinutes: 150,
        totalStudySeconds: 7 * 3600 + 30 * 60,
        completedPomodoros: 18,
        lastStudiedAt: today.subtract(const Duration(days: 2)).add(
              const Duration(hours: 17),
            ),
      ),
      SubjectModel(
        id: 'demo-sub-ia',
        name: 'Inteligencia Artificial',
        code: 'IA-302',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: today.add(const Duration(days: 65)),
          endDate: today.add(const Duration(days: 185)),
          isPassed: false,
        ),
        iconKey: 'psychology',
        colorValue: 0xFF2980B9,
        startDate: today.add(const Duration(days: 65)),
        endDate: today.add(const Duration(days: 185)),
        weeklyGoalMinutes: 180,
      ),
      SubjectModel(
        id: 'demo-sub-fpr',
        name: 'Fundamentos de Programación',
        code: 'FPR-101',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year - 1, 9, 10),
          endDate: DateTime(now.year, 1, 25),
          isPassed: true,
        ),
        iconKey: 'rocket',
        colorValue: 0xFFE67E22,
        isPassed: true,
        startDate: DateTime(now.year - 1, 9, 10),
        endDate: DateTime(now.year, 1, 25),
        totalStudySeconds: 18 * 3600,
        completedPomodoros: 43,
      ),
    ];

    DateTime atDay(int deltaDays, int hour, int minute) => DateTime(
          today.year,
          today.month,
          today.day + deltaDays,
          hour,
          minute,
        );

    // 2. Exámenes, entregas y deberes distribuidos en el mes actual
    final demoEvents = <AcademicEventModel>[
      AcademicEventModel(
        id: 'demo-evt-sql',
        subjectId: 'demo-sub-bdr',
        title: 'Entrega: Consultas SQL y Vistas',
        description: 'Modelo relacional normalizado en 3FN y script de pruebas.',
        type: EventType.assignment,
        dueAt: atDay(0, 23, 59),
        hasDueTime: true,
        targetMinutes: 125,
        completedPomodoros: 4,
        academicWeight: 25,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-avl',
        subjectId: 'demo-sub-eda',
        title: 'Hoja de ejercicios: Árboles AVL',
        description: 'Rotaciones dobles y análisis de coste amortizado.',
        type: EventType.academicActivity,
        dueAt: atDay(0, 19, 30),
        hasDueTime: true,
        targetMinutes: 50,
        completedPomodoros: 1,
        academicWeight: 10,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-eda-exam',
        subjectId: 'demo-sub-eda',
        title: 'Examen Parcial: Grafos y Árboles',
        description: 'Temas 3 al 6: recorridos BFS/DFS, Dijkstra y árboles equilibrados.',
        type: EventType.exam,
        dueAt: atDay(3, 10, 30),
        hasDueTime: true,
        targetMinutes: 200,
        completedPomodoros: 5,
        academicWeight: 35,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-cmn-exam',
        subjectId: 'demo-sub-cmn',
        title: 'Control de Integración Numérica',
        description: 'Reglas de Simpson, trapecio compuesto y cuadratura de Gauss.',
        type: EventType.exam,
        dueAt: atDay(6, 12, 0),
        hasDueTime: true,
        targetMinutes: 150,
        completedPomodoros: 3,
        academicWeight: 30,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-arc-lab',
        subjectId: 'demo-sub-arc',
        title: 'Práctica: Simulador de Memoria Caché',
        description: 'Comparativa entre correspondencia directa y asociativa por conjuntos.',
        type: EventType.assignment,
        dueAt: atDay(9, 23, 59),
        hasDueTime: true,
        targetMinutes: 175,
        completedPomodoros: 2,
        academicWeight: 20,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-cmn-hw',
        subjectId: 'demo-sub-cmn',
        title: 'Problemas de interpolación polinómica',
        description: 'Diferencias divididas de Newton y cota del error.',
        type: EventType.academicActivity,
        dueAt: atDay(-4, 18, 0),
        hasDueTime: true,
        isCompleted: true,
        targetMinutes: 75,
        completedPomodoros: 3,
        academicWeight: 10,
      ),
      AcademicEventModel(
        id: 'demo-evt-bdr-er',
        subjectId: 'demo-sub-bdr',
        title: 'Diseño Entidad-Relación Biblioteca',
        description: 'Diagrama conceptual y paso a tablas.',
        type: EventType.academicActivity,
        dueAt: atDay(-8, 20, 0),
        hasDueTime: true,
        isCompleted: true,
        targetMinutes: 75,
        completedPomodoros: 3,
        academicWeight: 10,
      ),
    ];

    // 3. Sesiones distribuidas en hoy, esta semana y las 2 semanas previas
    FocusSessionModel buildSession(
      String id,
      String subjectId,
      String? eventId,
      int deltaDays,
      int endHour,
      int endMin,
      int durationMins,
    ) {
      final completed = atDay(deltaDays, endHour, endMin);
      final secs = durationMins * 60;
      return FocusSessionModel(
        id: id,
        subjectId: subjectId,
        academicEventId: eventId,
        startedAt: completed.subtract(Duration(seconds: secs)),
        completedAt: completed,
        durationSeconds: secs,
      );
    }

    final demoSessions = <FocusSessionModel>[
      // Hoy (4 bloques = 1h 50m -> 61% de 3h diarias)
      buildSession('s-01', 'demo-sub-eda', 'demo-evt-eda-exam', 0, 9, 40, 25),
      buildSession('s-02', 'demo-sub-eda', 'demo-evt-eda-exam', 0, 10, 15, 25),
      buildSession('s-03', 'demo-sub-bdr', 'demo-evt-sql', 0, 11, 10, 35),
      buildSession('s-04', 'demo-sub-eda', 'demo-evt-avl', 0, 12, 0, 25),
      // Ayer (-1d)
      buildSession('s-05', 'demo-sub-bdr', 'demo-evt-sql', -1, 10, 0, 35),
      buildSession('s-06', 'demo-sub-bdr', 'demo-evt-sql', -1, 10, 45, 30),
      buildSession('s-07', 'demo-sub-cmn', 'demo-evt-cmn-exam', -1, 17, 15, 25),
      buildSession('s-08', 'demo-sub-cmn', 'demo-evt-cmn-exam', -1, 17, 50, 25),
      buildSession('s-09', 'demo-sub-eda', 'demo-evt-eda-exam', -1, 18, 30, 25),
      // Hace 2 días (-2d)
      buildSession('s-10', 'demo-sub-arc', 'demo-evt-arc-lab', -2, 16, 40, 25),
      buildSession('s-11', 'demo-sub-arc', 'demo-evt-arc-lab', -2, 17, 15, 25),
      buildSession('s-12', 'demo-sub-bdr', null, -2, 18, 15, 50),
      buildSession('s-13', 'demo-sub-eda', 'demo-evt-eda-exam', -2, 19, 10, 25),
      // Hace 3 días (-3d)
      buildSession('s-14', 'demo-sub-cmn', 'demo-evt-cmn-exam', -3, 10, 30, 25),
      buildSession('s-15', 'demo-sub-cmn', null, -3, 11, 15, 35),
      buildSession('s-16', 'demo-sub-eda', 'demo-evt-eda-exam', -3, 17, 45, 25),
      // Hace 4 y 5 días (-4d, -5d)
      buildSession('s-17', 'demo-sub-cmn', 'demo-evt-cmn-hw', -4, 17, 0, 40),
      buildSession('s-18', 'demo-sub-arc', null, -4, 18, 10, 35),
      buildSession('s-19', 'demo-sub-eda', null, -5, 10, 20, 50),
      buildSession('s-20', 'demo-sub-bdr', null, -5, 17, 30, 40),
      // Semana anterior (-8d a -12d) para comparativa positiva en Estadísticas
      buildSession('s-21', 'demo-sub-eda', null, -8, 10, 30, 50),
      buildSession('s-22', 'demo-sub-bdr', 'demo-evt-bdr-er', -9, 17, 20, 50),
      buildSession('s-23', 'demo-sub-cmn', null, -10, 11, 0, 45),
      buildSession('s-24', 'demo-sub-arc', null, -11, 18, 0, 50),
      buildSession('s-25', 'demo-sub-eda', null, -12, 16, 50, 45),
    ];

    final demoProfile = StudentProfileModel(
      displayName: preserveDebugName
          ? StudentProfileModel.debugUnlockToken
          : 'Lucía Martín',
      degreeName: 'Grado en Ingeniería Informática',
      avatarPath: 'avatar_rocket',
    );

    final demoSettings = PomodoroSettingsModel(
      focusMinutes: 25,
      shortBreakMinutes: 5,
      longBreakMinutes: 15,
      cyclesBeforeLongBreak: 4,
      dailyGoalHours: 3,
      themePreference: AppThemePreference.light,
      use24HourFormat: true,
      weekStartDay: 'Lunes',
    );

    final demoPomodoroState = PomodoroStateModel(
      phase: PomodoroPhase.focus,
      status: PomodoroStatus.idle,
      remainingSeconds: 25 * 60,
      totalSeconds: 25 * 60,
      currentCycle: 2,
      cyclesBeforeLongBreak: 4,
      activeSubjectId: 'demo-sub-eda',
      activeEventId: 'demo-evt-eda-exam',
    );

    await db.transaction(() async {
      await db.clearAllData();
      for (final s in demoSubjects) {
        await subjectsDao.insertSubject(s);
      }
      for (final e in demoEvents) {
        await eventsDao.insertEvent(e);
      }
      for (final fs in demoSessions) {
        await sessionsDao.insertSession(fs);
      }
      await profileDao.saveProfile(demoProfile);
      await pomodoroDao.saveSettings(demoSettings);
      await pomodoroDao.persistState(state: demoPomodoroState);
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);
  }

  /// Recarga todos los proveedores activos tras inyectar los datos de demostración desde Ajustes.
  static Future<void> seedAndReload(WidgetRef ref) async {
    final isUnlocked = ref.read(isDebugModeUnlockedProvider);
    if (!isUnlocked) return;
    final preserveDebugName =
        !kDebugMode && ref.read(profileProvider).hasDebugUnlockName;
    final db = ref.read(appDatabaseProvider);
    await NotificationService().cancelAllNotifications();
    await seedDatabase(
      db,
      isUnlocked: isUnlocked,
      preserveDebugName: preserveDebugName,
    );
    await ref.read(settingsProvider.notifier).reload();
    await ref.read(subjectsProvider.notifier).reload();
    await ref.read(academicEventsProvider.notifier).reload();
    await ref.read(focusSessionsProvider.notifier).reload();
    await ref.read(profileProvider.notifier).reload();
    await ref.read(pomodoroProvider.notifier).reload();
    ref.read(unboundedSessionProvider.notifier).reset();
  }
}
