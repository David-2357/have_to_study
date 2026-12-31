import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'theme/app_colors.dart';
import '../data/database/app_database.dart';
import '../data/database/daos/academic_events_dao.dart';
import '../data/database/daos/focus_sessions_dao.dart';
import '../data/database/daos/pomodoro_dao.dart';
import '../data/database/daos/profile_dao.dart';
import '../data/database/daos/reminders_dao.dart';
import '../data/database/daos/subjects_dao.dart';
import '../features/academic_events/domain/academic_event_model.dart';
import '../features/pomodoro/domain/pomodoro_models.dart';
import '../features/profile/domain/profile_model.dart';
import '../features/reminders/domain/reminder_model.dart';
import '../features/settings/domain/settings_models.dart';
import '../features/subjects/domain/subject_model.dart';
import '../shared/utils/time_utils.dart';
import '../l10n/l10n.dart';
import 'services/audio_feedback_service.dart';
import 'services/notification_service.dart';

export '../l10n/l10n.dart' show resolveSupportedAppLocale;

// ==========================================
// INFRASTRUCTURE & SERVICES PROVIDERS
// ==========================================
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Initialize appDatabaseProvider in main');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final audioFeedbackServiceProvider = Provider<AudioFeedbackService>((ref) {
  return AudioFeedbackService();
});

final isLocalCastActiveProvider = StateProvider<bool>((ref) => false);

/// Tracks whether the user explicitly closed the persistent ongoing session
/// notification via its inline close (×) button while paused. Automatically
/// cleared whenever a session starts, resumes, resets, transitions, or exits.
final ongoingNotificationDismissedProvider = StateProvider<bool>((ref) => false);

bool isMobileSoundMutedForLocalCast(Ref ref) {
  return ref.read(isLocalCastActiveProvider) &&
      ref.read(settingsProvider).muteMobileSoundsDuringLocalCast;
}

void _setWakelockSafe(bool enabled, {required bool hasBinding}) {
  if (!hasBinding) return;
  try {
    WakelockPlus.toggle(enable: enabled).catchError((_) {});
  } catch (_) {}
}

({
  String title,
  IconData subjectIcon,
  Color subjectColor,
}) _resolveSessionDisplayTarget(
  Ref ref, {
  String? subjectId,
  String? eventId,
  required Color fallbackColor,
}) {
  final subjects = ref.read(subjectsProvider);
  final events = ref.read(academicEventsProvider);
  final subject = subjectId != null
      ? subjects.where((s) => s.id == subjectId && s.isActive).firstOrNull
      : null;
  final event = (subject != null && eventId != null)
      ? events
          .where((e) => e.id == eventId && e.subjectId == subject.id)
          .firstOrNull
      : null;
  if (subject != null) {
    return (
      title: event != null ? event.title : subject.name,
      subjectIcon: subject.iconData,
      subjectColor: subject.color,
    );
  }
  final l10n = appLocalizationsForCode(ref.read(settingsProvider).languageCode);
  return (
    title: l10n.homeFreeStudySession,
    subjectIcon: Icons.school_rounded,
    subjectColor: fallbackColor,
  );
}

void _syncUnifiedOngoingNotification(
  Ref ref, {
  PomodoroStateModel? pomodoroOverride,
  PomodoroNotifier? pomodoroNotifierOverride,
  UnboundedSessionState? unboundedOverride,
  UnboundedSessionNotifier? unboundedNotifierOverride,
}) {
  final notifications = ref.read(notificationServiceProvider);
  final settings = ref.read(settingsProvider);
  notifications.setLanguageCode(settings.languageCode);
  final l10n = appLocalizationsForCode(settings.languageCode);
  if (!settings.persistentPomodoroNotification) {
    notifications.cancelOngoingSessionNotification();
    return;
  }

  final PomodoroStateModel pomodoro =
      pomodoroOverride ?? ref.read(pomodoroProvider);
  final UnboundedSessionState unbounded =
      unboundedOverride ?? ref.read(unboundedSessionProvider);
  final pomodoroActive = pomodoro.isRunning || pomodoro.isPaused;
  final unboundedActive = unbounded.isRunning || unbounded.isPaused;

  if (!pomodoroActive && !unboundedActive) {
    if (ref.read(ongoingNotificationDismissedProvider)) {
      ref.read(ongoingNotificationDismissedProvider.notifier).state = false;
    }
    notifications.cancelOngoingSessionNotification();
    return;
  }

  if (pomodoro.isRunning || unbounded.isRunning) {
    if (ref.read(ongoingNotificationDismissedProvider)) {
      ref.read(ongoingNotificationDismissedProvider.notifier).state = false;
    }
  } else if (ref.read(ongoingNotificationDismissedProvider)) {
    notifications.cancelOngoingSessionNotification();
    return;
  }

  final bool showUnbounded;
  if (unbounded.isRunning) {
    showUnbounded = true;
  } else if (pomodoro.isRunning) {
    showUnbounded = false;
  } else if (unbounded.isPaused && pomodoro.isPaused) {
    showUnbounded = unbounded.selectedMode == ActiveSessionMode.unbounded;
  } else {
    showUnbounded = unbounded.isPaused;
  }

  if (showUnbounded) {
    final UnboundedSessionNotifier unboundedNotifier =
        unboundedNotifierOverride ?? ref.read(unboundedSessionProvider.notifier);
    final elapsed = unboundedNotifier.currentElapsedSeconds;
    final elapsedMs = unboundedNotifier.currentElapsedMilliseconds;
    final hours = elapsed ~/ 3600;
    final mins = (elapsed % 3600) ~/ 60;
    final secs = elapsed % 60;
    final elapsedStr = hours > 0
        ? '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}'
        : '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    final target = _resolveSessionDisplayTarget(
      ref,
      subjectId: unbounded.activeSubjectId,
      eventId: unbounded.activeEventId,
      fallbackColor: AppColors.info,
    );
    final startedAt = unboundedNotifier.sessionStartedAt ??
        DateTime.now().subtract(Duration(seconds: elapsed));
    final startTimeStr = TimeUtils.formatTime(
      startedAt,
      use24Hour: settings.use24HourFormat,
      locale: l10n.localeName,
    );
    final subtitle = unbounded.isPaused
        ? l10n.notifOngoingPausedPrefix(startTimeStr)
        : l10n.notifOngoingStartPrefix(startTimeStr);
    notifications.showOngoingSessionNotification(
      title: target.title,
      subtitle: subtitle,
      sessionKey: 'unbounded',
      subjectIcon: target.subjectIcon,
      subjectColor: target.subjectColor,
      accentColor: AppColors.info,
      seconds: elapsed,
      exactMilliseconds: elapsedMs,
      pausedTimeText: elapsedStr,
      countDown: false,
      isPaused: unbounded.isPaused,
    );
  } else {
    final PomodoroNotifier pomodoroNotifier =
        pomodoroNotifierOverride ?? ref.read(pomodoroProvider.notifier);
    final target = _resolveSessionDisplayTarget(
      ref,
      subjectId: pomodoro.activeSubjectId,
      eventId: pomodoro.activeEventId,
      fallbackColor: pomodoro.phase.color,
    );
    final now = DateTime.now();
    final liveRemainingSec = pomodoro.isRunning
        ? pomodoroNotifier.liveRemainingSeconds
        : pomodoro.remainingSeconds;
    final liveRemainingMs = pomodoro.isRunning
        ? pomodoroNotifier.liveRemainingMilliseconds
        : (pomodoro.remainingSeconds * 1000);
    final fallbackStart = now.subtract(
      Duration(
        seconds: (pomodoro.totalSeconds - liveRemainingSec).clamp(0, 86400),
      ),
    );
    final startedAt = pomodoroNotifier.phaseStartedAt ?? fallbackStart;
    final startTimeStr = TimeUtils.formatTime(
      startedAt,
      use24Hour: settings.use24HourFormat,
      locale: l10n.localeName,
    );
    final subtitle = pomodoro.isPaused
        ? l10n.notifOngoingPausedPrefix(startTimeStr)
        : l10n.notifOngoingStartPrefix(startTimeStr);
    final pausedTimeStr =
        TimeUtils.formatSecondsToMinutesSeconds(liveRemainingSec);
    notifications.showOngoingSessionNotification(
      title: target.title,
      subtitle: subtitle,
      sessionKey: pomodoro.phase.name,
      subjectIcon: target.subjectIcon,
      subjectColor: target.subjectColor,
      accentColor: pomodoro.phase.color,
      seconds: liveRemainingSec,
      exactMilliseconds: liveRemainingMs,
      pausedTimeText: pausedTimeStr,
      countDown: true,
      isPaused: pomodoro.isPaused,
    );
  }
}

final subjectsDaoProvider = Provider<SubjectsDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SubjectsDao(db);
});

final academicEventsDaoProvider = Provider<AcademicEventsDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AcademicEventsDao(db);
});

final focusSessionsDaoProvider = Provider<FocusSessionsDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FocusSessionsDao(db);
});

final pomodoroDaoProvider = Provider<PomodoroDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return PomodoroDao(db);
});

final profileDaoProvider = Provider<ProfileDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProfileDao(db);
});

// ==========================================
// SUBJECTS NOTIFIER
// ==========================================
class SubjectsNotifier extends StateNotifier<List<SubjectModel>> {
  final SubjectsDao _dao;
  final Ref? _ref;
  Future<void> _syncQueue = Future<void>.value();

  SubjectsNotifier(this._dao, List<SubjectModel> initial, [this._ref])
      : super(initial) {
    Future.microtask(rescheduleAllUnattendedSubjectNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  Future<void> _enqueueSync(Future<void> Function() task) {
    final next = _syncQueue.then((_) => task()).catchError((Object _) {});
    _syncQueue = next;
    return next;
  }

  Future<void> _syncNotificationForSubject(String subjectId) {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      final current = state.where((s) => s.id == subjectId).firstOrNull;
      final settings = ref.read(settingsProvider);
      if (current == null ||
          !settings.notifyUnattendedSubjects ||
          !current.isActive) {
        await _notifications.cancelSubjectNotification(subjectId);
        return;
      }
      await _notifications.scheduleUnattendedSubjectNotification(
        subject: current,
        thresholdDays: settings.unattendedDaysThreshold,
      );
    });
  }

