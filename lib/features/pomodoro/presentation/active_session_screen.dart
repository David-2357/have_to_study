import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/event_completion_snackbar.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../domain/pomodoro_models.dart';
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

  void _syncSelectedModeWithRunningTimer() {
    if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final pomodoro = ref.watch(pomodoroProvider);
    final unbounded = ref.watch(unboundedSessionProvider);
    final activeMode = unbounded.selectedMode;
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final activeSubjectId = activeMode == ActiveSessionMode.pomodoro
        ? pomodoro.activeSubjectId
        : (unbounded.activeSubjectId ?? pomodoro.activeSubjectId);

    final activeEventId = activeMode == ActiveSessionMode.pomodoro
        ? pomodoro.activeEventId
        : (unbounded.activeEventId ?? pomodoro.activeEventId);

    SubjectModel? currentSubject;
    if (activeSubjectId != null) {
      currentSubject = subjects
          .where((s) => s.id == activeSubjectId && s.isActive)
          .firstOrNull;
    }

    final AcademicEventModel? currentEvent =
        (currentSubject != null && activeEventId != null)
            ? events
                .where(
                  (e) =>
                      e.id == activeEventId &&
                      e.subjectId == currentSubject!.id,
                )
                .firstOrNull
            : null;

    final isFocus = pomodoro.phase == PomodoroPhase.focus;
    final timerDialSize =
        (MediaQuery.sizeOf(context).width - 64).clamp(210.0, 256.0);

    final String cycleSubtitle;
    if (pomodoro.phase == PomodoroPhase.longBreak) {
      cycleSubtitle =
          'Descanso largo · Ronda de ${pomodoro.cyclesBeforeLongBreak} ciclos';
    } else if (pomodoro.phase == PomodoroPhase.shortBreak) {
      cycleSubtitle = 'Descanso corto tras ciclo ${pomodoro.currentCycle}';
    } else {
      cycleSubtitle =
          'Ciclo ${pomodoro.currentCycle} de ${pomodoro.cyclesBeforeLongBreak}';
    }

    final String primaryPomodoroLabel = pomodoro.isRunning
        ? 'Pausar'
        : (pomodoro.isPaused
            ? 'Reanudar'
            : (isFocus ? 'Iniciar concentración' : 'Iniciar descanso'));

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
              tooltip: 'Volver',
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
          title: const Text('Sesión de enfoque'),
          actions: [
            if (currentEvent != null && currentEvent.type != EventType.exam)
              IconButton(
                icon: Icon(
                  currentEvent.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  color: currentEvent.isCompleted
                      ? (colors.isDark
                          ? AppColors.successOnDark
                          : AppColors.success)
                      : colors.textPrimary,
                ),
                tooltip: currentEvent.isCompleted
                    ? 'Desmarcar actividad'
                    : 'Completar actividad',
                onPressed: () => toggleEventCompletionWithUndo(
                  context: context,
                  ref: ref,
                  event: currentEvent,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.swap_horiz_rounded),
              tooltip: 'Cambiar actividad',
              onPressed: () => showSelectActivitySheet(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              tooltip: 'Ajustes rápidos del temporizador',
              onPressed: () => showPomodoroQuickSettingsSheet(context),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            child: ResponsiveContent(
              maxWidth: 620,
              child: Column(
                children: [
                  AppSegmentedControl<ActiveSessionMode>(
                    selected: activeMode,
                    onChanged: (mode) => ref
                        .read(unboundedSessionProvider.notifier)
                        .setSelectedMode(mode),
                    segments: const [
                      AppSegment(
                        value: ActiveSessionMode.pomodoro,
                        label: 'Pomodoro',
                        icon: Icons.timer_outlined,
                      ),
                      AppSegment(
                        value: ActiveSessionMode.unbounded,
                        label: 'Sin límites',
                        icon: Icons.all_inclusive_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (activeMode == ActiveSessionMode.pomodoro) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: pomodoro.phase
                            .displayBackgroundColor(colors.isDark),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: pomodoro.phase
                                  .displayForegroundColor(colors.isDark),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              pomodoro.isRunning
                                  ? (isFocus
                                      ? 'EN CONCENTRACIÓN ACTIVA'
                                      : pomodoro.phase.label.toUpperCase())
                                  : (pomodoro.isPaused
                                      ? 'TEMPORIZADOR EN PAUSA'
                                      : pomodoro.phase.label.toUpperCase()),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: pomodoro.phase
                                    .displayForegroundColor(colors.isDark),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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
                    const SizedBox(height: 24),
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
                            label: const Text(
                              'Reiniciar',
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
                              isFocus ? 'Ir a descanso' : 'Ir a enfoque',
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
                      onPressed: () {
                        final hasProgress =
                            pomodoro.remainingSeconds < pomodoro.totalSeconds;
                        if (hasProgress) {
                          showDialog(
                            context: context,
                            builder: (dialogCtx) => AlertDialog(
                              title: const Text('¿Cancelar sesión de estudio?'),
                              content: const Text(
                                'Si has estudiado al menos 1 minuto, el tiempo transcurrido se guardará en tus estadísticas antes de cerrar.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogCtx),
                                  child: const Text('Continuar sesión'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(dialogCtx);
                                    ref
                                        .read(pomodoroProvider.notifier)
                                        .cancelSession();
                                    if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go('/pomodoro');
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.danger,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Cancelar sesión'),
                                ),
                              ],
                            ),
                          );
                        } else {
                          ref.read(pomodoroProvider.notifier).cancelSession();
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/pomodoro');
                          }
                        }
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      label: Text(
                        'Terminar y salir',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ] else ...[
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
                        final unboundedFg = colors.isDark
                            ? AppColors.infoOnDark
                            : AppColors.info;
                        final unboundedBg = colors.isDark
                            ? AppColors.info.withValues(alpha: 0.22)
                            : AppColors.infoLight;

                        return Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: unboundedBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: unboundedFg,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      unbounded.isRunning
                                          ? 'CRONÓMETRO EN MARCHA'
                                          : (unbounded.isPaused
                                              ? 'CRONÓMETRO EN PAUSA'
                                              : 'SESIÓN SIN LÍMITES'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: unboundedFg,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            CircularTimerWidget(
                              remainingSeconds: elapsed,
                              totalSeconds: pomoUnitSecs,
                              phase: PomodoroPhase.focus,
                              customTimeStr: stopwatchTimeStr,
                              customProgress:
                                  elapsed > 0 ? progressTowardsPomo : 1.0,
                              customColor: AppColors.info,
                              centerSubtitle:
                                  '$pomosEarned pomodoros (~${settings.focusMinutes}m c/u)',
                              size: timerDialSize,
                            ),
                            const SizedBox(height: 24),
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
                                      ? 'Pausar'
                                      : (elapsed > 0
                                          ? 'Reanudar'
                                          : 'Iniciar cronómetro'),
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
                                    label: const Text(
                                      'Reiniciar',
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
                                            const SnackBar(
                                              content: Text(
                                                'La sesión debe durar al menos 1 minuto para registrarse.',
                                              ),
                                              duration: Duration(seconds: 3),
                                            ),
                                          );
                                        } else {
                                          final m = res.secondsSaved ~/ 60;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Sesión guardada: $m min (${res.pomodorosEarned} pomodoros)',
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
                                      'Guardar sesión',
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
                          ],
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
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
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: (currentSubject
                                            ?.displayColor(colors.isDark) ??
                                        AppColors.primaryAdaptive(
                                            colors.isDark))
                                    .withValues(
                                        alpha: colors.isDark ? 0.22 : 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                currentSubject?.iconData ??
                                    Icons.school_rounded,
                                color: currentSubject
                                        ?.displayColor(colors.isDark) ??
                                    AppColors.primaryAdaptive(colors.isDark),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentSubject?.name ??
                                        'Sesión libre general',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  if (currentSubject?.code.isNotEmpty ??
                                      false) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      currentSubject!.code,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () =>
                                  showSelectActivitySheet(context, ref),
                              icon: const Icon(
                                Icons.swap_vert_rounded,
                                size: 16,
                              ),
                              label: const Text('Cambiar'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        if (currentEvent != null) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              AppChip(
                                label: currentEvent.type.displayName,
                                variant: AppChipVariant.custom,
                                customBackgroundColor: currentEvent.type
                                    .displayBackgroundColor(colors.isDark),
                                customForegroundColor: currentEvent.type
                                    .displayForegroundColor(colors.isDark),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              Builder(
                                builder: (context) {
                                  final eventSessions = sessions.where(
                                      (s) => s.academicEventId == currentEvent.id);
                                  final actualSecs = eventSessions.fold<int>(
                                    0,
                                    (sum, s) => sum + s.durationSeconds,
                                  );
                                  final targetSecs =
                                      currentEvent.targetMinutes * 60;
                                  final pct = targetSecs > 0
                                      ? ((actualSecs / targetSecs)
                                                  .clamp(0.0, 1.0) *
                                              100)
                                          .round()
                                      : currentEvent.progressPercent;
                                  return Text(
                                    '${TimeUtils.formatDurationHoursMinutes(actualSecs)} / ${TimeUtils.formatDurationHoursMinutes(targetSecs)} ($pct%)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentEvent.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: currentEvent.isCompleted
                                  ? colors.textSecondary
                                  : colors.textPrimary,
                              decoration: currentEvent.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'Fecha límite: ${TimeUtils.formatEventDate(currentEvent.dueAt, includeTime: currentEvent.hasDueTime, use24Hour: settings.use24HourFormat)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else
                          Row(
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 16,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Estudio general sin entrega específica vinculada',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SessionHistoryWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
