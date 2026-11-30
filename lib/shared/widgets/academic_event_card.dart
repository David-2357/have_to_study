import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_color_theme.dart';
import '../utils/time_utils.dart';
import '../../core/providers.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../features/academic_events/presentation/create_event_sheet.dart';
import 'app_chip.dart';

class AcademicEventCard extends ConsumerStatefulWidget {
  final AcademicEventModel event;
  final SubjectModel subject;
  final bool initialExpanded;
  final VoidCallback? onToggleExpand;

  const AcademicEventCard({
    super.key,
    required this.event,
    required this.subject,
    this.initialExpanded = false,
    this.onToggleExpand,
  });

  @override
  ConsumerState<AcademicEventCard> createState() => _AcademicEventCardState();
}

class _AcademicEventCardState extends ConsumerState<AcademicEventCard> {
  AppColorTheme get colors => context.colors;
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  void didUpdateWidget(covariant AcademicEventCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialExpanded != widget.initialExpanded) {
      _isExpanded = widget.initialExpanded;
    }
  }

  void _toggleExpand() {
    HapticFeedback.selectionClick();
    setState(() {
      _isExpanded = !_isExpanded;
    });
    widget.onToggleExpand?.call();
  }

  void _handleToggleComplete() {
    HapticFeedback.lightImpact();
    final wasCompleted = widget.event.isCompleted;
    ref.read(academicEventsProvider.notifier).toggleComplete(widget.event.id);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasCompleted ? 'Actividad reabierta' : 'Actividad completada',
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            ref
                .read(academicEventsProvider.notifier)
                .toggleComplete(widget.event.id);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final event = widget.event;
    final subject = widget.subject;
    final subColor = subject.displayColor(colors.isDark);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final focusMinutes = settings.focusMinutes > 0 ? settings.focusMinutes : 25;
    final pomodoroSeconds = focusMinutes * 60;
    final targetSeconds = event.targetMinutes * 60;

    final eventSessions =
        sessions.where((s) => s.academicEventId == event.id).toList();
    final actualSessionsSecs =
        eventSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final dedicatedSeconds = actualSessionsSecs > 0
        ? actualSessionsSecs
        : (event.completedPomodoros * pomodoroSeconds);

    DateTime? lastDedicatedDate;
    if (eventSessions.isNotEmpty) {
      lastDedicatedDate = eventSessions
          .map((s) => s.completedAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);
    }

    final String lastSessionDateStr;
    final String lastSessionSubStr;
    if (lastDedicatedDate != null) {
      lastSessionDateStr = TimeUtils.formatRelativeDate(lastDedicatedDate);
      final formattedDay =
          DateFormat('d MMM', 'es').format(lastDedicatedDate.toLocal());
      if (lastSessionDateStr == formattedDay) {
        lastSessionSubStr = TimeUtils.formatTime(
          lastDedicatedDate,
          use24Hour: settings.use24HourFormat,
        );
      } else {
        lastSessionSubStr = formattedDay;
      }
    } else {
      lastSessionDateStr = 'Nunca';
      lastSessionSubStr = 'Sin sesiones';
    }

    final progress = targetSeconds > 0
        ? (dedicatedSeconds / targetSeconds).clamp(0.0, 1.0)
        : (event.isCompleted ? 1.0 : 0.0);
    final progressPercent = (progress * 100).round();
    final isGoalReached = targetSeconds > 0 && dedicatedSeconds >= targetSeconds;

    final now = DateTime.now();
    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isOverdue = !event.isCompleted && event.dueAt.isBefore(now);
    final isDueSoon = !event.isCompleted && daysUntil >= 0 && daysUntil <= 2;

    final AppChipVariant dueChipVariant = event.isCompleted
        ? AppChipVariant.neutral
        : (isOverdue
            ? AppChipVariant.error
            : (isDueSoon ? AppChipVariant.warning : AppChipVariant.neutral));

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _toggleExpand,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    checked: event.isCompleted,
                    button: true,
                    label: event.isCompleted
                        ? 'Reabrir actividad ${event.title}'
                        : 'Marcar actividad ${event.title} como completada',
                    child: Tooltip(
                      message: event.isCompleted
                          ? 'Marcar como pendiente'
                          : 'Marcar como completada',
                      child: InkResponse(
                        onTap: subject.isActive ? _handleToggleComplete : null,
                        radius: 22,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            event.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: event.isCompleted
                                ? (colors.isDark
                                    ? AppColors.successOnDark
                                    : AppColors.success)
                                : colors.textSecondary,
                            size: 22,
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
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AppChip(
                              label: event.type.shortTag,
                              variant: AppChipVariant.custom,
                              customBackgroundColor:
                                  event.type.displayBackgroundColor(colors.isDark),
                              customForegroundColor:
                                  event.type.displayForegroundColor(colors.isDark),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            AppChip(
                              label: TimeUtils.formatRelativeDate(event.dueAt),
                              icon: isOverdue
                                  ? Icons.error_outline_rounded
                                  : Icons.schedule_rounded,
                              variant: dueChipVariant,
                              iconSize: 11,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            if (event.isPriority)
                              AppChip(
                                label: 'PRIORITARIO',
                                icon: Icons.star_rounded,
                                variant: AppChipVariant.warning,
                                iconSize: 12,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                textStyle: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            if (event.academicWeight > 0)
                              AppChip(
                                label: '${event.academicWeight}% nota',
                                variant: AppChipVariant.teal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                textStyle: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          event.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: event.isCompleted
                                ? colors.textSecondary
                                : colors.textPrimary,
                            decoration: event.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: colors.textSecondary,
                            decorationThickness: 2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: subColor.withValues(
                                  alpha: colors.isDark ? 0.22 : 0.14,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Icon(
                                subject.iconData,
                                size: 11,
                                color: subColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                subject.code.isNotEmpty
                                    ? '${subject.name} · ${subject.code}'
                                    : subject.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_outlined,
                                  size: 14,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  TimeUtils.formatEventDate(
                                    event.dueAt,
                                    includeTime: event.hasDueTime,
                                    use24Hour: settings.use24HourFormat,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            AppChip(
                              label: isGoalReached
                                  ? '${TimeUtils.formatDurationHoursMinutes(targetSeconds)} logrados'
                                  : (dedicatedSeconds > 0
                                      ? '${TimeUtils.formatDurationHoursMinutes(dedicatedSeconds)} / ${TimeUtils.formatDurationHoursMinutes(targetSeconds)}'
                                      : 'Meta: ${TimeUtils.formatDurationHoursMinutes(targetSeconds)}'),
                              icon: isGoalReached
                                  ? Icons.check_circle_rounded
                                  : Icons.timer_outlined,
                              variant: isGoalReached
                                  ? AppChipVariant.success
                                  : AppChipVariant.neutral,
                              iconSize: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _isExpanded ? 'Contraer detalles' : 'Ver detalles',
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    icon: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: colors.textSecondary,
                    ),
                    onPressed: _toggleExpand,
                  ),
                ],
              ),
              AnimatedSize(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _isExpanded
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 4, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            if (event.description.trim().isNotEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.surfaceVariant.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.notes_rounded,
                                      size: 16,
                                      color: colors.textSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        event.description.trim(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.4,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Progreso de preparación',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                Text(
                                  isGoalReached
                                      ? '100% completado'
                                      : '$progressPercent% completado',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isGoalReached
                                        ? (colors.isDark
                                            ? AppColors.successOnDark
                                            : AppColors.success)
                                        : AppColors.primaryAdaptive(colors.isDark),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor: colors.surfaceVariant,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isGoalReached
                                      ? AppColors.success
                                      : AppColors.primaryAdaptive(colors.isDark),
                                ),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _buildMetricPill(
                                  title: 'Último día',
                                  val: lastSessionDateStr,
                                  sub: lastSessionSubStr,
                                ),
                                const SizedBox(width: 8),
                                _buildMetricPill(
                                  title: 'Restante',
                                  val: TimeUtils.formatDurationHoursMinutes(
                                    (targetSeconds - dedicatedSeconds)
                                        .clamp(0, 999999),
                                  ),
                                  sub: isGoalReached
                                      ? 'Meta lograda'
                                      : '${((targetSeconds - dedicatedSeconds).clamp(0, 999999) / pomodoroSeconds).toStringAsFixed(1)} pomos',
                                ),
                                const SizedBox(width: 8),
                                _buildMetricPill(
                                  title: 'Meta',
                                  val: TimeUtils.formatDurationHoursMinutes(
                                    targetSeconds,
                                  ),
                                  sub:
                                      '~${(event.targetMinutes / focusMinutes).toStringAsFixed(1).replaceAll('.0', '')} pomos',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Eliminar actividad',
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('¿Eliminar actividad?'),
                                        content: Text(
                                          'Se eliminará "${event.title}". Las sesiones de estudio ya completadas se conservarán en tu historial.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: const Text('Cancelar'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.danger,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: const Text('Eliminar'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true && context.mounted) {
                                      await ref
                                          .read(academicEventsProvider.notifier)
                                          .deleteEvent(event.id);
                                    }
                                  },
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colors.isDark
                                        ? AppColors.dangerOnDark
                                        : AppColors.danger,
                                    size: 20,
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: subject.isActive
                                      ? () {
                                          showModalBottomSheet(
                                            context: context,
                                            isScrollControlled: true,
                                            useSafeArea: true,
                                            backgroundColor: Colors.transparent,
                                            builder: (context) =>
                                                CreateEventSheet(
                                              eventToEdit: event,
                                            ),
                                          );
                                        }
                                      : null,
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Editar'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colors.textPrimary,
                                    side: BorderSide(color: colors.border),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: subject.isActive
                                        ? () {
                                            ref
                                                .read(pomodoroProvider.notifier)
                                                .selectSubjectAndEvent(
                                                  subject.id,
                                                  event.id,
                                                );
                                            ref
                                                .read(pomodoroProvider.notifier)
                                                .startFocus();
                                            context.push('/session');
                                          }
                                        : null,
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 20,
                                    ),
                                    label: Text(
                                      subject.isPassed
                                          ? 'Aprobada'
                                          : (!subject.isActive
                                              ? 'No disponible'
                                              : 'Estudiar'),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricPill({
    required String title,
    required String val,
    required String sub,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              val,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: TextStyle(
                fontSize: 10,
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