  Future<void> rescheduleAllUnattendedSubjectNotifications() {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      await _notifications.cancelAllUnattendedSubjectNotifications();
      final settings = ref.read(settingsProvider);
      if (!settings.notifyUnattendedSubjects) return;
      for (final subject in state) {
        if (!mounted) return;
        if (!subject.isActive) continue;
        await _notifications.scheduleUnattendedSubjectNotification(
          subject: subject,
          thresholdDays: settings.unattendedDaysThreshold,
        );
      }
    });
  }

  Future<void> _handleSubjectStateChanged(
    SubjectModel subject, {
    bool syncDependentNotifiers = true,
  }) async {
    await _syncNotificationForSubject(subject.id);
    final ref = _ref;
    if (ref == null || !mounted) return;
    if (!subject.isActive) {
      await ref
          .read(pomodoroProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: subject.id);
      ref
          .read(unboundedSessionProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: subject.id);
    } else if (ref.read(pomodoroProvider).activeSubjectId == subject.id) {
      ref.read(pomodoroProvider.notifier).syncNotificationSoundMode();
      ref.read(pomodoroProvider.notifier).refreshOngoingNotification();
    }
    if (syncDependentNotifiers) {
      await ref
          .read(academicEventsProvider.notifier)
          .rescheduleAllPriorityNotifications();
      await ref.read(remindersProvider.notifier).rescheduleAllNotifications();
    }
  }

  Future<SubjectModel> createSubject({
    required String name,
    required String code,
    String period = '',
    required String iconKey,
    required int colorValue,
    bool isAnnual = false,
    DateTime? startDate,
    DateTime? endDate,
    int weeklyGoalMinutes = 120,
  }) async {
    final hadNoActiveSubjects = state.where((s) => s.isActive).isEmpty;
    final newSubject = SubjectModel(
      id: const Uuid().v4(),
      name: name,
      code: code,
      period: period.isNotEmpty
          ? period
          : SubjectModel.formatPeriodString(
              isAnnual: isAnnual,
              endDate: endDate,
              isPassed: false,
              startDate: startDate,
            ),
      iconKey: iconKey,
      colorValue: colorValue,
      isArchived: false,
      isAnnual: isAnnual,
      startDate: startDate,
      endDate: endDate,
      totalStudySeconds: 0,
      completedPomodoros: 0,
      weeklyGoalMinutes: weeklyGoalMinutes,
    );
    await _dao.insertSubject(newSubject);
    state = [...state, newSubject];
    await _syncNotificationForSubject(newSubject.id);

    final ref = _ref;
    if (ref != null && hadNoActiveSubjects && newSubject.isActive) {
      final pomo = ref.read(pomodoroProvider);
      if (pomo.isIdle && pomo.activeSubjectId == null) {
        await ref.read(pomodoroProvider.notifier).selectSubject(newSubject.id);
      }
    }
    return newSubject;
  }

  Future<void> updateSubject(SubjectModel updated) async {
    await _dao.updateSubject(updated);
    state = state.map((s) => s.id == updated.id ? updated : s).toList();
    await _handleSubjectStateChanged(updated);
  }

  Future<void> updateSubjects(List<SubjectModel> updatedList) async {
    for (final s in updatedList) {
      await _dao.updateSubject(s);
    }
    final map = {for (final s in updatedList) s.id: s};
    state = state.map((s) => map[s.id] ?? s).toList();
    for (final s in updatedList) {
      await _handleSubjectStateChanged(s, syncDependentNotifiers: false);
    }
    final ref = _ref;
    if (ref != null && mounted && updatedList.isNotEmpty) {
      await ref
          .read(academicEventsProvider.notifier)
          .rescheduleAllPriorityNotifications();
      await ref.read(remindersProvider.notifier).rescheduleAllNotifications();
    }
  }

  Future<void> deleteSubject(String id) async {
    final ref = _ref;
    if (ref != null) {
      final relatedEvents =
          ref.read(academicEventsProvider).where((e) => e.subjectId == id);
      for (final e in relatedEvents) {
        await _notifications.cancelEventNotification(e.id);
      }
    }
    await _dao.deleteSubject(id);
    state = state.where((s) => s.id != id).toList();
    await _enqueueSync(() => _notifications.cancelSubjectNotification(id));

    if (ref != null) {
      await ref
          .read(pomodoroProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: id);
      ref
          .read(unboundedSessionProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: id);
      await ref.read(academicEventsProvider.notifier).reload();
      await ref.read(focusSessionsProvider.notifier).reload();
      await ref.read(remindersProvider.notifier).reload();
    }
  }

  Future<void> toggleArchive(String id) async {
    SubjectModel? updatedSubject;
    state = state.map((s) {
      if (s.id == id) {
        final updated = s.copyWith(isArchived: !s.isArchived);
        updatedSubject = updated;
        return updated;
      }
      return s;
    }).toList();
    await _dao.toggleArchive(id);
    if (updatedSubject != null) {
      await _handleSubjectStateChanged(updatedSubject!);
    }
  }

  Future<void> togglePassed(String id) async {
    SubjectModel? updatedSubject;
    state = state.map((s) {
      if (s.id == id) {
        final updated = s.copyWith(isPassed: !s.isPassed);
        updatedSubject = updated;
        return updated;
      }
      return s;
    }).toList();
    await _dao.togglePassed(id);
    if (updatedSubject != null) {
      await _handleSubjectStateChanged(updatedSubject!);
    }
  }

  Future<void> addStudyTime(
    String subjectId,
    int seconds, [
    int pomodorosToAdd = 0,
  ]) async {
    SubjectModel? updatedSubject;
    state = state.map((s) {
      if (s.id == subjectId) {
        final updated = s.copyWith(
          totalStudySeconds: s.totalStudySeconds + seconds,
          completedPomodoros: s.completedPomodoros + pomodorosToAdd,
          lastStudiedAt: DateTime.now(),
        );
        updatedSubject = updated;
        return updated;
      }
      return s;
    }).toList();
    await _dao.addStudyTime(subjectId, seconds, pomodorosToAdd);
    if (updatedSubject != null) {
      await _syncNotificationForSubject(updatedSubject!.id);
    }
  }

  Future<void> syncSubjectStats(String subjectId) async {
    final ref = _ref;
    final sessions =
        await ref?.read(focusSessionsDaoProvider).getSessionsBySubject(subjectId) ??
            [];
    final current = state.where((s) => s.id == subjectId).firstOrNull;
    if (current == null) return;

    final focusMinutes = ref?.read(settingsProvider).focusMinutes ?? 25;
    final focusSeconds = (focusMinutes > 0 ? focusMinutes : 25) * 60;

    final totalSeconds =
        sessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final completedPomodoros = sessions.fold<int>(
      0,
      (sum, s) => sum + (s.durationSeconds / focusSeconds).round(),
    );
    final lastStudied = sessions.isNotEmpty
        ? sessions
            .map((s) => s.completedAt)
            .reduce((a, b) => a.isAfter(b) ? a : b)
        : null;

    final updated = current.copyWith(
      totalStudySeconds: totalSeconds,
      completedPomodoros: completedPomodoros,
      lastStudiedAt: lastStudied,
      clearLastStudiedAt: lastStudied == null,
    );
    state = state.map((s) => s.id == subjectId ? updated : s).toList();
    await _dao.updateSubject(updated);
    await _syncNotificationForSubject(updated.id);
  }

  Future<void> reload() async {
    state = await _dao.getAllSubjects();
    await rescheduleAllUnattendedSubjectNotifications();
  }
}

final subjectsProvider =
    StateNotifierProvider<SubjectsNotifier, List<SubjectModel>>((ref) {
  final dao = ref.watch(subjectsDaoProvider);
  return SubjectsNotifier(dao, [], ref);
});

class GoalAchievedPrompt {
  final String eventId;
  final String eventTitle;
  final EventType eventType;
  final String subjectId;
  final int targetMinutes;
  final int dedicatedSeconds;

  const GoalAchievedPrompt({
    required this.eventId,
    required this.eventTitle,
    required this.eventType,
    required this.subjectId,
    required this.targetMinutes,
    required this.dedicatedSeconds,
  });
}

class GoalAchievedPromptsNotifier
    extends StateNotifier<List<GoalAchievedPrompt>> {
  GoalAchievedPromptsNotifier() : super(const []);

  void enqueue(GoalAchievedPrompt prompt) {
    if (state.any((p) => p.eventId == prompt.eventId)) return;
    state = [...state, prompt];
  }

  void dismiss(String eventId) {
    if (!state.any((p) => p.eventId == eventId)) return;
    state = state.where((p) => p.eventId != eventId).toList();
  }

  void clear() {
    if (state.isEmpty) return;
    state = const [];
  }
}

final goalAchievedPromptsProvider = StateNotifierProvider<
    GoalAchievedPromptsNotifier, List<GoalAchievedPrompt>>((ref) {
  return GoalAchievedPromptsNotifier();
});

// ==========================================
// ACADEMIC EVENTS NOTIFIER
// ==========================================
class AcademicEventsNotifier extends StateNotifier<List<AcademicEventModel>> {
  final AcademicEventsDao _dao;
  final Ref? _ref;
  Future<void> _syncQueue = Future<void>.value();

  AcademicEventsNotifier(
    this._dao,
    List<AcademicEventModel> initial, [
    this._ref,
  ]) : super(initial) {
    Future.microtask(rescheduleAllPriorityNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  Future<void> _enqueueSync(Future<void> Function() task) {
    final next = _syncQueue.then((_) => task()).catchError((Object _) {});
    _syncQueue = next;
    return next;
  }

  Future<void> _syncNotificationForEvent(String eventId) {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      final current = state.where((e) => e.id == eventId).firstOrNull;
      if (current == null || !current.isPriority || current.isCompleted) {
        await _notifications.cancelEventNotification(eventId);
        return;
      }

      final subjects = ref.read(subjectsProvider);
      final subject =
          subjects.where((s) => s.id == current.subjectId).firstOrNull;
      if (subject == null || !subject.isActive) {
        await _notifications.cancelEventNotification(eventId);
        return;
      }
      final settings = ref.read(settingsProvider);

      await _notifications.schedulePriorityEventNotification(
        event: current,
        subjectName: subject.name,
        noticeDays: settings.priorityEventNoticeDays,
        use24HourFormat: settings.use24HourFormat,
      );
    });
  }

  Future<void> rescheduleAllPriorityNotifications() {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      await _notifications.cancelAllPriorityEventNotifications();
      final subjects = ref.read(subjectsProvider);
      final settings = ref.read(settingsProvider);
      for (final event in state) {
        if (!mounted) return;
        if (!event.isPriority || event.isCompleted) continue;
        final subject =
            subjects.where((s) => s.id == event.subjectId).firstOrNull;
        if (subject == null || !subject.isActive) continue;
        await _notifications.schedulePriorityEventNotification(
          event: event,
          subjectName: subject.name,
          noticeDays: settings.priorityEventNoticeDays,
          use24HourFormat: settings.use24HourFormat,
        );
      }
    });
  }

  Future<AcademicEventModel> createEvent({
    required String subjectId,
    required String title,
    required EventType type,
    String description = '',
    required DateTime dueAt,
    bool hasDueTime = false,
    bool? hasGoal,
    int? targetMinutes,
    int? targetPomodoros,
    int academicWeight = 0,
    bool? isPriority,
  }) async {
    if (subjectId.trim().isEmpty) {
      throw ArgumentError('Debe seleccionarse una asignatura válida.');
    }
    final ref = _ref;
    if (ref != null) {
      final targetSub =
          ref.read(subjectsProvider).where((s) => s.id == subjectId).firstOrNull;
      if (targetSub != null && !targetSub.isActive) {
        throw StateError(
          'Solo se pueden crear actividades en asignaturas activas.',
        );
      }
    }
    final newEvent = AcademicEventModel(
      id: const Uuid().v4(),
      subjectId: subjectId,
      title: title,
      type: type,
      description: description,
      dueAt: dueAt,
      hasDueTime: hasDueTime,
      hasGoal: hasGoal,
      targetMinutes: targetMinutes ??
          (targetPomodoros != null ? targetPomodoros * 25 : 100),
      completedPomodoros: 0,
      academicWeight: academicWeight,
      isPriority: isPriority,
    );
    await _dao.insertEvent(newEvent);
    state = [...state, newEvent];
    await _syncNotificationForEvent(newEvent.id);
    return newEvent;
  }

  Future<void> _advanceTimersIfEventCompleted(
    String completedEventId, {
    required bool recordMidSessionSegment,
  }) async {
    final ref = _ref;
    if (ref == null || !mounted) return;

    final pomo = ref.read(pomodoroProvider);
    final unbounded = ref.read(unboundedSessionProvider);
    final pomoMatches = pomo.activeEventId == completedEventId;
    final unboundedMatches = unbounded.activeEventId == completedEventId;
    if (!pomoMatches && !unboundedMatches) return;

    final activeSubjectIds = ref
        .read(subjectsProvider)
        .where((s) => s.isActive)
        .map((s) => s.id)
        .toSet();

    AcademicEventModel? pickNextNearest(String? preferredSubjectId) {
      final pending = state
          .where(
            (e) =>
                !e.isCompleted &&
                e.id != completedEventId &&
                activeSubjectIds.contains(e.subjectId),
          )
          .toList()
        ..sort((a, b) {
          final cmp = a.dueAt.compareTo(b.dueAt);
          if (cmp != 0) return cmp;
          final aSame = a.subjectId == preferredSubjectId ? 0 : 1;
          final bSame = b.subjectId == preferredSubjectId ? 0 : 1;
          return aSame.compareTo(bSame);
        });
      return pending.firstOrNull;
    }

    if (pomoMatches) {
      final next = pickNextNearest(pomo.activeSubjectId);
      final nextSubId = next?.subjectId ?? pomo.activeSubjectId;
      final nextEvtId = next?.id;
      if (recordMidSessionSegment) {
        await ref
            .read(pomodoroProvider.notifier)
            .selectSubjectAndEvent(nextSubId, nextEvtId);
      } else {
        await ref
            .read(pomodoroProvider.notifier)
            .replaceActiveTargetWithoutRecording(nextSubId, nextEvtId);
      }
    }

    if (unboundedMatches) {
      final currentSub = unbounded.activeSubjectId ?? pomo.activeSubjectId;
      final next = pickNextNearest(currentSub);
      final nextSubId = next?.subjectId ?? currentSub;
      final nextEvtId = next?.id;
      if (recordMidSessionSegment) {
        await ref
            .read(unboundedSessionProvider.notifier)
            .selectSubjectAndEvent(nextSubId, nextEvtId);
      } else {
        await ref
            .read(unboundedSessionProvider.notifier)
            .replaceActiveTargetWithoutRecording(nextSubId, nextEvtId);
      }
    }
  }

  Future<void> sanitizeCompletedActiveEvents() async {
    final ref = _ref;
    if (ref == null || !mounted) return;
    final pomoEvtId = ref.read(pomodoroProvider).activeEventId;
    if (pomoEvtId != null &&
        state.any((e) => e.id == pomoEvtId && e.isCompleted)) {
      await _advanceTimersIfEventCompleted(
        pomoEvtId,
        recordMidSessionSegment: false,
      );
    }
    final unboundedEvtId = ref.read(unboundedSessionProvider).activeEventId;
    if (unboundedEvtId != null &&
        state.any((e) => e.id == unboundedEvtId && e.isCompleted)) {
      await _advanceTimersIfEventCompleted(
        unboundedEvtId,
        recordMidSessionSegment: false,
      );
    }
  }

  Future<void> updateEvent(AcademicEventModel updated) async {
    final existing = state.where((e) => e.id == updated.id).firstOrNull;
    final normalized = updated.isCompleted
        ? (updated.completedAt != null
            ? updated
            : updated.copyWith(
                completedAt: existing?.completedAt ?? DateTime.now(),
              ))
        : updated.copyWith(clearCompletedAt: true);

    if (normalized.isCompleted) {
      _ref?.read(goalAchievedPromptsProvider.notifier).dismiss(normalized.id);
      await _advanceTimersIfEventCompleted(
        normalized.id,
        recordMidSessionSegment: true,
      );
    }
    await _dao.updateEvent(normalized);
    state = state.map((e) => e.id == normalized.id ? normalized : e).toList();
    await _syncNotificationForEvent(normalized.id);
    final ref = _ref;
    if (ref != null && mounted) {
      if (ref.read(pomodoroProvider).activeEventId == normalized.id) {
        ref.read(pomodoroProvider.notifier).refreshOngoingNotification();
      }
      if (ref.read(unboundedSessionProvider).activeEventId == normalized.id) {
        ref
            .read(unboundedSessionProvider.notifier)
            .syncPersistentNotification();
      }
    }
  }

  Future<void> setCompleted(
    String id,
    bool isCompleted, {
    DateTime? completedAtOverride,
    bool useOverrideWhenNull = false,
  }) async {
    final existing = state.where((e) => e.id == id).firstOrNull;
    if (existing == null || existing.isCompleted == isCompleted) return;
    if (isCompleted) {
      _ref?.read(goalAchievedPromptsProvider.notifier).dismiss(id);
      await _advanceTimersIfEventCompleted(
        id,
        recordMidSessionSegment: true,
      );
    }
    final current = state.where((e) => e.id == id).firstOrNull ?? existing;
    final updated = isCompleted
        ? current.copyWith(
            isCompleted: true,
            completedAt: useOverrideWhenNull
                ? completedAtOverride
                : (completedAtOverride ?? DateTime.now()),
            clearCompletedAt:
                useOverrideWhenNull && completedAtOverride == null,
          )
        : current.copyWith(
            isCompleted: false,
            clearCompletedAt: true,
          );
    state = state.map((e) => e.id == id ? updated : e).toList();
    await _dao.updateEvent(updated);
    await _syncNotificationForEvent(updated.id);
  }

  Future<void> toggleComplete(String id) async {
    final existing = state.where((e) => e.id == id).firstOrNull;
    if (existing == null) return;
    await setCompleted(id, !existing.isCompleted);
  }

  Future<void> deleteEvent(String id) async {
    _ref?.read(goalAchievedPromptsProvider.notifier).dismiss(id);
    await _dao.deleteEvent(id);
    state = state.where((e) => e.id != id).toList();
    await _enqueueSync(() => _notifications.cancelEventNotification(id));

    final ref = _ref;
    if (ref != null) {
      await ref
          .read(pomodoroProvider.notifier)
          .clearDeletedReferences(deletedEventId: id);
      ref
          .read(unboundedSessionProvider.notifier)
          .clearDeletedReferences(deletedEventId: id);
      await ref.read(focusSessionsProvider.notifier).reload();
    }
  }

  Future<void> incrementEventPomodoro(String eventId, [int amount = 1]) async {
    state = state.map((e) {
      if (e.id == eventId) {
        return e.copyWith(
          completedPomodoros: e.completedPomodoros + amount,
        );
      }
      return e;
    }).toList();
    await _dao.incrementEventPomodoro(eventId, amount);
  }

  Future<void> recordEventStudyTime(
    String eventId,
    int addedSeconds, {
    bool isNatural = false,
  }) async {
    final event = state.where((e) => e.id == eventId).firstOrNull;
    if (event == null) return;

    final focusMinutes = _ref?.read(settingsProvider).focusMinutes ?? 25;
    final pomodoroSeconds = (focusMinutes > 0 ? focusMinutes : 25) * 60;
    final targetSeconds = event.targetMinutes * 60;

    final eventSessions =
        await _ref?.read(focusSessionsDaoProvider).getSessionsByEvent(eventId) ??
            [];
    final totalDedicatedSeconds =
        eventSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);

    final equivalentPomos =
        pomodoroSeconds > 0 ? (totalDedicatedSeconds ~/ pomodoroSeconds) : 0;

    final positiveAdded = addedSeconds > 0 ? addedSeconds : 0;
    final previousDedicatedSeconds =
        (totalDedicatedSeconds - positiveAdded).clamp(0, totalDedicatedSeconds);
    final justReachedGoal = positiveAdded > 0 &&
        !event.isCompleted &&
        event.hasGoal &&
        targetSeconds > 0 &&
        previousDedicatedSeconds < targetSeconds &&
        totalDedicatedSeconds >= targetSeconds;

    final updated = event.copyWith(
      completedPomodoros: equivalentPomos.clamp(0, event.targetPomodoros),
    );

    state = state.map((e) => e.id == eventId ? updated : e).toList();
    await _dao.updateEvent(updated);
    await _syncNotificationForEvent(updated.id);

    if (justReachedGoal) {
      _ref?.read(goalAchievedPromptsProvider.notifier).enqueue(
            GoalAchievedPrompt(
              eventId: updated.id,
              eventTitle: updated.title,
              eventType: updated.type,
              subjectId: updated.subjectId,
              targetMinutes: updated.targetMinutes,
              dedicatedSeconds: totalDedicatedSeconds,
            ),
          );
    }
  }

  Future<void> reload() async {
    state = await _dao.getAllEvents();
    await rescheduleAllPriorityNotifications();
  }
}

