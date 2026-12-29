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
    String languageCode = 'es',
    String? appLanguageCode,
  }) async {
    if (!kDebugMode && !isUnlocked) {
      throw UnsupportedError(
        'DemoDataSeeder solo está disponible en modo desarrollo o con perfil [DEBUG].',
      );
    }

    final isEn = languageCode == 'en';
    String t(String es, String en) => isEn ? en : es;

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

    // 1. Asignaturas escolares realistas y equilibradas
    final demoSubjects = <SubjectModel>[
      SubjectModel(
        id: 'demo-sub-eda',
        name: t('Matemáticas', 'Mathematics'),
        code: t('MAT-201', 'MTH-201'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'calculate',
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
        name: t('Historia', 'History'),
        code: 'HIS-204',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'history',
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
        name: t('Biología', 'Biology'),
        code: 'BIO-105',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'biotech',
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
        name: t('Física y Química', 'Physics & Chemistry'),
        code: t('FYQ-202', 'PHY-202'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: periodStart,
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'science',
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
        id: 'demo-sub-so',
        name: t('Lengua y Literatura', 'English Literature'),
        code: t('LEN-205', 'LIT-205'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year, now.month - 1, 10),
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'book',
        colorValue: 0xFF0D9488,
        startDate: DateTime(now.year, now.month - 1, 10),
        endDate: periodEnd,
        weeklyGoalMinutes: 160,
        totalStudySeconds: 6 * 3600 + 25 * 60,
        completedPomodoros: 15,
        lastStudiedAt: today.subtract(const Duration(days: 1)).add(
              const Duration(hours: 19),
            ),
      ),
      SubjectModel(
        id: 'demo-sub-ia',
        name: t('Filosofía', 'Philosophy'),
        code: t('FIL-302', 'PHI-302'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: today.add(const Duration(days: 65)),
          endDate: today.add(const Duration(days: 185)),
          isPassed: false,
        ),
        iconKey: 'philosophy',
        colorValue: 0xFF2980B9,
        startDate: today.add(const Duration(days: 65)),
        endDate: today.add(const Duration(days: 185)),
        weeklyGoalMinutes: 180,
      ),
      SubjectModel(
        id: 'demo-sub-is',
        name: t('Economía', 'Economics'),
        code: 'ECO-304',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: today.add(const Duration(days: 120)),
          endDate: today.add(const Duration(days: 240)),
          isPassed: false,
        ),
        iconKey: 'economy',
        colorValue: 0xFF6366F1,
        startDate: today.add(const Duration(days: 120)),
        endDate: today.add(const Duration(days: 240)),
        weeklyGoalMinutes: 150,
      ),
      SubjectModel(
        id: 'demo-sub-red',
        name: t('Educación Plástica', 'Art & Design'),
        code: 'ART-203',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year, now.month - 3, 5),
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'art',
        colorValue: 0xFF0284C7,
        isArchived: true,
        startDate: DateTime(now.year, now.month - 3, 5),
        endDate: periodEnd,
        weeklyGoalMinutes: 120,
        totalStudySeconds: 4 * 3600 + 15 * 60,
        completedPomodoros: 10,
        lastStudiedAt: today.subtract(const Duration(days: 14)),
      ),
      SubjectModel(
        id: 'demo-sub-est',
        name: t('Música', 'Music'),
        code: 'MUS-108',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year, now.month - 4, 1),
          endDate: periodEnd,
          isPassed: false,
        ),
        iconKey: 'music',
        colorValue: 0xFF7C3AED,
        isArchived: true,
        startDate: DateTime(now.year, now.month - 4, 1),
        endDate: periodEnd,
        weeklyGoalMinutes: 120,
        totalStudySeconds: 3 * 3600 + 40 * 60,
        completedPomodoros: 8,
        lastStudiedAt: today.subtract(const Duration(days: 20)),
      ),
      SubjectModel(
        id: 'demo-sub-fis',
        name: t('Geografía', 'Geography'),
        code: 'GEO-104',
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year, now.month - 5, 1),
          endDate: today.subtract(const Duration(days: 10)),
          isPassed: false,
        ),
        iconKey: 'globe',
        colorValue: 0xFFD97706,
        startDate: DateTime(now.year, now.month - 5, 1),
        endDate: today.subtract(const Duration(days: 10)),
        weeklyGoalMinutes: 150,
        totalStudySeconds: 10 * 3600 + 20 * 60,
        completedPomodoros: 24,
        lastStudiedAt: today.subtract(const Duration(days: 12)),
      ),
      SubjectModel(
        id: 'demo-sub-fpr',
        name: t('Inglés', 'World Languages'),
        code: t('ING-101', 'LNG-101'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year - 1, 9, 10),
          endDate: DateTime(now.year, 1, 25),
          isPassed: true,
        ),
        iconKey: 'translate',
        colorValue: 0xFFE67E22,
        isPassed: true,
        startDate: DateTime(now.year - 1, 9, 10),
        endDate: DateTime(now.year, 1, 25),
        totalStudySeconds: 18 * 3600,
        completedPomodoros: 43,
      ),
      SubjectModel(
        id: 'demo-sub-alg',
        name: t('Educación Física', 'Physical Education'),
        code: t('EDF-102', 'PED-102'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year - 1, 9, 12),
          endDate: DateTime(now.year, 1, 20),
          isPassed: true,
        ),
        iconKey: 'fitness',
        colorValue: 0xFF059669,
        isPassed: true,
        startDate: DateTime(now.year - 1, 9, 12),
        endDate: DateTime(now.year, 1, 20),
        totalStudySeconds: 15 * 3600 + 30 * 60,
        completedPomodoros: 37,
      ),
      SubjectModel(
        id: 'demo-sub-mat',
        name: t('Tecnología', 'Computer Science'),
        code: t('TEC-103', 'CS-103'),
        period: SubjectModel.formatPeriodString(
          isAnnual: false,
          startDate: DateTime(now.year - 2, 2, 1),
          endDate: DateTime(now.year - 2, 6, 15),
          isPassed: true,
        ),
        iconKey: 'desktop',
        colorValue: 0xFFDB2777,
        isPassed: true,
        startDate: DateTime(now.year - 2, 2, 1),
        endDate: DateTime(now.year - 2, 6, 15),
        totalStudySeconds: 13 * 3600 + 15 * 60,
        completedPomodoros: 31,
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
        title: t('Ensayo: Revolución Industrial', 'Essay: Industrial Revolution'),
        description: t(
          'Causas económicas, avances técnicos y cambios sociales en Europa.',
          'Economic causes, technical advances, and social shifts in Europe.',
        ),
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
        title: t('Ecuaciones de Segundo Grado', 'Quadratic Equations'),
        description: t(
          'Hoja de ejercicios 4: factorización, fórmula general y problemas.',
          'Worksheet 4: factoring, quadratic formula, and word problems.',
        ),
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
        title: t('Derivadas y Límites', 'Derivatives & Limits'),
        description: t(
          'Temas 3 al 6: continuidad, reglas de derivación y optimización.',
          'Units 3–6: continuity, differentiation rules, and optimization.',
        ),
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
        title: t('La Célula y el ADN', 'Cells & DNA'),
        description: t(
          'Orgánulos celulares, replicación del ADN y síntesis de proteínas.',
          'Cell organelles, DNA replication, and protein synthesis.',
        ),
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
        title: t('Práctica: Leyes de Newton', 'Lab: Newton\'s Laws'),
        description: t(
          'Medición de aceleración en plano inclinado y cálculo de rozamiento.',
          'Measuring acceleration on an inclined plane and friction calculation.',
        ),
        type: EventType.assignment,
        dueAt: atDay(9, 23, 59),
        hasDueTime: true,
        targetMinutes: 175,
        completedPomodoros: 2,
        academicWeight: 20,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-so-threads',
        subjectId: 'demo-sub-so',
        title: t('Comentario: El Quijote', 'Essay: Macbeth Analysis'),
        description: t(
          'Análisis de personajes principales, temas y contexto histórico.',
          'Analysis of main characters, themes, and historical context.',
        ),
        type: EventType.assignment,
        dueAt: atDay(4, 23, 59),
        hasDueTime: true,
        targetMinutes: 150,
        completedPomodoros: 3,
        academicWeight: 20,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-so-exam',
        subjectId: 'demo-sub-so',
        title: t('Sintaxis y Figuras Literarias', 'Grammar & Literary Devices'),
        description: t(
          'Oraciones subordinadas, metáforas, métrica y comentario guiado.',
          'Complex clauses, metaphors, poetic meter, and guided analysis.',
        ),
        type: EventType.exam,
        dueAt: atDay(14, 9, 30),
        hasDueTime: true,
        targetMinutes: 180,
        completedPomodoros: 1,
        academicWeight: 30,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-bdr-idx',
        subjectId: 'demo-sub-bdr',
        title: t('Línea Temporal del Siglo XX', '20th Century Timeline'),
        description: t(
          'Hitos clave entre 1914 y 1991 con mapa comentado.',
          'Key milestones from 1914 to 1991 with an annotated map.',
        ),
        type: EventType.academicActivity,
        dueAt: atDay(2, 20, 0),
        hasDueTime: true,
        targetMinutes: 60,
        completedPomodoros: 1,
        academicWeight: 10,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-arc-pipeline',
        subjectId: 'demo-sub-arc',
        title: t('Ejercicios de Tabla Periódica', 'Periodic Table Exercises'),
        description: t(
          'Configuración electrónica, enlaces químicos y valencias.',
          'Electron configuration, chemical bonds, and valences.',
        ),
        type: EventType.academicActivity,
        dueAt: atDay(11, 18, 0),
        hasDueTime: true,
        hasGoal: false,
        targetMinutes: 60,
        completedPomodoros: 0,
        academicWeight: 10,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-eda-dp',
        subjectId: 'demo-sub-eda',
        title: t('Problemas de Probabilidad', 'Probability Problem Set'),
        description: t(
          'Diagramas de árbol, probabilidad condicionada y teorema de Bayes.',
          'Tree diagrams, conditional probability, and Bayes\' theorem.',
        ),
        type: EventType.assignment,
        dueAt: atDay(16, 23, 59),
        hasDueTime: true,
        targetMinutes: 150,
        completedPomodoros: 0,
        academicWeight: 20,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-bdr-tx',
        subjectId: 'demo-sub-bdr',
        title: t('Segunda Guerra Mundial', 'World War II'),
        description: t(
          'Alianzas, frentes principales, consecuencias y creación de la ONU.',
          'Alliances, major fronts, aftermath, and founding of the UN.',
        ),
        type: EventType.exam,
        dueAt: atDay(19, 10, 0),
        hasDueTime: true,
        targetMinutes: 180,
        completedPomodoros: 0,
        academicWeight: 25,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-cmn-ode',
        subjectId: 'demo-sub-cmn',
        title: t('Informe: Fotosíntesis', 'Lab Report: Photosynthesis'),
        description: t(
          'Resultados del experimento con luz natural frente a luz artificial.',
          'Experiment results comparing natural light vs. artificial light.',
        ),
        type: EventType.assignment,
        dueAt: atDay(22, 23, 59),
        hasDueTime: true,
        targetMinutes: 140,
        completedPomodoros: 0,
        academicWeight: 20,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-so-fs',
        subjectId: 'demo-sub-so',
        title: t('Resumen: Capítulos 4–6', 'Reading Summary: Chapters 4–6'),
        description: t(
          'Ideas principales, citas destacadas y vocabulario nuevo.',
          'Main ideas, key quotes, and new vocabulary.',
        ),
        type: EventType.academicActivity,
        dueAt: atDay(25, 20, 0),
        hasDueTime: true,
        hasGoal: false,
        targetMinutes: 50,
        completedPomodoros: 0,
        academicWeight: 10,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-arc-exam',
        subjectId: 'demo-sub-arc',
        title: t('Fuerzas, Energía y Reacciones', 'Forces, Energy & Reactions'),
        description: t(
          'Conservación de la energía, estequiometría y ajuste de reacciones.',
          'Conservation of energy, stoichiometry, and balancing equations.',
        ),
        type: EventType.exam,
        dueAt: atDay(28, 11, 30),
        hasDueTime: true,
        targetMinutes: 210,
        completedPomodoros: 0,
        academicWeight: 35,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-eda-final',
        subjectId: 'demo-sub-eda',
        title: t('Trigonometría y Geometría', 'Trigonometry & Geometry'),
        description: t(
          'Repaso global de razones trigonométricas, vectores y rectas.',
          'Full review of trigonometric ratios, vectors, and lines.',
        ),
        type: EventType.exam,
        dueAt: atDay(34, 9, 0),
        hasDueTime: true,
        targetMinutes: 240,
        completedPomodoros: 0,
        academicWeight: 40,
        isPriority: true,
      ),
      AcademicEventModel(
        id: 'demo-evt-bdr-project',
        subjectId: 'demo-sub-bdr',
        title: t('Presentación: Guerra Fría', 'Cold War Presentation'),
        description: t(
          'Diapositivas sobre la carrera espacial y la caída del Muro de Berlín.',
          'Slides covering the Space Race and the fall of the Berlin Wall.',
        ),
        type: EventType.assignment,
        dueAt: atDay(38, 23, 59),
        hasDueTime: true,
        targetMinutes: 200,
        completedPomodoros: 0,
        academicWeight: 30,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-cmn-seminar',
        subjectId: 'demo-sub-cmn',
        title: t('Esquema del Sistema Nervioso', 'Nervous System Diagram'),
        description: t(
          'Neuronas, sinapsis y diferencias entre sistema central y periférico.',
          'Neurons, synapses, and central vs. peripheral nervous system.',
        ),
        type: EventType.academicActivity,
        dueAt: atDay(41, 19, 0),
        hasDueTime: true,
        hasGoal: false,
        targetMinutes: 45,
        completedPomodoros: 0,
        academicWeight: 5,
        isPriority: false,
      ),
      AcademicEventModel(
        id: 'demo-evt-cmn-hw',
        subjectId: 'demo-sub-cmn',
        title: t('Cuadro de Mitosis y Meiosis', 'Mitosis vs. Meiosis Chart'),
        description: t(
          'Comparativa de fases, número de cromosomas y resultado final.',
          'Comparison of stages, chromosome counts, and final outcomes.',
        ),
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
        title: t('Mapa del Imperio Romano', 'Roman Empire Map'),
        description: t(
          'Expansión territorial, provincias principales y rutas comerciales.',
          'Territorial expansion, key provinces, and trade routes.',
        ),
        type: EventType.academicActivity,
        dueAt: atDay(-8, 20, 0),
        hasDueTime: true,
        isCompleted: true,
        targetMinutes: 75,
        completedPomodoros: 3,
        academicWeight: 10,
      ),
      AcademicEventModel(
        id: 'demo-evt-so-shell',
        subjectId: 'demo-sub-so',
        title: t('Redacción Argumentativa', 'Persuasive Essay'),
        description: t(
          'Estructura tesis-argumentos-conclusión con revisión ortográfica.',
          'Thesis-arguments-conclusion structure with proofreading.',
        ),
        type: EventType.assignment,
        dueAt: atDay(-11, 23, 59),
        hasDueTime: true,
        isCompleted: true,
        targetMinutes: 120,
        completedPomodoros: 4,
        academicWeight: 15,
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
      // Hace 2 a 4 semanas (-13d a -26d)
      buildSession('s-26', 'demo-sub-so', 'demo-evt-so-threads', -1, 19, 10, 30),
      buildSession('s-27', 'demo-sub-so', 'demo-evt-so-shell', -13, 18, 0, 45),
      buildSession('s-28', 'demo-sub-fis', null, -14, 17, 30, 40),
      buildSession('s-29', 'demo-sub-red', null, -15, 11, 15, 35),
      buildSession('s-30', 'demo-sub-so', null, -16, 16, 45, 50),
      buildSession('s-31', 'demo-sub-bdr', null, -18, 10, 20, 45),
      buildSession('s-32', 'demo-sub-eda', null, -19, 18, 30, 50),
      buildSession('s-33', 'demo-sub-est', null, -20, 17, 0, 30),
      buildSession('s-34', 'demo-sub-cmn', null, -22, 12, 0, 40),
      buildSession('s-35', 'demo-sub-arc', null, -24, 19, 0, 45),
      buildSession('s-36', 'demo-sub-so', null, -26, 10, 40, 35),
      // Meses anteriores (-30d a -140d)
      buildSession('s-37', 'demo-sub-eda', null, -31, 17, 15, 50),
      buildSession('s-38', 'demo-sub-bdr', null, -34, 11, 0, 45),
      buildSession('s-39', 'demo-sub-fis', null, -38, 18, 20, 50),
      buildSession('s-40', 'demo-sub-cmn', null, -42, 10, 30, 40),
      buildSession('s-41', 'demo-sub-arc', null, -47, 16, 45, 50),
      buildSession('s-42', 'demo-sub-fis', null, -52, 19, 10, 45),
      buildSession('s-43', 'demo-sub-red', null, -58, 12, 0, 35),
      buildSession('s-44', 'demo-sub-est', null, -64, 17, 40, 40),
      buildSession('s-45', 'demo-sub-fis', null, -72, 10, 15, 55),
      buildSession('s-46', 'demo-sub-fpr', null, -85, 18, 0, 50),
      buildSession('s-47', 'demo-sub-alg', null, -92, 11, 30, 45),
      buildSession('s-48', 'demo-sub-fpr', null, -105, 17, 15, 60),
      buildSession('s-49', 'demo-sub-alg', null, -118, 16, 30, 50),
      buildSession('s-50', 'demo-sub-mat', null, -135, 18, 45, 45),
    ];

    final demoProfile = StudentProfileModel(
      displayName: preserveDebugName
          ? StudentProfileModel.debugUnlockToken
          : t('Lucía Martín', 'Emma Carter'),
      degreeName: t(
        '2.º de Bachillerato',
        '11th Grade · High School',
      ),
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
      languageCode: appLanguageCode,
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
  static Future<void> seedAndReload(
    WidgetRef ref, {
    String languageCode = 'es',
  }) async {
    final isUnlocked = ref.read(isDebugModeUnlockedProvider);
    if (!isUnlocked) return;
    final preserveDebugName =
        !kDebugMode && ref.read(profileProvider).hasDebugUnlockName;
    final currentAppLanguageCode = ref.read(settingsProvider).languageCode;
    final db = ref.read(appDatabaseProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final subjectsNotifier = ref.read(subjectsProvider.notifier);
    final eventsNotifier = ref.read(academicEventsProvider.notifier);
    final remindersNotifier = ref.read(remindersProvider.notifier);
    final sessionsNotifier = ref.read(focusSessionsProvider.notifier);
    final profileNotifier = ref.read(profileProvider.notifier);
    final pomodoroNotifier = ref.read(pomodoroProvider.notifier);
    final unboundedNotifier = ref.read(unboundedSessionProvider.notifier);
    await NotificationService().cancelAllNotifications();
    await seedDatabase(
      db,
      isUnlocked: isUnlocked,
      preserveDebugName: preserveDebugName,
      languageCode: languageCode,
      appLanguageCode: currentAppLanguageCode,
    );
    await settingsNotifier.reload();
    await subjectsNotifier.reload();
    await eventsNotifier.reload();
    await remindersNotifier.reload();
    await sessionsNotifier.reload();
    await profileNotifier.reload();
    await pomodoroNotifier.reload();
    unboundedNotifier.reset();
  }
}
