import 'package:drift/drift.dart';
import '../app_database.dart';
import '../../../features/pomodoro/domain/pomodoro_models.dart';
import '../../../features/settings/domain/settings_models.dart';

class PomodoroDao {
  final AppDatabase _db;

  PomodoroDao(this._db);

  // ==========================================
  // SETTINGS (Singleton ID = 1)
  // ==========================================
  Future<PomodoroSettingsModel> getSettings() async {
    final row = await (_db.select(_db.pomodoroSettingsEntries)..where((t) => t.id.equals(1))).getSingleOrNull();

    if (row == null) {
      return PomodoroSettingsModel();
    }
    final extraRow = await _db
        .customSelect(
          'SELECT weekly_goal_days, persistent_pomodoro_notification, mute_mobile_sounds_during_local_cast, language_code, break_completion_sound, reminder_notification_hour '
          'FROM pomodoro_settings_entries WHERE id = 1',
        )
        .getSingleOrNull();
    final weeklyGoalDays = extraRow?.readNullable<int>('weekly_goal_days') ?? 5;
    final persistentPomodoroNotification =
        (extraRow?.readNullable<int>('persistent_pomodoro_notification') ?? 1) !=
            0;
    final muteMobileSoundsDuringLocalCast =
        (extraRow?.readNullable<int>('mute_mobile_sounds_during_local_cast') ??
                1) !=
            0;
    final languageCode = extraRow?.readNullable<String>('language_code');
    final breakCompletionSound =
        extraRow?.readNullable<String>('break_completion_sound') ??
            'Tono suave';
    final reminderNotificationHour =
        extraRow?.readNullable<int>('reminder_notification_hour') ?? 9;

    return PomodoroSettingsModel(
      focusMinutes: row.focusMinutes,
      shortBreakMinutes: row.shortBreakMinutes,
      longBreakMinutes: row.longBreakMinutes,
      cyclesBeforeLongBreak: row.cyclesBeforeLongBreak,
      autoStartBreaks: row.autoStartBreaks,
      autoStartFocus: row.autoStartFocus,
      preventScreenLock: row.preventScreenLock,
      dailyGoalHours: row.dailyGoalHours,
      weeklyGoalDays: weeklyGoalDays,
      completionSound: row.completionSound,
      breakCompletionSound: breakCompletionSound,
      themePreference: AppThemePreference.values.firstWhere(
        (t) => t.name == row.themePreference,
        orElse: () => AppThemePreference.system,
      ),
      use24HourFormat: row.use24HourFormat,
      weekStartDay: row.weekStartDay,
      notifyUnattendedSubjects: row.notifyUnattendedSubjects,
      unattendedDaysThreshold: row.unattendedDaysThreshold,
      priorityEventNoticeDays: row.priorityEventNoticeDays,
      usePercentageStats: row.usePercentageStats,
      enableSubjectWeeklyGoal: row.enableSubjectWeeklyGoal,
      persistentPomodoroNotification: persistentPomodoroNotification,
      muteMobileSoundsDuringLocalCast: muteMobileSoundsDuringLocalCast,
      reminderNotificationHour: reminderNotificationHour,
      languageCode: languageCode,
    );
  }