final academicEventsProvider =
    StateNotifierProvider<AcademicEventsNotifier, List<AcademicEventModel>>(
        (ref) {
  final dao = ref.watch(academicEventsDaoProvider);
  return AcademicEventsNotifier(dao, [], ref);
});

final remindersDaoProvider = Provider<RemindersDao>((ref) {
  return RemindersDao(ref.watch(appDatabaseProvider));
});

class RemindersNotifier extends StateNotifier<List<ReminderModel>> {
  final RemindersDao _dao;
  final Ref? _ref;
  Future<void> _syncQueue = Future<void>.value();

  RemindersNotifier(
    this._dao,
    List<ReminderModel> initial, [
    this._ref,
  ]) : super(initial) {
    Future.microtask(rescheduleAllNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  Future<void> _enqueueSync(Future<void> Function() task) {
    final next = _syncQueue.then((_) => task()).catchError((Object _) {});
    _syncQueue = next;
    return next;
  }

  Future<void> _syncNotificationForReminder(ReminderModel reminder) {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      final current = state.where((r) => r.id == reminder.id).firstOrNull;
      if (current == null) {
        await _notifications.cancelReminderNotification(reminder.id);
        return;
      }
      final subjects = ref.read(subjectsProvider);
      final subject = current.subjectId == null
          ? null
          : subjects.where((s) => s.id == current.subjectId).firstOrNull;
      final notificationHour =
          ref.read(settingsProvider).reminderNotificationHour;
      await _notifications.scheduleReminderNotification(
        reminder: current,
        subjectName: subject?.name,
        subjectColorValue: subject?.colorValue,
        notificationHour: notificationHour,
      );
    });
  }

  Future<void> rescheduleAllNotifications() {
    return _enqueueSync(() async {
      final ref = _ref;
      if (ref == null || !mounted) return;
      await _notifications.cancelAllReminderNotifications();
      final subjects = ref.read(subjectsProvider);
      final notificationHour =
          ref.read(settingsProvider).reminderNotificationHour;
      for (final reminder in state) {
        if (!mounted) return;
        final subject = reminder.subjectId == null
            ? null
            : subjects.where((s) => s.id == reminder.subjectId).firstOrNull;
        await _notifications.scheduleReminderNotification(
          reminder: reminder,
          subjectName: subject?.name,
          subjectColorValue: subject?.colorValue,
          notificationHour: notificationHour,
        );
      }
    });
  }

  Future<ReminderModel> createReminder({
    required String title,
    String? subjectId,
    required DateTime date,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Reminder title cannot be empty.');
    }
    final cleanSubjectId =
        (subjectId != null && subjectId.trim().isNotEmpty) ? subjectId : null;
    final reminder = ReminderModel(
      id: const Uuid().v4(),
      title: trimmedTitle,
      subjectId: cleanSubjectId,
      date: date,
    );
    await _dao.insertReminder(reminder);
    if (!mounted) return reminder;
    state = [...state, reminder]
      ..sort((a, b) => a.date.compareTo(b.date));
    await _syncNotificationForReminder(reminder);
    return reminder;
  }

