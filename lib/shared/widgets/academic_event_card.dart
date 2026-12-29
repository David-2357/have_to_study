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
import 'event_completion_snackbar.dart';

/// Formats the collapsed due label consistently across Studies, Calendar, and Home.
({String label, bool hasRelativeLabel}) formatCollapsedActivityDueInfo({
  required AcademicEventModel event,
  required int daysUntil,
  required bool isOverdue,
  required bool isUrgent,
  required bool use24HourFormat,
  required AppLocalizations l10n,
}) {
  final relative = TimeUtils.formatRelativeDate(event.dueAt, l10n: l10n);
  final exactDateOnly = TimeUtils.formatEventDate(
    event.dueAt,
    includeTime: false,
    use24Hour: use24HourFormat,
    locale: l10n.localeName,
  );

  if (isUrgent && daysUntil >= -7 && daysUntil <= 7) {
    final base =
        (isOverdue && daysUntil == 0) ? l10n.eventCardDueToday : relative;
    if (daysUntil >= 0 && daysUntil <= 2 && event.hasDueTime) {
      final timeStr = TimeUtils.formatTime(
        event.dueAt,
        use24Hour: use24HourFormat,
        locale: l10n.localeName,
      );
      return (label: '$base, $timeStr', hasRelativeLabel: true);
    }
    return (label: base, hasRelativeLabel: true);
  }

  if (!event.isCompleted && daysUntil >= 3 && daysUntil <= 7) {
    return (label: relative, hasRelativeLabel: true);
  }

  return (label: exactDateOnly, hasRelativeLabel: false);
}

/// Shared collapsed activity card row used across Studies, Calendar, and Home.
class ActivityCardHeader extends StatelessWidget {
  final AcademicEventModel event;
  final SubjectModel? subject;
  final bool showSubject;
  final bool isExpanded;
  final String? dueLabel;
  final bool isOverdue;
  final bool isDueSoon;
  final String? completedDateLabel;
  final double? goalProgress;
  final bool isGoalReached;
  final bool canToggleComplete;
  final VoidCallback onToggleComplete;
  final Widget? trailing;

