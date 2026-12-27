import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/settings/domain/settings_models.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../l10n/l10n.dart';
import '../../shared/utils/time_utils.dart';
import '../providers.dart';
import '../theme/app_colors.dart';

/// Synchronizes native Android home screen widgets (This Week Stats,
/// Current Timer, and Pending Activities) with live Riverpod / SQLite state.
class HomeWidgetService {
  static final HomeWidgetService _instance = HomeWidgetService._internal();
  factory HomeWidgetService() => _instance;
  HomeWidgetService._internal();

  static const MethodChannel _channel =
      MethodChannel('com.havetostudy.have_to_study/home_widgets');

  static final Map<String, String> _iconBase64Cache = {};

  bool get _isSupported => !kIsWeb && Platform.isAndroid;

  Future<String?> _renderIconBase64(IconData iconData, String cacheKey) async {
    if (!_isSupported) return null;
    final cached = _iconBase64Cache[cacheKey];
    if (cached != null) return cached;
    try {
      const double size = 64;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final painter = TextPainter(
        textDirection: ui.TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(iconData.codePoint),
          style: TextStyle(
            fontSize: 48,
            fontFamily: iconData.fontFamily,
            package: iconData.fontPackage,
            color: const ui.Color(0xFFFFFFFF),
          ),
        ),
      )..layout();
      final dx = (size - painter.width) / 2;
      final dy = (size - painter.height) / 2;
      painter.paint(canvas, ui.Offset(dx, dy));
      final picture = recorder.endRecording();
      final image = await picture.toImage(size.toInt(), size.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return null;
      final encoded = base64Encode(byteData.buffer.asUint8List());
      _iconBase64Cache[cacheKey] = encoded;
      return encoded;
    } catch (e) {
      debugPrint('[HomeWidgetService] Icon render failed for $cacheKey: $e');
      return null;
    }
  }

  Future<void> _invoke(String method, Map<String, dynamic> payload) async {
    if (!_isSupported) return;
    try {
      await _channel.invokeMethod<void>(method, {
        'json': jsonEncode(payload),
      });
    } catch (e) {
      debugPrint('[HomeWidgetService] Error calling $method: $e');
    }
  }

  Future<void> syncWeekStats({
    required List<FocusSessionModel> sessions,
    required PomodoroSettingsModel settings,
    required String? languageCode,
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toLocal();
    final today = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    );
    final weekStart = TimeUtils.startOfWeek(
      referenceNow,
      weekStartDay: settings.weekStartDay,
    );
    final weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);
    final daysElapsed =
        (TimeUtils.calendarDaysBetween(weekStart, today) + 1).clamp(1, 7);
    final todayIndex =
        TimeUtils.calendarDaysBetween(weekStart, today).clamp(0, 6);

    final l10n = appLocalizationsForCode(languageCode);
    final locale = l10n.localeName;
    final dailyGoalSeconds = settings.dailyGoalHours * 3600;

    final daySeconds = List<int>.filled(7, 0);
    int weekTotalSeconds = 0;
    int weekCycles = 0;
    int goalDaysMet = 0;

    for (final s in sessions) {
      final completed = s.completedAt.toLocal();
      if (!completed.isBefore(weekStart) && completed.isBefore(weekEnd)) {
        weekTotalSeconds += s.durationSeconds;
        weekCycles += 1;
        final idx =
            TimeUtils.calendarDaysBetween(weekStart, completed).clamp(0, 6);
        daySeconds[idx] += s.durationSeconds;
      }
    }

    final dayPercents = <int>[];
    final dayLabels = <String>[];
    for (int i = 0; i < 7; i++) {
      final dayDate =
          DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      dayLabels.add(DateFormat.EEEEE(locale).format(dayDate).toUpperCase());
      if (dailyGoalSeconds > 0 && daySeconds[i] >= dailyGoalSeconds) {
        goalDaysMet += 1;
      }
      final pct = dailyGoalSeconds > 0
          ? ((daySeconds[i] / dailyGoalSeconds) * 100).round().clamp(0, 100)
          : (daySeconds[i] > 0 ? 100 : 0);
      dayPercents.add(pct);
    }

    final weeklyGoalDays = settings.weeklyGoalDays.clamp(1, 7);
    final weeklyTargetSeconds = dailyGoalSeconds * weeklyGoalDays;
    final goalProgress = weeklyTargetSeconds > 0
        ? ((weekTotalSeconds / weeklyTargetSeconds) * 100).round().clamp(0, 100)
        : 0;
    final avgSeconds = weekTotalSeconds ~/ daysElapsed;
    final isSpanish = locale.startsWith('es');