  Future<void> updateReminder(ReminderModel updated) async {
    final trimmedTitle = updated.title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Reminder title cannot be empty.');
    }
    final cleanSubjectId =
        (updated.subjectId != null && updated.subjectId!.trim().isNotEmpty)
            ? updated.subjectId
            : null;
    final normalized = ReminderModel(
      id: updated.id,
      title: trimmedTitle,
      subjectId: cleanSubjectId,
      date: updated.date,
    );
    await _dao.updateReminder(normalized);
    if (!mounted) return;
    state = [
      for (final r in state)
        if (r.id == normalized.id) normalized else r,
    ]..sort((a, b) => a.date.compareTo(b.date));
    await _syncNotificationForReminder(normalized);
  }

  Future<void> deleteReminder(String id) async {
    await _dao.deleteReminder(id);
    if (!mounted) return;
    state = state.where((r) => r.id != id).toList();
    await _enqueueSync(() => _notifications.cancelReminderNotification(id));
  }

  Future<void> restoreReminder(ReminderModel reminder) async {
    if (state.any((r) => r.id == reminder.id)) return;
    await _dao.insertReminder(reminder);
    if (!mounted) return;
    state = [...state, reminder]
      ..sort((a, b) => a.date.compareTo(b.date));
    await _syncNotificationForReminder(reminder);
  }

  Future<void> reload() async {
    final items = await _dao.getAllReminders();
    if (!mounted) return;
    state = items;
    await rescheduleAllNotifications();
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, List<ReminderModel>>((ref) {
  final dao = ref.watch(remindersDaoProvider);
  final notifier = RemindersNotifier(dao, const [], ref);
  return notifier;
});

final studiesActiveTabProvider = StateProvider<int>((ref) => 0);

// ==========================================
// POMODORO NOTIFIER CON RECUPERACIÓN DETERMINISTA
// ==========================================
class PomodoroPhaseCompletionEvent {
  final PomodoroPhase completedPhase;
  final String? subjectId;
  final DateTime completedAt;

  const PomodoroPhaseCompletionEvent({
    required this.completedPhase,
    this.subjectId,
    required this.completedAt,
  });
}

class PomodoroNotifier extends StateNotifier<PomodoroStateModel>
    with WidgetsBindingObserver {
  final PomodoroDao _dao;
  final Ref _ref;
  final StreamController<PomodoroPhaseCompletionEvent> _phaseCompletions =
      StreamController<PomodoroPhaseCompletionEvent>.broadcast();
  Timer? _timer;
  DateTime? _lastResumedAt;
  int? _runningBaseRemainingMs;
  int? _pausedRemainingMs;
  bool _observerAttached = false;

  void _setRunningAnchor(
    DateTime now,
    int remainingSeconds, {
    int? remainingMilliseconds,
  }) {
    _lastResumedAt = now;
    _runningBaseRemainingMs =
        remainingMilliseconds ??
        ((remainingSeconds < 0 ? 0 : remainingSeconds) * 1000);
    _pausedRemainingMs = null;
  }

  void _clearRunningAnchor({int? pausedMilliseconds}) {
    _lastResumedAt = null;
    _runningBaseRemainingMs = null;
    _pausedRemainingMs = pausedMilliseconds;
  }

  int _computeCurrentRemainingMs([DateTime? now]) {
    if (state.isIdle) {
      return state.remainingMilliseconds ??
          ((state.remainingSeconds < 0 ? 0 : state.remainingSeconds) * 1000);
    }
    if (state.status != PomodoroStatus.running ||
        _lastResumedAt == null ||
        _runningBaseRemainingMs == null) {
      return _pausedRemainingMs ??
          state.remainingMilliseconds ??
          ((state.remainingSeconds < 0 ? 0 : state.remainingSeconds) * 1000);
    }
    final current = now ?? DateTime.now();
    final elapsedMs = current.difference(_lastResumedAt!).inMilliseconds;
    return _runningBaseRemainingMs! - (elapsedMs > 0 ? elapsedMs : 0);
  }

  int _computeCurrentRemaining([DateTime? now]) {
    if (state.status != PomodoroStatus.running ||
        _lastResumedAt == null ||
        _runningBaseRemainingMs == null) {
      return state.remainingSeconds;
    }
    final remMs = _computeCurrentRemainingMs(now);
    if (remMs <= 0) {
      return remMs ~/ 1000;
    }
    return (remMs + 999) ~/ 1000;
  }

  DateTime? _computeTargetEndAt() {
    if (state.status != PomodoroStatus.running ||
        _lastResumedAt == null ||
        _runningBaseRemainingMs == null) {
      return null;
    }
    final safeMs = _runningBaseRemainingMs! > 0 ? _runningBaseRemainingMs! : 0;
    return _lastResumedAt!.add(Duration(milliseconds: safeMs));
  }

  Future<void> _persistAnchoredState() {
    if (state.isRunning &&
        _lastResumedAt != null &&
        _runningBaseRemainingMs != null) {
      final baseSeconds = (_runningBaseRemainingMs! + 999) ~/ 1000;
      return _dao.persistState(
        state: state.copyWith(
          remainingSeconds: baseSeconds,
          remainingMilliseconds: _runningBaseRemainingMs,
        ),
        lastResumedAt: _lastResumedAt,
        remainingMilliseconds: _runningBaseRemainingMs,
      );
    }
    return _dao.persistState(
      state: state,
      lastResumedAt: null,
      remainingMilliseconds: _pausedRemainingMs ?? state.remainingMilliseconds,
    );
  }

  PomodoroNotifier(this._dao, this._ref, PomodoroStateModel initial)
      : super(initial) {
    _attachLifecycleObserver();
    _notifications.bindOngoingActionHandler(_handleOngoingNotificationAction);
    _bootstrapInitialState();
  }

  DateTime? get phaseStartedAt => state.phaseStartedAt;
  DateTime? get currentSegmentStartedAt => state.currentSegmentStartedAt;
  DateTime? get targetEndAt => _computeTargetEndAt() ?? state.targetEndAt;
  DateTime? estimatedCompletionAt([DateTime? now]) {
    if (state.isIdle) return null;
    if (state.isRunning) {
      final exactEnd = _computeTargetEndAt() ?? state.targetEndAt;
      if (exactEnd != null) return exactEnd;
    }
    final reference = now ?? DateTime.now();
    final remMs = liveRemainingMilliseconds;
    return reference.add(Duration(milliseconds: remMs));
  }
  int get liveRemainingSeconds {
    final maxBound = state.totalSeconds > 0 ? state.totalSeconds : 86400;
    return _computeCurrentRemaining().clamp(0, maxBound);
  }

  int get liveRemainingMilliseconds {
    return _computeCurrentRemainingMs().clamp(0, 86400 * 1000);
  }

  Stream<PomodoroPhaseCompletionEvent> get phaseCompletions =>
      _phaseCompletions.stream;
  void refreshOngoingNotification() => _syncOngoingNotification();
  void syncNotificationSoundMode() {
    if (state.isRunning) {
      _scheduleNotificationForCurrentPhase();
    }
  }

  Future<void> _handleOngoingNotificationAction(String rawPayload) async {
    final parts = rawPayload.split('|');
    final action = parts.first;
    final sessionKey = parts.length > 1 ? parts[1] : null;

    if (action == 'refresh_ongoing') {
      await syncWithRealTime(lateAutoStart: true);
      _ref.read(unboundedSessionProvider.notifier).syncWithRealTime();
      _syncOngoingNotification();
      return;
    }

    if (action == 'closed_on_app_exit') {
      await syncWithRealTime(lateAutoStart: true);
      _ref.read(unboundedSessionProvider.notifier).syncWithRealTime();
      final unboundedNow = _ref.read(unboundedSessionProvider);
      if (!state.isRunning && !unboundedNow.isRunning) {
        _ref.read(ongoingNotificationDismissedProvider.notifier).state = true;
        await _notifications.cancelOngoingSessionNotification();
      }
      return;
    }

    // The ticker can be throttled while the app is in the background, so the
    // phase may have already ended without the state knowing it. Catch up with
    // real time before applying the action, otherwise pausing would freeze the
    // stale remaining time of a phase that is already over.
    final phaseBeforeSync = state.phase;
    final transitionedLate = await syncWithRealTime(lateAutoStart: true);
    if (action == 'close_ongoing') {
      _ref.read(ongoingNotificationDismissedProvider.notifier).state = true;
      final unboundedNow = _ref.read(unboundedSessionProvider);
      final unboundedNotifierNow = _ref.read(unboundedSessionProvider.notifier);
      if (state.isRunning) {
        pause();
      }
      if (unboundedNow.isRunning) {
        unboundedNotifierNow.pause();
      }
      await _notifications.cancelOngoingSessionNotification();
      return;
    }

    if (transitionedLate && mounted && sessionKey != 'unbounded') {
      if (action == 'pause' || action == 'toggle_pause') {
        // The phase that the button referred to is over; the transition
        // already moved on to the next one (paused or auto-started).
        return;
      }
      if ((action == 'skip_phase' || action == 'resume') &&
          state.phase != phaseBeforeSync) {
        if (state.isIdle) startCurrentPhase();
        return;
      }
    }

    final unbounded = _ref.read(unboundedSessionProvider);
    final unboundedNotifier = _ref.read(unboundedSessionProvider.notifier);

    final bool isUnboundedTarget;
    if (sessionKey != null) {
      isUnboundedTarget = sessionKey == 'unbounded';
    } else if (unbounded.isRunning) {
      isUnboundedTarget = true;
    } else if (state.isRunning) {
      isUnboundedTarget = false;
    } else if (unbounded.isPaused && !state.isPaused) {
      isUnboundedTarget = true;
    } else if (state.isPaused && !unbounded.isPaused) {
      isUnboundedTarget = false;
    } else {
      isUnboundedTarget =
          unbounded.selectedMode == ActiveSessionMode.unbounded &&
              unbounded.isPaused;
    }

    switch (action) {
      case 'pause':
        if (isUnboundedTarget) {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.unbounded);
          unboundedNotifier.pause();
        } else {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.pomodoro);
          pause();
        }
        break;
      case 'resume':
        if (isUnboundedTarget) {
          unboundedNotifier.resume();
        } else if (state.isPaused) {
          resume();
        } else {
          startCurrentPhase();
        }
        break;
      case 'toggle_pause':
        if (isUnboundedTarget) {
          if (unbounded.isRunning) {
            unboundedNotifier.setSelectedMode(ActiveSessionMode.unbounded);
            unboundedNotifier.pause();
          } else {
            unboundedNotifier.resume();
          }
        } else {
          if (state.isRunning) {
            unboundedNotifier.setSelectedMode(ActiveSessionMode.pomodoro);
            pause();
          } else if (state.isPaused) {
            resume();
          } else {
            startCurrentPhase();
          }
        }
        break;
      case 'skip_phase':
        skipToNextPhase(forceAutoStart: true);
        break;
      case 'save_unbounded':
        unawaited(unboundedNotifier.finishAndSave());
        break;
      case 'reset':
        if (isUnboundedTarget) {
          unboundedNotifier.reset(forceAutoStart: true);
        } else {
          reset(forceAutoStart: true);
        }
        break;
    }
  }

  NotificationService get _notifications =>
      _ref.read(notificationServiceProvider);
  AudioFeedbackService get _audio => _ref.read(audioFeedbackServiceProvider);

  void _attachLifecycleObserver() {
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    } catch (_) {
      _observerAttached = false;
    }
  }

  void _bootstrapInitialState() {
    Future.microtask(() {
      if (mounted) {
        unawaited(
          _ref
              .read(academicEventsProvider.notifier)
              .sanitizeCompletedActiveEvents(),
        );
      }
    });

    if (state.expiredInBackgroundAt != null) {
      final expiredAt = state.expiredInBackgroundAt;
      Future.microtask(() {
        if (mounted) {
          _handlePhaseTransition(
            isNatural: true,
            playSound: false,
            completedAtOverride: expiredAt,
          );
        }
      });
      return;
    }

    if (state.status == PomodoroStatus.running) {
      final now = DateTime.now();
      final exactRemMs = state.remainingMilliseconds ??
          ((state.remainingSeconds > 0 ? state.remainingSeconds : 0) * 1000);
      _setRunningAnchor(
        now,
        state.remainingSeconds,
        remainingMilliseconds: exactRemMs,
      );
      final spentMs =
          ((state.totalSeconds * 1000) - exactRemMs).clamp(0, 86400 * 1000);
      final recoveredPhaseStart =
          state.phaseStartedAt ?? now.subtract(Duration(milliseconds: spentMs));
      final recoveredSegmentStart = state.phase == PomodoroPhase.focus
          ? (state.currentSegmentStartedAt ?? recoveredPhaseStart)
          : null;
      final computedEnd = now.add(Duration(milliseconds: exactRemMs));
      state = state.copyWith(
        phaseStartedAt: recoveredPhaseStart,
        currentSegmentStartedAt: recoveredSegmentStart,
        clearCurrentSegment: state.phase != PomodoroPhase.focus,
        remainingMilliseconds: exactRemMs,
        targetEndAt: computedEnd,
      );
      if (exactRemMs > 0) {
        _startTicker();
        Future.microtask(() {
          if (mounted) {
            _scheduleNotificationForCurrentPhase();
          }
        });
      } else {
        Future.microtask(() {
          if (mounted) {
            _handlePhaseTransition(isNatural: true, playSound: false);
          }
        });
      }
    } else if (state.status == PomodoroStatus.paused) {
      _pausedRemainingMs = state.remainingMilliseconds ??
          ((state.remainingSeconds > 0 ? state.remainingSeconds : 0) * 1000);
      Future.microtask(() {
        if (mounted) {
          unawaited(_notifications.cancelPomodoroNotification());
          _syncOngoingNotification();
        }
      });
    } else {
      Future.microtask(() {
        if (mounted) {
          unawaited(_notifications.cancelPomodoroNotification());
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        syncWithRealTime().then((_) {
          if (mounted) _syncOngoingNotification();
        }),
      );
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      if (this.state.status == PomodoroStatus.running) {
        unawaited(_persistAnchoredState());
      }
    }
  }

  /// Catches the timer up with the real clock without shifting [_lastResumedAt]
  /// (avoiding sub-second truncation drift). Returns `true` when the current
  /// phase had already ended and a phase transition was performed.
  Future<bool> syncWithRealTime({bool lateAutoStart = false}) async {
    if (state.status != PomodoroStatus.running ||
        _lastResumedAt == null ||
        _runningBaseRemainingMs == null) {
      return false;
    }

    final now = DateTime.now();
    final baseRemMs = _runningBaseRemainingMs!;
    final elapsedMs = now.difference(_lastResumedAt!).inMilliseconds;

    if (elapsedMs > 0) {
      final newRemainingMs = baseRemMs - elapsedMs;
      if (newRemainingMs <= 0) {
        final completedAt =
            _lastResumedAt!.add(Duration(milliseconds: baseRemMs));
        _timer?.cancel();
        final playSound = elapsedMs <= (baseRemMs + 5000);
        await _handlePhaseTransition(
          isNatural: true,
          playSound: playSound,
          completedAtOverride: completedAt,
          lateAutoStart: lateAutoStart,
        );
        return true;
      } else {
        final newRemainingSec = (newRemainingMs + 999) ~/ 1000;
        final exactEnd = _computeTargetEndAt();
        if (newRemainingSec != state.remainingSeconds ||
            exactEnd != state.targetEndAt) {
          state = state.copyWith(
            remainingSeconds: newRemainingSec,
            remainingMilliseconds: newRemainingMs,
            targetEndAt: exactEnd,
          );
          _syncOngoingNotification();
        }
        _startTicker();
      }
    }
    return false;
  }

  void _scheduleNotificationForCurrentPhase() {
    final remMs = _computeCurrentRemainingMs();
    if (state.status != PomodoroStatus.running || remMs <= 0) {
      _notifications.cancelPomodoroNotification();
      _syncOngoingNotification();
      return;
    }

    final scheduledTime =
        _computeTargetEndAt() ?? DateTime.now().add(Duration(milliseconds: remMs));

    String? subjectName;
    if (state.activeSubjectId != null) {
      final subjects = _ref.read(subjectsProvider);
      subjectName =
          subjects.where((s) => s.id == state.activeSubjectId).firstOrNull?.name;
    }

    _notifications.schedulePomodoroCompletion(
      scheduledTime: scheduledTime,
      phase: state.phase,
      subjectName: subjectName,
    );
    _syncOngoingNotification();
  }

  void _syncOngoingNotification() {
    _syncUnifiedOngoingNotification(
      _ref,
      pomodoroOverride: state,
      pomodoroNotifierOverride: this,
    );
  }

  Future<void> _recordFocusSession({
    required bool isNatural,
    DateTime? completedAtOverride,
  }) async {
    if (state.phase != PomodoroPhase.focus) return;

    final segmentStart =
        state.currentSegmentStartRemainingSeconds ?? state.totalSeconds;
    final liveRem =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    final elapsed = isNatural
        ? segmentStart
        : (segmentStart - liveRem).clamp(0, 86400);

    if (elapsed >= 60) {
      final completedAt = completedAtOverride ?? DateTime.now();
      final recordedStart =
          state.currentSegmentStartedAt ?? state.phaseStartedAt;
      final startedAt = (recordedStart != null &&
              !recordedStart.isAfter(completedAt))
          ? recordedStart
          : completedAt.subtract(Duration(seconds: elapsed));
      final subjects = _ref.read(subjectsProvider);
      final events = _ref.read(academicEventsProvider);

      final validSubjectId = (state.activeSubjectId != null &&
              subjects.any((s) => s.id == state.activeSubjectId && s.isActive))
          ? state.activeSubjectId
          : null;
      final validEventId = (validSubjectId != null &&
              state.activeEventId != null &&
              events.any(
                (e) =>
                    e.id == state.activeEventId &&
                    e.subjectId == validSubjectId,
              ))
          ? state.activeEventId
          : null;

      final session = FocusSessionModel(
        id: const Uuid().v4(),
        subjectId: validSubjectId,
        academicEventId: validEventId,
        startedAt: startedAt,
        completedAt: completedAt,
        durationSeconds: elapsed,
      );
      await _ref.read(focusSessionsDaoProvider).insertSession(session);

      if (validSubjectId != null) {
        await _ref.read(subjectsProvider.notifier).addStudyTime(
              validSubjectId,
              elapsed,
              isNatural ? 1 : 0,
            );
      }

      if (validEventId != null) {
        await _ref.read(academicEventsProvider.notifier).recordEventStudyTime(
              validEventId,
              elapsed,
              isNatural: isNatural,
            );
      }

      await _ref.read(focusSessionsProvider.notifier).reload();
    }
  }

  Future<void> selectSubjectAndEvent(String? subjectId, String? eventId) async {
    final hasChanged =
        state.activeSubjectId != subjectId || state.activeEventId != eventId;
    if (!hasChanged) return;

    if (state.phase == PomodoroPhase.focus && !state.isIdle) {
      await _recordFocusSession(isNatural: false);
      if (!mounted) return;
    }

    final liveRem =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    final now = DateTime.now();
    state = state.copyWith(
      activeSubjectId: subjectId,
      activeEventId: eventId,
      clearActiveSubject: subjectId == null,
      clearActiveEvent: eventId == null,
      remainingSeconds: liveRem,
      currentSegmentStartRemainingSeconds:
          state.phase == PomodoroPhase.focus && !state.isIdle ? liveRem : null,
      currentSegmentStartedAt:
          state.phase == PomodoroPhase.focus && state.isRunning ? now : null,
      clearCurrentSegment:
          state.phase != PomodoroPhase.focus || state.isIdle,
    );
    await _persistAnchoredState();
    if (!mounted) return;
    if (state.isRunning) {
      _scheduleNotificationForCurrentPhase();
    }
  }

  Future<void> replaceActiveTargetWithoutRecording(
    String? subjectId,
    String? eventId,
  ) async {
    final liveRem =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    final now = DateTime.now();
    state = state.copyWith(
      activeSubjectId: subjectId,
      activeEventId: eventId,
      clearActiveSubject: subjectId == null,
      clearActiveEvent: eventId == null,
      remainingSeconds: liveRem,
      currentSegmentStartRemainingSeconds:
          state.phase == PomodoroPhase.focus && !state.isIdle ? liveRem : null,
      currentSegmentStartedAt:
          state.phase == PomodoroPhase.focus && state.isRunning ? now : null,
      clearCurrentSegment:
          state.phase != PomodoroPhase.focus || state.isIdle,
    );
    await _persistAnchoredState();
    if (!mounted) return;
    if (state.isRunning) {
      _scheduleNotificationForCurrentPhase();
    }
  }

  Future<void> clearDeletedReferences({
    String? deletedSubjectId,
    String? deletedEventId,
  }) async {
    final clearSub =
        deletedSubjectId != null && state.activeSubjectId == deletedSubjectId;
    final clearEvt = clearSub ||
        (deletedEventId != null && state.activeEventId == deletedEventId);
    if (!clearSub && !clearEvt) return;

    state = state.copyWith(
      clearActiveSubject: clearSub,
      clearActiveEvent: clearEvt,
    );
    await _persistAnchoredState();
    if (!mounted) return;
    if (state.isRunning) {
      _scheduleNotificationForCurrentPhase();
    } else {
      _syncOngoingNotification();
    }
  }

  Future<void> selectSubject(String? subjectId) async {
    await selectSubjectAndEvent(subjectId, null);
  }

  void startCurrentPhase() {
    if (state.phase == PomodoroPhase.focus) {
      startFocus();
    } else {
      startBreak();
    }
  }

  void startFocus() {
    unawaited(_audio.stop());
    _notifications.cancelPomodoroNotification();
    final settings = _ref.read(settingsProvider);
    final focusSeconds = settings.focusMinutes * 60;
    final now = DateTime.now();
    final isResuming = state.phase == PomodoroPhase.focus && !state.isIdle;

    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }

    final pausedCandidateMs = _pausedRemainingMs ?? state.remainingMilliseconds;
    final resumeMs = isResuming &&
            pausedCandidateMs != null &&
            ((pausedCandidateMs + 999) ~/ 1000) == state.remainingSeconds
        ? pausedCandidateMs
        : (isResuming ? state.remainingSeconds : focusSeconds) * 1000;
    final nextPhaseStart =
        isResuming ? (state.phaseStartedAt ?? now) : now;
    final nextSegmentStart =
        isResuming ? (state.currentSegmentStartedAt ?? nextPhaseStart) : now;

    _setRunningAnchor(
      now,
      isResuming ? state.remainingSeconds : focusSeconds,
      remainingMilliseconds: resumeMs,
    );
    state = state.copyWith(
      phase: PomodoroPhase.focus,
      status: PomodoroStatus.running,
      remainingSeconds: isResuming ? state.remainingSeconds : focusSeconds,
      totalSeconds: focusSeconds,
      currentSegmentStartRemainingSeconds: isResuming
          ? (state.currentSegmentStartRemainingSeconds ??
              state.remainingSeconds)
          : focusSeconds,
      phaseStartedAt: nextPhaseStart,
      currentSegmentStartedAt: nextSegmentStart,
      remainingMilliseconds: resumeMs,
      targetEndAt: now.add(Duration(milliseconds: resumeMs)),
    );

    _dao.persistState(
      state: state,
      lastResumedAt: now,
      remainingMilliseconds: resumeMs,
    );
    _ref.read(unboundedSessionProvider.notifier).pause();
    _ref
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  void startBreak() {
    unawaited(_audio.stop());
    _notifications.cancelPomodoroNotification();
    final settings = _ref.read(settingsProvider);
    final targetPhase = state.phase == PomodoroPhase.longBreak
        ? PomodoroPhase.longBreak
        : PomodoroPhase.shortBreak;
    final breakSeconds = _getPhaseDuration(targetPhase, settings);
    final now = DateTime.now();
    final isResuming = state.phase == targetPhase && !state.isIdle;

    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }

    final pausedCandidateMs = _pausedRemainingMs ?? state.remainingMilliseconds;
    final resumeBreakMs = isResuming &&
            pausedCandidateMs != null &&
            ((pausedCandidateMs + 999) ~/ 1000) == state.remainingSeconds
        ? pausedCandidateMs
        : (isResuming ? state.remainingSeconds : breakSeconds) * 1000;
    final nextPhaseStart =
        isResuming ? (state.phaseStartedAt ?? now) : now;

    _setRunningAnchor(
      now,
      isResuming ? state.remainingSeconds : breakSeconds,
      remainingMilliseconds: resumeBreakMs,
    );
    state = state.copyWith(
      phase: targetPhase,
      status: PomodoroStatus.running,
      remainingSeconds: isResuming ? state.remainingSeconds : breakSeconds,
      totalSeconds: breakSeconds,
      phaseStartedAt: nextPhaseStart,
      remainingMilliseconds: resumeBreakMs,
      targetEndAt: now.add(Duration(milliseconds: resumeBreakMs)),
      clearCurrentSegment: true,
    );

    _dao.persistState(
      state: state,
      lastResumedAt: now,
      remainingMilliseconds: resumeBreakMs,
    );
    _ref.read(unboundedSessionProvider.notifier).pause();
    _ref
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  void pause() {
    unawaited(_audio.stop());
    if (!state.isRunning) return;
    final now = DateTime.now();
    final actualRemainingMs = _computeCurrentRemainingMs(now);
    final actualRemaining =
        actualRemainingMs <= 0 ? 0 : ((actualRemainingMs + 999) ~/ 1000);
    _timer?.cancel();
    if (actualRemainingMs <= 0) {
      final baseRemMs =
          _runningBaseRemainingMs ?? (state.remainingSeconds * 1000);
      final completedAt = _lastResumedAt != null
          ? _lastResumedAt!.add(Duration(milliseconds: baseRemMs))
          : now;
      final elapsedMs = _lastResumedAt != null
          ? now.difference(_lastResumedAt!).inMilliseconds
          : 0;
      final playSound = elapsedMs <= (baseRemMs + 5000);
      unawaited(
        _handlePhaseTransition(
          isNatural: true,
          playSound: playSound,
          completedAtOverride: completedAt,
          lateAutoStart: false,
        ),
      );
      return;
    }
    _clearRunningAnchor(pausedMilliseconds: actualRemainingMs);
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(
      status: PomodoroStatus.paused,
      remainingSeconds: actualRemaining,
      remainingMilliseconds: actualRemainingMs,
      clearTargetEndAt: true,
    );
    _dao.persistState(
      state: state,
      lastResumedAt: null,
      remainingMilliseconds: actualRemainingMs,
    );
    _notifications.cancelPomodoroNotification();
    _syncOngoingNotification();
  }

  /// Debug helper to jump the active Pomodoro timer to an exact remaining
  /// duration (in seconds) while keeping timestamps and notifications in sync.
  void debugSetRemainingSeconds(int seconds) {
    unawaited(_audio.stop());
    _timer?.cancel();

    final clampedSeconds = seconds.clamp(1, 86400);
    final nextTotal =
        clampedSeconds > state.totalSeconds ? clampedSeconds : state.totalSeconds;
    final remMs = clampedSeconds * 1000;
    final elapsedSeconds = (nextTotal - clampedSeconds).clamp(0, nextTotal);
    final now = DateTime.now();
    final backdatedStart = now.subtract(Duration(seconds: elapsedSeconds));
    final isFocus = state.phase == PomodoroPhase.focus;
    final wasRunning = state.isRunning;

    if (wasRunning) {
      _setRunningAnchor(
        now,
        clampedSeconds,
        remainingMilliseconds: remMs,
      );
      state = state.copyWith(
        status: PomodoroStatus.running,
        totalSeconds: nextTotal,
        remainingSeconds: clampedSeconds,
        remainingMilliseconds: remMs,
        currentSegmentStartRemainingSeconds: isFocus ? nextTotal : null,
        phaseStartedAt: backdatedStart,
        currentSegmentStartedAt: isFocus ? backdatedStart : null,
        clearCurrentSegment: !isFocus,
        targetEndAt: now.add(Duration(milliseconds: remMs)),
      );
      _dao.persistState(
        state: state,
        lastResumedAt: now,
        remainingMilliseconds: remMs,
      );
      _ref.read(unboundedSessionProvider.notifier).pause();
      _ref
          .read(unboundedSessionProvider.notifier)
          .setSelectedMode(ActiveSessionMode.pomodoro);
      _startTicker();
      _scheduleNotificationForCurrentPhase();
      _syncOngoingNotification();
    } else {
      _clearRunningAnchor(pausedMilliseconds: remMs);
      _setWakelockSafe(false, hasBinding: _observerAttached);
      state = state.copyWith(
        status: PomodoroStatus.paused,
        totalSeconds: nextTotal,
        remainingSeconds: clampedSeconds,
        remainingMilliseconds: remMs,
        currentSegmentStartRemainingSeconds: isFocus ? nextTotal : null,
        phaseStartedAt: backdatedStart,
        currentSegmentStartedAt: isFocus ? backdatedStart : null,
        clearCurrentSegment: !isFocus,
        clearTargetEndAt: true,
      );
      _dao.persistState(
        state: state,
        lastResumedAt: null,
        remainingMilliseconds: remMs,
      );
      _ref
          .read(unboundedSessionProvider.notifier)
          .setSelectedMode(ActiveSessionMode.pomodoro);
      _notifications.cancelPomodoroNotification();
      _syncOngoingNotification();
    }
  }

  void resume() {
    unawaited(_audio.stop());
    final settings = _ref.read(settingsProvider);
    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }
    final now = DateTime.now();
    final pausedCandidateMs = _pausedRemainingMs ?? state.remainingMilliseconds;
    final resumeMs = pausedCandidateMs != null &&
            ((pausedCandidateMs + 999) ~/ 1000) == state.remainingSeconds
        ? pausedCandidateMs
        : (state.remainingSeconds * 1000);
    final spentMs =
        ((state.totalSeconds * 1000) - resumeMs).clamp(0, 86400 * 1000);
    final nextPhaseStart =
        state.phaseStartedAt ?? now.subtract(Duration(milliseconds: spentMs));
    final nextSegmentStart = state.phase == PomodoroPhase.focus
        ? (state.currentSegmentStartedAt ??
            (resumeMs >= (state.totalSeconds * 1000) ? now : nextPhaseStart))
        : null;

    _setRunningAnchor(
      now,
      state.remainingSeconds,
      remainingMilliseconds: resumeMs,
    );
    state = state.copyWith(
      status: PomodoroStatus.running,
      currentSegmentStartRemainingSeconds:
          state.phase == PomodoroPhase.focus
              ? (state.currentSegmentStartRemainingSeconds ??
                  state.remainingSeconds)
              : null,
      phaseStartedAt: nextPhaseStart,
      currentSegmentStartedAt: nextSegmentStart,
      clearCurrentSegment: state.phase != PomodoroPhase.focus,
      remainingMilliseconds: resumeMs,
      targetEndAt: now.add(Duration(milliseconds: resumeMs)),
    );
    _dao.persistState(
      state: state,
      lastResumedAt: now,
      remainingMilliseconds: resumeMs,
    );
    _ref.read(unboundedSessionProvider.notifier).pause();
    _ref
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  void reset({bool forceAutoStart = false}) {
    unawaited(_audio.stop());
    _timer?.cancel();

    final liveRemBeforeReset =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    _clearRunningAnchor();
    if (state.phase == PomodoroPhase.focus && !state.isIdle) {
      state = state.copyWith(remainingSeconds: liveRemBeforeReset);
      _recordFocusSession(isNatural: false);
    }

    final settings = _ref.read(settingsProvider);
    final duration = _getPhaseDuration(state.phase, settings);

    if (forceAutoStart) {
      _notifications.cancelPomodoroNotification();
      if (settings.preventScreenLock) {
        _setWakelockSafe(true, hasBinding: _observerAttached);
      }
      final now = DateTime.now();
      final durationMs = duration * 1000;
      _setRunningAnchor(now, duration, remainingMilliseconds: durationMs);
      state = state.copyWith(
        status: PomodoroStatus.running,
        remainingSeconds: duration,
        totalSeconds: duration,
        currentSegmentStartRemainingSeconds:
            state.phase == PomodoroPhase.focus ? duration : null,
        phaseStartedAt: now,
        currentSegmentStartedAt:
            state.phase == PomodoroPhase.focus ? now : null,
        clearCurrentSegment: state.phase != PomodoroPhase.focus,
        remainingMilliseconds: durationMs,
        targetEndAt: now.add(Duration(milliseconds: durationMs)),
      );
      _dao.persistState(
        state: state,
        lastResumedAt: now,
        remainingMilliseconds: durationMs,
      );
      _startTicker();
      _scheduleNotificationForCurrentPhase();
      return;
    }

    _setWakelockSafe(false, hasBinding: _observerAttached);
    _notifications.cancelAllPomodoroNotifications();
    state = state.copyWith(
      status: PomodoroStatus.idle,
      remainingSeconds: duration,
      totalSeconds: duration,
      remainingMilliseconds: duration * 1000,
      clearCurrentSegment: true,
      clearPhaseStartedAt: true,
      clearTargetEndAt: true,
    );
    _dao.persistState(
      state: state,
      lastResumedAt: null,
      remainingMilliseconds: duration * 1000,
    );
  }

  void skipToNextPhase({bool forceAutoStart = false}) {
    unawaited(_audio.stop());
    _timer?.cancel();
    final liveRemBeforeSkip =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    _clearRunningAnchor();
    if (!state.isIdle && liveRemBeforeSkip != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: liveRemBeforeSkip);
    }
    if (forceAutoStart) {
      _notifications.cancelPomodoroNotification();
    } else {
      _notifications.cancelAllPomodoroNotifications();
    }
    _handlePhaseTransition(isNatural: false, forceAutoStart: forceAutoStart);
  }

  int get currentUnsavedFocusElapsedSeconds {
    if (state.phase != PomodoroPhase.focus || state.isIdle) return 0;
    final segmentStart =
        state.currentSegmentStartRemainingSeconds ?? state.totalSeconds;
    final rem = state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    return (segmentStart - rem).clamp(0, 86400);
  }

  Future<({int pomodorosEarned, int secondsSaved})> cancelSession({
    bool saveProgress = true,
  }) async {
    _timer?.cancel();
    final liveRemBeforeCancel =
        state.isRunning ? liveRemainingSeconds : state.remainingSeconds;
    _clearRunningAnchor();
    unawaited(_audio.stop());
    _setWakelockSafe(false, hasBinding: _observerAttached);
    _notifications.cancelAllPomodoroNotifications();

    int secondsSaved = 0;
    int pomodorosEarned = 0;
    if (saveProgress && state.phase == PomodoroPhase.focus && !state.isIdle) {
      if (liveRemBeforeCancel != state.remainingSeconds) {
        state = state.copyWith(remainingSeconds: liveRemBeforeCancel);
      }
      final segmentStart =
          state.currentSegmentStartRemainingSeconds ?? state.totalSeconds;
      final elapsed =
          (segmentStart - liveRemBeforeCancel).clamp(0, 86400);
      if (elapsed >= 60) {
        final focusMinutes = _ref.read(settingsProvider).focusMinutes;
        final pomoUnitSeconds = (focusMinutes > 0 ? focusMinutes : 25) * 60;
        secondsSaved = elapsed;
        pomodorosEarned = (elapsed / pomoUnitSeconds).round();
        await _recordFocusSession(isNatural: false);
      }
    }

    final wasLongBreak = state.phase == PomodoroPhase.longBreak;
    final wasShortBreak = state.phase == PomodoroPhase.shortBreak;
    final nextCycleOnCancel = wasLongBreak
        ? 1
        : (wasShortBreak ? (state.currentCycle + 1) : state.currentCycle);

    final settings = _ref.read(settingsProvider);
    final focusSeconds = settings.focusMinutes * 60;
    state = state.copyWith(
      phase: PomodoroPhase.focus,
      status: PomodoroStatus.idle,
      remainingSeconds: focusSeconds,
      totalSeconds: focusSeconds,
      remainingMilliseconds: focusSeconds * 1000,
      currentCycle: nextCycleOnCancel,
      cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
      clearCurrentSegment: true,
      clearPhaseStartedAt: true,
      clearTargetEndAt: true,
    );
    await _dao.persistState(
      state: state,
      lastResumedAt: null,
      remainingMilliseconds: focusSeconds * 1000,
    );
    return (pomodorosEarned: pomodorosEarned, secondsSaved: secondsSaved);
  }

  void _startTicker() {
    _timer?.cancel();
    if (state.status != PomodoroStatus.running) return;
    final remMs = _computeCurrentRemainingMs();
    if (remMs <= 0) {
      _onTickerFire();
      return;
    }
    final displayedSec = (remMs + 999) ~/ 1000;
    final nextBoundaryRemMs = (displayedSec - 1) * 1000;
    final delayMs = ((remMs - nextBoundaryRemMs) + 12).clamp(16, 1050);
    _timer = Timer(Duration(milliseconds: delayMs), _onTickerFire);
  }

  void _onTickerFire() {
    if (!mounted || state.status != PomodoroStatus.running) {
      _timer?.cancel();
      return;
    }
    final remMs = _computeCurrentRemainingMs();
    if (remMs > 0) {
      final displayedSec = (remMs + 999) ~/ 1000;
      if (displayedSec != state.remainingSeconds) {
        state = state.copyWith(
          remainingSeconds: displayedSec,
          remainingMilliseconds: remMs,
        );
      }
      _startTicker();
    } else {
      _timer?.cancel();
      final lateByMs = -remMs;
      if (lateByMs > 5000) {
        unawaited(syncWithRealTime(lateAutoStart: true));
      } else {
        final exactCompletedAt = _computeTargetEndAt();
        _handlePhaseTransition(
          isNatural: true,
          completedAtOverride: exactCompletedAt,
        );
      }
    }
  }

  Future<void> _handlePhaseTransition({
    bool isNatural = true,
    bool playSound = true,
    DateTime? completedAtOverride,
    bool forceAutoStart = false,
    bool lateAutoStart = false,
  }) async {
    final settings = _ref.read(settingsProvider);
    final isBackgroundRecovery = completedAtOverride != null &&
        DateTime.now().difference(completedAtOverride).inMilliseconds.abs() >
            5000;
    bool isForeground = true;
    try {
      isForeground =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    } catch (_) {}

    if (isNatural) {
      final actualCompletedAt = completedAtOverride ?? DateTime.now();
      if (!_phaseCompletions.isClosed &&
          DateTime.now().difference(actualCompletedAt).inSeconds.abs() <= 30) {
        _phaseCompletions.add(
          PomodoroPhaseCompletionEvent(
            completedPhase: state.phase,
            subjectId: state.activeSubjectId,
            completedAt: actualCompletedAt,
          ),
        );
      }

      if (playSound && !isMobileSoundMutedForLocalCast(_ref)) {
        final sound = state.phase == PomodoroPhase.focus
            ? settings.completionSound
            : settings.breakCompletionSound;
        await _audio.playCompletionAlert(sound);
      }

      if (!isForeground && !isBackgroundRecovery) {
        String? subjectName;
        if (state.activeSubjectId != null) {
          final subjects = _ref.read(subjectsProvider);
          subjectName = subjects
              .where((s) => s.id == state.activeSubjectId)
              .firstOrNull
              ?.name;
        }
        await _notifications.showImmediateCompletionNotification(
          phase: state.phase,
          subjectName: subjectName,
        );
      } else {
        await _notifications.cancelPomodoroNotification();
      }
    } else if (forceAutoStart) {
      await _notifications.cancelPomodoroNotification();
    } else {
      await _notifications.cancelAllPomodoroNotifications();
    }

    if (state.phase == PomodoroPhase.focus) {
      await _recordFocusSession(
        isNatural: isNatural,
        completedAtOverride: completedAtOverride,
      );

      final isLongBreak = state.currentCycle >= settings.cyclesBeforeLongBreak;
      final breakSeconds = isLongBreak
          ? settings.longBreakMinutes * 60
          : settings.shortBreakMinutes * 60;
      final breakMs = breakSeconds * 1000;

      final autoRun =
          (forceAutoStart || settings.autoStartBreaks) &&
              (!isBackgroundRecovery || lateAutoStart);
      final nowBreak = DateTime.now();

      if (autoRun) {
        _setRunningAnchor(nowBreak, breakSeconds, remainingMilliseconds: breakMs);
      } else {
        _clearRunningAnchor(pausedMilliseconds: breakMs);
      }

      state = state.copyWith(
        phase: isLongBreak ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak,
        status: autoRun
            ? PomodoroStatus.running
            : (isNatural ? PomodoroStatus.paused : PomodoroStatus.idle),
        remainingSeconds: breakSeconds,
        totalSeconds: breakSeconds,
        remainingMilliseconds: breakMs,
        currentCycle: state.currentCycle,
        cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
        phaseStartedAt: autoRun ? nowBreak : null,
        clearPhaseStartedAt: !autoRun,
        targetEndAt:
            autoRun ? nowBreak.add(Duration(milliseconds: breakMs)) : null,
        clearTargetEndAt: !autoRun,
        clearCurrentSegment: true,
      );

      await _dao.persistState(
        state: state,
        lastResumedAt: autoRun ? nowBreak : null,
        remainingMilliseconds: breakMs,
      );

      if (autoRun) {
        _startTicker();
        _scheduleNotificationForCurrentPhase();
      }
    } else {
      final nextCycle = (state.phase == PomodoroPhase.longBreak)
          ? 1
          : (state.currentCycle + 1);

      final focusSeconds = settings.focusMinutes * 60;
      final focusMs = focusSeconds * 1000;
      final autoRun =
          (forceAutoStart || settings.autoStartFocus) &&
              (!isBackgroundRecovery || lateAutoStart);
      final nowFocus = DateTime.now();

      if (autoRun) {
        _setRunningAnchor(nowFocus, focusSeconds, remainingMilliseconds: focusMs);
      } else {
        _clearRunningAnchor(pausedMilliseconds: focusMs);
      }

      state = state.copyWith(
        phase: PomodoroPhase.focus,
        status: autoRun
            ? PomodoroStatus.running
            : (isNatural ? PomodoroStatus.paused : PomodoroStatus.idle),
        remainingSeconds: focusSeconds,
        totalSeconds: focusSeconds,
        remainingMilliseconds: focusMs,
        currentCycle: nextCycle,
        cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
        currentSegmentStartRemainingSeconds: focusSeconds,
        phaseStartedAt: autoRun ? nowFocus : null,
        clearPhaseStartedAt: !autoRun,
        currentSegmentStartedAt: autoRun ? nowFocus : null,
        targetEndAt:
            autoRun ? nowFocus.add(Duration(milliseconds: focusMs)) : null,
        clearTargetEndAt: !autoRun,
      );

      await _dao.persistState(
        state: state,
        lastResumedAt: autoRun ? nowFocus : null,
        remainingMilliseconds: focusMs,
      );

      if (autoRun) {
        _startTicker();
        _scheduleNotificationForCurrentPhase();
      }
    }
    if (isNatural && _ref.read(ongoingNotificationDismissedProvider)) {
      _ref.read(ongoingNotificationDismissedProvider.notifier).state = false;
    }
    _syncOngoingNotification();
  }

  void syncSettings(PomodoroSettingsModel settings) {
    final isUnstartedPhase = state.isIdle ||
        (state.isPaused &&
            state.totalSeconds > 0 &&
            state.remainingSeconds == state.totalSeconds);
    final nextDuration =
        isUnstartedPhase ? _getPhaseDuration(state.phase, settings) : null;
    if (nextDuration != null) {
      _pausedRemainingMs = nextDuration * 1000;
    }
    state = state.copyWith(
      cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
      remainingSeconds: nextDuration,
      totalSeconds: nextDuration,
      remainingMilliseconds: nextDuration != null ? nextDuration * 1000 : null,
      currentSegmentStartRemainingSeconds: nextDuration,
    );
    unawaited(_persistAnchoredState());
    _syncOngoingNotification();
  }

  int _getPhaseDuration(PomodoroPhase phase, PomodoroSettingsModel settings) {
    switch (phase) {
      case PomodoroPhase.focus:
        return settings.focusMinutes * 60;
      case PomodoroPhase.shortBreak:
        return settings.shortBreakMinutes * 60;
      case PomodoroPhase.longBreak:
        return settings.longBreakMinutes * 60;
    }
  }

  Future<void> reload() async {
    _timer?.cancel();
    _clearRunningAnchor();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = await _dao.getStateWithDeterministicRecovery();
    _bootstrapInitialState();
  }

  /// Solo desarrollo (`kDebugMode` o usuario `[DEBUG]`): inicia la fase indicada
  /// a pocos segundos de terminar para probar en vivo sonido y notificación real.
  Future<void> debugStartCountdownAtSeconds({
    int seconds = 5,
    PomodoroPhase? phase,
  }) async {
    if (!_ref.read(isDebugModeUnlockedProvider)) return;
    _timer?.cancel();
    await _notifications.cancelAllPomodoroNotifications();
    final settings = _ref.read(settingsProvider);
    final targetPhase = phase ?? state.phase;
    final clampedSeconds = seconds < 2 ? 2 : seconds;
    final fullDuration = _getPhaseDuration(targetPhase, settings);
    final total = fullDuration >= clampedSeconds ? fullDuration : clampedSeconds;
    final now = DateTime.now();

    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }

    final clampedMs = clampedSeconds * 1000;
    _setRunningAnchor(now, clampedSeconds, remainingMilliseconds: clampedMs);
    state = state.copyWith(
      phase: targetPhase,
      status: PomodoroStatus.running,
      remainingSeconds: clampedSeconds,
      totalSeconds: total,
      remainingMilliseconds: clampedMs,
      phaseStartedAt: now,
      currentSegmentStartRemainingSeconds:
          targetPhase == PomodoroPhase.focus ? clampedSeconds : null,
      currentSegmentStartedAt:
          targetPhase == PomodoroPhase.focus ? now : null,
      clearCurrentSegment: targetPhase != PomodoroPhase.focus,
      targetEndAt: now.add(Duration(milliseconds: clampedMs)),
    );
    await _dao.persistState(
      state: state,
      lastResumedAt: now,
      remainingMilliseconds: clampedMs,
    );
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  @override
  void dispose() {
    if (_observerAttached) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
    }
    _timer?.cancel();
    _phaseCompletions.close();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    super.dispose();
  }
}

