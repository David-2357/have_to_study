import 'package:flutter/material.dart';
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

  void _handleToggleComplete() {
    final wasCompleted = widget.event.isCompleted;
    ref.read(academicEventsProvider.notifier).toggleComplete(widget.event.id);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasCompleted ? 'Actividad reabierta' : '¡Actividad completada! 🎉'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: Colors.white,
          onPressed: () {
            ref.read(academicEventsProvider.notifier).toggleComplete(widget.event.id);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final event = widget.event;
    final subject = widget.subject;
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final focusMinutes = settings.focusMinutes > 0 ? settings.focusMinutes : 25;
    final pomodoroSeconds = focusMinutes * 60;
    final targetSeconds = event.targetMinutes * 60;

    // Calcular el tiempo real dedicado a este evento específico a partir de las sesiones
    final eventSessions = sessions.where((s) => s.academicEventId == event.id).toList();
    final actualSessionsSecs = eventSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final dedicatedSeconds = actualSessionsSecs > 0
        ? actualSessionsSecs
        : (event.completedPomodoros * pomodoroSeconds);

    // Obtener la fecha de la última sesión dedicada a este evento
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
      final formattedDay = DateFormat('d MMM', 'es').format(lastDedicatedDate.toLocal());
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

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: subject.displayColor(colors.isDark), width: 6),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera: Checkbox + Badge Tipo + Tiempo restante + Icono expandir
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _handleToggleComplete,
                          child: Icon(
                            event.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: event.isCompleted
                                ? AppColors.success
                                : colors.textSecondary,
                            size: 20,
                          ),
                        ),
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
                          icon: Icons.access_time_filled_rounded,
                          variant: AppChipVariant.warning,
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
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: colors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                      widget.onToggleExpand?.call();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Título
              Text(
                event.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: event.isCompleted ? colors.textSecondary : colors.textPrimary,
                  decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: colors.textSecondary,
                  decorationThickness: 2,
                ),
              ),

              const SizedBox(height: 6),

              // Asignatura
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: subject.displayColor(colors.isDark),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    subject.code.isNotEmpty ? '${subject.name} · ${subject.code}' : subject.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Fecha y Pomodoros
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time_rounded, size: 14, color: colors.textSecondary),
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
                    icon: isGoalReached ? Icons.check_circle_rounded : Icons.timer_outlined,
                    variant: isGoalReached ? AppChipVariant.success : AppChipVariant.neutral,
                    iconSize: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    borderRadius: BorderRadius.circular(8),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              // Sección Expandida con Estadísticas y Botón Iniciar Pomodoro
              if (_isExpanded) ...[
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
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
                          ? '100% completado (Meta lograda)'
                          : '$progressPercent% completado',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isGoalReached ? AppColors.success : AppColors.primary,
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
                      isGoalReached ? AppColors.success : AppColors.primary,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 14),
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
                      val: TimeUtils.formatDurationHoursMinutes((targetSeconds - dedicatedSeconds).clamp(0, 999999)),
                      sub: isGoalReached
                          ? '¡Meta lograda!'
                          : '${((targetSeconds - dedicatedSeconds).clamp(0, 999999) / pomodoroSeconds).toStringAsFixed(1)} pomos rest.',
                    ),
                    const SizedBox(width: 8),
                    _buildMetricPill(
                      title: 'Meta',
                      val: TimeUtils.formatDurationHoursMinutes(targetSeconds),
                      sub: '~${(event.targetMinutes / focusMinutes).toStringAsFixed(1).replaceAll('.0', '')} pomos objetivo',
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: const Text(
                              '¿Eliminar actividad?',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            content: Text(
                              'Se eliminará "${event.title}". Las sesiones de estudio ya completadas se conservarán en tu historial.',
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
                        if (confirm == true && context.mounted) {
                          await ref
                              .read(academicEventsProvider.notifier)
                              .deleteEvent(event.id);
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626),
                        size: 20,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => CreateEventSheet(eventToEdit: event),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Editar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textPrimary,
                        side: BorderSide(color: colors.border),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref.read(pomodoroProvider.notifier).selectSubjectAndEvent(subject.id, event.id);
                          ref.read(pomodoroProvider.notifier).startFocus();
                          context.push('/session');
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text('Iniciar Pomodoro'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricPill({required String title, required String val, required String sub}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              val,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: TextStyle(
                fontSize: 9,
                color: colors.textSecondary,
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