    final totalFormatted = TimeUtils.formatDurationHoursMinutes(weekTotalSeconds);
    final goalCaption = dailyGoalSeconds > 0
        ? l10n.statsDailyGoalLineCaption(settings.dailyGoalHours)
        : '';
    final subtitle = '$totalFormatted · ${TimeUtils.formatDurationHoursMinutes(avgSeconds)}/d';

    return _invoke('updateWeekStats', {
      'title': l10n.statsThisWeekPaceTitle,
      'subtitle': subtitle,
      'goalChip': l10n.statsGoalFraction(goalDaysMet, weeklyGoalDays),
      'goalLineCaption': goalCaption,
      'totalFormatted': totalFormatted,
      'cyclesLabel':
          '$weekCycles ${isSpanish ? (weekCycles == 1 ? 'ciclo' : 'ciclos') : (weekCycles == 1 ? 'cycle' : 'cycles')}',
      'avgLabel': '${TimeUtils.formatDurationHoursMinutes(avgSeconds)}/d',
      'goalProgress': goalProgress,
      'dailyGoalSeconds': dailyGoalSeconds,
      'dayLabels': dayLabels,
      'daySeconds': daySeconds,
      'dayPercents': dayPercents,
      'todayIndex': todayIndex,
    });
  }

  Future<void> syncCurrentTimer({
    required PomodoroStateModel pomodoro,
    required UnboundedSessionState unbounded,
    required List<SubjectModel> subjects,
    required List<AcademicEventModel> events,
    required String? languageCode,
    bool ringTickOnly = false,
  }) {
    final l10n = appLocalizationsForCode(languageCode);
    final isSpanish = l10n.localeName.startsWith('es');

    final bool useUnbounded;
    if (unbounded.isRunning) {
      useUnbounded = true;
    } else if (pomodoro.isRunning) {
      useUnbounded = false;
    } else if (unbounded.isPaused && !pomodoro.isPaused) {
      useUnbounded = true;
    } else if (pomodoro.isPaused && !unbounded.isPaused) {
      useUnbounded = false;
    } else {
      useUnbounded = unbounded.selectedMode == ActiveSessionMode.unbounded;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final String status;
    final String mode;
    final String phaseLabel;
    final String subtitle;
    final String? subjectId;
    final String? eventId;
    final bool countDown;
    final int milliseconds;
    final int totalMilliseconds;
    final int ringColor;
    final String pausedTimeText;
    final String primaryAction;
    final String secondaryAction;

    if (useUnbounded) {
      mode = 'unbounded';
      status = unbounded.isRunning
          ? 'running'
          : (unbounded.isPaused ? 'paused' : 'idle');
      phaseLabel = isSpanish ? 'SIN LÍMITES' : 'STOPWATCH';
      subtitle = unbounded.isRunning
          ? (isSpanish ? 'En curso' : 'Running')
          : (unbounded.isPaused
              ? (isSpanish ? 'En pausa' : 'Paused')
              : (isSpanish ? 'Listo' : 'Ready'));
      subjectId = unbounded.activeSubjectId ?? pomodoro.activeSubjectId;
      eventId = unbounded.activeEventId ?? pomodoro.activeEventId;
      countDown = false;
      milliseconds =
          unbounded.elapsedMilliseconds ?? (unbounded.elapsedSeconds * 1000);
      totalMilliseconds = 3600 * 1000;
      ringColor = AppColors.info.toARGB32();
      pausedTimeText =
          TimeUtils.formatSecondsToMinutesSeconds(unbounded.elapsedSeconds);
      primaryAction = unbounded.isRunning ? 'pause|unbounded' : 'resume|unbounded';
      secondaryAction = unbounded.hasProgress ? 'save_unbounded|unbounded' : '';
    } else {
      mode = 'pomodoro';
      status = pomodoro.isRunning
          ? 'running'
          : (pomodoro.isPaused ? 'paused' : 'idle');
      phaseLabel = switch (pomodoro.phase) {
        PomodoroPhase.focus => isSpanish ? 'ENFOQUE' : 'FOCUS',
        PomodoroPhase.shortBreak => isSpanish ? 'DESCANSO' : 'BREAK',
        PomodoroPhase.longBreak => isSpanish ? 'DESCANSO LARGO' : 'LONG BREAK',
      };
      subtitle = pomodoro.isRunning
          ? (isSpanish
              ? 'Ciclo ${pomodoro.currentCycle}/${pomodoro.cyclesBeforeLongBreak}'
              : 'Cycle ${pomodoro.currentCycle}/${pomodoro.cyclesBeforeLongBreak}')
          : (pomodoro.isPaused
              ? (isSpanish ? 'En pausa' : 'Paused')
              : (isSpanish ? 'Listo para estudiar' : 'Ready to study'));
      subjectId = pomodoro.activeSubjectId;
      eventId = pomodoro.activeEventId;
      countDown = true;
      totalMilliseconds = pomodoro.totalSeconds * 1000;
      milliseconds = (pomodoro.isRunning && pomodoro.targetEndAt != null)
          ? (pomodoro.targetEndAt!.millisecondsSinceEpoch - nowMs)
              .clamp(0, totalMilliseconds)
          : (pomodoro.remainingMilliseconds ?? (pomodoro.remainingSeconds * 1000));
      ringColor = pomodoro.phase.color.toARGB32();
      final displayPausedSeconds = (pomodoro.isPaused &&
              pomodoro.remainingMilliseconds != null)
          ? (pomodoro.remainingMilliseconds! ~/ 1000).clamp(0, pomodoro.totalSeconds)
          : pomodoro.remainingSeconds;
      pausedTimeText =
          TimeUtils.formatSecondsToMinutesSeconds(displayPausedSeconds);
      primaryAction = pomodoro.isRunning ? 'pause|pomodoro' : 'resume|pomodoro';
      secondaryAction = !pomodoro.isIdle ? 'skip_phase|pomodoro' : '';
    }

    final event = eventId == null
        ? null
        : events.where((e) => e.id == eventId).firstOrNull;
    final subject = subjectId == null
        ? null
        : subjects.where((s) => s.id == subjectId).firstOrNull;

    final String title;
    if (event != null && subject != null) {
      title = '${subject.name} · ${event.title}';
    } else if (event != null) {
      title = event.title;
    } else if (subject != null) {
      title = subject.name;
    } else {
      title = isSpanish ? 'Estudio libre' : 'Free study';
    }

    return _invoke('updateCurrentTimer', {
      'mode': mode,
      'status': status,
      'phaseLabel': phaseLabel,
      'subtitle': subtitle,
      'title': title,
      'countDown': countDown,
      'milliseconds': milliseconds,
      'totalMilliseconds': totalMilliseconds,
      'ringColor': ringColor,
      'updatedAtEpochMs': nowMs,
      'pausedTimeText': pausedTimeText,
      'primaryAction': primaryAction,
      'secondaryAction': secondaryAction,
      'ringTickOnly': ringTickOnly,
    });
  }

  Future<void> syncPendingActivities({
    required List<AcademicEventModel> events,
    required List<SubjectModel> subjects,
    required String? languageCode,
    List<FocusSessionModel> sessions = const [],
    DateTime? now,
  }) async {
    final referenceNow = (now ?? DateTime.now()).toLocal();
    final l10n = appLocalizationsForCode(languageCode);
    final isSpanish = l10n.localeName.startsWith('es');

    final activeSubjectMap = {
      for (final s in subjects)
        if (s.isActive) s.id: s,
    };

    final studiedSecondsByEvent = <String, int>{};
    for (final s in sessions) {
      final eid = s.academicEventId;
      if (eid != null && eid.isNotEmpty) {
        studiedSecondsByEvent[eid] =
            (studiedSecondsByEvent[eid] ?? 0) + s.durationSeconds;
      }
    }

    final pending = events
        .where(
          (e) => !e.isCompleted && activeSubjectMap.containsKey(e.subjectId),
        )
        .toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    final iconMap = <String, String>{};
    final allItems = <Map<String, dynamic>>[];
    for (final e in pending) {
      final subject = activeSubjectMap[e.subjectId];
      final daysUntil = TimeUtils.calendarDaysBetween(referenceNow, e.dueAt);
      final isOverdue = e.dueAt.isBefore(referenceNow);
      final isDueSoon = !isOverdue && daysUntil >= 0 && daysUntil <= 2;

      final dueLabel = isOverdue
          ? l10n.selectActivityOverdueShort
          : TimeUtils.formatRelativeDate(
              e.dueAt,
              referenceDate: referenceNow,
              l10n: l10n,
            );
      final dueState = isOverdue ? 'overdue' : (isDueSoon ? 'soon' : 'normal');
      final typeLabel = e.type.localizedDisplayName(l10n);

      final targetSeconds = e.targetMinutes * 60;
      final hasGoal = e.hasGoal && targetSeconds > 0;
      final double goalProgress = hasGoal
          ? ((studiedSecondsByEvent[e.id] ?? 0) / targetSeconds).clamp(0.0, 1.0)
          : 0.0;

      final iconKey = subject?.iconKey ?? 'school';
      if (subject != null && !iconMap.containsKey(iconKey)) {
        final iconBase64 = await _renderIconBase64(subject.iconData, iconKey);
        if (iconBase64 != null && iconBase64.isNotEmpty) {
          iconMap[iconKey] = iconBase64;
        }
      }

      allItems.add({
        'id': e.id,
        'title': e.title,
        'dueLabel': dueLabel,
        'dueState': dueState,
        'subjectName': subject?.name ?? '',
        'subjectColorLight':
            subject?.displayColor(false).toARGB32() ?? AppColors.primary.toARGB32(),
        'subjectColorDark':
            subject?.displayColor(true).toARGB32() ?? AppColors.primaryOnDark.toARGB32(),
        'iconKey': iconKey,
        'typeKey': e.type.name,
        'typeLabel': typeLabel,
        'hasGoal': hasGoal,
        'goalProgress': goalProgress,
      });
    }

    return _invoke('updatePendingActivities', {
      'title': isSpanish ? 'PENDIENTES' : 'PENDING ACTIVITIES',
      'countLabel': '${pending.length}',
      'emptyTitle': isSpanish ? '¡Todo al día!' : 'All caught up!',
      'emptySubtitle': isSpanish
          ? 'No tienes actividades pendientes'
          : 'No pending activities',
      'iconMap': iconMap,
      'items': allItems,
    });
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  return HomeWidgetService();
});

