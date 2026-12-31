import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/academic_event_card.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../domain/pomodoro_models.dart';
import '../../local_cast/presentation/local_cast_sheet.dart';
import '../../subjects/domain/subject_model.dart';
import '../../academic_events/domain/academic_event_model.dart';
import 'widgets/circular_timer_widget.dart';
import 'widgets/select_activity_sheet.dart';
import 'widgets/pomodoro_quick_settings_sheet.dart';
import 'widgets/session_history_widget.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  ConsumerState<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  AppColorTheme get colors => context.colors;
  Timer? _clockMinuteRefreshTimer;
  PageController? _pageController;
  bool _isPopping = false;
  int? _programmaticTargetPage;

  int _modeToPage(ActiveSessionMode mode) =>
      mode == ActiveSessionMode.unbounded ? 1 : 0;

  ActiveSessionMode _pageToMode(int page) =>
      page == 1 ? ActiveSessionMode.unbounded : ActiveSessionMode.pomodoro;

  PageController get _controller => _pageController ??= PageController(
        initialPage: _modeToPage(
          ref.read(unboundedSessionProvider).selectedMode,
        ),
      );

  @override
  void initState() {
    super.initState();
    _scheduleNextClockMinuteRefresh();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _clockMinuteRefreshTimer?.cancel();
    super.dispose();
  }

  void _animateToPage(int targetPage, {required bool disableMotion}) {
    final ctrl = _controller;
    if (!ctrl.hasClients || ctrl.page?.round() == targetPage) return;
    _programmaticTargetPage = targetPage;
    if (disableMotion) {
      ctrl.jumpToPage(targetPage);
      _programmaticTargetPage = null;
    } else {
      ctrl
          .animateToPage(
            targetPage,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
        if (_programmaticTargetPage == targetPage) {
          _programmaticTargetPage = null;
        }
      });
    }
  }

  void _selectMode(ActiveSessionMode mode, {required bool disableMotion}) {
    if (ref.read(unboundedSessionProvider).selectedMode != mode) {
      ref.read(unboundedSessionProvider.notifier).setSelectedMode(mode);
    }
    _animateToPage(_modeToPage(mode), disableMotion: disableMotion);
  }

  void _scheduleNextClockMinuteRefresh() {
    _clockMinuteRefreshTimer?.cancel();
    final now = DateTime.now();
    final msIntoMinute = (now.second * 1000) + now.millisecond;
    final delayMs = (60000 - msIntoMinute + 30).clamp(200, 60050);
    _clockMinuteRefreshTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      final pomo = ref.read(pomodoroProvider);
      if (!pomo.isRunning) {
        setState(() {});
      }
      _scheduleNextClockMinuteRefresh();
    });
  }

  Widget _buildEstimatedCompletionPill({
    required BuildContext context,
    required PomodoroStateModel pomodoro,
    required bool use24HourFormat,
  }) {
    final l10n = context.l10n;
    final pomoNotifier = ref.read(pomodoroProvider.notifier);
    final now = DateTime.now();
    final DateTime estimatedEnd = pomodoro.isRunning
        ? (pomoNotifier.estimatedCompletionAt(now) ??
            now.add(Duration(seconds: pomodoro.remainingSeconds)))
        : (pomodoro.isPaused
            ? (pomoNotifier.estimatedCompletionAt(now) ??
                now.add(Duration(seconds: pomodoro.remainingSeconds)))
            : now.add(
                Duration(
                  seconds: pomodoro.remainingSeconds > 0
                      ? pomodoro.remainingSeconds
                      : pomodoro.totalSeconds,
                ),
              ));
    final formattedEnd = TimeUtils.formatTime(
      estimatedEnd,
      use24Hour: use24HourFormat,
      locale: l10n.localeName,
    );
    final String label = pomodoro.isRunning
        ? l10n.sessionEstFinishRunning(formattedEnd)
        : (pomodoro.isPaused
            ? l10n.sessionEstFinishPaused(formattedEnd)
            : l10n.sessionEstFinishIdle(formattedEnd));
    final fgColor = pomodoro.isRunning ? Colors.white : colors.textSecondary;
    final bgColor = pomodoro.isRunning
        ? pomodoro.phase.color
        : colors.surfaceVariant;
    final borderColor = pomodoro.isRunning
        ? pomodoro.phase.color
        : colors.border;

    return Container(
      key: const ValueKey('pomodoro_estimated_finish_pill'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnboundedStartTimePill({
    required BuildContext context,
    required UnboundedSessionState unbounded,
    required bool use24HourFormat,
  }) {
    final l10n = context.l10n;
    final unboundedNotifier = ref.read(unboundedSessionProvider.notifier);
    final now = DateTime.now();
    final hasStarted = unbounded.isRunning || unbounded.elapsedSeconds > 0;
    final String label;
    if (hasStarted) {
      final startTime = unboundedNotifier.sessionStartedAt ??
          unbounded.sessionStartedAt ??
          now.subtract(Duration(seconds: unbounded.elapsedSeconds));
      final formattedStart = TimeUtils.formatTime(
        startTime,
        use24Hour: use24HourFormat,
        locale: l10n.localeName,
      );
      label = l10n.sessionUnboundedStartedAt(formattedStart);
    } else {
      label = l10n.sessionUnboundedNotStarted;
    }
    final fgColor = unbounded.isRunning ? Colors.white : colors.textSecondary;
    final bgColor =
        unbounded.isRunning ? AppColors.info : colors.surfaceVariant;
    final borderColor = unbounded.isRunning ? AppColors.info : colors.border;

    return Container(
      key: const ValueKey('unbounded_start_time_pill'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _syncSelectedModeWithRunningTimer() {
    if (!mounted) return;
    _isPopping = true;
    final unbounded = ref.read(unboundedSessionProvider);
    final pomodoro = ref.read(pomodoroProvider);
    if (unbounded.isRunning &&
        unbounded.selectedMode != ActiveSessionMode.unbounded) {
      ref
          .read(unboundedSessionProvider.notifier)
          .setSelectedMode(ActiveSessionMode.unbounded);
    } else if (pomodoro.isRunning &&
        unbounded.selectedMode != ActiveSessionMode.pomodoro) {
      ref
          .read(unboundedSessionProvider.notifier)
          .setSelectedMode(ActiveSessionMode.pomodoro);
    }
  }

  static const int _minSecondsForExitConfirmation = 10;

  void _exitSessionScreen(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pomodoro');
    }
  }

  Future<void> _handleFinishAndExitPomodoro(
    BuildContext context, {
    required SubjectModel? currentSubject,
    required AcademicEventModel? currentEvent,
  }) async {
    HapticFeedback.selectionClick();
    final notifier = ref.read(pomodoroProvider.notifier);
    final pomodoro = ref.read(pomodoroProvider);
    final isBreak = pomodoro.phase != PomodoroPhase.focus;
    final liveRem = pomodoro.isRunning
        ? notifier.liveRemainingSeconds
        : pomodoro.remainingSeconds;
    final elapsedSeconds = isBreak
        ? (pomodoro.totalSeconds - liveRem).clamp(0, 86400)
        : notifier.currentUnsavedFocusElapsedSeconds;

    if (!isBreak &&
        (pomodoro.isIdle || elapsedSeconds < _minSecondsForExitConfirmation)) {
      HapticFeedback.lightImpact();
      await notifier.cancelSession(saveProgress: false);
      if (!context.mounted) return;
      _exitSessionScreen(context);
      return;
    }

    if (isBreak && pomodoro.isIdle && elapsedSeconds == 0) {
      HapticFeedback.lightImpact();
      await notifier.cancelSession(saveProgress: false);
      if (!context.mounted) return;
      _exitSessionScreen(context);
      return;
    }

    final choice = await showDialog<_SessionExitChoice>(
      context: context,
      builder: (_) => _SessionExitDialog(
        mode: ActiveSessionMode.pomodoro,
        currentSubject: currentSubject,
        currentEvent: currentEvent,
      ),
    );

    if (!context.mounted ||
        choice == null ||
        choice == _SessionExitChoice.continueSession) {
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;

    if (choice == _SessionExitChoice.saveAndExit) {
      HapticFeedback.lightImpact();
      final res = await notifier.cancelSession(saveProgress: true);
      if (!context.mounted) return;
      _exitSessionScreen(context);
      if (res.secondsSaved > 0) {
        final mins = res.secondsSaved ~/ 60;
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.sessionSavedSummary(mins, res.pomodorosEarned)),
              duration: const Duration(seconds: 4),
            ),
          );
      }
    } else if (choice == _SessionExitChoice.discardAndExit) {
      HapticFeedback.lightImpact();
      await notifier.cancelSession(saveProgress: false);
      if (!context.mounted) return;
      _exitSessionScreen(context);
    }
  }

  Future<void> _handleFinishAndExitUnbounded(
    BuildContext context, {
    required SubjectModel? currentSubject,
    required AcademicEventModel? currentEvent,
  }) async {
    HapticFeedback.selectionClick();
    final notifier = ref.read(unboundedSessionProvider.notifier);
    final elapsedSeconds = notifier.currentElapsedSeconds;

    if (elapsedSeconds < _minSecondsForExitConfirmation) {
      HapticFeedback.lightImpact();
      notifier.reset();
      _exitSessionScreen(context);
      return;
    }

    final choice = await showDialog<_SessionExitChoice>(
      context: context,
      builder: (_) => _SessionExitDialog(
        mode: ActiveSessionMode.unbounded,
        currentSubject: currentSubject,
        currentEvent: currentEvent,
      ),
    );

    if (!context.mounted ||
        choice == null ||
        choice == _SessionExitChoice.continueSession) {
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;

    if (choice == _SessionExitChoice.saveAndExit) {
      HapticFeedback.lightImpact();
      final res = await notifier.finishAndSave();
      if (!context.mounted) return;
      _exitSessionScreen(context);
      if (res.secondsSaved > 0) {
        final mins = res.secondsSaved ~/ 60;
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.sessionSavedSummary(mins, res.pomodorosEarned)),
              duration: const Duration(seconds: 4),
            ),
          );
      }
    } else if (choice == _SessionExitChoice.discardAndExit) {
      HapticFeedback.lightImpact();
      notifier.reset();
      _exitSessionScreen(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    ref.listen<ActiveSessionMode>(
      unboundedSessionProvider.select((s) => s.selectedMode),
      (_, nextMode) {
        if (_isPopping) return;
        _animateToPage(
          _modeToPage(nextMode),
          disableMotion: disableMotion,
        );
      },
    );
    final pomodoro = ref.watch(pomodoroProvider);
    final unbounded = ref.watch(unboundedSessionProvider);
    final activeMode = unbounded.selectedMode;
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    (SubjectModel?, AcademicEventModel?) resolveTarget(
      ActiveSessionMode mode,
    ) {
      final subjectId = mode == ActiveSessionMode.pomodoro
          ? pomodoro.activeSubjectId
          : (unbounded.activeSubjectId ?? pomodoro.activeSubjectId);
      final eventId = mode == ActiveSessionMode.pomodoro
          ? pomodoro.activeEventId
          : (unbounded.activeEventId ?? pomodoro.activeEventId);
      final subject = subjectId == null
          ? null
          : subjects.where((s) => s.id == subjectId && s.isActive).firstOrNull;
      final event = (subject != null && eventId != null)
          ? events
              .where((e) => e.id == eventId && e.subjectId == subject.id)
              .firstOrNull
          : null;
      return (subject, event);
    }

    final (pomodoroSubject, pomodoroEvent) =
        resolveTarget(ActiveSessionMode.pomodoro);
    final (unboundedSubject, unboundedEvent) =
        resolveTarget(ActiveSessionMode.unbounded);

    final isFocus = pomodoro.phase == PomodoroPhase.focus;
    final timerDialSize =
        (MediaQuery.sizeOf(context).width - 64).clamp(210.0, 256.0);

    final l10n = context.l10n;
    final String cycleSubtitle;
    if (pomodoro.phase == PomodoroPhase.longBreak) {
      cycleSubtitle =
          l10n.sessionLongBreakAfterCycles(pomodoro.cyclesBeforeLongBreak);
    } else if (pomodoro.phase == PomodoroPhase.shortBreak) {
      cycleSubtitle = l10n.sessionShortBreakAfterCycle(pomodoro.currentCycle);
    } else {
      cycleSubtitle = l10n.sessionCycleOf(
        pomodoro.currentCycle,
        pomodoro.cyclesBeforeLongBreak,
      );
    }

    final String primaryPomodoroLabel = pomodoro.isRunning
        ? l10n.homeActionPause
        : (pomodoro.isPaused
            ? l10n.homeActionResume
            : (isFocus ? l10n.sessionStartFocus : l10n.sessionStartBreak));

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _syncSelectedModeWithRunningTimer();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              colors.isDark ? Brightness.light : Brightness.dark,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: colors.background,
          systemNavigationBarIconBrightness:
              colors.isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
        ),
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            leading: IconButton(
              tooltip: l10n.commonBack,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                _syncSelectedModeWithRunningTimer();
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/pomodoro');
                }
              },
            ),
          title: Text(l10n.sessionTitle),
          actions: [
            const LocalCastActionButton(),
            IconButton(
              icon: const Icon(Icons.swap_horiz_rounded),
              tooltip: l10n.sessionChangeActivityTooltip,
              onPressed: () => showSelectActivitySheet(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              tooltip: l10n.sessionQuickSettingsTooltip,
              onPressed: () => showPomodoroQuickSettingsSheet(context),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              ResponsiveContent(
                maxWidth: 620,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: AppSegmentedControl<ActiveSessionMode>(
                    selected: activeMode,
                    onChanged: (mode) =>
                        _selectMode(mode, disableMotion: disableMotion),
                    segments: [
                      AppSegment(
                        value: ActiveSessionMode.pomodoro,
                        label: l10n.sessionModePomodoro,
                        icon: Icons.timer_outlined,
                      ),
                      AppSegment(
                        value: ActiveSessionMode.unbounded,
                        label: l10n.sessionModeUnbounded,
                        icon: Icons.all_inclusive_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (index) {
                    if (_isPopping) return;
                    if (_programmaticTargetPage != null) {
                      if (index == _programmaticTargetPage) {
                        _programmaticTargetPage = null;
                      }
                      return;
                    }
                    final mode = _pageToMode(index);
                    if (ref.read(unboundedSessionProvider).selectedMode !=
                        mode) {
                      ref
                          .read(unboundedSessionProvider.notifier)
                          .setSelectedMode(mode);
                    }
                  },
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                      child: ResponsiveContent(
                        maxWidth: 620,
                        child: Column(
                          children: [
                    const SizedBox(height: 12),
                    CircularTimerWidget(
                      remainingSeconds: pomodoro.remainingSeconds,
                      totalSeconds: pomodoro.totalSeconds,
                      phase: pomodoro.phase,
                      centerSubtitle: cycleSubtitle,
                      size: timerDialSize,
                    ),
                    const SizedBox(height: 18),
                    Semantics(
                      label: cycleSubtitle,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(
                          pomodoro.cyclesBeforeLongBreak,
                          (index) {
                            final bool isCompleted;
                            final bool isCurrent;

                            if (pomodoro.phase == PomodoroPhase.longBreak) {
                              isCompleted = true;
                              isCurrent = false;
                            } else if (pomodoro.phase ==
                                PomodoroPhase.shortBreak) {
                              isCompleted = index <= pomodoro.currentCycle - 1;
                              isCurrent = false;
                            } else {
                              isCompleted = index < pomodoro.currentCycle - 1;
                              isCurrent = index == pomodoro.currentCycle - 1;
                            }

                            return AnimatedContainer(
                              duration: disableMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              width: isCurrent ? 24 : 9,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? AppColors.primaryAdaptive(colors.isDark)
                                    : (isCompleted
                                        ? AppColors.teal
                                        : colors.surfaceVariant),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildEstimatedCompletionPill(
                      context: context,
                      pomodoro: pomodoro,
                      use24HourFormat: settings.use24HourFormat,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          if (pomodoro.isRunning) {
                            ref.read(pomodoroProvider.notifier).pause();
                          } else if (pomodoro.isPaused) {
                            ref.read(unboundedSessionProvider.notifier).pause();
                            ref.read(pomodoroProvider.notifier).resume();
                          } else {
                            ref.read(unboundedSessionProvider.notifier).pause();
                            ref
                                .read(pomodoroProvider.notifier)
                                .startCurrentPhase();
                          }
                        },
                        icon: Icon(
                          pomodoro.isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 24,
                        ),
                        label: Text(
                          primaryPomodoroLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pomodoro.phase.color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ref.read(pomodoroProvider.notifier).reset();
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(
                              l10n.sessionReset,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              side: BorderSide(color: colors.border),
                              backgroundColor: colors.surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(pomodoroProvider.notifier)
                                  .skipToNextPhase();
                            },
                            icon: Icon(
                              Icons.skip_next_rounded,
                              size: 18,
                              color: isFocus
                                  ? (colors.isDark
                                      ? AppColors.tealOnDark
                                      : AppColors.teal)
                                  : AppColors.primaryAdaptive(colors.isDark),
                            ),
                            label: Text(
                              isFocus
                                  ? l10n.sessionGoToBreak
                                  : l10n.sessionGoToFocus,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isFocus
                                    ? (colors.isDark
                                        ? AppColors.tealOnDark
                                        : AppColors.teal)
                                    : AppColors.primaryAdaptive(colors.isDark),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: colors.border),
                              backgroundColor: colors.surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _handleFinishAndExitPomodoro(
                        context,
                        currentSubject: pomodoroSubject,
                        currentEvent: pomodoroEvent,
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      label: Text(
                        l10n.sessionFinishAndExit,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                    ..._buildActivityAndHistorySection(
                      context: context,
                      currentSubject: pomodoroSubject,
                      currentEvent: pomodoroEvent,
                      sessions: sessions,
                      use24HourFormat: settings.use24HourFormat,
                    ),
                          ],
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                      child: ResponsiveContent(
                        maxWidth: 620,
                        child: Column(
                          children: [
                    Builder(
                      builder: (context) {
                        final elapsed = unbounded.elapsedSeconds;
                        final hours = elapsed ~/ 3600;
                        final mins = (elapsed % 3600) ~/ 60;
                        final secs = elapsed % 60;
                        final stopwatchTimeStr = hours > 0
                            ? '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}'
                            : '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
                        final pomoUnitSecs = (settings.focusMinutes > 0
                                ? settings.focusMinutes
                                : 25) *
                            60;
                        final pomosEarned = (elapsed / pomoUnitSecs).round();
                        final progressTowardsPomo = elapsed > 0
                            ? (elapsed % pomoUnitSecs) / pomoUnitSecs
                            : 0.0;

                        return Column(
                          children: [
                            const SizedBox(height: 12),
                            CircularTimerWidget(
                              remainingSeconds: elapsed,
                              totalSeconds: pomoUnitSecs,
                              phase: PomodoroPhase.focus,
                              customTimeStr: stopwatchTimeStr,
                              customProgress:
                                  elapsed > 0 ? progressTowardsPomo : 1.0,
                              customColor: AppColors.info,
                              centerSubtitle: l10n.sessionPomosEach(
                                pomosEarned,
                                settings.focusMinutes,
                              ),
                              size: timerDialSize,
                            ),
                            const SizedBox(height: 16),
                            _buildUnboundedStartTimePill(
                              context: context,
                              unbounded: unbounded,
                              use24HourFormat: settings.use24HourFormat,
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  if (unbounded.isRunning) {
                                    ref
                                        .read(unboundedSessionProvider.notifier)
                                        .pause();
                                  } else if (elapsed > 0) {
                                    ref.read(pomodoroProvider.notifier).pause();
                                    ref
                                        .read(unboundedSessionProvider.notifier)
                                        .resume();
                                  } else {
                                    ref.read(pomodoroProvider.notifier).pause();
                                    ref
                                        .read(unboundedSessionProvider.notifier)
                                        .start();
                                  }
                                },
                                icon: Icon(
                                  unbounded.isRunning
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 24,
                                ),
                                label: Text(
                                  unbounded.isRunning
                                      ? l10n.homeActionPause
                                      : (elapsed > 0
                                          ? l10n.homeActionResume
                                          : l10n.homeStartStopwatch),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.info,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => ref
                                        .read(unboundedSessionProvider.notifier)
                                        .reset(),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      l10n.sessionReset,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: colors.textPrimary,
                                      side: BorderSide(color: colors.border),
                                      backgroundColor: colors.surface,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      HapticFeedback.lightImpact();
                                      final res = await ref
                                          .read(
                                              unboundedSessionProvider.notifier)
                                          .finishAndSave();
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .hideCurrentSnackBar();
                                        if (res.secondsSaved <= 0) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.sessionMinOneMinute,
                                              ),
                                              duration:
                                                  const Duration(seconds: 3),
                                            ),
                                          );
                                        } else {
                                          final m = res.secondsSaved ~/ 60;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.sessionSavedSummary(
                                                  m,
                                                  res.pomodorosEarned,
                                                ),
                                              ),
                                              duration:
                                                  const Duration(seconds: 4),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    icon: Icon(
                                      Icons.task_alt_rounded,
                                      size: 18,
                                      color: colors.isDark
                                          ? AppColors.successOnDark
                                          : AppColors.success,
                                    ),
                                    label: Text(
                                      l10n.sessionSaveSession,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colors.isDark
                                            ? AppColors.successOnDark
                                            : AppColors.success,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: colors.border),
                                      backgroundColor: colors.surface,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () =>
                                  _handleFinishAndExitUnbounded(
                                context,
                                currentSubject: unboundedSubject,
                                currentEvent: unboundedEvent,
                              ),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: colors.textSecondary,
                              ),
                              label: Text(
                                l10n.sessionFinishAndExit,
                                style: TextStyle(color: colors.textSecondary),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    ..._buildActivityAndHistorySection(
                      context: context,
                      currentSubject: unboundedSubject,
                      currentEvent: unboundedEvent,
                      sessions: sessions,
                      use24HourFormat: settings.use24HourFormat,
                    ),
                          ],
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

  List<Widget> _buildActivityAndHistorySection({
    required BuildContext context,
    required SubjectModel? currentSubject,
    required AcademicEventModel? currentEvent,
    required List<FocusSessionModel> sessions,
    required bool use24HourFormat,
  }) {
    return [
      const SizedBox(height: 20),
      _ActiveFocusTargetCard(
        currentSubject: currentSubject,
        currentEvent: currentEvent,
        sessions: sessions,
        use24HourFormat: use24HourFormat,
        onChangeTap: () {
          HapticFeedback.selectionClick();
          showSelectActivitySheet(context, ref);
        },
      ),
      const SizedBox(height: 20),
      const SessionHistoryWidget(),
    ];
  }
}

class _ActiveFocusTargetCard extends StatelessWidget {
  final SubjectModel? currentSubject;
  final AcademicEventModel? currentEvent;
  final List<FocusSessionModel> sessions;
  final bool use24HourFormat;
  final VoidCallback onChangeTap;

  const _ActiveFocusTargetCard({
    required this.currentSubject,
    required this.currentEvent,
    required this.sessions,
    required this.use24HourFormat,
    required this.onChangeTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final subjectColor = currentSubject?.displayColor(colors.isDark) ??
        AppColors.primaryAdaptive(colors.isDark);
    final subjectName = currentSubject?.name ?? l10n.sessionGeneralFree;
    final event = currentEvent;

    final changePill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: colors.border.withValues(alpha: colors.isDark ? 0.85 : 0.9),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.swap_horiz_rounded,
            size: 14,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.commonChange,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );

    if (event == null) {
      return Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onChangeTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: subjectColor.withValues(
                      alpha: colors.isDark ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    currentSubject?.iconData ?? Icons.school_rounded,
                    color: subjectColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subjectName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.sessionNoSpecificTask,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                changePill,
              ],
            ),
          ),
        ),
      );
    }

    final eventSessions = sessions.where((s) => s.academicEventId == event.id);
    final actualSecs = eventSessions.fold<int>(
      0,
      (sum, s) => sum + s.durationSeconds,
    );
    final targetSecs = event.targetMinutes * 60;
    final progress = targetSecs > 0
        ? (actualSecs / targetSecs).clamp(0.0, 1.0)
        : (event.isCompleted ? 1.0 : 0.0);
    final pct = (progress * 100).round();
    final isGoalReached = event.hasGoal && targetSecs > 0 && progress >= 1.0;
    final progressColor = subjectColor;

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
      use24HourFormat: use24HourFormat,
      l10n: l10n,
    );
    final dueColor = isOverdue
        ? AppColors.dangerAdaptive(colors.isDark)
        : (isDueSoon
            ? AppColors.warningAdaptive(colors.isDark)
            : colors.textSecondary);
    final eventTypeFg = event.type.displayForegroundColor(colors.isDark);
    final eventTypeBg = event.type.displayBackgroundColor(colors.isDark);
    final showFooter = event.hasGoal || actualSecs > 0;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChangeTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: subjectColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      subjectName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  changePill,
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, showFooter ? 12 : 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: eventTypeBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      event.type.iconData,
                      color: eventTypeFg,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                  color: event.isCompleted
                                      ? colors.textSecondary
                                      : colors.textPrimary,
                                  decoration: event.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            if (isGoalReached && !event.isCompleted) ...[
                              const SizedBox(width: 5),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: AppColors.successAdaptive(colors.isDark),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              event.type.localizedDisplayName(l10n),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: eventTypeFg,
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
                                  color: dueColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  dueInfo.label,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: isUrgent
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: dueColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (showFooter) ...[
              Divider(
                height: 1,
                thickness: 1,
                indent: 14,
                endIndent: 14,
                color: colors.border.withValues(
                  alpha: colors.isDark ? 0.55 : 0.7,
                ),
              ),
              if (event.hasGoal)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: colors.surfaceVariant,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(progressColor),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${TimeUtils.formatDurationHoursMinutes(actualSecs)} / ${TimeUtils.formatDurationHoursMinutes(targetSecs)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: progressColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 9, 14, 11),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timelapse_rounded,
                        size: 13.5,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        TimeUtils.formatDurationHoursMinutes(actualSecs),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                          fontFeatures: const [
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _SessionExitChoice {
  saveAndExit,
  discardAndExit,
  continueSession,
}

class _SessionExitDialog extends ConsumerWidget {
  final ActiveSessionMode mode;
  final SubjectModel? currentSubject;
  final AcademicEventModel? currentEvent;

  const _SessionExitDialog({
    required this.mode,
    required this.currentSubject,
    required this.currentEvent,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final isPomodoro = mode == ActiveSessionMode.pomodoro;

    final pomodoro = ref.watch(pomodoroProvider);
    final unbounded = ref.watch(unboundedSessionProvider);

    final bool isRunning;
    final bool isBreak;
    final int elapsed;
    final int breakRemaining;

    if (isPomodoro) {
      isRunning = pomodoro.isRunning;
      isBreak = pomodoro.phase != PomodoroPhase.focus;
      if (isBreak) {
        breakRemaining = pomodoro.remainingSeconds.clamp(0, 86400);
        elapsed =
            (pomodoro.totalSeconds - pomodoro.remainingSeconds).clamp(0, 86400);
      } else {
        breakRemaining = 0;
        final segStart = pomodoro.currentSegmentStartRemainingSeconds ??
            pomodoro.totalSeconds;
        elapsed = (segStart - pomodoro.remainingSeconds).clamp(0, 86400);
      }
    } else {
      isRunning = unbounded.isRunning;
      isBreak = false;
      breakRemaining = 0;
      elapsed = unbounded.elapsedSeconds;
    }

    final canSave = !isBreak && elapsed >= 60;

    String formatClock(int totalSecs) {
      final h = totalSecs ~/ 3600;
      final m = (totalSecs % 3600) ~/ 60;
      final s = totalSecs % 60;
      return h > 0
          ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
          : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }

    final formattedTime = isBreak
        ? l10n.sessionBreakRemainingLabel(formatClock(breakRemaining))
        : formatClock(elapsed);

    final pomoUnitSecs =
        (settings.focusMinutes > 0 ? settings.focusMinutes : 25) * 60;
    final pomosEarned = isPomodoro ? 0 : (elapsed / pomoUnitSecs).round();

    final int nextFocusCycle = pomodoro.phase == PomodoroPhase.longBreak
        ? 1
        : (pomodoro.phase == PomodoroPhase.shortBreak
            ? (pomodoro.currentCycle + 1)
            : pomodoro.currentCycle);
    final int totalCycles = settings.cyclesBeforeLongBreak > 0
        ? settings.cyclesBeforeLongBreak
        : pomodoro.cyclesBeforeLongBreak;

    final Color accent;
    final Color accentTint;
    final IconData headerIcon;

    if (isPomodoro) {
      accent = pomodoro.phase.displayForegroundColor(colors.isDark);
      accentTint = pomodoro.phase.displayBackgroundColor(colors.isDark);
      headerIcon = isBreak ? Icons.coffee_rounded : Icons.timer_outlined;
    } else {
      accent = colors.isDark ? AppColors.infoOnDark : AppColors.info;
      accentTint = colors.isDark
          ? AppColors.info.withValues(alpha: 0.22)
          : AppColors.infoLight;
      headerIcon = Icons.all_inclusive_rounded;
    }

    final dangerAccent = AppColors.dangerAdaptive(colors.isDark);
    final String targetLabel;
    final Color targetColor;
    if (isBreak) {
      targetLabel = pomodoro.phase.localizedLabel(l10n);
      targetColor = accent;
    } else {
      targetLabel = currentEvent != null
          ? currentEvent!.title
          : (currentSubject?.name ?? l10n.sessionGeneralFree);
      targetColor = currentSubject?.displayColor(colors.isDark) ?? accent;
    }

    final String dialogTitle = isBreak
        ? l10n.sessionBreakFinishDialogTitle
        : (isPomodoro
            ? l10n.sessionCancelDialogTitle
            : l10n.sessionUnboundedFinishDialogTitle);
    final String dialogBody = isBreak
        ? l10n.sessionPomodoroFinishBodyBreak(nextFocusCycle, totalCycles)
        : (canSave
            ? l10n.sessionUnboundedFinishBodySaveable
            : l10n.sessionUnboundedFinishBodyUnderMin);

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.border),
      ),
      contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: accentTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                headerIcon,
                color: accent,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              dialogTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              dialogBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: targetColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          targetLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRunning
                                ? (isBreak
                                    ? Icons.hourglass_bottom_rounded
                                    : Icons.timer_outlined)
                                : Icons.pause_circle_outline_rounded,
                            size: 16,
                            color: accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: isBreak ? 15.5 : 18,
                              fontWeight: FontWeight.w900,
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (isBreak)
                        AppChip.label(
                          label: l10n.sessionBreakNextCycleChip(
                            nextFocusCycle,
                            totalCycles,
                          ),
                          icon: Icons.bolt_rounded,
                          variant: AppChipVariant.primary,
                        )
                      else if (canSave && !isPomodoro)
                        AppChip.label(
                          label: l10n.studiesPomosShort(pomosEarned),
                          icon: Icons.bolt_rounded,
                          variant: AppChipVariant.success,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isBreak) ...[
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context)
                    .pop(_SessionExitChoice.discardAndExit),
                icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                label: Text(
                  l10n.sessionBreakEndAndExitBtn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pomodoro.phase.color,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => Navigator.of(context)
                    .pop(_SessionExitChoice.continueSession),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
                label: Text(
                  l10n.sessionBreakContinueBtn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ] else ...[
              if (canSave) ...[
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(_SessionExitChoice.saveAndExit),
                  icon: const Icon(Icons.task_alt_rounded, size: 18),
                  label: Text(
                    l10n.sessionUnboundedSaveAndExitBtn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context)
                    .pop(_SessionExitChoice.discardAndExit),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: dangerAccent,
                ),
                label: Text(
                  l10n.sessionUnboundedDiscardBtn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: dangerAccent,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: dangerAccent,
                  side: BorderSide(
                    color: dangerAccent.withValues(alpha: 0.45),
                  ),
                  backgroundColor: colors.surface,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => Navigator.of(context)
                    .pop(_SessionExitChoice.continueSession),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
                label: Text(
                  l10n.sessionContinueSession,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
