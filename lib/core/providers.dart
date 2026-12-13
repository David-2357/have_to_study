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
    final fallbackStart = now.subtract(
      Duration(
        seconds:
            (pomodoro.totalSeconds - pomodoro.remainingSeconds).clamp(0, 86400),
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
        TimeUtils.formatSecondsToMinutesSeconds(pomodoro.remainingSeconds);
    notifications.showOngoingSessionNotification(
      title: target.title,
      subtitle: subtitle,
      sessionKey: pomodoro.phase.name,
      subjectIcon: target.subjectIcon,
      subjectColor: target.subjectColor,
      accentColor: pomodoro.phase.color,
      seconds: pomodoro.remainingSeconds,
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

  SubjectsNotifier(this._dao, List<SubjectModel> initial, [this._ref])
      : super(initial) {
    Future.microtask(rescheduleAllUnattendedSubjectNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  void _syncNotificationForSubject(
    SubjectModel subject, [
    PomodoroSettingsModel? currentSettings,
  ]) {
    final ref = _ref;
    if (ref == null) return;
    final PomodoroSettingsModel settings =
        currentSettings ?? ref.read(settingsProvider);

    if (!settings.notifyUnattendedSubjects || !subject.isActive) {
      _notifications.cancelSubjectNotification(subject.id);
      return;
    }

    _notifications.scheduleUnattendedSubjectNotification(
      subject: subject,
      thresholdDays: settings.unattendedDaysThreshold,
    );
  }

  void rescheduleAllUnattendedSubjectNotifications() {
    final ref = _ref;
    if (ref == null || !mounted) return;
    final settings = ref.read(settingsProvider);
    for (final subject in state) {
      _syncNotificationForSubject(subject, settings);
    }
  }

  void _handleSubjectStateChanged(SubjectModel subject) {
    _syncNotificationForSubject(subject);
    final ref = _ref;
    if (ref == null || !mounted) return;
    if (!subject.isActive) {
      unawaited(
        ref
            .read(pomodoroProvider.notifier)
            .clearDeletedReferences(deletedSubjectId: subject.id),
      );
      ref
          .read(unboundedSessionProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: subject.id);
    }
    ref
        .read(academicEventsProvider.notifier)
        .rescheduleAllPriorityNotifications();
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
    _syncNotificationForSubject(newSubject);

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
    _handleSubjectStateChanged(updated);
  }

  Future<void> updateSubjects(List<SubjectModel> updatedList) async {
    for (final s in updatedList) {
      await _dao.updateSubject(s);
    }
    final map = {for (final s in updatedList) s.id: s};
    state = state.map((s) => map[s.id] ?? s).toList();
    for (final s in updatedList) {
      _handleSubjectStateChanged(s);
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
    await _notifications.cancelSubjectNotification(id);

    await _dao.deleteSubject(id);
    state = state.where((s) => s.id != id).toList();

    if (ref != null) {
      await ref
          .read(pomodoroProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: id);
      ref
          .read(unboundedSessionProvider.notifier)
          .clearDeletedReferences(deletedSubjectId: id);
      await ref.read(academicEventsProvider.notifier).reload();
      await ref.read(focusSessionsProvider.notifier).reload();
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
      _handleSubjectStateChanged(updatedSubject!);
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
      _handleSubjectStateChanged(updatedSubject!);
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
      _syncNotificationForSubject(updatedSubject!);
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
    _syncNotificationForSubject(updated);
  }

  Future<void> reload() async {
    state = await _dao.getAllSubjects();
    rescheduleAllUnattendedSubjectNotifications();
  }
}

final subjectsProvider =
    StateNotifierProvider<SubjectsNotifier, List<SubjectModel>>((ref) {
  final dao = ref.watch(subjectsDaoProvider);
  return SubjectsNotifier(dao, [], ref);
});

// ==========================================
// ACADEMIC EVENTS NOTIFIER
// ==========================================
class AcademicEventsNotifier extends StateNotifier<List<AcademicEventModel>> {
  final AcademicEventsDao _dao;
  final Ref? _ref;

  AcademicEventsNotifier(
    this._dao,
    List<AcademicEventModel> initial, [
    this._ref,
  ]) : super(initial) {
    Future.microtask(rescheduleAllPriorityNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  void _syncNotificationForEvent(AcademicEventModel event) {
    final ref = _ref;
    if (ref == null) return;
    if (!event.isPriority || event.isCompleted) {
      _notifications.cancelEventNotification(event.id);
      return;
    }

    final subjects = ref.read(subjectsProvider);
    final subject = subjects.where((s) => s.id == event.subjectId).firstOrNull;
    if (subject == null || !subject.isActive) {
      _notifications.cancelEventNotification(event.id);
      return;
    }
    final settings = ref.read(settingsProvider);

    _notifications.schedulePriorityEventNotification(
      event: event,
      subjectName: subject.name,
      noticeDays: settings.priorityEventNoticeDays,
      use24HourFormat: settings.use24HourFormat,
    );
  }

  void rescheduleAllPriorityNotifications() {
    if (_ref == null || !mounted) return;
    for (final event in state) {
      _syncNotificationForEvent(event);
    }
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
    _syncNotificationForEvent(newEvent);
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
      await _advanceTimersIfEventCompleted(
        normalized.id,
        recordMidSessionSegment: true,
      );
    }
    await _dao.updateEvent(normalized);
    state = state.map((e) => e.id == normalized.id ? normalized : e).toList();
    _syncNotificationForEvent(normalized);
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
    _syncNotificationForEvent(updated);
  }

  Future<void> toggleComplete(String id) async {
    final existing = state.where((e) => e.id == id).firstOrNull;
    if (existing == null) return;
    await setCompleted(id, !existing.isCompleted);
  }

  Future<void> deleteEvent(String id) async {
    await _dao.deleteEvent(id);
    state = state.where((e) => e.id != id).toList();
    await _notifications.cancelEventNotification(id);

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

    final isGoalReached = event.hasGoal &&
        targetSeconds > 0 &&
        totalDedicatedSeconds >= targetSeconds;

    final becameCompleted = !event.isCompleted && isGoalReached;
    final updated = event.copyWith(
      completedPomodoros: equivalentPomos.clamp(0, event.targetPomodoros),
      isCompleted: isGoalReached ? true : event.isCompleted,
      completedAt: becameCompleted ? DateTime.now() : event.completedAt,
    );

    state = state.map((e) => e.id == eventId ? updated : e).toList();
    await _dao.updateEvent(updated);
    _syncNotificationForEvent(updated);
    if (becameCompleted) {
      await _advanceTimersIfEventCompleted(
        eventId,
        recordMidSessionSegment: false,
      );
    }
  }

  Future<void> reload() async {
    state = await _dao.getAllEvents();
    rescheduleAllPriorityNotifications();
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

  RemindersNotifier(
    this._dao,
    List<ReminderModel> initial, [
    this._ref,
  ]) : super(initial) {
    Future.microtask(rescheduleAllNotifications);
  }

  NotificationService get _notifications =>
      _ref?.read(notificationServiceProvider) ?? NotificationService();

  void _syncNotificationForReminder(ReminderModel reminder) {
    final ref = _ref;
    if (ref == null) return;
    final subjects = ref.read(subjectsProvider);
    final subjectName = reminder.subjectId == null
        ? null
        : subjects.where((s) => s.id == reminder.subjectId).firstOrNull?.name;
    final notificationHour = ref.read(settingsProvider).reminderNotificationHour;
    _notifications.scheduleReminderNotification(
      reminder: reminder,
      subjectName: subjectName,
      notificationHour: notificationHour,
    );
  }

  void rescheduleAllNotifications() {
    if (_ref == null || !mounted) return;
    for (final reminder in state) {
      _syncNotificationForReminder(reminder);
    }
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
    _syncNotificationForReminder(reminder);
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
    _syncNotificationForReminder(normalized);
  }

  Future<void> deleteReminder(String id) async {
    await _dao.deleteReminder(id);
    if (!mounted) return;
    state = state.where((r) => r.id != id).toList();
    await _notifications.cancelReminderNotification(id);
  }

  Future<void> restoreReminder(ReminderModel reminder) async {
    if (state.any((r) => r.id == reminder.id)) return;
    await _dao.insertReminder(reminder);
    if (!mounted) return;
    state = [...state, reminder]
      ..sort((a, b) => a.date.compareTo(b.date));
    _syncNotificationForReminder(reminder);
  }

  Future<void> reload() async {
    final items = await _dao.getAllReminders();
    if (!mounted) return;
    state = items;
    rescheduleAllNotifications();
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, List<ReminderModel>>((ref) {
  final dao = ref.watch(remindersDaoProvider);
  final notifier = RemindersNotifier(dao, const [], ref);
  Future.microtask(notifier.reload);
  return notifier;
});

final studiesActiveTabProvider = StateProvider<int>((ref) => 0);

// ==========================================
// POMODORO NOTIFIER CON RECUPERACIÓN DETERMINISTA
// ==========================================
class PomodoroNotifier extends StateNotifier<PomodoroStateModel>
    with WidgetsBindingObserver {
  final PomodoroDao _dao;
  final Ref _ref;
  Timer? _timer;
  DateTime? _lastResumedAt;
  int? _runningBaseRemainingSeconds;
  DateTime? _phaseStartedAt;
  bool _observerAttached = false;

  void _setRunningAnchor(DateTime now, int remainingSeconds) {
    _lastResumedAt = now;
    _runningBaseRemainingSeconds = remainingSeconds;
  }

  void _clearRunningAnchor() {
    _lastResumedAt = null;
    _runningBaseRemainingSeconds = null;
  }

  int _computeCurrentRemaining([DateTime? now]) {
    if (state.status != PomodoroStatus.running ||
        _lastResumedAt == null ||
        _runningBaseRemainingSeconds == null) {
      return state.remainingSeconds;
    }
    final current = now ?? DateTime.now();
    final elapsed = current.difference(_lastResumedAt!).inSeconds;
    return _runningBaseRemainingSeconds! - (elapsed > 0 ? elapsed : 0);
  }

  PomodoroNotifier(this._dao, this._ref, PomodoroStateModel initial)
      : super(initial) {
    _attachLifecycleObserver();
    _notifications.bindOngoingActionHandler(_handleOngoingNotificationAction);
    _bootstrapInitialState();
  }

  DateTime? get phaseStartedAt => _phaseStartedAt;
  void refreshOngoingNotification() => _syncOngoingNotification();

  Future<void> _handleOngoingNotificationAction(String rawPayload) async {
    final parts = rawPayload.split('|');
    final action = parts.first;
    final sessionKey = parts.length > 1 ? parts[1] : null;

    // The ticker can be throttled while the app is in the background, so the
    // phase may have already ended without the state knowing it. Catch up with
    // real time before applying the action, otherwise pausing would freeze the
    // stale remaining time of a phase that is already over.
    final phaseBeforeSync = state.phase;
    final transitionedLate = await syncWithRealTime(lateAutoStart: true);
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
      _setRunningAnchor(now, state.remainingSeconds);
      final spent = (state.totalSeconds - state.remainingSeconds).clamp(0, 86400);
      _phaseStartedAt = now.subtract(Duration(seconds: spent));
      if (state.remainingSeconds > 0) {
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
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(syncWithRealTime());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (this.state.status == PomodoroStatus.running) {
        _dao.persistState(state: this.state, lastResumedAt: _lastResumedAt);
      }
    }
  }

  /// Catches the timer up with the real clock. Returns `true` when the current
  /// phase had already ended and a phase transition was performed.
  Future<bool> syncWithRealTime({bool lateAutoStart = false}) async {
    if (state.status != PomodoroStatus.running || _lastResumedAt == null) {
      return false;
    }

    final now = DateTime.now();
    final baseRem = _runningBaseRemainingSeconds ?? state.remainingSeconds;
    final elapsed = now.difference(_lastResumedAt!).inSeconds;

    if (elapsed > 0) {
      final newRemaining = baseRem - elapsed;
      if (newRemaining <= 0) {
        final completedAt =
            _lastResumedAt!.add(Duration(seconds: baseRem));
        _timer?.cancel();
        final playSound = elapsed <= (baseRem + 5);
        await _handlePhaseTransition(
          isNatural: true,
          playSound: playSound,
          completedAtOverride: completedAt,
          lateAutoStart: lateAutoStart,
        );
        return true;
      } else {
        state = state.copyWith(remainingSeconds: newRemaining);
        _setRunningAnchor(now, newRemaining);
        await _dao.persistState(state: state, lastResumedAt: now);
        _syncOngoingNotification();
      }
    }
    return false;
  }

  void _scheduleNotificationForCurrentPhase() {
    if (state.status != PomodoroStatus.running || state.remainingSeconds <= 0) {
      _notifications.cancelPomodoroNotification();
      _syncOngoingNotification();
      return;
    }

    final now = DateTime.now();
    final scheduledTime = now.add(Duration(seconds: state.remainingSeconds));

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
    final elapsed = isNatural
        ? segmentStart
        : (segmentStart - state.remainingSeconds);

    if (elapsed >= 60) {
      final completedAt = completedAtOverride ?? DateTime.now();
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
        startedAt: completedAt.subtract(Duration(seconds: elapsed)),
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
    }

    state = state.copyWith(
      activeSubjectId: subjectId,
      activeEventId: eventId,
      clearActiveSubject: subjectId == null,
      clearActiveEvent: eventId == null,
      currentSegmentStartRemainingSeconds: state.remainingSeconds,
    );
    await _dao.persistState(
      state: state,
      lastResumedAt: state.isRunning ? _lastResumedAt : null,
    );
    if (state.isRunning) {
      _scheduleNotificationForCurrentPhase();
    }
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
      currentSegmentStartRemainingSeconds: state.remainingSeconds,
    );
    await _dao.persistState(
      state: state,
      lastResumedAt: state.isRunning ? _lastResumedAt : null,
    );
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
    await _dao.persistState(
      state: state,
      lastResumedAt: state.isRunning ? _lastResumedAt : null,
    );
    _syncOngoingNotification();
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

    state = state.copyWith(
      phase: PomodoroPhase.focus,
      status: PomodoroStatus.running,
      remainingSeconds: isResuming ? state.remainingSeconds : focusSeconds,
      totalSeconds: focusSeconds,
      currentSegmentStartRemainingSeconds: isResuming
          ? (state.currentSegmentStartRemainingSeconds ??
              state.remainingSeconds)
          : focusSeconds,
    );

    if (!isResuming || _phaseStartedAt == null) {
      _phaseStartedAt = now;
    }
    _setRunningAnchor(now, state.remainingSeconds);
    _dao.persistState(state: state, lastResumedAt: now);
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

    state = state.copyWith(
      phase: targetPhase,
      status: PomodoroStatus.running,
      remainingSeconds: isResuming ? state.remainingSeconds : breakSeconds,
      totalSeconds: breakSeconds,
      clearCurrentSegment: true,
    );

    if (!isResuming || _phaseStartedAt == null) {
      _phaseStartedAt = now;
    }
    _setRunningAnchor(now, state.remainingSeconds);
    _dao.persistState(state: state, lastResumedAt: now);
    _ref.read(unboundedSessionProvider.notifier).pause();
    _ref
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  void pause() {
    if (!state.isRunning) return;
    final now = DateTime.now();
    final actualRemaining = _computeCurrentRemaining(now);
    _timer?.cancel();
    if (actualRemaining <= 0) {
      final baseRem = _runningBaseRemainingSeconds ?? state.remainingSeconds;
      final completedAt = _lastResumedAt != null
          ? _lastResumedAt!.add(Duration(seconds: baseRem))
          : now;
      final elapsed = _lastResumedAt != null
          ? now.difference(_lastResumedAt!).inSeconds
          : 0;
      final playSound = elapsed <= (baseRem + 5);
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
    _clearRunningAnchor();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(
      status: PomodoroStatus.paused,
      remainingSeconds: actualRemaining,
    );
    _dao.persistState(state: state, lastResumedAt: null);
    _notifications.cancelPomodoroNotification();
    _syncOngoingNotification();
  }

  void resume() {
    unawaited(_audio.stop());
    final settings = _ref.read(settingsProvider);
    if (settings.preventScreenLock) {
      _setWakelockSafe(true, hasBinding: _observerAttached);
    }
    final now = DateTime.now();
    state = state.copyWith(
      status: PomodoroStatus.running,
      currentSegmentStartRemainingSeconds:
          state.phase == PomodoroPhase.focus
              ? (state.currentSegmentStartRemainingSeconds ??
                  state.remainingSeconds)
              : null,
      clearCurrentSegment: state.phase != PomodoroPhase.focus,
    );
    _phaseStartedAt ??= now.subtract(
      Duration(
        seconds: (state.totalSeconds - state.remainingSeconds).clamp(0, 86400),
      ),
    );
    _setRunningAnchor(now, state.remainingSeconds);
    _dao.persistState(state: state, lastResumedAt: now);
    _ref.read(unboundedSessionProvider.notifier).pause();
    _ref
        .read(unboundedSessionProvider.notifier)
        .setSelectedMode(ActiveSessionMode.pomodoro);
    _startTicker();
    _scheduleNotificationForCurrentPhase();
  }

  void reset({bool forceAutoStart = false}) {
    _timer?.cancel();
    _clearRunningAnchor();
    _phaseStartedAt = null;

    if (state.phase == PomodoroPhase.focus && !state.isIdle) {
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
      _setRunningAnchor(now, duration);
      _phaseStartedAt = now;
      state = state.copyWith(
        status: PomodoroStatus.running,
        remainingSeconds: duration,
        totalSeconds: duration,
        currentSegmentStartRemainingSeconds:
            state.phase == PomodoroPhase.focus ? duration : null,
        clearCurrentSegment: state.phase != PomodoroPhase.focus,
      );
      _dao.persistState(state: state, lastResumedAt: now);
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
      clearCurrentSegment: true,
    );
    _dao.persistState(state: state, lastResumedAt: null);
  }

  void skipToNextPhase({bool forceAutoStart = false}) {
    _timer?.cancel();
    _clearRunningAnchor();
    if (forceAutoStart) {
      _notifications.cancelPomodoroNotification();
    } else {
      _notifications.cancelAllPomodoroNotifications();
    }
    _handlePhaseTransition(isNatural: false, forceAutoStart: forceAutoStart);
  }

  void cancelSession() {
    _timer?.cancel();
    _clearRunningAnchor();
    _phaseStartedAt = null;
    unawaited(_audio.stop());
    _setWakelockSafe(false, hasBinding: _observerAttached);
    _notifications.cancelAllPomodoroNotifications();

    if (state.phase == PomodoroPhase.focus && !state.isIdle) {
      _recordFocusSession(isNatural: false);
    }

    final settings = _ref.read(settingsProvider);
    final focusSeconds = settings.focusMinutes * 60;
    state = state.copyWith(
      phase: PomodoroPhase.focus,
      status: PomodoroStatus.idle,
      remainingSeconds: focusSeconds,
      totalSeconds: focusSeconds,
      clearCurrentSegment: true,
    );
    _dao.persistState(state: state, lastResumedAt: null);
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != PomodoroStatus.running) {
        _timer?.cancel();
        return;
      }
      final actualRemaining = _computeCurrentRemaining();
      if (actualRemaining > 0) {
        if (actualRemaining != state.remainingSeconds) {
          state = state.copyWith(remainingSeconds: actualRemaining);
        }
      } else {
        _timer?.cancel();
        final lateBy = -actualRemaining;
        if (lateBy > 5) {
          unawaited(syncWithRealTime(lateAutoStart: true));
        } else {
          _handlePhaseTransition(isNatural: true);
        }
      }
    });
  }

  Future<void> _handlePhaseTransition({
    bool isNatural = true,
    bool playSound = true,
    DateTime? completedAtOverride,
    bool forceAutoStart = false,
    bool lateAutoStart = false,
  }) async {
    final settings = _ref.read(settingsProvider);
    bool isForeground = true;
    try {
      isForeground =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    } catch (_) {}

    if (isNatural) {
      if (playSound) {
        final sound = state.phase == PomodoroPhase.focus
            ? settings.completionSound
            : settings.breakCompletionSound;
        await _audio.playCompletionAlert(sound);
      }

      if (!isForeground && completedAtOverride == null) {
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
        await _notifications.cancelAllPomodoroNotifications();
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

      final autoRun =
          (forceAutoStart || settings.autoStartBreaks) &&
              (completedAtOverride == null || lateAutoStart);

      state = state.copyWith(
        phase: isLongBreak ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak,
        status: autoRun
            ? PomodoroStatus.running
            : (isNatural ? PomodoroStatus.paused : PomodoroStatus.idle),
        remainingSeconds: breakSeconds,
        totalSeconds: breakSeconds,
        currentCycle: state.currentCycle,
        cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
        clearCurrentSegment: true,
      );

      final nowBreak = DateTime.now();
      await _dao.persistState(
        state: state,
        lastResumedAt: autoRun ? nowBreak : null,
      );

      if (autoRun) {
        _setRunningAnchor(nowBreak, breakSeconds);
        _phaseStartedAt = nowBreak;
        _startTicker();
        _scheduleNotificationForCurrentPhase();
      } else {
        _clearRunningAnchor();
        _phaseStartedAt = null;
      }
    } else {
      final nextCycle = (state.phase == PomodoroPhase.longBreak)
          ? 1
          : (state.currentCycle + 1);

      final focusSeconds = settings.focusMinutes * 60;
      final autoRun =
          (forceAutoStart || settings.autoStartFocus) &&
              (completedAtOverride == null || lateAutoStart);

      state = state.copyWith(
        phase: PomodoroPhase.focus,
        status: autoRun
            ? PomodoroStatus.running
            : (isNatural ? PomodoroStatus.paused : PomodoroStatus.idle),
        remainingSeconds: focusSeconds,
        totalSeconds: focusSeconds,
        currentCycle: nextCycle,
        cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
        currentSegmentStartRemainingSeconds: focusSeconds,
      );

      final nowFocus = DateTime.now();
      await _dao.persistState(
        state: state,
        lastResumedAt: autoRun ? nowFocus : null,
      );

      if (autoRun) {
        _setRunningAnchor(nowFocus, focusSeconds);
        _phaseStartedAt = nowFocus;
        _startTicker();
        _scheduleNotificationForCurrentPhase();
      } else {
        _clearRunningAnchor();
        _phaseStartedAt = null;
      }
    }
    _syncOngoingNotification();
  }

  void syncSettings(PomodoroSettingsModel settings) {
    final nextDuration =
        state.isIdle ? _getPhaseDuration(state.phase, settings) : null;
    state = state.copyWith(
      cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak,
      remainingSeconds: nextDuration,
      totalSeconds: nextDuration,
    );
    _dao.persistState(
      state: state,
      lastResumedAt: state.isRunning ? _lastResumedAt : null,
    );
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

    state = state.copyWith(
      phase: targetPhase,
      status: PomodoroStatus.running,
      remainingSeconds: clampedSeconds,
      totalSeconds: total,
      currentSegmentStartRemainingSeconds:
          targetPhase == PomodoroPhase.focus ? clampedSeconds : null,
      clearCurrentSegment: targetPhase != PomodoroPhase.focus,
    );
    _setRunningAnchor(now, clampedSeconds);
    await _dao.persistState(state: state, lastResumedAt: now);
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
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(oldSession.academicEventId!, 0);
      }
      if (updated.academicEventId != null &&
          updated.academicEventId != oldSession.academicEventId) {
        await ref
            .read(academicEventsProvider.notifier)
            .recordEventStudyTime(updated.academicEventId!, 0);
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
    final reminderHourChanged =
        state.reminderNotificationHour != updated.reminderNotificationHour;
    final languageChanged = state.languageCode != updated.languageCode;
    state = updated;
    if (languageChanged) {
      NotificationService().setLanguageCode(updated.languageCode);
    }
    await _dao.saveSettings(updated);
    _ref?.read(pomodoroProvider.notifier).syncSettings(updated);
    if (persistentChanged || languageChanged) {
      _ref?.read(unboundedSessionProvider.notifier).syncPersistentNotification();
    }
    if (priorityNoticeOrTimeFormatChanged || languageChanged) {
      _ref
          ?.read(academicEventsProvider.notifier)
          .rescheduleAllPriorityNotifications();
    }
    if (unattendedSettingsChanged || languageChanged) {
      _ref
          ?.read(subjectsProvider.notifier)
          .rescheduleAllUnattendedSubjectNotifications();
    }
    if (reminderHourChanged || languageChanged) {
      _ref?.read(remindersProvider.notifier).rescheduleAllNotifications();
    }
  }

  Future<void> resetToDefaults() async {
    final defaults = PomodoroSettingsModel();
    state = defaults;
    await _dao.saveSettings(defaults);
    _ref?.read(pomodoroProvider.notifier).syncSettings(defaults);
    _ref?.read(unboundedSessionProvider.notifier).syncPersistentNotification();
    _ref
        ?.read(academicEventsProvider.notifier)
        .rescheduleAllPriorityNotifications();
    _ref
        ?.read(subjectsProvider.notifier)
        .rescheduleAllUnattendedSubjectNotifications();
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
  int _baseElapsedSeconds;
  bool _observerAttached = false;

  UnboundedSessionNotifier(
    this._ref, {
    PomodoroDao? dao,
    UnboundedSessionState initial = const UnboundedSessionState(),
  })  : _dao = dao, // ignore: prefer_initializing_formals
        _baseElapsedSeconds = initial.elapsedSeconds,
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
      _sessionStartedAt = now.subtract(Duration(seconds: _baseElapsedSeconds));
      final settings = _ref.read(settingsProvider);
      if (settings.preventScreenLock) {
        _setWakelockSafe(true, hasBinding: _observerAttached);
      }
      _dao?.persistUnboundedState(state: state, lastResumedAt: now);
      _startTicker();
      Future.microtask(() {
        if (mounted) {
          syncPersistentNotification();
        }
      });
    }
  }

  DateTime? get sessionStartedAt => _sessionStartedAt;
  int get currentElapsedSeconds => _computeCurrentElapsed();

  void syncPersistentNotification() {
    _syncUnifiedOngoingNotification(
      _ref,
      unboundedOverride: state,
      unboundedNotifierOverride: this,
    );
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      syncWithRealTime();
    });
  }

  Future<void> _persist() async {
    final dao = _dao;
    if (dao == null) return;
    await dao.persistUnboundedState(
      state: state,
      lastResumedAt: state.isRunning ? _lastResumedAt : null,
    );
  }

  int _computeCurrentElapsed([DateTime? now]) {
    if (!state.isRunning || _lastResumedAt == null) {
      return _baseElapsedSeconds;
    }
    final current = now ?? DateTime.now();
    final delta = current.difference(_lastResumedAt!).inSeconds;
    return _baseElapsedSeconds + (delta > 0 ? delta : 0);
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
      if (state.isRunning) {
        _baseElapsedSeconds = _computeCurrentElapsed();
        final now = DateTime.now();
        _lastResumedAt = now;
        state = state.copyWith(elapsedSeconds: _baseElapsedSeconds);
      }
      unawaited(_persist());
    }
  }

  void syncWithRealTime([DateTime? now]) {
    if (!state.isRunning || _lastResumedAt == null) return;
    state = state.copyWith(elapsedSeconds: _computeCurrentElapsed(now));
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
      _baseElapsedSeconds = 0;
      _lastResumedAt = state.isRunning ? DateTime.now() : null;
      state = state.copyWith(
        elapsedSeconds: 0,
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
    if (_baseElapsedSeconds == 0 || _sessionStartedAt == null) {
      _sessionStartedAt = _baseElapsedSeconds > 0
          ? now.subtract(Duration(seconds: _baseElapsedSeconds))
          : now;
    }
    _lastResumedAt = now;
    state = state.copyWith(
      isRunning: true,
      selectedMode: ActiveSessionMode.unbounded,
      activeSubjectId: nextSubjectId,
      activeEventId: nextEventId,
    );
    unawaited(_persist());
    _startTicker();
    syncPersistentNotification();
  }

  void pause() {
    if (!state.isRunning) return;
    final computed = _computeCurrentElapsed();
    _baseElapsedSeconds = computed > 0 ? computed : 1;
    _lastResumedAt = null;
    _timer?.cancel();
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(
      elapsedSeconds: _baseElapsedSeconds,
      isRunning: false,
    );
    unawaited(_persist());
    syncPersistentNotification();
  }

  void resume() {
    start();
  }

  void reset({bool forceAutoStart = false}) {
    _timer?.cancel();
    _baseElapsedSeconds = 0;
    if (forceAutoStart) {
      final settings = _ref.read(settingsProvider);
      if (settings.preventScreenLock) {
        _setWakelockSafe(true, hasBinding: _observerAttached);
      }
      final now = DateTime.now();
      _lastResumedAt = now;
      _sessionStartedAt = now;
      state = state.copyWith(elapsedSeconds: 0, isRunning: true);
      unawaited(_persist());
      _startTicker();
      syncPersistentNotification();
      return;
    }
    _lastResumedAt = null;
    _sessionStartedAt = null;
    _setWakelockSafe(false, hasBinding: _observerAttached);
    state = state.copyWith(elapsedSeconds: 0, isRunning: false);
    unawaited(_persist());
    syncPersistentNotification();
  }

  Future<void> reload() async {
    _timer?.cancel();
    _lastResumedAt = null;
    _setWakelockSafe(false, hasBinding: _observerAttached);
    final dao = _dao;
    if (dao == null) {
      _baseElapsedSeconds = 0;
      state = const UnboundedSessionState();
      return;
    }
    final loaded = await dao.getUnboundedStateWithRecovery();
    _baseElapsedSeconds = loaded.elapsedSeconds;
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
    final session = FocusSessionModel(
      id: const Uuid().v4(),
      subjectId: validSubjectId,
      academicEventId: validEventId,
      startedAt: now.subtract(Duration(seconds: seconds)),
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