/// Keeps all 3 Android home screen widgets synchronized whenever relevant
/// study state changes (works in both foreground and headless background boots).
final homeWidgetSyncProvider = Provider<void>((ref) {
  final service = ref.watch(homeWidgetServiceProvider);

  void pushAll() {
    final sessions = ref.read(focusSessionsProvider);
    final settings = ref.read(settingsProvider);
    final subjects = ref.read(subjectsProvider);
    final events = ref.read(academicEventsProvider);
    final pomodoro = ref.read(pomodoroProvider);
    final unbounded = ref.read(unboundedSessionProvider);
    final lang = settings.languageCode;

    service.syncWeekStats(
      sessions: sessions,
      settings: settings,
      languageCode: lang,
    );
    service.syncCurrentTimer(
      pomodoro: pomodoro,
      unbounded: unbounded,
      subjects: subjects,
      events: events,
      languageCode: lang,
    );
    service.syncPendingActivities(
      events: events,
      subjects: subjects,
      sessions: sessions,
      languageCode: lang,
    );
  }

  void pushTimer({bool ringTickOnly = false}) {
    final settings = ref.read(settingsProvider);
    service.syncCurrentTimer(
      pomodoro: ref.read(pomodoroProvider),
      unbounded: ref.read(unboundedSessionProvider),
      subjects: ref.read(subjectsProvider),
      events: ref.read(academicEventsProvider),
      languageCode: settings.languageCode,
      ringTickOnly: ringTickOnly,
    );
  }

  void pushWeek() {
    final settings = ref.read(settingsProvider);
    service.syncWeekStats(
      sessions: ref.read(focusSessionsProvider),
      settings: settings,
      languageCode: settings.languageCode,
    );
  }

  void pushPending() {
    final settings = ref.read(settingsProvider);
    service.syncPendingActivities(
      events: ref.read(academicEventsProvider),
      subjects: ref.read(subjectsProvider),
      sessions: ref.read(focusSessionsProvider),
      languageCode: settings.languageCode,
    );
  }

  ref.listen(focusSessionsProvider, (_, _) {
    pushWeek();
    pushPending();
  });
  ref.listen(settingsProvider, (_, _) => pushAll());
  ref.listen(subjectsProvider, (_, _) {
    pushPending();
    pushTimer();
  });
  ref.listen(academicEventsProvider, (_, _) {
    pushPending();
    pushTimer();
  });
  ref.listen(pomodoroProvider, (prev, next) {
    final fullChange = prev == null ||
        prev.status != next.status ||
        prev.phase != next.phase ||
        prev.currentCycle != next.currentCycle ||
        prev.activeSubjectId != next.activeSubjectId ||
        prev.activeEventId != next.activeEventId ||
        prev.targetEndAt != next.targetEndAt ||
        (next.status != PomodoroStatus.running &&
            prev.remainingSeconds != next.remainingSeconds);
    if (fullChange) {
      pushTimer();
    } else if (next.isRunning &&
        (prev.remainingSeconds ~/ 5 != next.remainingSeconds ~/ 5)) {
      pushTimer(ringTickOnly: true);
    }
  });
  ref.listen(unboundedSessionProvider, (prev, next) {
    final fullChange = prev == null ||
        prev.isRunning != next.isRunning ||
        prev.selectedMode != next.selectedMode ||
        prev.activeSubjectId != next.activeSubjectId ||
        prev.activeEventId != next.activeEventId ||
        (!next.isRunning && prev.elapsedSeconds != next.elapsedSeconds);
    if (fullChange) {
      pushTimer();
    } else if (next.isRunning &&
        (prev.elapsedSeconds ~/ 5 != next.elapsedSeconds ~/ 5)) {
      pushTimer(ringTickOnly: true);
    }
  });

  Future.microtask(pushAll);
});