  const ActivityCardHeader({
    super.key,
    required this.event,
    required this.subject,
    this.showSubject = true,
    this.isExpanded = false,
    this.dueLabel,
    this.isOverdue = false,
    this.isDueSoon = false,
    this.completedDateLabel,
    this.goalProgress,
    this.isGoalReached = false,
    this.canToggleComplete = true,
    required this.onToggleComplete,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final typeColor = event.type.displayForegroundColor(colors.isDark);
    final successAdaptive = AppColors.successAdaptive(colors.isDark);
    final warningAdaptive = AppColors.warningAdaptive(colors.isDark);
    final dangerAdaptive = AppColors.dangerAdaptive(colors.isDark);
    final isUrgent = isOverdue || isDueSoon;
    final showSubjectMeta = showSubject && subject != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
              onTap: canToggleComplete ? onToggleComplete : null,
              radius: 22,
              child: SizedBox(
                width: 48,
                height: 48,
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
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(0, 2, trailing == null ? 10 : 0, 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Tooltip(
                      message: event.type.localizedDisplayName(l10n),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color:
                              event.type.displayBackgroundColor(colors.isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          event.type.iconData,
                          size: 18,
                          color: typeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  event.title,
                                  maxLines: isExpanded ? null : 1,
                                  overflow: isExpanded
                                      ? null
                                      : TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    height: 1.24,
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
                              if (isGoalReached && !event.isCompleted) ...[
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 14,
                                  color: successAdaptive,
                                ),
                              ],
                              if (event.isPriority) ...[
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: l10n.commonPriorityActivity,
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: warningAdaptive,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 5),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final maxTrailingWidth =
                                  (constraints.maxWidth - 56)
                                      .clamp(32.0, double.infinity);
                              return Row(
                                children: [
                                  if (showSubjectMeta)
                                    Flexible(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: subject!
                                                  .displayColor(colors.isDark),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              subject!.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Flexible(
                                      child: Text(
                                        event.type.localizedDisplayName(l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: typeColor,
                                        ),
                                      ),
                                    ),
                                  if (!event.isCompleted &&
                                      dueLabel != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '·',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: maxTrailingWidth,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isOverdue
                                                ? Icons.error_outline_rounded
                                                : (isDueSoon
                                                    ? Icons.schedule_rounded
                                                    : Icons.event_outlined),
                                            size: 13,
                                            color: isOverdue
                                                ? dangerAdaptive
                                                : (isDueSoon
                                                    ? warningAdaptive
                                                    : colors.textSecondary),
                                          ),
                                          const SizedBox(width: 3.5),
                                          Flexible(
                                            child: Text(
                                              dueLabel!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: isUrgent
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                color: isOverdue
                                                    ? dangerAdaptive
                                                    : (isDueSoon
                                                        ? warningAdaptive
                                                        : colors.textSecondary),
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (completedDateLabel != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '·',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: maxTrailingWidth,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.task_alt_rounded,
                                            size: 13,
                                            color: successAdaptive,
                                          ),
                                          const SizedBox(width: 3.5),
                                          Flexible(
                                            child: Text(
                                              completedDateLabel!,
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
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (goalProgress != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: goalProgress,
                      minHeight: 3.5,
                      backgroundColor: colors.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryAdaptive(colors.isDark),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 4),
          trailing!,
        ],
      ],
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final event = widget.event;
    final subject = widget.subject;
    final typeColor = event.type.displayForegroundColor(colors.isDark);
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

    final dueInfo = formatCollapsedActivityDueInfo(
      event: event,
      daysUntil: daysUntil,
      isOverdue: isOverdue,
      isUrgent: isUrgent,
      use24HourFormat: settings.use24HourFormat,
      l10n: l10n,
    );
    final dueLabel = dueInfo.label;
    final hasRelativeDueLabel = dueInfo.hasRelativeLabel;

    final successAdaptive = AppColors.successAdaptive(colors.isDark);
    final dangerAdaptive = AppColors.dangerAdaptive(colors.isDark);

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

    final showExpandedDueDate = event.isCompleted || hasRelativeDueLabel;
    final showExpandedTimeOnly = !showExpandedDueDate && event.hasDueTime;
    final hasExpandedFacts = widget.showSubject ||
        showExpandedDueDate ||
        showExpandedTimeOnly ||
        event.academicWeight > 0;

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
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ActivityCardHeader(
                event: event,
                subject: subject,
                showSubject: widget.showSubject,
                isExpanded: _isExpanded,
                dueLabel: dueLabel,
                isOverdue: isOverdue,
                isDueSoon: isDueSoon,
                completedDateLabel: completedDateLabel,
                goalProgress: (event.hasGoal &&
                        targetSeconds > 0 &&
                        !_isExpanded &&
                        !event.isCompleted)
                    ? progress
                    : null,
                isGoalReached: isGoalReached,
                canToggleComplete: subject.isActive,
                onToggleComplete: _handleToggleComplete,
                trailing: IconButton(
                  tooltip: _isExpanded
                      ? l10n.eventCardCollapseDetails
                      : l10n.eventCardViewDetails,
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.textSecondary,
                  ),
                  onPressed: _toggleExpand,
                ),
              ),
              AnimatedSize(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _isExpanded
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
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
                                  if (widget.showSubject)
                                    _buildExpandedFact(
                                      icon: event.type.iconData,
                                      iconColor: typeColor,
                                      text: event.type
                                          .localizedDisplayName(l10n),
                                    ),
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
                                  if (showExpandedTimeOnly)
                                    _buildExpandedFact(
                                      icon: Icons.schedule_rounded,
                                      iconColor: colors.textSecondary,
                                      text: TimeUtils.formatTime(
                                        event.dueAt,
                                        use24Hour: settings.use24HourFormat,
                                        locale: l10n.localeName,
                                      ),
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
                                    AppColors.primaryAdaptive(
                                      colors.isDark,
                                    ),
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildMetricPill(
                                    title: l10n.eventCardLastDay,
                                    val: lastSessionDateStr,
                                    sub: lastSessionSubStr,
                                  ),
                                  if (event.hasGoal) ...[
                                    const SizedBox(width: 8),
                                    _buildMetricPill(
                                      title: l10n.eventCardStudied,
                                      val: TimeUtils.formatDurationHoursMinutes(
                                        dedicatedSeconds,
                                      ),
                                      sub: l10n.eventCardSessionsCount(
                                        eventSessions.length,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildMetricPill(
                                      title: l10n.eventCardRemaining,
                                      val: TimeUtils.formatDurationHoursMinutes(
                                        (targetSeconds - dedicatedSeconds)
                                            .clamp(0, 999999),
                                      ),
                                      sub: isGoalReached
                                          ? l10n.eventCardGoalAchieved
                                          : '${((targetSeconds - dedicatedSeconds).clamp(0, 999999) / pomodoroSeconds).toStringAsFixed(1)} pomos',
                                    ),
                                  ] else ...[
                                    const SizedBox(width: 8),
                                    _buildMetricPill(
                                      title: l10n.eventCardStudied,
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
                            ),
                            if (subject.isActive) ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: l10n.eventCardDeleteTooltip,
                                    constraints: const BoxConstraints(
                                      minWidth: 44,
                                      minHeight: 44,
                                    ),
                                    style: IconButton.styleFrom(
                                      side: BorderSide(
                                        color: dangerAdaptive.withValues(
                                          alpha: 0.32,
                                        ),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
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
                                      color: dangerAdaptive,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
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
                                      minimumSize: const Size(0, 44),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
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
                                        minimumSize: const Size(0, 44),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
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
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricPill({
    required String title,
    required String val,
    String? sub,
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
          mainAxisAlignment: MainAxisAlignment.center,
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
            if (sub != null)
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
