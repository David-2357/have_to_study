import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/academic_event_card.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../academic_events/presentation/create_event_sheet.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../domain/subject_model.dart';

class SubjectDetailScreen extends ConsumerStatefulWidget {
  final String subjectId;

  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  ConsumerState<SubjectDetailScreen> createState() =>
      _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen> {
  AppColorTheme get colors => context.colors;
  int _selectedTab = 0; // 0: Actividades, 1: Historial

  Future<void> _confirmDeleteSubject(
    BuildContext context,
    SubjectModel subject,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '¿Eliminar asignatura?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Se eliminará "${subject.name}" junto con sus actividades asociadas. '
          'Las sesiones de estudio completadas se conservarán en tu historial general.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(subjectsProvider.notifier).deleteSubject(subject.id);
      if (context.mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/studies');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final subject =
        subjects.where((s) => s.id == widget.subjectId).firstOrNull;
    if (subject == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/studies'),
          ),
          title: const Text('Asignatura'),
        ),
        body: Center(
          child: Text(
            'La asignatura ya no existe.',
            style: TextStyle(color: colors.textSecondary),
          ),
        ),
      );
    }

    final subjectEvents =
        events.where((e) => e.subjectId == subject.id).toList();
    final pendingEvents =
        subjectEvents.where((e) => !e.isCompleted).toList();
    final completedEvents =
        subjectEvents.where((e) => e.isCompleted).toList();
    final subjectSessions =
        sessions.where((s) => s.subjectId == subject.id).toList();

    final now = DateTime.now();
    final startOfWeek =
        TimeUtils.startOfWeek(now, weekStartDay: settings.weekStartDay);
    final weekSubjectSessions = subjectSessions
        .where((s) => !s.completedAt.toLocal().isBefore(startOfWeek));
    final weekStudySeconds = weekSubjectSessions.fold<int>(
      0,
      (sum, s) => sum + s.durationSeconds,
    );
    final weeklyGoalSeconds = subject.weeklyGoalMinutes * 60;
    final double? weeklyGoalProgress = weeklyGoalSeconds > 0
        ? (weekStudySeconds / weeklyGoalSeconds).clamp(0.0, 1.0)
        : null;

    final totalTargetPomos =
        subjectEvents.fold<int>(0, (sum, e) => sum + e.targetPomodoros);
    final double pomoProgress;
    final String pomoSub;
    final bool showPomoProgress;

    if (totalTargetPomos > 0) {
      pomoProgress =
          (subject.completedPomodoros / totalTargetPomos).clamp(0.0, 1.0);
      final pct = (pomoProgress * 100).round();
      pomoSub = '$pct% del objetivo';
      showPomoProgress = true;
    } else if (subject.completedPomodoros > 0) {
      pomoProgress = 1.0;
      pomoSub =
          'Meta sem: ${TimeUtils.formatDurationHoursMinutes(weeklyGoalSeconds)}';
      showPomoProgress = false;
    } else {
      pomoProgress = 0.0;
      pomoSub =
          'Meta sem: ${TimeUtils.formatDurationHoursMinutes(weeklyGoalSeconds)}';
      showPomoProgress = false;
    }

