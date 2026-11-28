import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../core/providers.dart';
import '../../domain/pomodoro_models.dart';

void showSelectActivitySheet(BuildContext context, WidgetRef ref) {
  final colors = context.colors;
  final subjects = ref
      .read(subjectsProvider)
      .where((s) => !s.isArchived)
      .toList()
    ..sort((a, b) {
      if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
      return a.name.compareTo(b.name);
    });
  final events = ref.read(academicEventsProvider);
  final pomodoro = ref.read(pomodoroProvider);
  final activeSubjectId = pomodoro.activeSubjectId;
  final activeEventId = pomodoro.activeEventId;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          final accent = AppColors.primaryAdaptive(colors.isDark);
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Seleccionar asignatura o actividad',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    pomodoro.phase == PomodoroPhase.focus && !pomodoro.isIdle
                        ? 'El tiempo acumulado se guardará en la actividad actual y continuarás con los minutos restantes.'
                        : 'Vincula tu sesión a una entrega concreta o estudia libremente por asignatura.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: pomodoro.phase == PomodoroPhase.focus &&
                              !pomodoro.isIdle
                          ? accent
                          : colors.textSecondary,
                      fontWeight: pomodoro.phase == PomodoroPhase.focus &&
                              !pomodoro.isIdle
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: activeSubjectId == null
                        ? AppColors.primary
                            .withValues(alpha: colors.isDark ? 0.22 : 0.1)
                        : colors.surfaceVariant.withValues(alpha: 0.55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: activeSubjectId == null ? accent : colors.border,
                      ),
                    ),
                    child: InkWell(
                      onTap: () async {
                        await ref
                            .read(pomodoroProvider.notifier)
                            .selectSubjectAndEvent(null, null);
                        await ref
                            .read(unboundedSessionProvider.notifier)
                            .selectSubjectAndEvent(null, null);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: activeSubjectId == null
                                  ? accent
                                  : colors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Sesión libre general (sin asignatura)',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: activeSubjectId == null
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: activeSubjectId == null
                                      ? accent
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                            if (activeSubjectId == null)
                              Icon(
                                Icons.check_circle_rounded,
                                color: accent,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (subjects.isEmpty)
                    Expanded(
                      child: Center(
                        child: AppEmptyState(
                          compact: true,
                          icon: Icons.school_outlined,
                          iconColor: AppColors.primary,
                          title: 'No tienes asignaturas aún',
                          description:
                              'Crea una asignatura para organizar tus bloques de estudio por materia.',
                          actionLabel: 'Crear asignatura',
                          primaryAction: true,
                          onAction: () {
                            Navigator.pop(context);
                            context.push('/create-subject');
                          },
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: subjects.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final subject = subjects[index];
                          final subColor = subject.displayColor(colors.isDark);
                          final relatedEvents = events
                              .where(
                                (e) =>
                                    e.subjectId == subject.id && !e.isCompleted,
                              )
                              .toList();
                          final isSubjectActive = activeSubjectId == subject.id;

                          return Container(
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    isSubjectActive ? subColor : colors.border,
                                width: isSubjectActive ? 1.5 : 1.0,
                              ),
                            ),
                            child: Theme(
                              data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                initiallyExpanded: isSubjectActive,
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: subColor.withValues(
                                      alpha: colors.isDark ? 0.22 : 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    subject.iconData,
                                    color: subColor,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  subject.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  subject.isUpcoming
                                      ? 'Próximo curso · Inicia el ${TimeUtils.formatEventDate(subject.startDate!)}'
                                      : (relatedEvents.isNotEmpty
                                          ? '${relatedEvents.length} ${relatedEvents.length == 1 ? 'actividad pendiente' : 'actividades pendientes'}'
                                          : 'Sin entregas pendientes'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                children: [
                                  const Divider(
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                  ),
                                  ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 2,
                                    ),
                                    leading: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: isSubjectActive &&
                                                activeEventId == null
                                            ? subColor.withValues(alpha: 0.2)
                                            : colors.surfaceVariant,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.menu_book_rounded,
                                        size: 16,
                                        color: isSubjectActive &&
                                                activeEventId == null
                                            ? subColor
                                            : colors.textSecondary,
                                      ),
                                    ),
                                    title: Text(
                                      'Sesión libre de ${subject.name}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSubjectActive &&
                                                activeEventId == null
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                        color: isSubjectActive &&
                                                activeEventId == null
                                            ? subColor
                                            : colors.textPrimary,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Estudio general de la materia',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    trailing: isSubjectActive &&
                                            activeEventId == null
                                        ? Icon(
                                            Icons.check_circle_rounded,
                                            color: subColor,
                                            size: 20,
                                          )
                                        : null,
                                    onTap: () async {
                                      final wasFocusMidSession =
                                          pomodoro.phase ==
                                                  PomodoroPhase.focus &&
                                              !pomodoro.isIdle;
                                      await ref
                                          .read(pomodoroProvider.notifier)
                                          .selectSubjectAndEvent(
                                            subject.id,
                                            null,
                                          );
                                      await ref
                                          .read(
                                              unboundedSessionProvider.notifier)
                                          .selectSubjectAndEvent(
                                            subject.id,
                                            null,
                                          );
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      if (wasFocusMidSession &&
                                          context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Continuando en: ${subject.name}',
                                            ),
                                            duration:
                                                const Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  if (relatedEvents.isNotEmpty) ...[
                                    ...relatedEvents.map((event) {
                                      final isThisEventActive =
                                          activeEventId == event.id;
                                      return ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 2,
                                        ),
                                        leading: AppChip(
                                          label: event.type.displayName,
                                          variant: AppChipVariant.custom,
                                          customBackgroundColor: event.type
                                              .displayBackgroundColor(
                                                  colors.isDark),
                                          customForegroundColor: event.type
                                              .displayForegroundColor(
                                                  colors.isDark),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        title: Text(
                                          event.title,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isThisEventActive
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: isThisEventActive
                                                ? accent
                                                : colors.textPrimary,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Meta: ${TimeUtils.formatDurationHoursMinutes(event.targetMinutes * 60)} · ${TimeUtils.formatEventDate(event.dueAt)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                        trailing: isThisEventActive
                                            ? Icon(
                                                Icons.check_circle_rounded,
                                                color: accent,
                                                size: 20,
                                              )
                                            : null,
                                        onTap: () async {
                                          final wasFocusMidSession =
                                              pomodoro.phase ==
                                                      PomodoroPhase.focus &&
                                                  !pomodoro.isIdle;
                                          await ref
                                              .read(pomodoroProvider.notifier)
                                              .selectSubjectAndEvent(
                                                subject.id,
                                                event.id,
                                              );
                                          await ref
                                              .read(unboundedSessionProvider
                                                  .notifier)
                                              .selectSubjectAndEvent(
                                                subject.id,
                                                event.id,
                                              );
                                          if (ctx.mounted) Navigator.pop(ctx);
                                          if (wasFocusMidSession &&
                                              context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Continuando en: ${event.title}',
                                                ),
                                                duration:
                                                    const Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        },
                                      );
                                    }),
                                  ],
                                  const SizedBox(height: 6),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