final pomodoroProvider =
    StateNotifierProvider<PomodoroNotifier, PomodoroStateModel>((ref) {
  final dao = ref.watch(pomodoroDaoProvider);
  return PomodoroNotifier(dao, ref, PomodoroStateModel());
});

// ==========================================
// FOCUS SESSIONS NOTIFIER
// ==========================================
class FocusSessionsNotifier extends StateNotifier<List<FocusSessionModel>> {
  final FocusSessionsDao _dao;
  final Ref? _ref;

  FocusSessionsNotifier(this._dao, List<FocusSessionModel> initial, [this._ref])
      : super(initial);

  Future<void> reload() async {
    state = await _dao.getAllSessions();
  }

  Future<void> deleteSession(String sessionId) async {
    final session = state.where((s) => s.id == sessionId).firstOrNull;
    if (session == null) return;

    await _dao.deleteSession(sessionId);
    state = state.where((s) => s.id != sessionId).toList();

    final ref = _ref;
    if (ref != null) {
      if (session.subjectId != null) {
        await ref
            .read(subjectsProvider.notifier)
            .syncSubjectStats(session.subjectId!);
      }
      if (session.academicEventId != null) {
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(session.academicEventId!, 0);
      }
    }
  }

  Future<void> restoreSession(FocusSessionModel session) async {
    if (state.any((s) => s.id == session.id)) return;
    await _dao.insertSession(session);
    state = [...state, session]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    final ref = _ref;
    if (ref != null) {
      if (session.subjectId != null) {
        await ref
            .read(subjectsProvider.notifier)
            .syncSubjectStats(session.subjectId!);
      }
      if (session.academicEventId != null) {
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(session.academicEventId!, 0);
      }
    }
  }