    final nextExam =
        pendingEvents.where((e) => e.type == EventType.exam).firstOrNull;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: TextButton.icon(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/studies'),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          label: const Text(
            'Estudios',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        leadingWidth: 110,
        title: Text(
          subject.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: colors.textPrimary),
            tooltip: 'Editar asignatura',
            onPressed: () {
              context.push('/create-subject?id=${subject.id}');
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
            ),
            tooltip: 'Agregar actividad',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: Colors.transparent,
                builder: (context) =>
                    CreateEventSheet(preselectedSubjectId: subject.id),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
            onSelected: (action) async {
              if (action == 'passed') {
                await ref
                    .read(subjectsProvider.notifier)
                    .togglePassed(subject.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        subject.isPassed
                            ? '${subject.name} marcada en curso activo.'
                            : '¡Enhorabuena! Has marcado ${subject.name} como aprobada.',
                      ),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              } else if (action == 'archive') {
                await ref
                    .read(subjectsProvider.notifier)
                    .toggleArchive(subject.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        subject.isArchived
                            ? 'Asignatura desarchivada'
                            : 'Asignatura archivada',
                      ),
                    ),
                  );
                }
              } else if (action == 'delete') {
                await _confirmDeleteSubject(context, subject);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'passed',
                child: Row(
                  children: [
                    Icon(
                      subject.isPassed
                          ? Icons.replay_rounded
                          : Icons.verified_outlined,
                      size: 18,
                      color: AppColors.teal,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      subject.isPassed
                          ? 'Desmarcar aprobada'
                          : 'Marcar como aprobada',
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    Icon(
                      subject.isArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Text(subject.isArchived ? 'Desarchivar' : 'Archivar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Color(0xFFDC2626),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Eliminar asignatura',
                      style: TextStyle(color: Color(0xFFDC2626)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de Identidad Superior
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: subject.displayColor(colors.isDark),
                          width: 6,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: subject
                                    .displayColor(colors.isDark)
                                    .withValues(
                                      alpha: colors.isDark ? 0.25 : 0.12,
                                    ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                subject.iconData,
                                color: subject.displayColor(colors.isDark),
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (subject.code.isNotEmpty) ...[
                                        AppChip(
                                          label: subject.code,
                                          variant: AppChipVariant.info,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          textStyle: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      AppChip(
                                        label: subject.isAnnual
                                            ? 'Anual'
                                            : 'Semestral',
                                        variant: AppChipVariant.neutral,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                        textStyle: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subject.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                subject.startDate != null &&
                                        subject.endDate != null
                                    ? '${TimeUtils.formatEventDate(subject.startDate!)} – ${TimeUtils.formatEventDate(subject.endDate!)}'
                                    : (subject.endDate != null
                                        ? 'Finaliza: ${TimeUtils.formatEventDate(subject.endDate!)}'
                                        : (subject.startDate != null
                                            ? 'Inicia: ${TimeUtils.formatEventDate(subject.startDate!)}'
                                            : (subject.lastStudiedAt != null
                                                ? 'Último: ${TimeUtils.formatRelativeDate(subject.lastStudiedAt!)}'
                                                : 'Sin sesiones aún'))),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Builder(
                              builder: (context) {
                                final String statusText;
                                final IconData statusIcon;
                                final AppChipVariant statusVariant;

                                if (subject.isPassed) {
                                  statusText = 'Aprobada';
                                  statusIcon = Icons.verified_rounded;
                                  statusVariant = AppChipVariant.success;
                                } else if (subject.isArchived) {
                                  statusText = 'Archivada';
                                  statusIcon = Icons.archive_outlined;
                                  statusVariant = AppChipVariant.neutral;
                                } else if (subject.isUpcoming) {
                                  statusText = 'Próximo periodo';
                                  statusIcon = Icons.schedule_rounded;
                                  statusVariant = AppChipVariant.info;
                                } else if (subject.isExpired) {
                                  statusText = 'Periodo finalizado';
                                  statusIcon = Icons.warning_amber_rounded;
                                  statusVariant = AppChipVariant.warning;
                                } else {
                                  statusText = 'En curso activo';
                                  statusIcon =
                                      Icons.check_circle_outline_rounded;
                                  statusVariant = AppChipVariant.success;
                                }

                                return AppChip(
                                  label: statusText,
                                  icon: statusIcon,
                                  variant: statusVariant,
                                  iconSize: 12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  textStyle: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Fila de 3 Tarjetas de Métricas
              Row(
                children: [
                  StatCard(
                    isExpanded: true,
                    padding: const EdgeInsets.all(12),
                    borderRadius: 16,
                    valueFontSize: 15,
                    title: 'DEDICADO',
                    value: TimeUtils.formatDurationHoursMinutes(
                      subject.totalStudySeconds,
                    ),
                    subtitle: weekStudySeconds > 0
                        ? '+${TimeUtils.formatDurationHoursMinutes(weekStudySeconds)} / ${TimeUtils.formatDurationHoursMinutes(weeklyGoalSeconds)}'
                        : '0m / ${TimeUtils.formatDurationHoursMinutes(weeklyGoalSeconds)} sem.',
                    icon: Icons.access_time_rounded,
                    iconColor: AppColors.info,
                    progress: weeklyGoalProgress,
                    progressColor: AppColors.info,
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    isExpanded: true,
                    padding: const EdgeInsets.all(12),
                    borderRadius: 16,
                    valueFontSize: 15,
                    title: 'POMODOROS',
                    value: '${subject.completedPomodoros} pomos',
                    subtitle: pomoSub,
                    icon: Icons.hourglass_empty_rounded,
                    iconColor: AppColors.primary,
                    progress: showPomoProgress ? pomoProgress : null,
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    isExpanded: true,
                    padding: const EdgeInsets.all(12),
                    borderRadius: 16,
                    valueFontSize: 15,
                    title: 'ACTIVIDADES',
                    value: '${pendingEvents.length}',
                    subtitle: 'pendientes',
                    icon: Icons.assignment_outlined,
                    iconColor: const Color(0xFF8B5CF6),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Botón Destacado: Iniciar Pomodoro de [Subject]
              InkWell(
                onTap: () {
                  final relatedEvent =
                      pendingEvents.isNotEmpty ? pendingEvents.first.id : null;
                  ref
                      .read(pomodoroProvider.notifier)
                      .selectSubjectAndEvent(subject.id, relatedEvent);
                  ref.read(pomodoroProvider.notifier).startFocus();
                  context.push('/session');
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Iniciar Pomodoro de ${subject.name}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sesión de ${settings.focusMinutes} min · Enfoque intensivo',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Próximo Hito Clave (si existe)
              if (nextExam != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const AppChip(
                                label: 'PRÓXIMO HITO CLAVE',
                                icon: Icons.flag_rounded,
                                variant: AppChipVariant.primary,
                                iconSize: 12,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(6)),
                              ),
                              const SizedBox(width: 6),
                              if (nextExam.academicWeight > 0)
                                Text(
                                  'Valor ${nextExam.academicWeight}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                          AppChip(
                            label: TimeUtils.formatRelativeDate(nextExam.dueAt),
                            variant: AppChipVariant.primary,
                            customBackgroundColor: AppColors.primary,
                            customForegroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        nextExam.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            TimeUtils.formatEventDate(
                              nextExam.dueAt,
                              includeTime: nextExam.hasDueTime,
                              use24Hour: settings.use24HourFormat,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final examSessions = sessions
                              .where((s) => s.academicEventId == nextExam.id);
                          final actualExamSecs = examSessions.fold<int>(
                            0,
                            (sum, s) => sum + s.durationSeconds,
                          );
                          final targetExamSecs = nextExam.targetMinutes * 60;
                          final examProgress = targetExamSecs > 0
                              ? (actualExamSecs / targetExamSecs)
                                  .clamp(0.0, 1.0)
                              : nextExam.progress;
                          final examPercent = (examProgress * 100).round();
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Preparación del examen',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    examPercent >= 100
                                        ? '100% preparado (Meta lograda)'
                                        : '$examPercent% preparado (${TimeUtils.formatDurationHoursMinutes(actualExamSecs)})',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: examPercent >= 100
                                          ? AppColors.success
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: examProgress,
                                  backgroundColor: colors.surfaceVariant,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    examPercent >= 100
                                        ? AppColors.success
                                        : AppColors.primary,
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Toggle Actividades | Historial
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 0
                                ? colors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Actividades (${pendingEvents.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedTab == 0
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: _selectedTab == 0
                                  ? colors.textPrimary
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 1
                                ? colors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Historial (${subjectSessions.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedTab == 1
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: _selectedTab == 1
                                  ? colors.textPrimary
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (_selectedTab == 0)
                _buildActivitiesList(
                  context,
                  pendingEvents,
                  completedEvents,
                  subject,
                )
              else
                _buildHistoryList(
                  subjectSessions,
                  use24HourFormat: settings.use24HourFormat,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivitiesList(
    BuildContext context,
    List<AcademicEventModel> pending,
    List<AcademicEventModel> completed,
    SubjectModel subject,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>
                      CreateEventSheet(preselectedSubjectId: subject.id),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Nueva actividad'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        if (pending.isEmpty && completed.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No hay actividades asociadas a esta asignatura.',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          )
        else ...[
          ...pending.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AcademicEventCard(event: e, subject: subject),
            ),
          ),
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Completadas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: colors.textSecondary,
                ),
              ),
            ),
            ...completed.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AcademicEventCard(event: e, subject: subject),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildHistoryList(
    List<FocusSessionModel> sessions, {
    required bool use24HourFormat,
  }) {
    if (sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No hay historial de sesiones para esta asignatura.',
            style: TextStyle(color: colors.textSecondary),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final s = sessions[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sesión de concentración completada',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            TimeUtils.formatEventDate(
                              s.completedAt,
                              includeTime: true,
                              use24Hour: use24HourFormat,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                TimeUtils.formatDurationHoursMinutes(s.durationSeconds),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
