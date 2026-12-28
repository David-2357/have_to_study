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
import '../../../shared/widgets/event_completion_snackbar.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../core/providers.dart';
import '../../../core/services/audio_feedback_service.dart';
import '../../../l10n/l10n.dart';
import '../domain/pomodoro_models.dart';
import '../../local_cast/presentation/local_cast_sheet.dart';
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
    final unbounded = ref.watch(unboundedSessionProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final isUnboundedCard = unbounded.isRunning
        ? true
        : (pomodoro.isRunning
            ? false
            : unbounded.selectedMode == ActiveSessionMode.unbounded);
    final effectiveSubjectId = isUnboundedCard
        ? (unbounded.activeSubjectId ?? pomodoro.activeSubjectId)
        : pomodoro.activeSubjectId;
    final effectiveEventId = isUnboundedCard
        ? (unbounded.activeEventId ?? pomodoro.activeEventId)
        : pomodoro.activeEventId;

    SubjectModel? currentSubject;
    if (effectiveSubjectId != null) {
      currentSubject = subjects
          .where((s) => s.id == effectiveSubjectId && s.isActive)
          .firstOrNull;
    }

    AcademicEventModel? currentEvent;
    if (currentSubject != null && effectiveEventId != null) {
      currentEvent = events
          .where(
            (e) =>
                e.id == effectiveEventId &&
                e.subjectId == currentSubject!.id &&
                !e.isCompleted,
          )
          .firstOrNull;
    }

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = DateTime(now.year, now.month, now.day - 1);
    final todaySessions = sessions.where((s) {
      final local = s.completedAt.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).toList();
    final yesterdaySeconds = sessions.where((s) {
      final local = s.completedAt.toLocal();
      return !local.isBefore(yesterdayStart) && local.isBefore(todayStart);
    }).fold<int>(0, (sum, s) => sum + s.durationSeconds);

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

    final completedTodayEvents = events.where((e) {
      if (!e.isCompleted || e.completedAt == null) return false;
      final local = e.completedAt!.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: ValueListenableBuilder<String?>(
        valueListenable: AudioFeedbackService().activeSoundNotifier,
        builder: (context, activeSound, _) {
          if (activeSound == null) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () {
              HapticFeedback.lightImpact();
              AudioFeedbackService().stop();
            },
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.volume_off_rounded),
            label: Text(context.l10n.homeStopAlarmBtn),
          );
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHeader(
                  subtitle: context.l10n.homeSubtitle,
                  leadingAction: const LocalCastActionButton(),
                ),
                const SizedBox(height: 8),

                _buildPomodoroMiniCard(
                  context: context,
                  ref: ref,
                  pomodoro: pomodoro,
                  unbounded: unbounded,
                  isUnboundedCard: isUnboundedCard,
                  focusMinutes: settings.focusMinutes,
                  currentSubject: currentSubject,
                  currentEvent: currentEvent,
                ),

                const SizedBox(height: 24),

                _buildDailyStatsSection(
                  todayBlocks: todayBlocks,
                  todaySeconds: todaySeconds,
                  yesterdaySeconds: yesterdaySeconds,
                  goalPercent: goalPercent,
                  usePercentageStats: settings.usePercentageStats,
                ),

                if (completedTodayEvents.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildCompletedTodaySection(
                    context: context,
                    ref: ref,
                    completedTodayEvents: completedTodayEvents,
                    subjects: subjects,
                    use24Hour: settings.use24HourFormat,
                  ),
                ],

                const SizedBox(height: 24),

                _buildUpcomingTasksSection(
                  context: context,
                  ref: ref,
                  pendingEvents: pendingEvents,
                  subjects: subjects,
                  sessions: sessions,
                  usePercentageStats: settings.usePercentageStats,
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
    required UnboundedSessionState unbounded,
    required bool isUnboundedCard,
    required int focusMinutes,
    required SubjectModel? currentSubject,
    required AcademicEventModel? currentEvent,
  }) {
    final subjectColor = currentSubject?.displayColor(colors.isDark) ??
        AppColors.primaryAdaptive(colors.isDark);
    final pomoUnitSecs = (focusMinutes > 0 ? focusMinutes : 25) * 60;
    final elapsed = unbounded.elapsedSeconds;
    final elapsedHours = elapsed ~/ 3600;
    final elapsedMins = (elapsed % 3600) ~/ 60;
    final elapsedSecs = elapsed % 60;
    final unboundedTimeStr = elapsedHours > 0
        ? '${elapsedHours.toString().padLeft(2, '0')}:${elapsedMins.toString().padLeft(2, '0')}:${elapsedSecs.toString().padLeft(2, '0')}'
        : '${elapsedMins.toString().padLeft(2, '0')}:${elapsedSecs.toString().padLeft(2, '0')}';

    final isCardRunning =
        isUnboundedCard ? unbounded.isRunning : pomodoro.isRunning;
    final isCardPaused =
        isUnboundedCard ? unbounded.isPaused : pomodoro.isPaused;
    final cardColor = isUnboundedCard ? AppColors.info : pomodoro.phase.color;
    final pillBg = isUnboundedCard
        ? (colors.isDark
            ? AppColors.info.withValues(alpha: 0.22)
            : AppColors.infoLight)
        : pomodoro.phase.displayBackgroundColor(colors.isDark);
    final pillFg = isUnboundedCard
        ? (colors.isDark ? AppColors.infoOnDark : AppColors.info)
        : pomodoro.phase.displayForegroundColor(colors.isDark);

    final progress = isUnboundedCard
        ? (elapsed > 0 ? (elapsed % pomoUnitSecs) / pomoUnitSecs : 1.0)
        : (pomodoro.totalSeconds > 0
            ? (pomodoro.remainingSeconds / pomodoro.totalSeconds)
                .clamp(0.0, 1.0)
            : 1.0);

    final l10n = context.l10n;
    final statusLabel = isUnboundedCard
        ? (unbounded.isRunning
            ? l10n.homeStopwatchRunning
            : (unbounded.isPaused
                ? l10n.homePausedUnbounded
                : l10n.homeUnboundedLabel))
        : (pomodoro.isRunning
            ? pomodoro.phase.localizedLabel(l10n).toUpperCase()
            : (pomodoro.isPaused
                ? l10n.homePausedLabel
                : (pomodoro.phase == PomodoroPhase.focus
                    ? l10n.homeReadyToStart
                    : pomodoro.phase.localizedLabel(l10n).toUpperCase())));

    final suffixLabel = isUnboundedCard
        ? l10n.homeUnboundedPomosSuffix((elapsed / pomoUnitSecs).round())
        : (pomodoro.phase == PomodoroPhase.longBreak
            ? (pomodoro.isPaused ? l10n.homeLongBreakSuffix : '')
            : l10n.homeCycleSuffix(
                pomodoro.currentCycle,
                pomodoro.cyclesBeforeLongBreak,
              ));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isCardRunning
                ? cardColor.withValues(alpha: 0.65)
                : colors.border,
            width: isCardRunning ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            ref.read(unboundedSessionProvider.notifier).setSelectedMode(
                  isUnboundedCard
                      ? ActiveSessionMode.unbounded
                      : ActiveSessionMode.pomodoro,
                );
            context.push('/session');
          },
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
                          color: pillBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: pillFg,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              flex: 3,
                              child: Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: pillFg,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            if (suffixLabel.isNotEmpty &&
                                MediaQuery.sizeOf(context).width >= 350) ...[
                              const SizedBox(width: 4),
                              Flexible(
                                flex: 2,
                                child: Text(
                                  suffixLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: pillFg.withValues(alpha: 0.85),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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
                                l10n.commonChange,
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
                          Text(
                            currentEvent?.title ??
                                currentSubject?.name ??
                                l10n.homeFreeStudySession,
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
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 4,
                              runSpacing: 2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  currentSubject.code.isNotEmpty
                                      ? '${currentSubject.name} · ${currentSubject.code}'
                                      : currentSubject.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '·',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                ),
                                Text(
                                  currentEvent.type.displayName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: currentEvent.type
                                        .displayForegroundColor(colors.isDark),
                                  ),
                                ),
                              ],
                            ),
                          ] else if (currentSubject?.code.isNotEmpty ??
                              false) ...[
                            const SizedBox(height: 2),
                            Text(
                              currentSubject!.code,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: colors.textMuted,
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
                              backgroundColor: cardColor.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                cardColor,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                            Icon(
                              isCardRunning
                                  ? (isUnboundedCard
                                      ? Icons.all_inclusive_rounded
                                      : (pomodoro.phase == PomodoroPhase.focus
                                          ? Icons.local_fire_department_rounded
                                          : Icons.self_improvement_rounded))
                                  : (isCardPaused
                                      ? Icons.pause_rounded
                                      : (isUnboundedCard
                                          ? Icons.all_inclusive_rounded
                                          : Icons.timer_outlined)),
                              size: 16,
                              color: cardColor,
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
                              isUnboundedCard
                                  ? unboundedTimeStr
                                  : TimeUtils.formatSecondsToMinutesSeconds(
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
                              isCardRunning
                                  ? l10n.homeRunningTapToOpen
                                  : (isCardPaused
                                      ? l10n.homePausedTapToOpen
                                      : l10n.homeTapForFullscreen),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isCardRunning
                                    ? pillFg
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: isCardRunning
                            ? l10n.homePauseTimer
                            : (isCardPaused
                                ? l10n.homeResumeTimer
                                : (isUnboundedCard
                                    ? l10n.homeStartStopwatch
                                    : (pomodoro.phase == PomodoroPhase.focus
                                        ? l10n.homeStartFocus
                                        : l10n.homeStartBreak))),
                        child: Material(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              if (isUnboundedCard) {
                                if (unbounded.isRunning) {
                                  ref
                                      .read(unboundedSessionProvider.notifier)
                                      .setSelectedMode(
                                        ActiveSessionMode.unbounded,
                                      );
                                  ref
                                      .read(unboundedSessionProvider.notifier)
                                      .pause();
                                } else if (unbounded.isPaused) {
                                  ref
                                      .read(unboundedSessionProvider.notifier)
                                      .resume();
                                } else {
                                  ref
                                      .read(unboundedSessionProvider.notifier)
                                      .start();
                                }
                              } else {
                                if (pomodoro.isRunning) {
                                  ref
                                      .read(unboundedSessionProvider.notifier)
                                      .setSelectedMode(
                                        ActiveSessionMode.pomodoro,
                                      );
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
                                  ref
                                      .read(pomodoroProvider.notifier)
                                      .startCurrentPhase();
                                }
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
                                      isCardRunning
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isCardRunning
                                          ? l10n.homeActionPause
                                          : (isCardPaused
                                              ? l10n.homeActionResume
                                              : (isUnboundedCard ||
                                                      pomodoro.phase ==
                                                          PomodoroPhase.focus
                                                  ? l10n.homeActionStart
                                                  : l10n.homeActionBreak)),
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
    required List<FocusSessionModel> sessions,
    required bool usePercentageStats,
  }) {
    final l10n = context.l10n;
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
                        l10n.homeUpcomingActivities,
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
                  l10n.commonAdd,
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
              title: l10n.homeAllCaughtUpTitle,
              description: l10n.homeAllCaughtUpDesc,
              actionLabel: l10n.homeCreateActivity,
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
                  sessions: sessions,
                  usePercentageStats: usePercentageStats,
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
                    l10n.homeShowMoreRemaining(
                      pendingEvents.length - _visibleEventsCount,
                    ),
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
                  label: Text(l10n.homeShowLess),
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
    required List<FocusSessionModel> sessions,
    required bool usePercentageStats,
  }) {
    final now = DateTime.now();
    final use24Hour = ref.watch(settingsProvider).use24HourFormat;
    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isDueSoon =
        daysUntil >= 0 && daysUntil <= 2 && event.dueAt.isAfter(now);
    final isOverdue = event.dueAt.isBefore(now);
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final dangerAdaptive = AppColors.dangerAdaptive(colors.isDark);
    final warningAdaptive = AppColors.warningAdaptive(colors.isDark);
    final typeColor = event.type.displayForegroundColor(colors.isDark);
    final dueStatusColor = isOverdue
        ? dangerAdaptive
        : (isDueSoon ? warningAdaptive : colors.textSecondary);

    return Material(
      key: ValueKey(event.id),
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
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: context.l10n.homeMarkCompletedLabel(event.title),
                child: Tooltip(
                  message: context.l10n.homeCompleteActivityTooltip,
                  child: InkResponse(
                    onTap: () => toggleEventCompletionWithUndo(
                      context: context,
                      ref: ref,
                      event: event,
                    ),
                    radius: 22,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        Icons.radio_button_unchecked_rounded,
                        color: colors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: event.type.localizedDisplayName(context.l10n),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: event.type.displayBackgroundColor(colors.isDark),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: event.isPriority
                                ? Text.rich(
                                    TextSpan(
                                      text: event.title,
                                      children: [
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 4,
                                            ),
                                            child: Icon(
                                              Icons.star_rounded,
                                              size: 12.5,
                                              color: warningAdaptive,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.24,
                                      color: colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : Text(
                                    event.title,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.24,
                                      color: colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (subject != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: subject.displayColor(colors.isDark),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    subject.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              event.type.localizedDisplayName(context.l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: typeColor,
                              ),
                            ),
                          Text(
                            '·',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: colors.textMuted,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOverdue
                                    ? Icons.error_outline_rounded
                                    : (isDueSoon
                                        ? Icons.schedule_rounded
                                        : Icons.event_outlined),
                                size: 12.5,
                                color: dueStatusColor,
                              ),
                              const SizedBox(width: 3.5),
                              Flexible(
                                child: Text(
                                  event.hasDueTime
                                      ? '${TimeUtils.formatRelativeDate(event.dueAt, l10n: context.l10n)}, ${TimeUtils.formatTime(event.dueAt, use24Hour: use24Hour, locale: context.l10n.localeName)}'
                                      : TimeUtils.formatRelativeDate(
                                          event.dueAt,
                                          l10n: context.l10n,
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: isDueSoon || isOverdue
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: dueStatusColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (event.hasGoal)
                            Builder(
                              builder: (context) {
                                if (usePercentageStats) {
                                  final eventSecs = sessions
                                      .where(
                                        (s) => s.academicEventId == event.id,
                                      )
                                      .fold<int>(
                                        0,
                                        (sum, s) => sum + s.durationSeconds,
                                      );
                                  final targetSecs = event.targetMinutes * 60;
                                  final pct = targetSecs > 0
                                      ? ((eventSecs / targetSecs) * 100)
                                          .clamp(0, 100)
                                          .round()
                                      : event.progressPercent;
                                  return Text(
                                    context.l10n.homePrepPercent(pct),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  );
                                }
                                return Text(
                                  context.l10n.homeGoalDuration(
                                    TimeUtils.formatDurationHoursMinutes(
                                      event.targetMinutes * 60,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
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
              const SizedBox(width: 4),
              IconButton(
                tooltip: context.l10n.homeStudyWithPomodoroTooltip(event.title),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
                  ref
                      .read(unboundedSessionProvider.notifier)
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
    required int yesterdaySeconds,
    required int goalPercent,
    required bool usePercentageStats,
  }) {
    final l10n = context.l10n;
    final tealAdaptive = colors.isDark ? AppColors.tealOnDark : AppColors.teal;

    if (usePercentageStats) {
      final remainingPct = (100 - goalPercent).clamp(0, 100);
      final String dailyGoalSub;
      if (todaySeconds == 0) {
        dailyGoalSub = l10n.homeNoProgressToday;
      } else if (goalPercent >= 100) {
        dailyGoalSub = l10n.homeDailyGoalCompleted;
      } else if (goalPercent >= 75) {
        dailyGoalSub = l10n.homeVeryCloseRemaining(remainingPct);
      } else {
        dailyGoalSub = l10n.homeRemainingToday(remainingPct);
      }

      final String relativeValue;
      final String relativeSub;
      final IconData? relativeIcon;
      final Color relativeColor;

      if (todaySeconds == 0 && yesterdaySeconds == 0) {
        relativeValue = '0%';
        relativeSub = l10n.homeNoActivityTodayYesterday;
        relativeIcon = null;
        relativeColor = colors.textSecondary;
      } else if (yesterdaySeconds == 0) {
        relativeValue = '+100%';
        relativeSub = l10n.homeMoreActiveThanYesterday;
        relativeIcon = Icons.trending_up_rounded;
        relativeColor = tealAdaptive;
      } else if (todaySeconds == 0) {
        relativeValue = '0%';
        relativeSub = l10n.homeReadyToMatchYesterday;
        relativeIcon = Icons.trending_flat_rounded;
        relativeColor = colors.textSecondary;
      } else {
        final diffPct =
            (((todaySeconds - yesterdaySeconds) / yesterdaySeconds) * 100)
                .round();
        if (diffPct.abs() <= 10) {
          relativeValue = l10n.homeAboutSameYesterday;
          relativeSub = l10n.homeAlmostSameYesterday;
          relativeIcon = Icons.trending_flat_rounded;
          relativeColor = diffPct < 0 ? colors.textSecondary : tealAdaptive;
        } else if (diffPct > 10) {
          relativeValue = '+$diffPct%';
          relativeSub = l10n.homeMoreThanYesterday(diffPct);
          relativeIcon = Icons.trending_up_rounded;
          relativeColor = tealAdaptive;
        } else {
          relativeValue = '$diffPct%';
          relativeSub = l10n.homeLessThanYesterday(-diffPct);
          relativeIcon = Icons.trending_down_rounded;
          relativeColor = AppColors.primaryAdaptive(colors.isDark);
        }
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.homeTodayProgress,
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
                    title: l10n.homeDailyGoalTitle,
                    value: '$goalPercent%',
                    icon: Icons.flag_rounded,
                    iconColor: AppColors.primary,
                    progress: (goalPercent / 100.0).clamp(0.0, 1.0),
                    subtitle: dailyGoalSub,
                    subtitleColor:
                        goalPercent >= 100 ? tealAdaptive : colors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  StatCard(
                    isExpanded: true,
                    title: l10n.homeRelativePaceTitle,
                    value: relativeValue,
                    icon: Icons.insights_rounded,
                    iconColor: AppColors.teal,
                    subtitle: relativeSub,
                    subtitleIcon: relativeIcon,
                    subtitleColor: relativeColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeTodayActivity,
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
                  title: l10n.homeBlocksTodayTitle,
                  value: l10n.homeBlocksValue(todayBlocks),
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
                          text: todayBlocks == 1
                              ? l10n.homeBlockSingular
                              : l10n.homeBlockPlural,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.teal,
                  subtitle: todayBlocks > 0
                      ? l10n.homeBlocksAverageSub(
                          TimeUtils.formatDurationHoursMinutes(
                            todaySeconds ~/ todayBlocks,
                          ),
                        )
                      : l10n.homeNoSessionsToday,
                  subtitleColor: colors.textSecondary,
                ),
                const SizedBox(width: 12),
                StatCard(
                  isExpanded: true,
                  title: l10n.homeTimeTodayTitle,
                  value: TimeUtils.formatDurationHoursMinutes(todaySeconds),
                  icon: Icons.access_time_rounded,
                  iconColor: AppColors.info,
                  progress: goalPercent / 100.0,
                  progressColor: AppColors.info,
                  subtitle: l10n.homePercentOfDailyGoal(goalPercent),
                  subtitleColor:
                      goalPercent >= 100 ? tealAdaptive : colors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTodaySection({
    required BuildContext context,
    required WidgetRef ref,
    required List<AcademicEventModel> completedTodayEvents,
    required List<SubjectModel> subjects,
    required bool use24Hour,
  }) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.homeCompletedToday,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppChip(
                label: '${completedTodayEvents.length}',
                variant: AppChipVariant.teal,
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
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: completedTodayEvents.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final event = completedTodayEvents[index];
              final subject =
                  subjects.where((s) => s.id == event.subjectId).firstOrNull;
              return _buildCompletedTaskCard(
                context: context,
                ref: ref,
                event: event,
                subject: subject,
                use24Hour: use24Hour,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTaskCard({
    required BuildContext context,
    required WidgetRef ref,
    required AcademicEventModel event,
    required SubjectModel? subject,
    required bool use24Hour,
  }) {
    final l10n = context.l10n;
    final successAdaptive = AppColors.successAdaptive(colors.isDark);
    final warningAdaptive = AppColors.warningAdaptive(colors.isDark);
    final typeColor = event.type.displayForegroundColor(colors.isDark);
    final isEditable = subject != null && subject.isActive;

    return Material(
      key: ValueKey('completed-today-${event.id}'),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isEditable
            ? () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => CreateEventSheet(eventToEdit: event),
                );
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: l10n.eventCardReopenLabel(event.title),
                child: Tooltip(
                  message: l10n.eventCardMarkPendingTooltip,
                  child: InkResponse(
                    onTap: () => toggleEventCompletionWithUndo(
                      context: context,
                      ref: ref,
                      event: event,
                    ),
                    radius: 22,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 22,
                        color: successAdaptive,
                      ),
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: event.type.localizedDisplayName(context.l10n),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: event.type.displayBackgroundColor(colors.isDark),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: event.isPriority
                                ? Text.rich(
                                    TextSpan(
                                      text: event.title,
                                      children: [
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 4,
                                            ),
                                            child: Icon(
                                              Icons.star_rounded,
                                              size: 12.5,
                                              color: warningAdaptive,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.24,
                                      color: colors.textSecondary,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: colors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : Text(
                                    event.title,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.24,
                                      color: colors.textSecondary,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: colors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (subject != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: subject.displayColor(colors.isDark),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    subject.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              event.type.localizedDisplayName(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: typeColor,
                              ),
                            ),
                          if (event.completedAt != null) ...[
                            Text(
                              '·',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colors.textMuted,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.task_alt_rounded,
                                  size: 12.5,
                                  color: successAdaptive,
                                ),
                                const SizedBox(width: 3.5),
                                Text(
                                  l10n.homeCompletedAtTime(
                                    TimeUtils.formatTime(
                                      event.completedAt!.toLocal(),
                                      use24Hour: use24Hour,
                                      locale: l10n.localeName,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: successAdaptive,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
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