  Future<void> updateSession(FocusSessionModel updated) async {
    final oldSession = state.where((s) => s.id == updated.id).firstOrNull;
    if (oldSession == null) return;

    await _dao.updateSession(updated);
    state = state.map((s) => s.id == updated.id ? updated : s).toList();

    final ref = _ref;
    if (ref != null) {
      if (oldSession.subjectId != null) {
        await ref
            .read(subjectsProvider.notifier)
            .syncSubjectStats(oldSession.subjectId!);
      }
      if (updated.subjectId != null &&
          updated.subjectId != oldSession.subjectId) {
        await ref
            .read(subjectsProvider.notifier)
            .syncSubjectStats(updated.subjectId!);
      }

      if (oldSession.academicEventId != null) {
        final sameEventDelta =
            updated.academicEventId == oldSession.academicEventId
                ? (updated.durationSeconds - oldSession.durationSeconds)
                : 0;
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(
              oldSession.academicEventId!,
              sameEventDelta > 0 ? sameEventDelta : 0,
            );
      }
      if (updated.academicEventId != null &&
          updated.academicEventId != oldSession.academicEventId) {
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(
              updated.academicEventId!,
              updated.durationSeconds,
            );
      }
    }
  }
}

final focusSessionsProvider =
    StateNotifierProvider<FocusSessionsNotifier, List<FocusSessionModel>>(
        (ref) {
  final dao = ref.watch(focusSessionsDaoProvider);
  return FocusSessionsNotifier(dao, [], ref);
});

