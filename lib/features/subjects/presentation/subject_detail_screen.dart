import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/academic_event_card.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/subject_status.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../academic_events/presentation/create_event_sheet.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../../pomodoro/presentation/widgets/edit_session_sheet.dart';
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
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.subjectDetailDeleteTitle),
        content: Text(l10n.subjectDetailDeleteBody(subject.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.commonDelete),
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
    final l10n = context.l10n;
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
            tooltip: l10n.commonBack,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/studies'),
          ),
          title: Text(l10n.subjectDetailFallbackTitle),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AppEmptyState(
              icon: Icons.menu_book_outlined,
              title: l10n.subjectDetailNotAvailable,
              description: l10n.subjectDetailNoLongerExists,
              actionLabel: l10n.subjectDetailBackToStudies,
              onAction: () => context.go('/studies'),
            ),
          ),
        ),
      );
    }

    final status = subject.status;
    final subColor = status == SubjectStatus.inactive
        ? colors.textMuted
        : subject.displayColor(colors.isDark);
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
    final enableWeeklyGoal = settings.enableSubjectWeeklyGoal;
    final weeklyGoalSeconds = subject.weeklyGoalMinutes * 60;
    final double? weeklyGoalProgress =
        (enableWeeklyGoal && weeklyGoalSeconds > 0)
            ? (weekStudySeconds / weeklyGoalSeconds).clamp(0.0, 1.0)
            : null;

    final String pomoSub = subject.lastStudiedAt != null
        ? l10n.subjectDetailLastLabel(
            TimeUtils.formatRelativeDate(subject.lastStudiedAt!, l10n: l10n),
          )
        : l10n.subjectDetailNoSessionsYet;

    final nextExam =
        pendingEvents.where((e) => e.type == EventType.exam).firstOrNull;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/studies'),
        ),
        title: Text(subject.name),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: colors.textPrimary),
            tooltip: l10n.subjectDetailEditTooltip,
            onPressed: () {
              context.push('/create-subject?id=${subject.id}');
            },
          ),
          if (subject.isActive)
            IconButton(
              icon: Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.primaryAdaptive(colors.isDark),
              ),
              tooltip: l10n.studiesNewActivity,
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
            tooltip: l10n.subjectDetailMoreOptions,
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
                            ? l10n.studiesReactivatedActiveSnackbar(
                                subject.name,
                              )
                            : l10n.subjectDetailMarkedPassed(subject.name),
                      ),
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
                            ? l10n.studiesReactivatedSnackbar(subject.name)
                            : l10n.subjectDetailArchived,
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
                          : SubjectStatus.passed.icon,
                      size: 18,
                      color: SubjectStatus.passed.accent(colors),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      subject.isPassed
                          ? l10n.subjectDetailUnmarkPassed
                          : l10n.subjectDetailMarkPassed,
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
                          ? Icons.play_circle_outline_rounded
                          : Icons.pause_circle_outline_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      subject.isArchived
                          ? l10n.subjectDetailUnarchive
                          : l10n.subjectDetailArchive,
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: colors.isDark
                          ? AppColors.dangerOnDark
                          : AppColors.danger,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.subjectDetailDeleteSubject,
                      style: TextStyle(
                        color: colors.isDark
                            ? AppColors.dangerOnDark
                            : AppColors.danger,
                      ),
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: subColor.withValues(
                                alpha: colors.isDark ? 0.22 : 0.14,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              subject.iconData,
                              color: subColor,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (subject.code.isNotEmpty)
                                      AppChip(
                                        label: subject.code,
                                        variant: AppChipVariant.info,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    AppChip(
                                      label: subject.isAnnual
                                          ? l10n.studiesModalityAnnual
                                          : l10n.studiesModalitySemester,
                                      variant: AppChipVariant.neutral,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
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
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              subject.startDate != null &&
                                      subject.endDate != null
                                  ? '${TimeUtils.formatEventDate(subject.startDate!, locale: l10n.localeName)} – ${TimeUtils.formatEventDate(subject.endDate!, locale: l10n.localeName)}'
                                  : (subject.endDate != null
                                      ? l10n.subjectDetailEndsOn(
                                          TimeUtils.formatEventDate(
                                            subject.endDate!,
                                            locale: l10n.localeName,
                                          ),
                                        )
                                      : (subject.startDate != null
                                          ? l10n.subjectDetailStartsOn(
                                              TimeUtils.formatEventDate(
                                                subject.startDate!,
                                                locale: l10n.localeName,
                                              ),
                                            )
                                          : (subject.lastStudiedAt != null
                                              ? l10n.subjectDetailLastLabel(
                                                  TimeUtils.formatRelativeDate(
                                                    subject.lastStudiedAt!,
                                                    l10n: l10n,
                                                  ),
                                                )
                                              : l10n.subjectDetailNoSessionsYet))),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Semantics(
                            button: true,
                            label:
                                '${l10n.subjectStatusSheetTitle}: ${status.label(l10n, subject)}',
                            child: AppChip(
                              variant: status.chipVariant,
                              icon: status.icon,
                              iconSize: 13,
                              padding: const EdgeInsets.fromLTRB(9, 4, 6, 4),
                              borderRadius: BorderRadius.circular(9),
                              onTap: () => _openStatusSheet(context, subject),
                              content: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      status.label(l10n, subject),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: status.accent(colors),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 15,
                                    color: status.accent(colors),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StatCard(
                        isExpanded: true,
                        padding: const EdgeInsets.all(12),
                        borderRadius: 14,
                        valueFontSize: 16,
                        title: l10n.subjectDetailCardDedicated,
                        value: TimeUtils.formatDurationHoursMinutes(
                          subject.totalStudySeconds,
                        ),
                        subtitle: (subject.isActive && enableWeeklyGoal)
                            ? l10n.subjectDetailWeekGoalSub(
                                TimeUtils.formatDurationHoursMinutes(
                                  weekStudySeconds,
                                ),
                                TimeUtils.formatDurationHoursMinutes(
                                  weeklyGoalSeconds,
                                ),
                              )
                            : l10n.subjectDetailTotalSessionsSub(
                                subjectSessions.length,
                              ),
                        icon: Icons.access_time_rounded,
                        iconColor: AppColors.info,
                        progress: (subject.isActive && enableWeeklyGoal)
                            ? weeklyGoalProgress
                            : null,
                        progressColor: AppColors.info,
                      ),
                      const SizedBox(width: 10),
                      StatCard(
                        isExpanded: true,
                        padding: const EdgeInsets.all(12),
                        borderRadius: 14,
                        valueFontSize: 16,
                        title: l10n.subjectDetailCardPomodoros,
                        value: '${subject.completedPomodoros}',
                        subtitle: pomoSub,
                        icon: Icons.hourglass_empty_rounded,
                        iconColor: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      if (subject.isActive)
                        StatCard(
                          isExpanded: true,
                          padding: const EdgeInsets.all(12),
                          borderRadius: 14,
                          valueFontSize: 16,
                          title: l10n.subjectDetailCardPending,
                          value: '${pendingEvents.length}',
                          subtitle: l10n.subjectDetailActivityCountSub(
                            pendingEvents.length,
                          ),
                          icon: Icons.assignment_outlined,
                          iconColor: AppColors.purple,
                        )
                      else
                        StatCard(
                          isExpanded: true,
                          padding: const EdgeInsets.all(12),
                          borderRadius: 14,
                          valueFontSize: 16,
                          title: l10n.subjectDetailCardCompleted,
                          value: '${completedEvents.length}',
                          subtitle: subjectEvents.isEmpty
                              ? l10n.subjectDetailNoActivitiesSub
                              : l10n.subjectDetailOfDeliverablesSub(
                                  subjectEvents.length,
                                ),
                          icon: Icons.task_alt_rounded,
                          iconColor: AppColors.teal,
                          progress: subjectEvents.isNotEmpty
                              ? (completedEvents.length / subjectEvents.length)
                                  .clamp(0.0, 1.0)
                              : null,
                          progressColor: AppColors.teal,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                if (!subject.isActive)
                  _buildReadOnlyBanner(context, subject)
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        final relatedEvent = pendingEvents.isNotEmpty
                            ? pendingEvents.first.id
                            : null;
                        ref
                            .read(pomodoroProvider.notifier)
                            .selectSubjectAndEvent(subject.id, relatedEvent);
                        ref.read(pomodoroProvider.notifier).startFocus();
                        context.push('/session');
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: Text(
                        l10n.subjectDetailStudyCta(
                          subject.name,
                          settings.focusMinutes,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                if (subject.isActive && nextExam != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                AppChip(
                                  label: l10n.subjectDetailNextExamBadge,
                                  icon: Icons.flag_rounded,
                                  variant: AppChipVariant.error,
                                  iconSize: 12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(6),
                                  ),
                                ),
                                if (nextExam.academicWeight > 0)
                                  Text(
                                    l10n.subjectDetailAcademicWeight(
                                      nextExam.academicWeight,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            AppChip(
                              label: TimeUtils.formatRelativeDate(
                                nextExam.dueAt,
                                l10n: l10n,
                              ),
                              variant: AppChipVariant.primary,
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
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                TimeUtils.formatEventDate(
                                  nextExam.dueAt,
                                  includeTime: nextExam.hasDueTime,
                                  use24Hour: settings.use24HourFormat,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final examSessions = sessions.where(
                                (s) => s.academicEventId == nextExam.id);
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
                                    Expanded(
                                      child: Text(
                                        l10n.subjectDetailAccumulatedPrep,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        examPercent >= 100
                                            ? l10n.eventCardPercentPrepared(100)
                                            : '$examPercent% (${TimeUtils.formatDurationHoursMinutes(actualExamSecs)})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: examPercent >= 100
                                              ? (colors.isDark
                                                  ? AppColors.successOnDark
                                                  : AppColors.success)
                                              : AppColors.primaryAdaptive(
                                                  colors.isDark),
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: examProgress,
                                    backgroundColor: colors.surfaceVariant,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      examPercent >= 100
                                          ? AppColors.success
                                          : AppColors.primaryAdaptive(
                                              colors.isDark),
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

                AppSegmentedControl<int>(
                  selected: _selectedTab,
                  onChanged: (val) => setState(() => _selectedTab = val),
                  segments: [
                    AppSegment(
                      value: 0,
                      label: l10n.studiesTabActivities,
                      icon: Icons.assignment_outlined,
                      badge: subject.isActive
                          ? '${pendingEvents.length}'
                          : '${subjectEvents.length}',
                    ),
                    AppSegment(
                      value: 1,
                      label: l10n.subjectDetailTabHistory,
                      icon: Icons.history_rounded,
                      badge: '${subjectSessions.length}',
                    ),
                  ],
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
                    context,
                    subjectSessions,
                    subjectEvents,
                    isSubjectActive: subject.isActive,
                    use24HourFormat: settings.use24HourFormat,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setSubjectActive(
    BuildContext context,
    SubjectModel subject,
  ) async {
    final l10n = context.l10n;
    final notifier = ref.read(subjectsProvider.notifier);
    if (subject.isArchived && subject.isPassed) {
      await notifier.updateSubject(
        subject.copyWith(isArchived: false, isPassed: false),
      );
    } else if (subject.isArchived) {
      await notifier.toggleArchive(subject.id);
    } else if (subject.isPassed) {
      await notifier.togglePassed(subject.id);
    } else {
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.studiesReactivatedActiveSnackbar(subject.name)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _openStatusSheet(BuildContext context, SubjectModel subject) {
    final l10n = context.l10n;
    showSubjectStatusSheet(
      context: context,
      subject: subject,
      onSetActive: () => _setSubjectActive(context, subject),
      onSetPassed: () async {
        final notifier = ref.read(subjectsProvider.notifier);
        if (subject.isArchived) {
          await notifier.updateSubject(
            subject.copyWith(isPassed: true, isArchived: false),
          );
        } else if (!subject.isPassed) {
          await notifier.togglePassed(subject.id);
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.subjectDetailMarkedPassed(subject.name))),
          );
        }
      },
      onSetInactive: () async {
        final notifier = ref.read(subjectsProvider.notifier);
        if (subject.isPassed) {
          await notifier.updateSubject(
            subject.copyWith(isArchived: true, isPassed: false),
          );
        } else if (!subject.isArchived) {
          await notifier.toggleArchive(subject.id);
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.subjectDetailArchived)),
          );
        }
      },
      onEditDates: () => context.push('/create-subject?id=${subject.id}'),
      onResolveEnded: () => context.push('/course-closure?onlyExpired=true'),
    );
  }

  Widget _buildReadOnlyBanner(BuildContext context, SubjectModel subject) {
    final l10n = context.l10n;
    final status = subject.status;
    final icon = status.icon;
    final fg = status.accent(colors);
    final bg = status.containerBg(colors);
    final border = status.containerBorder(colors);

    final String title;
    final String subtitle;
    final IconData actionIcon;
    final String actionLabel;
    final VoidCallback onAction;

    switch (status) {
      case SubjectStatus.passed:
        title = l10n.subjectDetailReadOnlyPassedTitle;
        subtitle = l10n.subjectDetailReadOnlyPassedSub;
        actionIcon = Icons.replay_rounded;
        actionLabel = l10n.subjectDetailUnmarkPassed;
        onAction = () => _setSubjectActive(context, subject);
      case SubjectStatus.inactive:
        title = l10n.subjectDetailReadOnlyPausedTitle;
        subtitle = l10n.subjectDetailReadOnlyPausedSub;
        actionIcon = Icons.play_circle_outline_rounded;
        actionLabel = l10n.studiesReactivate;
        onAction = () => _setSubjectActive(context, subject);
      case SubjectStatus.upcoming:
        title = l10n.subjectDetailReadOnlyUpcomingTitle;
        subtitle = l10n.subjectDetailReadOnlyUpcomingSub;
        actionIcon = Icons.edit_calendar_rounded;
        actionLabel = l10n.subjectStatusActionEditDates;
        onAction = () => context.push('/create-subject?id=${subject.id}');
      case SubjectStatus.ended:
      case SubjectStatus.active:
        title = l10n.subjectDetailReadOnlyExpiredTitle;
        subtitle = l10n.subjectDetailReadOnlyExpiredSub;
        actionIcon = Icons.tune_rounded;
        actionLabel = l10n.studiesResolveCourse;
        onAction = () => context.push('/course-closure?onlyExpired=true');
    }

    final titleColor =
        status == SubjectStatus.inactive ? colors.textPrimary : fg;
    final ctaColor =
        status == SubjectStatus.inactive ? colors.textPrimary : fg;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: ctaColor,
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
              ),
              icon: Icon(actionIcon, size: 15),
              label: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesList(
    BuildContext context,
    List<AcademicEventModel> pending,
    List<AcademicEventModel> completed,
    SubjectModel subject,
  ) {
    final l10n = context.l10n;
    if (pending.isEmpty && completed.isEmpty) {
      return AppEmptyState(
        compact: true,
        icon: Icons.assignment_outlined,
        iconColor: AppColors.primary,
        title: l10n.subjectDetailNoRecordedActivities,
        description: subject.isActive
            ? l10n.subjectDetailCreateActivityHint(subject.name)
            : l10n.subjectDetailNoActivitiesInSubject,
        actionLabel: subject.isActive ? l10n.studiesNewActivity : null,
        primaryAction: true,
        onAction: subject.isActive
            ? () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>
                      CreateEventSheet(preselectedSubjectId: subject.id),
                );
              }
            : null,
      );
    }

    if (!subject.isActive) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (completed.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.subjectDetailCompletedActivitiesCount(completed.length),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ),
            ...completed.map(
              (e) => Padding(
                key: ValueKey('completed-${e.id}'),
                padding: const EdgeInsets.only(bottom: 12),
                child: AcademicEventCard(
                  key: ValueKey(e.id),
                  event: e,
                  subject: subject,
                  showSubject: false,
                ),
              ),
            ),
          ],
          if (pending.isNotEmpty) ...[
            if (completed.isNotEmpty) const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.subjectDetailUncompletedCount(pending.length),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ),
            ...pending.map(
              (e) => Padding(
                key: ValueKey('pending-${e.id}'),
                padding: const EdgeInsets.only(bottom: 12),
                child: AcademicEventCard(
                  key: ValueKey(e.id),
                  event: e,
                  subject: subject,
                  showSubject: false,
                ),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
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
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.subjectDetailAddActivityBtn),
            ),
          ),
        ),
        ...pending.map(
          (e) => Padding(
            key: ValueKey('pending-${e.id}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: AcademicEventCard(
              key: ValueKey(e.id),
              event: e,
              subject: subject,
              showSubject: false,
            ),
          ),
        ),
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Completadas (${completed.length})',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          ...completed.map(
            (e) => Padding(
              key: ValueKey('completed-${e.id}'),
              padding: const EdgeInsets.only(bottom: 12),
              child: AcademicEventCard(
                key: ValueKey(e.id),
                event: e,
                subject: subject,
                showSubject: false,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryList(
    BuildContext context,
    List<FocusSessionModel> sessions,
    List<AcademicEventModel> events, {
    required bool isSubjectActive,
    required bool use24HourFormat,
  }) {
    final l10n = context.l10n;
    if (sessions.isEmpty) {
      return AppEmptyState(
        compact: true,
        icon: Icons.history_rounded,
        title: l10n.subjectDetailNoHistoryTitle,
        description: l10n.subjectDetailNoHistoryDesc,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sessions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final s = sessions[index];
        final linkedEvent = s.academicEventId != null
            ? events.where((e) => e.id == s.academicEventId).firstOrNull
            : null;
        return Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            onTap: isSubjectActive ? () => EditSessionSheet.show(context, s) : null,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: colors.isDark
                        ? AppColors.successOnDark
                        : AppColors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          linkedEvent?.title ?? l10n.subjectDetailGeneralStudy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${TimeUtils.formatEventDate(s.completedAt, includeTime: false, use24Hour: use24HourFormat, locale: l10n.localeName)} · ${TimeUtils.formatTime(s.startedAt, use24Hour: use24HourFormat, locale: l10n.localeName)} – ${TimeUtils.formatTime(s.completedAt, use24Hour: use24HourFormat, locale: l10n.localeName)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textSecondary,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    TimeUtils.formatDurationHoursMinutes(s.durationSeconds),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: AppColors.primaryAdaptive(colors.isDark),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (isSubjectActive) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
