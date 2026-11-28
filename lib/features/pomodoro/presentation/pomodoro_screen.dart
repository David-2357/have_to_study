import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../core/providers.dart';
import '../domain/pomodoro_models.dart';
import '../../subjects/domain/subject_model.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../academic_events/presentation/create_event_sheet.dart';
import 'widgets/select_activity_sheet.dart';

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  AppColorTheme get colors => context.colors;
  int _visibleEventsCount = 3;

  @override
  Widget build(BuildContext context) {
    final pomodoro = ref.watch(pomodoroProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    SubjectModel? currentSubject;
    if (pomodoro.activeSubjectId != null) {
      currentSubject = subjects
          .where((s) => s.id == pomodoro.activeSubjectId && s.isActive)
          .firstOrNull;
    }

    AcademicEventModel? currentEvent;
    if (pomodoro.activeEventId != null) {
      currentEvent =
          events.where((e) => e.id == pomodoro.activeEventId).firstOrNull;
    }

    final now = DateTime.now();
    final todaySessions = sessions.where((s) {
      final local = s.completedAt.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).toList();

    final todayBlocks = todaySessions.length;
    final todaySeconds =
        todaySessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final dailyTargetSeconds = settings.dailyGoalHours * 3600;
    final goalPercent = dailyTargetSeconds > 0
        ? ((todaySeconds / dailyTargetSeconds) * 100).clamp(0, 100).round()
        : 100;

    final pendingEvents = events.where((e) {
      if (e.isCompleted) return false;
      final sub = subjects.where((s) => s.id == e.subjectId).firstOrNull;
      return sub != null && sub.isActive;
    }).toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(subtitle: 'Panel principal'),
                const SizedBox(height: 8),

                _buildPomodoroMiniCard(
                  context: context,
                  ref: ref,
                  pomodoro: pomodoro,
                  currentSubject: currentSubject,
                  currentEvent: currentEvent,
                ),

                const SizedBox(height: 24),

                _buildDailyStatsSection(
                  todayBlocks: todayBlocks,
                  todaySeconds: todaySeconds,
                  goalPercent: goalPercent,
                ),

                const SizedBox(height: 24),

                _buildUpcomingTasksSection(
                  context: context,
                  ref: ref,
                  pendingEvents: pendingEvents,
                  subjects: subjects,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPomodoroMiniCard({
    required BuildContext context,
    required WidgetRef ref,
    required PomodoroStateModel pomodoro,
    required SubjectModel? currentSubject,
    required AcademicEventModel? currentEvent,
  }) {
    final subjectColor = currentSubject?.displayColor(colors.isDark) ??
        AppColors.primaryAdaptive(colors.isDark);
    final progress = pomodoro.totalSeconds > 0
        ? (pomodoro.remainingSeconds / pomodoro.totalSeconds).clamp(0.0, 1.0)
        : 1.0;

    final statusLabel = pomodoro.isRunning
        ? pomodoro.phase.label.toUpperCase()
        : (pomodoro.isPaused ? 'EN PAUSA' : 'LISTO PARA INICIAR');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: pomodoro.isRunning
                ? pomodoro.phase.color.withValues(alpha: 0.65)
                : colors.border,
            width: pomodoro.isRunning ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/session'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: pomodoro.phase
                              .displayBackgroundColor(colors.isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: pomodoro.phase
                                    .displayForegroundColor(colors.isDark),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: pomodoro.phase
                                      .displayForegroundColor(colors.isDark),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              pomodoro.phase == PomodoroPhase.longBreak
                                  ? '· Descanso largo'
                                  : '· Ciclo ${pomodoro.currentCycle}/${pomodoro.cyclesBeforeLongBreak}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: pomodoro.phase
                                    .displayForegroundColor(colors.isDark)
                                    .withValues(alpha: 0.85),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: () => showSelectActivitySheet(context, ref),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swap_vert_rounded,
                                size: 15,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Cambiar',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: subjectColor.withValues(
                          alpha: colors.isDark ? 0.2 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        currentSubject?.iconData ?? Icons.school_rounded,
                        color: subjectColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((currentSubject?.code.isNotEmpty ?? false) ||
                              currentEvent != null) ...[
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (currentSubject?.code.isNotEmpty ?? false)
                                  AppChip(
                                    label: currentSubject!.code,
                                    variant: AppChipVariant.info,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                if (currentEvent != null)
                                  AppChip(
                                    label: currentEvent.type.shortTag,
                                    variant: AppChipVariant.custom,
                                    customBackgroundColor: currentEvent.type
                                        .displayBackgroundColor(colors.isDark),
                                    customForegroundColor: currentEvent.type
                                        .displayForegroundColor(colors.isDark),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    textStyle: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            currentEvent?.title ??
                                currentSubject?.name ??
                                'Sesión libre de estudio',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (currentEvent != null &&
                              currentSubject != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              currentSubject.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 4,
                              backgroundColor:
                                  pomodoro.phase.color.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                pomodoro.phase.color,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                            Icon(
                              pomodoro.isRunning
                                  ? (pomodoro.phase == PomodoroPhase.focus
                                      ? Icons.local_fire_department_rounded
                                      : Icons.self_improvement_rounded)
                                  : (pomodoro.isPaused
                                      ? Icons.pause_rounded
                                      : Icons.timer_outlined),
                              size: 16,
                              color: pomodoro.phase.color,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              TimeUtils.formatSecondsToMinutesSeconds(
                                pomodoro.remainingSeconds,
                              ),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: colors.textPrimary,
                                letterSpacing: -0.6,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              pomodoro.isRunning
                                  ? 'En marcha · Toca para abrir'
                                  : (pomodoro.isPaused
                                      ? 'En pausa · Toca para abrir'
                                      : 'Toca para pantalla completa'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: pomodoro.isRunning
                                    ? pomodoro.phase
                                        .displayForegroundColor(colors.isDark)
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: pomodoro.isRunning
                            ? 'Pausar temporizador'
                            : (pomodoro.isPaused
                                ? 'Reanudar temporizador'
                                : 'Iniciar enfoque'),
                        child: Material(
                          color: pomodoro.phase.color,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              if (pomodoro.isRunning) {
                                ref.read(pomodoroProvider.notifier).pause();
                              } else if (pomodoro.isPaused) {
                                ref
                                    .read(unboundedSessionProvider.notifier)
                                    .pause();
                                ref.read(pomodoroProvider.notifier).resume();
                              } else {
                                ref
                                    .read(unboundedSessionProvider.notifier)
                                    .pause();
                                ref.read(pomodoroProvider.notifier).startFocus();
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 42,
                                minWidth: 96,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      pomodoro.isRunning
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      pomodoro.isRunning
                                          ? 'Pausar'
                                          : (pomodoro.isPaused
                                              ? 'Reanudar'
                                              : 'Iniciar'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingTasksSection({
    required BuildContext context,
    required WidgetRef ref,
    required List<AcademicEventModel> pendingEvents,
    required List<SubjectModel> subjects,
  }) {
    final visibleEvents = pendingEvents.take(_visibleEventsCount).toList();
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Próximas actividades',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (pendingEvents.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      AppChip(
                        label: '${pendingEvents.length}',
                        variant: AppChipVariant.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => _openCreateEventSheet(context),
                icon: Icon(Icons.add_rounded, size: 18, color: accent),
                label: Text(
                  'Añadir',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (pendingEvents.isEmpty)
            AppEmptyState(
              compact: true,
              icon: Icons.task_alt_rounded,
              iconColor: AppColors.teal,
              title: '¡Estás al día!',
              description:
                  'No tienes entregas ni exámenes pendientes por ahora.',
              actionLabel: 'Crear actividad',
              onAction: () => _openCreateEventSheet(context),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleEvents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final event = visibleEvents[index];
                final subject =
                    subjects.where((s) => s.id == event.subjectId).firstOrNull;
                return _buildTaskCard(
                  context: context,
                  ref: ref,
                  event: event,
                  subject: subject,
                );
              },
            ),
            if (pendingEvents.length > _visibleEventsCount) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _visibleEventsCount += 3;
                    });
                  },
                  icon: const Icon(Icons.expand_more_rounded, size: 20),
                  label: Text(
                    'Ver más (${pendingEvents.length - _visibleEventsCount} restantes)',
                  ),
                ),
              ),
            ] else if (_visibleEventsCount > 3 && pendingEvents.length > 3) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _visibleEventsCount = 3;
                    });
                  },
                  icon: const Icon(Icons.expand_less_rounded, size: 20),
                  label: const Text('Mostrar menos'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTaskCard({
    required BuildContext context,
    required WidgetRef ref,
    required AcademicEventModel event,
    required SubjectModel? subject,
  }) {
    final now = DateTime.now();
    final use24Hour = ref.watch(settingsProvider).use24HourFormat;
    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isDueSoon =
        daysUntil >= 0 && daysUntil <= 2 && event.dueAt.isAfter(now);
    final isOverdue = event.dueAt.isBefore(now);
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CreateEventSheet(eventToEdit: event),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: 'Marcar "${event.title}" como completada',
                child: Tooltip(
                  message: 'Completar actividad',
                  child: InkResponse(
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final wasCompleted = event.isCompleted;
                      await ref
                          .read(academicEventsProvider.notifier)
                          .toggleComplete(event.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              wasCompleted
                                  ? 'Actividad reabierta'
                                  : '"${event.title}" completada',
                            ),
                            duration: const Duration(seconds: 4),
                            action: SnackBarAction(
                              label: 'Deshacer',
                              onPressed: () {
                                ref
                                    .read(academicEventsProvider.notifier)
                                    .toggleComplete(event.id);
                              },
                            ),
                          ),
                        );
                      }
                    },
                    radius: 22,
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Center(
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.textMuted,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        AppChip(
                          label: event.type.shortTag,
                          variant: AppChipVariant.custom,
                          customBackgroundColor: event.type
                              .displayBackgroundColor(colors.isDark),
                          customForegroundColor: event.type
                              .displayForegroundColor(colors.isDark),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          textStyle: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (subject != null)
                          AppChip(
                            label: subject.name,
                            variant: AppChipVariant.custom,
                            customBackgroundColor: subject
                                .displayColor(colors.isDark)
                                .withValues(alpha: colors.isDark ? 0.22 : 0.12),
                            customForegroundColor:
                                subject.displayColor(colors.isDark),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            textStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: isOverdue
                                  ? accent
                                  : (isDueSoon
                                      ? (colors.isDark
                                          ? AppColors.warningOnDark
                                          : AppColors.warning)
                                      : colors.textSecondary),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              TimeUtils.formatRelativeDate(event.dueAt),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isDueSoon || isOverdue
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isOverdue
                                    ? accent
                                    : (isDueSoon
                                        ? (colors.isDark
                                            ? AppColors.warningOnDark
                                            : AppColors.warning)
                                        : colors.textSecondary),
                              ),
                            ),
                            if (event.hasDueTime) ...[
                              const SizedBox(width: 4),
                              Text(
                                '· ${TimeUtils.formatTime(event.dueAt, use24Hour: use24Hour)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '· Meta: ${TimeUtils.formatDurationHoursMinutes(event.targetMinutes * 60)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Estudiar "${event.title}" con Pomodoro',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.isDark
                        ? AppColors.primary.withValues(alpha: 0.22)
                        : AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: accent,
                    size: 18,
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ref
                      .read(pomodoroProvider.notifier)
                      .selectSubjectAndEvent(event.subjectId, event.id);
                  context.push('/session');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyStatsSection({
    required int todayBlocks,
    required int todaySeconds,
    required int goalPercent,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actividad de hoy',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatCard(
                  isExpanded: true,
                  title: 'BLOQUES HOY',
                  value: '$todayBlocks bloques',
                  valueWidget: RichText(
                    text: TextSpan(
                      text: '$todayBlocks ',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      children: [
                        TextSpan(
                          text: todayBlocks == 1 ? 'bloque' : 'bloques',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.primary,
                  progress: goalPercent / 100.0,
                  subtitle: '$goalPercent% de tu meta diaria',
                  subtitleColor:
                      colors.isDark ? AppColors.tealOnDark : AppColors.teal,
                ),
                const SizedBox(width: 12),
                StatCard(
                  isExpanded: true,
                  title: 'TIEMPO DE HOY',
                  value: TimeUtils.formatDurationHoursMinutes(todaySeconds),
                  icon: Icons.access_time_rounded,
                  iconColor: AppColors.info,
                  progress: goalPercent / 100.0,
                  progressColor: AppColors.info,
                  subtitle: todaySeconds > 0 ? 'Tiempo concentrado' : 'Sin sesiones hoy',
                  subtitleColor: todaySeconds > 0
                      ? (colors.isDark ? AppColors.tealOnDark : AppColors.teal)
                      : colors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateEventSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateEventSheet(),
    );
  }
}