  Future<void> saveSettings(PomodoroSettingsModel settings) async {
    await _db.into(_db.pomodoroSettingsEntries).insertOnConflictUpdate(
      PomodoroSettingsEntriesCompanion(
        id: const Value(1),
        focusMinutes: Value(settings.focusMinutes),
        shortBreakMinutes: Value(settings.shortBreakMinutes),
        longBreakMinutes: Value(settings.longBreakMinutes),
        cyclesBeforeLongBreak: Value(settings.cyclesBeforeLongBreak),
        autoStartBreaks: Value(settings.autoStartBreaks),
        autoStartFocus: Value(settings.autoStartFocus),
        preventScreenLock: Value(settings.preventScreenLock),
        dailyGoalHours: Value(settings.dailyGoalHours),
        completionSound: Value(settings.completionSound),
        themePreference: Value(settings.themePreference.name),
        use24HourFormat: Value(settings.use24HourFormat),
        weekStartDay: Value(settings.weekStartDay),
        notifyUnattendedSubjects: Value(settings.notifyUnattendedSubjects),
        unattendedDaysThreshold: Value(settings.unattendedDaysThreshold),
        priorityEventNoticeDays: Value(settings.priorityEventNoticeDays),
        usePercentageStats: Value(settings.usePercentageStats),
        enableSubjectWeeklyGoal: Value(settings.enableSubjectWeeklyGoal),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.customStatement(
      'UPDATE pomodoro_settings_entries '
      'SET weekly_goal_days = ?, persistent_pomodoro_notification = ?, mute_mobile_sounds_during_local_cast = ?, language_code = ?, break_completion_sound = ?, reminder_notification_hour = ? '
      'WHERE id = 1',
      [
        settings.weeklyGoalDays,
        settings.persistentPomodoroNotification ? 1 : 0,
        settings.muteMobileSoundsDuringLocalCast ? 1 : 0,
        settings.languageCode,
        settings.breakCompletionSound,
        settings.reminderNotificationHour,
      ],
    );
  }

  // ==========================================
  // STATE & DETERMINISTIC TIME RECOVERY (Singleton ID = 1)
  // ==========================================
  Future<PomodoroStateModel> getStateWithDeterministicRecovery() async {
    final row = await (_db.select(_db.pomodoroStateEntries)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row == null) {
      return PomodoroStateModel();
    }

    final extraRow = await _db
        .customSelect(
          'SELECT phase_started_at_ms, current_segment_started_at_ms, remaining_ms, last_resumed_at_ms '
          'FROM pomodoro_state_entries WHERE id = 1',
        )
        .getSingleOrNull();
    final phaseStartedAtMs = extraRow?.readNullable<int>('phase_started_at_ms');
    final segmentStartedAtMs =
        extraRow?.readNullable<int>('current_segment_started_at_ms');
    final persistedRemainingMs = extraRow?.readNullable<int>('remaining_ms');
    final persistedLastResumedAtMs =
        extraRow?.readNullable<int>('last_resumed_at_ms');

    final phase = PomodoroPhase.values.firstWhere(
      (p) => p.name == row.phase,
      orElse: () => PomodoroPhase.focus,
    );
    final status = PomodoroStatus.values.firstWhere(
      (s) => s.name == row.status,
      orElse: () => PomodoroStatus.idle,
    );

    final DateTime? phaseStartedAt = phaseStartedAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(phaseStartedAtMs)
        : null;
    final DateTime? segmentStartedAt = segmentStartedAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(segmentStartedAtMs)
        : phaseStartedAt;

    final int baseRemainingMs = persistedRemainingMs ??
        ((row.remainingSeconds > 0 ? row.remainingSeconds : 0) * 1000);
    int remainingMilliseconds = baseRemainingMs;
    int remainingSeconds =
        remainingMilliseconds <= 0 ? 0 : ((remainingMilliseconds + 999) ~/ 1000);
    PomodoroStatus calculatedStatus = status;
    DateTime? expiredInBackgroundAt;
    DateTime? targetEndAt;

    final DateTime? effectiveLastResumedAt = persistedLastResumedAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(persistedLastResumedAtMs)
        : row.lastResumedAt;

    // Deterministic wall-clock recovery after background execution or cold boot
    if (status == PomodoroStatus.running && effectiveLastResumedAt != null) {
      final now = DateTime.now();
      final elapsedMs = now.difference(effectiveLastResumedAt).inMilliseconds;
      if (elapsedMs > 0) {
        remainingMilliseconds = baseRemainingMs - elapsedMs;
        if (remainingMilliseconds <= 0) {
          expiredInBackgroundAt = effectiveLastResumedAt.add(
            Duration(milliseconds: baseRemainingMs > 0 ? baseRemainingMs : 0),
          );
          remainingMilliseconds = 0;
          remainingSeconds = 0;
          calculatedStatus = PomodoroStatus.idle;
        } else {
          remainingSeconds = (remainingMilliseconds + 999) ~/ 1000;
          targetEndAt = effectiveLastResumedAt.add(
            Duration(milliseconds: baseRemainingMs),
          );
        }
      } else {
        targetEndAt = effectiveLastResumedAt.add(
          Duration(milliseconds: baseRemainingMs > 0 ? baseRemainingMs : 0),
        );
      }
    }

    return PomodoroStateModel(
      phase: phase,
      status: calculatedStatus,
      remainingSeconds: remainingSeconds > 0 ? remainingSeconds : 0,
      totalSeconds: row.totalSeconds,
      currentCycle: row.currentCycle,
      cyclesBeforeLongBreak: row.cyclesBeforeLongBreak,
      activeSubjectId: row.activeSubjectId,
      activeEventId: row.activeEventId,
      currentSegmentStartRemainingSeconds:
          row.currentSegmentStartRemainingSeconds,
      phaseStartedAt: status == PomodoroStatus.idle ? null : phaseStartedAt,
      currentSegmentStartedAt:
          status == PomodoroStatus.idle ? null : segmentStartedAt,
      remainingMilliseconds:
          remainingMilliseconds > 0 ? remainingMilliseconds : 0,
      targetEndAt: targetEndAt,
      expiredInBackgroundAt: expiredInBackgroundAt,
    );
  }

  Future<void> persistState({
    required PomodoroStateModel state,
    DateTime? lastResumedAt,
    int? remainingMilliseconds,
  }) async {
    final effectiveRemainingMs = remainingMilliseconds ??
        state.remainingMilliseconds ??
        ((state.remainingSeconds > 0 ? state.remainingSeconds : 0) * 1000);
    await _db.into(_db.pomodoroStateEntries).insertOnConflictUpdate(
      PomodoroStateEntriesCompanion(
        id: const Value(1),
        phase: Value(state.phase.name),
        status: Value(state.status.name),
        activeSubjectId: Value(state.activeSubjectId),
        activeEventId: Value(state.activeEventId),
        remainingSeconds: Value(state.remainingSeconds),
        totalSeconds: Value(state.totalSeconds),
        currentCycle: Value(state.currentCycle),
        cyclesBeforeLongBreak: Value(state.cyclesBeforeLongBreak),
        currentSegmentStartRemainingSeconds:
            Value(state.currentSegmentStartRemainingSeconds),
        lastResumedAt: Value(lastResumedAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.customStatement(
      'UPDATE pomodoro_state_entries '
      'SET phase_started_at_ms = ?, current_segment_started_at_ms = ?, remaining_ms = ?, last_resumed_at_ms = ? '
      'WHERE id = 1',
      [
        state.isIdle ? null : state.phaseStartedAt?.millisecondsSinceEpoch,
        state.isIdle
            ? null
            : state.currentSegmentStartedAt?.millisecondsSinceEpoch,
        effectiveRemainingMs,
        lastResumedAt?.millisecondsSinceEpoch,
      ],
    );
  }

  // ==========================================
  // UNBOUNDED SESSION STATE & MODE RECOVERY (Singleton ID = 1)
  // ==========================================
  Future<UnboundedSessionState> getUnboundedStateWithRecovery() async {
    final row = await _db
        .customSelect(
          'SELECT * FROM unbounded_session_entries WHERE id = 1',
        )
        .getSingleOrNull();
    if (row == null) {
      return const UnboundedSessionState();
    }

    final modeStr = row.readNullable<String>('selected_mode') ?? 'pomodoro';
    final selectedMode = modeStr == 'unbounded'
        ? ActiveSessionMode.unbounded
        : ActiveSessionMode.pomodoro;
    final isRunning = (row.readNullable<int>('is_running') ?? 0) != 0;
    final baseElapsed = row.readNullable<int>('elapsed_seconds') ?? 0;
    final persistedElapsedMs = row.readNullable<int>('elapsed_ms');
    final persistedStartedAtMs = row.readNullable<int>('session_started_at_ms');
    final activeSubjectId = row.readNullable<String>('active_subject_id');
    final activeEventId = row.readNullable<String>('active_event_id');
    final lastResumedAtMs = row.readNullable<int>('last_resumed_at_ms');

    int computedElapsedMs = persistedElapsedMs ??
        ((baseElapsed < 0 ? 0 : baseElapsed) * 1000);
    if (computedElapsedMs < 0) computedElapsedMs = 0;

    if (isRunning && lastResumedAtMs != null) {
      final resumedAt = DateTime.fromMillisecondsSinceEpoch(lastResumedAtMs);
      final deltaMs = DateTime.now().difference(resumedAt).inMilliseconds;
      if (deltaMs > 0) {
        computedElapsedMs += deltaMs;
      }
    }

    final computedElapsed = computedElapsedMs ~/ 1000;
    final DateTime? sessionStartedAt =
        (isRunning || computedElapsed > 0) && persistedStartedAtMs != null
            ? DateTime.fromMillisecondsSinceEpoch(persistedStartedAtMs)
            : null;

    return UnboundedSessionState(
      elapsedSeconds: computedElapsed,
      elapsedMilliseconds: computedElapsedMs,
      sessionStartedAt: sessionStartedAt,
      isRunning: isRunning,
      activeSubjectId: activeSubjectId,
      activeEventId: activeEventId,
      selectedMode: selectedMode,
    );
  }

  Future<void> persistUnboundedState({
    required UnboundedSessionState state,
    DateTime? lastResumedAt,
    int? elapsedMilliseconds,
  }) async {
    final effectiveElapsedMs = elapsedMilliseconds ??
        state.elapsedMilliseconds ??
        ((state.elapsedSeconds < 0 ? 0 : state.elapsedSeconds) * 1000);
    await _db.customStatement(
      'INSERT OR REPLACE INTO unbounded_session_entries '
      '(id, selected_mode, is_running, elapsed_seconds, active_subject_id, active_event_id, last_resumed_at_ms, elapsed_ms, session_started_at_ms) '
      'VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        state.selectedMode.name,
        state.isRunning ? 1 : 0,
        state.elapsedSeconds,
        state.activeSubjectId,
        state.activeEventId,
        lastResumedAt?.millisecondsSinceEpoch,
        effectiveElapsedMs,
        (state.isRunning || state.elapsedSeconds > 0)
            ? state.sessionStartedAt?.millisecondsSinceEpoch
            : null,
      ],
    );
  }
}