// ==========================================
// PROFILE NOTIFIER
// ==========================================
class ProfileNotifier extends StateNotifier<StudentProfileModel> {
  final ProfileDao _dao;

  ProfileNotifier(this._dao, StudentProfileModel initial) : super(initial);

  Future<void> updateProfile(StudentProfileModel updated) async {
    state = updated;
    await _dao.saveProfile(updated);
  }

  Future<void> reload() async {
    state = await _dao.getProfile();
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, StudentProfileModel>((ref) {
  final dao = ref.watch(profileDaoProvider);
  return ProfileNotifier(dao, StudentProfileModel());
});

final isDebugModeUnlockedProvider = Provider<bool>((ref) {
  final profile = ref.watch(profileProvider);
  return kDebugMode || profile.hasDebugUnlockName;
});

// ==========================================
// SETTINGS NOTIFIER
// ==========================================
class SettingsNotifier extends StateNotifier<PomodoroSettingsModel> {
  final PomodoroDao _dao;
  final Ref? _ref;

  SettingsNotifier(this._dao, PomodoroSettingsModel initial, [this._ref])
      : super(initial);

  Future<void> updateSettings(PomodoroSettingsModel updated) async {
    final priorityNoticeOrTimeFormatChanged =
        state.priorityEventNoticeDays != updated.priorityEventNoticeDays ||
            state.use24HourFormat != updated.use24HourFormat;
    final unattendedSettingsChanged =
        state.notifyUnattendedSubjects != updated.notifyUnattendedSubjects ||
            state.unattendedDaysThreshold != updated.unattendedDaysThreshold;
    final persistentChanged = state.persistentPomodoroNotification !=
        updated.persistentPomodoroNotification;
    final muteLocalCastChanged = state.muteMobileSoundsDuringLocalCast !=
        updated.muteMobileSoundsDuringLocalCast;
    final reminderHourChanged =
        state.reminderNotificationHour != updated.reminderNotificationHour;
    final languageChanged = state.languageCode != updated.languageCode;
    state = updated;
    if (languageChanged) {
      NotificationService().setLanguageCode(updated.languageCode);
    }
    if (muteLocalCastChanged) {
      final ref = _ref;
      if (ref != null) {
        final shouldMute = ref.read(isLocalCastActiveProvider) &&
            updated.muteMobileSoundsDuringLocalCast;
        ref.read(audioFeedbackServiceProvider).setMutedByLocalCast(shouldMute);
        ref.read(notificationServiceProvider).setPomodoroSoundMuted(shouldMute);
        ref.read(pomodoroProvider.notifier).syncNotificationSoundMode();
      }
    }
    await _dao.saveSettings(updated);
    _ref?.read(pomodoroProvider.notifier).syncSettings(updated);
    if (persistentChanged || languageChanged) {
      _ref?.read(unboundedSessionProvider.notifier).syncPersistentNotification();
    }
    if (priorityNoticeOrTimeFormatChanged || languageChanged) {
      await _ref
          ?.read(academicEventsProvider.notifier)
          .rescheduleAllPriorityNotifications();
    }
    if (unattendedSettingsChanged || languageChanged) {
      await _ref
          ?.read(subjectsProvider.notifier)
          .rescheduleAllUnattendedSubjectNotifications();
    }
    if (reminderHourChanged || languageChanged) {
      await _ref?.read(remindersProvider.notifier).rescheduleAllNotifications();
    }
  }

  Future<void> resetToDefaults() async {
    final defaults = PomodoroSettingsModel();
    state = defaults;
    NotificationService().setLanguageCode(defaults.languageCode);
    final ref = _ref;
    if (ref != null) {
      final shouldMute = ref.read(isLocalCastActiveProvider) &&
          defaults.muteMobileSoundsDuringLocalCast;
      ref.read(audioFeedbackServiceProvider).setMutedByLocalCast(shouldMute);
      ref.read(notificationServiceProvider).setPomodoroSoundMuted(shouldMute);
    }
    await _dao.saveSettings(defaults);
    _ref?.read(pomodoroProvider.notifier).syncSettings(defaults);
    _ref?.read(unboundedSessionProvider.notifier).syncPersistentNotification();
    await _ref
        ?.read(academicEventsProvider.notifier)
        .rescheduleAllPriorityNotifications();
    await _ref
        ?.read(subjectsProvider.notifier)
        .rescheduleAllUnattendedSubjectNotifications();
    await _ref?.read(remindersProvider.notifier).rescheduleAllNotifications();
  }

  Future<void> setLanguagePreference(AppLanguagePreference preference) async {
    final code = preference.languageCode;
    await updateSettings(
      state.copyWith(
        languageCode: code,
        clearLanguageCode: code == null,
      ),
    );
  }

  Future<void> reload() async {
    state = await _dao.getSettings();
    NotificationService().setLanguageCode(state.languageCode);
    final ref = _ref;
    if (ref != null) {
      final shouldMute = ref.read(isLocalCastActiveProvider) &&
          state.muteMobileSoundsDuringLocalCast;
      ref.read(audioFeedbackServiceProvider).setMutedByLocalCast(shouldMute);
      ref.read(notificationServiceProvider).setPomodoroSoundMuted(shouldMute);
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, PomodoroSettingsModel>((ref) {
  final dao = ref.watch(pomodoroDaoProvider);
  return SettingsNotifier(dao, PomodoroSettingsModel(), ref);
});

/// Single source of truth for the manually selected application [Locale].
/// Returns `null` when following the device's system language.
final selectedLocaleProvider = Provider<Locale?>((ref) {
  final code = ref.watch(settingsProvider.select((s) => s.languageCode));
  return code != null ? Locale(code) : null;
});

// ==========================================
// SESIÓN SIN LÍMITES (CRONÓMETRO CONTINUO CON RELOJ REAL + PERSISTENCIA)
// ==========================================
class UnboundedSessionNotifier extends StateNotifier<UnboundedSessionState>
    with WidgetsBindingObserver {
  final Ref _ref;
  final PomodoroDao? _dao;
  Timer? _timer;
  DateTime? _lastResumedAt;
  DateTime? _sessionStartedAt;
  int _baseElapsedMs;
  bool _observerAttached = false;

  UnboundedSessionNotifier(
    this._ref, {
    PomodoroDao? dao,
    UnboundedSessionState initial = const UnboundedSessionState(),
  })  : _dao = dao, // ignore: prefer_initializing_formals
        _baseElapsedMs = initial.elapsedMilliseconds ??
            ((initial.elapsedSeconds < 0 ? 0 : initial.elapsedSeconds) * 1000),
        _sessionStartedAt = initial.sessionStartedAt,
        super(initial) {
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    } catch (_) {
      _observerAttached = false;
    }
    _bootstrapInitialState();
  }

  void _bootstrapInitialState() {
    if (state.isRunning) {
      final now = DateTime.now();
      _lastResumedAt = now;
      _sessionStartedAt = state.sessionStartedAt ??
          now.subtract(Duration(milliseconds: _baseElapsedMs));
      final settings = _ref.read(settingsProvider);
      if (settings.preventScreenLock) {
        _setWakelockSafe(true, hasBinding: _observerAttached);
      }
      state = state.copyWith(
        elapsedSeconds: _baseElapsedMs ~/ 1000,
        elapsedMilliseconds: _baseElapsedMs,
        sessionStartedAt: _sessionStartedAt,
      );
      _dao?.persistUnboundedState(
        state: state,
        lastResumedAt: now,
        elapsedMilliseconds: _baseElapsedMs,
      );
      _startTicker();
      Future.microtask(() {
        if (mounted) {
          syncPersistentNotification();
        }
      });
    } else if (state.isPaused) {
      _sessionStartedAt = state.sessionStartedAt;
      Future.microtask(() {
        if (mounted) {
          syncPersistentNotification();
        }
      });
    }
  }

  DateTime? get sessionStartedAt => _sessionStartedAt ?? state.sessionStartedAt;
  AudioFeedbackService get _audio => _ref.read(audioFeedbackServiceProvider);
  int get currentElapsedSeconds => _computeCurrentElapsed();
  int get currentElapsedMilliseconds => _computeCurrentElapsedMs();

  void syncPersistentNotification() {
    _syncUnifiedOngoingNotification(
      _ref,
      unboundedOverride: state,
      unboundedNotifierOverride: this,
    );
  }

  void _startTicker() {
    _timer?.cancel();
    if (!state.isRunning || _lastResumedAt == null) return;
    final elapMs = _computeCurrentElapsedMs();
    final displayedSec = elapMs ~/ 1000;
    final nextBoundaryMs = (displayedSec + 1) * 1000;
    final delayMs = ((nextBoundaryMs - elapMs) + 12).clamp(16, 1050);
    _timer = Timer(Duration(milliseconds: delayMs), _onTickerFire);
  }

  void _onTickerFire() {
    if (!mounted || !state.isRunning || _lastResumedAt == null) {
      _timer?.cancel();
      return;
    }
    final nextMs = _computeCurrentElapsedMs();
    final nextSec = nextMs ~/ 1000;
    if (nextSec != state.elapsedSeconds) {
      state = state.copyWith(
        elapsedSeconds: nextSec,
        elapsedMilliseconds: nextMs,
      );
    }
    _startTicker();
  }

  Future<void> _persist() async {
    final dao = _dao;
    if (dao == null) return;
    if (state.isRunning && _lastResumedAt != null) {
      await dao.persistUnboundedState(
        state: state.copyWith(
          elapsedSeconds: _baseElapsedMs ~/ 1000,
          elapsedMilliseconds: _baseElapsedMs,
          sessionStartedAt: _sessionStartedAt,
        ),
        lastResumedAt: _lastResumedAt,
        elapsedMilliseconds: _baseElapsedMs,
      );
      return;
    }
    await dao.persistUnboundedState(
      state: state.copyWith(
        elapsedMilliseconds: _baseElapsedMs,
        sessionStartedAt: _sessionStartedAt,
      ),
      lastResumedAt: null,
      elapsedMilliseconds: _baseElapsedMs,
    );
  }

  int _computeCurrentElapsedMs([DateTime? now]) {
    final safeBase = _baseElapsedMs < 0 ? 0 : _baseElapsedMs;
    if (!state.isRunning || _lastResumedAt == null) {
      return safeBase;
    }
    final current = now ?? DateTime.now();
    final deltaMs = current.difference(_lastResumedAt!).inMilliseconds;
    return safeBase + (deltaMs > 0 ? deltaMs : 0);
  }

  int _computeCurrentElapsed([DateTime? now]) {
    return _computeCurrentElapsedMs(now) ~/ 1000;
  }

  @override
  // ignore: avoid_renaming_method_parameters
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      syncWithRealTime();
      syncPersistentNotification();
    } else if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.inactive ||
        lifecycleState == AppLifecycleState.detached) {
      unawaited(_persist());
    }
  }

  void syncWithRealTime([DateTime? now]) {
    if (!state.isRunning || _lastResumedAt == null) return;
    final nextSec = _computeCurrentElapsed(now);
    if (nextSec != state.elapsedSeconds) {
      state = state.copyWith(elapsedSeconds: nextSec);
    }
    _startTicker();
  }

  void setSelectedMode(ActiveSessionMode mode) {
    if (state.selectedMode == mode) return;
    state = state.copyWith(selectedMode: mode);
    unawaited(_persist());
    final pomodoro = _ref.read(pomodoroProvider);
    if (!state.isRunning && !pomodoro.isRunning) {
      syncPersistentNotification();
    }
  }

  Future<void> selectSubjectAndEvent(
    String? subjectId,
    String? eventId,
  ) async {
    if (state.activeSubjectId == subjectId && state.activeEventId == eventId) {
      return;
    }

    final currentElapsed = _computeCurrentElapsed();
    if (currentElapsed >= 60) {
      await _saveCurrentSession(overrideSeconds: currentElapsed);
      _baseElapsedMs = 0;
      final now = DateTime.now();
      _lastResumedAt = state.isRunning ? now : null;
      _sessionStartedAt = state.isRunning ? now : null;
      state = state.copyWith(
        elapsedSeconds: 0,
        elapsedMilliseconds: 0,
        sessionStartedAt: _sessionStartedAt,
        clearSessionStartedAt: !state.isRunning,
        activeSubjectId: subjectId,
        activeEventId: eventId,
        clearActiveSubject: subjectId == null,
        clearActiveEvent: eventId == null,
      );
    } else {
      state = state.copyWith(
        activeSubjectId: subjectId,
        activeEventId: eventId,
        clearActiveSubject: subjectId == null,
        clearActiveEvent: eventId == null,
      );
    }
    await _persist();
    syncPersistentNotification();
  }

  Future<void> replaceActiveTargetWithoutRecording(
    String? subjectId,
    String? eventId,
  ) async {
    state = state.copyWith(
      activeSubjectId: subjectId,
      activeEventId: eventId,
      clearActiveSubject: subjectId == null,
      clearActiveEvent: eventId == null,
    );
    await _persist();
    syncPersistentNotification();
  }

  void clearDeletedReferences({
    String? deletedSubjectId,
    String? deletedEventId,
  }) {
    final clearSub =
        deletedSubjectId != null && state.activeSubjectId == deletedSubjectId;
    final clearEvt = clearSub ||
        (deletedEventId != null && state.activeEventId == deletedEventId);
    if (!clearSub && !clearEvt) return;

    state = state.copyWith(
      clearActiveSubject: clearSub,
      clearActiveEvent: clearEvt,
    );
    unawaited(_persist());
    syncPersistentNotification();
  }

  void start() {
    if (state.isRunning) return;
    unawaited(_audio.stop());
    _ref.read(pomodoroProvider.notifier).pause();
    _timer?.cancel();
    final settings = _ref.read(settingsProvider);
    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }
    String? nextSubjectId = state.activeSubjectId;
    String? nextEventId = state.activeEventId;
    if (nextSubjectId == null) {
      final pomo = _ref.read(pomodoroProvider);
      nextSubjectId = pomo.activeSubjectId;
      nextEventId = pomo.activeEventId;
    }
    final now = DateTime.now();
    _sessionStartedAt ??= state.sessionStartedAt;
    if (_baseElapsedMs == 0 || _sessionStartedAt == null) {
      _sessionStartedAt = _baseElapsedMs > 0
          ? now.subtract(Duration(milliseconds: _baseElapsedMs))
          : now;
    }
    _lastResumedAt = now;
    state = state.copyWith(
      isRunning: true,
      selectedMode: ActiveSessionMode.unbounded,
      activeSubjectId: nextSubjectId,
      activeEventId: nextEventId,
      sessionStartedAt: _sessionStartedAt,
      elapsedMilliseconds: _baseElapsedMs,
    );
    unawaited(_persist());
    _startTicker();
    syncPersistentNotification();
  }

