import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/l10n.dart';
import '../../../academic_events/domain/academic_event_model.dart';
import '../../../academic_events/presentation/create_event_sheet.dart';
import '../../domain/pomodoro_models.dart';

void showSelectActivitySheet(BuildContext context, WidgetRef ref) {
  final colors = context.colors;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => _SelectActivitySheetContent(parentContext: context),
  );
}

class _SelectActivitySheetContent extends ConsumerWidget {
  final BuildContext parentContext;

  const _SelectActivitySheetContent({required this.parentContext});

  Future<void> _openCreateActivity(
    BuildContext sheetContext,
    WidgetRef ref, {
    String? preselectedSubjectId,
  }) async {
    final pomodoro = ref.read(pomodoroProvider);
    final wasFocusMidSession =
        pomodoro.phase == PomodoroPhase.focus && !pomodoro.isIdle;

    final created = await showModalBottomSheet<AcademicEventModel>(
      context: sheetContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateEventSheet(
        preselectedSubjectId: preselectedSubjectId,
      ),
    );

    if (created == null) return;

    await ref
        .read(pomodoroProvider.notifier)
        .selectSubjectAndEvent(created.subjectId, created.id);
    await ref
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(created.subjectId, created.id);

    if (sheetContext.mounted) {
      Navigator.pop(sheetContext);
    }
    if (parentContext.mounted) {
      final l10n = parentContext.l10n;
      ScaffoldMessenger.of(parentContext)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasFocusMidSession
                  ? l10n.selectActivityContinuingIn(created.title)
                  : l10n.selectActivityCreatedLinked(created.title),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final subjects = ref
        .watch(subjectsProvider)
        .where((s) => s.isActive)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final events = ref.watch(academicEventsProvider);
    final pomodoro = ref.watch(pomodoroProvider);
    final unbounded = ref.watch(unboundedSessionProvider);
    final isUnboundedActive = unbounded.isRunning
        ? true
        : (pomodoro.isRunning
            ? false
            : unbounded.selectedMode == ActiveSessionMode.unbounded);
    final activeSubjectId = isUnboundedActive
        ? (unbounded.activeSubjectId ?? pomodoro.activeSubjectId)
        : pomodoro.activeSubjectId;
    final activeEventId = isUnboundedActive
        ? (unbounded.activeEventId ?? pomodoro.activeEventId)
        : pomodoro.activeEventId;
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (sheetContext, scrollController) {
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
                        l10n.selectActivityTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  pomodoro.phase == PomodoroPhase.focus && !pomodoro.isIdle
                      ? l10n.selectActivityMidSessionHint
                      : l10n.selectActivityIdleHint,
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
                if (subjects.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openCreateActivity(
                        sheetContext,
                        ref,
                        preselectedSubjectId: activeSubjectId,
                      ),
                      icon: Icon(Icons.add_rounded, size: 18, color: accent),
                      label: Text(
                        l10n.selectActivityNewActivity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: BorderSide(color: accent.withValues(alpha: 0.55)),
                        backgroundColor: AppColors.primary.withValues(
                          alpha: colors.isDark ? 0.14 : 0.06,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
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
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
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
                              l10n.selectActivityFreeGeneral,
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
                        title: l10n.selectActivityNoSubjectsTitle,
                        description: l10n.selectActivityNoSubjectsDesc,
                        actionLabel: l10n.selectActivityCreateSubject,
                        primaryAction: true,
                        onAction: () {
                          Navigator.pop(sheetContext);
                          parentContext.push('/create-subject');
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

                        return Material(
                          color: colors.surface,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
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
                                    ? l10n.selectActivityUpcomingStarts(
                                        TimeUtils.formatEventDate(
                                          subject.startDate!,
                                          locale: l10n.localeName,
                                        ),
                                      )
                                    : (relatedEvents.isNotEmpty
                                        ? l10n.selectActivityPendingCount(
                                            relatedEvents.length,
                                          )
                                        : l10n.selectActivityNoPending),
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
                                    l10n.selectActivityFreeSubject(subject.name),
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
                                    l10n.selectActivityGeneralOption,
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
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    if (wasFocusMidSession &&
                                        parentContext.mounted) {
                                      ScaffoldMessenger.of(parentContext)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.selectActivityContinuingIn(
                                              subject.name,
                                            ),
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
                                        label: event.type
                                            .localizedDisplayName(l10n),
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
                                        event.hasGoal
                                            ? '${l10n.eventCardGoalTitle}: ${TimeUtils.formatDurationHoursMinutes(event.targetMinutes * 60)} · ${TimeUtils.formatEventDate(event.dueAt, locale: l10n.localeName)}'
                                            : TimeUtils.formatEventDate(
                                                event.dueAt,
                                                locale: l10n.localeName,
                                              ),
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
                                        if (sheetContext.mounted) {
                                          Navigator.pop(sheetContext);
                                        }
                                        if (wasFocusMidSession &&
                                            parentContext.mounted) {
                                          ScaffoldMessenger.of(parentContext)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.selectActivityContinuingIn(
                                                  event.title,
                                                ),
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
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 0,
                                  ),
                                  leading: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: subColor.withValues(
                                        alpha: colors.isDark ? 0.18 : 0.12,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                      color: subColor,
                                    ),
                                  ),
                                  title: Text(
                                    '${l10n.selectActivityNewActivity} · ${subject.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: subColor,
                                    ),
                                  ),
                                  onTap: () => _openCreateActivity(
                                    sheetContext,
                                    ref,
                                    preselectedSubjectId: subject.id,
                                  ),
                                ),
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
  }
}
