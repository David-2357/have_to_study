import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_color_theme.dart';
import '../utils/time_utils.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../features/academic_events/presentation/create_event_sheet.dart';
import 'app_chip.dart';
import 'event_completion_snackbar.dart';

class AcademicEventCard extends ConsumerStatefulWidget {
  final AcademicEventModel event;
  final SubjectModel subject;
  final bool initialExpanded;
  final bool showSubject;
  final VoidCallback? onToggleExpand;

  const AcademicEventCard({
    super.key,
    required this.event,
    required this.subject,
    this.initialExpanded = false,
    this.showSubject = true,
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
    toggleEventCompletionWithUndo(
      context: context,
      ref: ref,
      event: widget.event,
    );
  }

  ({String label, bool hasRelativeLabel}) _formatCollapsedDueInfo({
    required AcademicEventModel event,
    required int daysUntil,
    required bool isOverdue,
    required bool isUrgent,
    required bool use24HourFormat,
  }) {
    final l10n = context.l10n;
    final relative = TimeUtils.formatRelativeDate(event.dueAt, l10n: l10n);
    final exactDate = TimeUtils.formatEventDate(
      event.dueAt,
      includeTime: event.hasDueTime,
      use24Hour: use24HourFormat,
      locale: l10n.localeName,
    );

    if (isUrgent && daysUntil >= -7 && daysUntil <= 7) {
      final base =
          (isOverdue && daysUntil == 0) ? l10n.eventCardDueToday : relative;
      return (label: base, hasRelativeLabel: true);
    }

    if (!event.isCompleted && daysUntil >= 3 && daysUntil <= 7) {
      return (label: relative, hasRelativeLabel: true);
    }

    return (label: exactDate, hasRelativeLabel: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final event = widget.event;
    final subject = widget.subject;
    final subColor = subject.displayColor(colors.isDark);
    final typeColor = event.type.displayForegroundColor(colors.isDark);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);
    final usePercentageStats = settings.usePercentageStats;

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
      lastSessionDateStr =
          TimeUtils.formatRelativeDate(lastDedicatedDate, l10n: l10n);
      final formattedDay = DateFormat('d MMM', l10n.localeName)
          .format(lastDedicatedDate.toLocal());
      if (lastSessionDateStr == formattedDay) {
        lastSessionSubStr = TimeUtils.formatTime(
          lastDedicatedDate,
          use24Hour: settings.use24HourFormat,
          locale: l10n.localeName,
        );
      } else {
        lastSessionSubStr = formattedDay;
      }
    } else {
      lastSessionDateStr = l10n.commonNever;
      lastSessionSubStr = l10n.eventCardNoSessions;
    }

    final progress = event.hasGoal && targetSeconds > 0
        ? (dedicatedSeconds / targetSeconds).clamp(0.0, 1.0)
        : (event.isCompleted ? 1.0 : 0.0);
    final progressPercent = (progress * 100).round();
    final isGoalReached =
        event.hasGoal && targetSeconds > 0 && dedicatedSeconds >= targetSeconds;

    final now = DateTime.now();
    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isOverdue = !event.isCompleted && event.dueAt.isBefore(now);
    final isDueSoon =
        !event.isCompleted && !isOverdue && daysUntil >= 0 && daysUntil <= 2;
    final isUrgent = isOverdue || isDueSoon;

    final dueInfo = _formatCollapsedDueInfo(
      event: event,
      daysUntil: daysUntil,
      isOverdue: isOverdue,
      isUrgent: isUrgent,
      use24HourFormat: settings.use24HourFormat,
    );
    final dueLabel = dueInfo.label;
    final hasRelativeDueLabel = dueInfo.hasRelativeLabel;

    final successAdaptive =
        colors.isDark ? AppColors.successOnDark : AppColors.success;
    final warningAdaptive =
        colors.isDark ? AppColors.warningOnDark : AppColors.warning;

    final String? completedDateLabel;
    if (event.isCompleted && event.completedAt != null) {
      final completedLocal = event.completedAt!.toLocal();
      final formattedDate = completedLocal.year == now.year
          ? TimeUtils.formatEventDate(
              completedLocal,
              includeTime: false,
              locale: l10n.localeName,
            )
          : DateFormat('d MMM y', l10n.localeName).format(completedLocal);
      completedDateLabel = l10n.eventCardCompletedOnDate(formattedDate);
    } else {
      completedDateLabel = null;
    }

    final String prepSummaryLabel;
    if (usePercentageStats) {
      prepSummaryLabel = isGoalReached
          ? l10n.eventCardPercentPrepared(100)
          : l10n.eventCardPercentShort(progressPercent);
    } else if (isGoalReached) {
      prepSummaryLabel = l10n.eventCardTargetAchieved(
        TimeUtils.formatDurationHoursMinutes(targetSeconds),
      );
    } else if (dedicatedSeconds > 0) {
      prepSummaryLabel =
          '${TimeUtils.formatDurationHoursMinutes(dedicatedSeconds)} / ${TimeUtils.formatDurationHoursMinutes(targetSeconds)}';
    } else {
      prepSummaryLabel =
          '${l10n.eventCardGoalTitle} ${TimeUtils.formatDurationHoursMinutes(targetSeconds)}';
    }

    final showExpandedDueDate = event.isCompleted || hasRelativeDueLabel;
    final hasExpandedFacts =
        showExpandedDueDate || event.isPriority || event.academicWeight > 0;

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
          padding: const EdgeInsets.fromLTRB(8, 12, 10, 12),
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
                        ? l10n.eventCardReopenLabel(event.title)
                        : l10n.eventCardCompleteLabel(event.title),
                    child: Tooltip(
                      message: event.isCompleted
                          ? l10n.eventCardMarkPendingTooltip
                          : l10n.eventCardMarkCompletedTooltip,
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
                                ? successAdaptive
                                : colors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  event.title,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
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
                              ),
                              if (event.isPriority) ...[
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Tooltip(
                                    message: l10n.commonPriorityActivity,
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: warningAdaptive,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 5,
                            runSpacing: 3,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (widget.showSubject) ...[
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: subColor.withValues(
                                      alpha: colors.isDark ? 0.22 : 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Icon(
                                    subject.iconData,
                                    size: 10,
                                    color: subColor,
                                  ),
                                ),
                                Text(
                                  subject.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '·',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ] else
                                Icon(
                                  event.type.iconData,
                                  size: 13,
                                  color: typeColor,
                                ),
                              Text(
                                event.type.localizedDisplayName(l10n),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: typeColor,
                                ),
                              ),
                              if (event.academicWeight > 0)
                                Text(
                                  '· ${event.academicWeight}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (!event.isCompleted ||
                              event.hasGoal ||
                              completedDateLabel != null) ...[
                            const SizedBox(height: 9),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 6,
                              children: [
                                if (!event.isCompleted) ...[
                                  if (isUrgent)
                                    AppChip(
                                      label: dueLabel,
                                      icon: isOverdue
                                          ? Icons.error_outline_rounded
                                          : Icons.schedule_rounded,
                                      variant: isOverdue
                                          ? AppChipVariant.error
                                          : AppChipVariant.warning,
                                      iconSize: 12,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      borderRadius: BorderRadius.circular(7),
                                    )
                                  else
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.event_outlined,
                                          size: 13.5,
                                          color: colors.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            dueLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: colors.textSecondary,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                                if (completedDateLabel != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.task_alt_rounded,
                                        size: 13.5,
                                        color: successAdaptive,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          completedDateLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: successAdaptive,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (event.hasGoal)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isGoalReached
                                            ? Icons.check_circle_rounded
                                            : Icons.timer_outlined,
                                        size: 13,
                                        color: isGoalReached
                                            ? successAdaptive
                                            : colors.textMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          prepSummaryLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: isGoalReached
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isGoalReached
                                                ? successAdaptive
                                                : colors.textSecondary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                          if (event.hasGoal &&
                              !_isExpanded &&
                              !event.isCompleted &&
                              progress > 0) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 3,
                                backgroundColor: colors.surfaceVariant,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isGoalReached
                                      ? AppColors.success
                                      : AppColors.primaryAdaptive(
                                          colors.isDark,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _isExpanded
                        ? l10n.eventCardCollapseDetails
                        : l10n.eventCardViewDetails,
                    constraints:
                        const BoxConstraints(minWidth: 38, minHeight: 38),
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
                            if (hasExpandedFacts) ...[
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                children: [
                                  if (showExpandedDueDate)
                                    _buildExpandedFact(
                                      icon: Icons.calendar_today_rounded,
                                      iconColor: colors.textSecondary,
                                      text: TimeUtils.formatEventDate(
                                        event.dueAt,
                                        includeTime: event.hasDueTime,
                                        use24Hour: settings.use24HourFormat,
                                        locale: l10n.localeName,
                                      ),
                                    ),
                                  if (event.isPriority)
                                    _buildExpandedFact(
                                      icon: Icons.star_rounded,
                                      iconColor: warningAdaptive,
                                      text: l10n.commonPriority,
                                    ),
                                  if (event.academicWeight > 0)
                                    _buildExpandedFact(
                                      icon: Icons.percent_rounded,
                                      iconColor: colors.isDark
                                          ? AppColors.tealOnDark
                                          : AppColors.teal,
                                      text: l10n.eventCardGradeWeight(
                                        event.academicWeight,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (event.description.trim().isNotEmpty) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.surfaceVariant
                                      .withValues(alpha: 0.65),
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
                            if (event.hasGoal) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.eventCardPrepProgress,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    l10n.eventCardPercentCompleted(
                                      isGoalReached ? 100 : progressPercent,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isGoalReached
                                          ? successAdaptive
                                          : AppColors.primaryAdaptive(
                                              colors.isDark,
                                            ),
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
                                        : AppColors.primaryAdaptive(
                                            colors.isDark,
                                          ),
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Row(
                              children: [
                                _buildMetricPill(
                                  title: l10n.eventCardLastDay,
                                  val: lastSessionDateStr,
                                  sub: lastSessionSubStr,
                                ),
                                if (event.hasGoal) ...[
                                  const SizedBox(width: 8),
                                  _buildMetricPill(
                                    title: l10n.eventCardRemaining,
                                    val: usePercentageStats
                                        ? '${(100 - progressPercent).clamp(0, 100)}%'
                                        : TimeUtils.formatDurationHoursMinutes(
                                            (targetSeconds - dedicatedSeconds)
                                                .clamp(0, 999999),
                                          ),
                                    sub: isGoalReached
                                        ? l10n.eventCardGoalAchieved
                                        : (usePercentageStats
                                            ? l10n.eventCardToComplete
                                            : '${((targetSeconds - dedicatedSeconds).clamp(0, 999999) / pomodoroSeconds).toStringAsFixed(1)} pomos'),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildMetricPill(
                                    title: usePercentageStats
                                        ? l10n.eventCardProgressTitle
                                        : l10n.eventCardGoalTitle,
                                    val: usePercentageStats
                                        ? '$progressPercent%'
                                        : TimeUtils.formatDurationHoursMinutes(
                                            targetSeconds,
                                          ),
                                    sub: usePercentageStats
                                        ? l10n.eventCardSessionsCount(
                                            eventSessions.length,
                                          )
                                        : '~${(event.targetMinutes / focusMinutes).toStringAsFixed(1).replaceAll('.0', '')} pomos',
                                  ),
                                ] else ...[
                                  const SizedBox(width: 8),
                                  _buildMetricPill(
                                    title: l10n.subjectDetailCardDedicated,
                                    val: TimeUtils.formatDurationHoursMinutes(
                                      actualSessionsSecs,
                                    ),
                                    sub: l10n.eventCardSessionsCount(
                                      eventSessions.length,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (subject.isActive) ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: l10n.eventCardDeleteTooltip,
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: Text(
                                            l10n.eventCardDeleteTitle,
                                          ),
                                          content: Text(
                                            l10n.eventCardDeleteBody(
                                              event.title,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(false),
                                              child: Text(l10n.commonCancel),
                                            ),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.danger,
                                                foregroundColor: Colors.white,
                                              ),
                                              child: Text(l10n.commonDelete),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true && context.mounted) {
                                        await ref
                                            .read(
                                              academicEventsProvider.notifier,
                                            )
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
                                    onPressed: () {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        useSafeArea: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) => CreateEventSheet(
                                          eventToEdit: event,
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: Text(l10n.commonEdit),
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
                                      onPressed: () {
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
                                      },
                                      icon: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 20,
                                      ),
                                      label: Text(l10n.eventCardStudyBtn),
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

  Widget _buildExpandedFact({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: iconColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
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