  void pause() {
    unawaited(_audio.stop());
    if (!state.isRunning) return;
    final computedMs = _computeCurrentElapsedMs();
    _baseElapsedMs = computedMs >= 1000 ? computedMs : 1000;
    _lastResumedAt = null;
    _timer?.cancel();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(
      elapsedSeconds: _baseElapsedMs ~/ 1000,
      elapsedMilliseconds: _baseElapsedMs,
      sessionStartedAt: _sessionStartedAt,
      isRunning: false,
    );
    unawaited(_persist());
    syncPersistentNotification();
  }

  void resume() {
    start();
  }

  /// Debug helper to jump the Unbounded stopwatch to an exact elapsed
  /// duration (in seconds) while keeping start timestamp and persistence in sync.
  void debugSetElapsedSeconds(int seconds) {
    unawaited(_audio.stop());
    _timer?.cancel();

    final clampedSeconds = seconds.clamp(0, 86400);
    final elapsedMs = clampedSeconds * 1000;
    final now = DateTime.now();
    final wasRunning = state.isRunning;

    _baseElapsedMs = elapsedMs;
    _sessionStartedAt = clampedSeconds > 0
        ? now.subtract(Duration(seconds: clampedSeconds))
        : null;

    if (wasRunning) {
      _lastResumedAt = now;
      state = state.copyWith(
        elapsedSeconds: clampedSeconds,
        elapsedMilliseconds: elapsedMs,
        sessionStartedAt: _sessionStartedAt ?? now,
        isRunning: true,
        selectedMode: ActiveSessionMode.unbounded,
      );
      unawaited(_persist());
      _startTicker();
      syncPersistentNotification();
    } else {
      _lastResumedAt = null;
      _setWakelockSafe(false, hasBinding: _observerAttached);
      state = state.copyWith(
        elapsedSeconds: clampedSeconds,
        elapsedMilliseconds: elapsedMs,
        sessionStartedAt: _sessionStartedAt,
        clearSessionStartedAt: clampedSeconds == 0,
        isRunning: false,
        selectedMode: ActiveSessionMode.unbounded,
      );
      unawaited(_persist());
      syncPersistentNotification();
    }
  }

  void reset({bool forceAutoStart = false}) {
    unawaited(_audio.stop());
    _timer?.cancel();
    _baseElapsedMs = 0;
    if (forceAutoStart) {
      final settings = _ref.read(settingsProvider);
      if (settings.preventScreenLock) {
        _setWakelockSafe(true, hasBinding: _observerAttached);
      }
      final now = DateTime.now();
      _lastResumedAt = now;
      _sessionStartedAt = now;
      state = state.copyWith(
        elapsedSeconds: 0,
        elapsedMilliseconds: 0,
        sessionStartedAt: now,
        isRunning: true,
      );
      unawaited(_persist());
      _startTicker();
      syncPersistentNotification();
      return;
    }
    _lastResumedAt = null;
    _sessionStartedAt = null;
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(
      elapsedSeconds: 0,
      elapsedMilliseconds: 0,
      clearSessionStartedAt: true,
      isRunning: false,
    );
    unawaited(_persist());
    syncPersistentNotification();
  }

  Future<void> reload() async {
    _timer?.cancel();
    _lastResumedAt = null;
    _setWakelockSafe(false, hasBinding: _observerAttached);
    final dao = _dao;
    if (dao == null) {
      _baseElapsedMs = 0;
      _sessionStartedAt = null;
      state = const UnboundedSessionState();
      return;
    }
    final loaded = await dao.getUnboundedStateWithRecovery();
    _baseElapsedMs = loaded.elapsedMilliseconds ??
        ((loaded.elapsedSeconds < 0 ? 0 : loaded.elapsedSeconds) * 1000);
    _sessionStartedAt = loaded.sessionStartedAt;
    state = loaded;
    _bootstrapInitialState();
  }

  Future<({int pomodorosEarned, int secondsSaved})> finishAndSave() async {
    final seconds = _computeCurrentElapsed();
    if (seconds < 60) {
      reset();
      return (pomodorosEarned: 0, secondsSaved: 0);
    }

    final focusMinutes = _ref.read(settingsProvider).focusMinutes;
    final pomoUnitSeconds = (focusMinutes > 0 ? focusMinutes : 25) * 60;
    final pomosEarned = (seconds / pomoUnitSeconds).round();
    await _saveCurrentSession(overrideSeconds: seconds);

    reset();
    return (pomodorosEarned: pomosEarned, secondsSaved: seconds);
  }

  Future<void> cancelSession() async {
    unawaited(_audio.stop());
    await finishAndSave();
  }

  Future<void> _saveCurrentSession({int? overrideSeconds}) async {
    final seconds = overrideSeconds ?? _computeCurrentElapsed();
    if (seconds < 60) return;

    final focusMinutes = _ref.read(settingsProvider).focusMinutes;
    final pomoUnitSeconds = (focusMinutes > 0 ? focusMinutes : 25) * 60;
    final pomosEarned = (seconds / pomoUnitSeconds).round();

    final subjects = _ref.read(subjectsProvider);
    final events = _ref.read(academicEventsProvider);

    final validSubjectId = (state.activeSubjectId != null &&
            state.activeSubjectId!.isNotEmpty &&
            subjects.any((s) => s.id == state.activeSubjectId && s.isActive))
        ? state.activeSubjectId
        : null;
    final validEventId = (validSubjectId != null &&
            state.activeEventId != null &&
            state.activeEventId!.isNotEmpty &&
            events.any(
              (e) =>
                  e.id == state.activeEventId && e.subjectId == validSubjectId,
            ))
        ? state.activeEventId
        : null;

    final now = DateTime.now();
    final recordedStart = _sessionStartedAt ?? state.sessionStartedAt;
    final startedAt = (recordedStart != null && !recordedStart.isAfter(now))
        ? recordedStart
        : now.subtract(Duration(seconds: seconds));
    final session = FocusSessionModel(
      id: const Uuid().v4(),
      subjectId: validSubjectId,
      academicEventId: validEventId,
      startedAt: startedAt,
      completedAt: now,
      durationSeconds: seconds,
    );

    await _ref.read(focusSessionsDaoProvider).insertSession(session);

    if (validSubjectId != null) {
      await _ref
          .read(subjectsProvider.notifier)
          .addStudyTime(validSubjectId, seconds, pomosEarned);
    }

    if (validEventId != null) {
      await _ref
          .read(academicEventsProvider.notifier)
          .recordEventStudyTime(validEventId, seconds, isNatural: false);
    }

    await _ref.read(focusSessionsProvider.notifier).reload();
  }

  @override
  void dispose() {
    if (_observerAttached) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
    }
    _timer?.cancel();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    super.dispose();
  }
}

final unboundedSessionProvider =
    StateNotifierProvider<UnboundedSessionNotifier, UnboundedSessionState>(
        (ref) {
  PomodoroDao? dao;
  try {
    dao = ref.watch(pomodoroDaoProvider);
  } catch (_) {
    dao = null;
  }
  return UnboundedSessionNotifier(ref, dao: dao);
});
