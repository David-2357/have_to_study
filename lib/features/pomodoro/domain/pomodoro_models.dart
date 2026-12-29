import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';

enum PomodoroPhase {
  focus,
  shortBreak,
  longBreak;

  String get label {
    switch (this) {
      case PomodoroPhase.focus:
        return 'FASE: CONCENTRACIÓN';
      case PomodoroPhase.shortBreak:
        return 'DESCANSO CORTO';
      case PomodoroPhase.longBreak:
        return 'DESCANSO LARGO';
    }
  }

  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case PomodoroPhase.focus:
        return l10n.phaseFocusUpper;
      case PomodoroPhase.shortBreak:
        return l10n.phaseShortBreakUpper;
      case PomodoroPhase.longBreak:
        return l10n.phaseLongBreakUpper;
    }
  }

  Color get color {
    switch (this) {
      case PomodoroPhase.focus:
        return AppColors.primary;
      case PomodoroPhase.shortBreak:
        return AppColors.teal;
      case PomodoroPhase.longBreak:
        return const Color(0xFF0891B2); // Cyan-teal, distinct from unbounded blue
    }
  }

  Color get backgroundColor {
    switch (this) {
      case PomodoroPhase.focus:
        return AppColors.primaryLight;
      case PomodoroPhase.shortBreak:
        return AppColors.tealLight;
      case PomodoroPhase.longBreak:
        return const Color(0xFFECFEFF);
    }
  }

  Color displayBackgroundColor(bool isDark) {
    if (isDark) {
      return color.withValues(alpha: 0.22);
    }
    return backgroundColor;
  }

  Color displayForegroundColor(bool isDark) {
    if (isDark) {
      switch (this) {
        case PomodoroPhase.focus:
          return const Color(0xFFF87171);
        case PomodoroPhase.shortBreak:
          return const Color(0xFF5EEAD4);
        case PomodoroPhase.longBreak:
          return const Color(0xFF22D3EE);
      }
    }
    return color;
  }
}

enum PomodoroStatus {
  idle,
  running,
  paused,
}

class PomodoroStateModel {
  final PomodoroPhase phase;
  final PomodoroStatus status;
  final int remainingSeconds;
  final int totalSeconds;
  final int currentCycle;
  final int cyclesBeforeLongBreak;
  final String? activeSubjectId;
  final String? activeEventId;
  final int? currentSegmentStartRemainingSeconds;
  final DateTime? phaseStartedAt;
  final DateTime? currentSegmentStartedAt;
  final int? remainingMilliseconds;
  final DateTime? targetEndAt;
  final DateTime? expiredInBackgroundAt;

  PomodoroStateModel({
    this.phase = PomodoroPhase.focus,
    this.status = PomodoroStatus.idle,
    this.remainingSeconds = 25 * 60,
    this.totalSeconds = 25 * 60,
    this.currentCycle = 1,
    this.cyclesBeforeLongBreak = 4,
    this.activeSubjectId,
    this.activeEventId,
    this.currentSegmentStartRemainingSeconds,
    this.phaseStartedAt,
    this.currentSegmentStartedAt,
    this.remainingMilliseconds,
    this.targetEndAt,
    this.expiredInBackgroundAt,
  });

  bool get isRunning => status == PomodoroStatus.running;
  bool get isPaused => status == PomodoroStatus.paused;
  bool get isIdle => status == PomodoroStatus.idle;

  double get progress {
    if (totalSeconds <= 0) return 1.0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  /// Exact wall-clock completion estimate assuming the timer runs continuously
  /// from [now] without further pauses. Returns `null` when idle.
  DateTime? estimatedCompletionAt([DateTime? now]) {
    if (isIdle) return null;
    if (isRunning && targetEndAt != null) {
      return targetEndAt;
    }
    final reference = now ?? DateTime.now();
    final remMs = remainingMilliseconds ??
        ((remainingSeconds < 0 ? 0 : remainingSeconds) * 1000);
    return reference.add(Duration(milliseconds: remMs < 0 ? 0 : remMs));
  }

  PomodoroStateModel copyWith({
    PomodoroPhase? phase,
    PomodoroStatus? status,
    int? remainingSeconds,
    int? totalSeconds,
    int? currentCycle,
    int? cyclesBeforeLongBreak,
    String? activeSubjectId,
    String? activeEventId,
    int? currentSegmentStartRemainingSeconds,
    DateTime? phaseStartedAt,
    DateTime? currentSegmentStartedAt,
    int? remainingMilliseconds,
    DateTime? targetEndAt,
    DateTime? expiredInBackgroundAt,
    bool clearActiveSubject = false,
    bool clearActiveEvent = false,
    bool clearCurrentSegment = false,
    bool clearPhaseStartedAt = false,
    bool clearRemainingMilliseconds = false,
    bool clearTargetEndAt = false,
    bool clearExpiredInBackground = true,
  }) {
    return PomodoroStateModel(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      currentCycle: currentCycle ?? this.currentCycle,
      cyclesBeforeLongBreak:
          cyclesBeforeLongBreak ?? this.cyclesBeforeLongBreak,
      activeSubjectId:
          clearActiveSubject ? null : (activeSubjectId ?? this.activeSubjectId),
      activeEventId:
          clearActiveEvent ? null : (activeEventId ?? this.activeEventId),
      currentSegmentStartRemainingSeconds: clearCurrentSegment
          ? null
          : (currentSegmentStartRemainingSeconds ??
              this.currentSegmentStartRemainingSeconds),
      phaseStartedAt: clearPhaseStartedAt
          ? null
          : (phaseStartedAt ?? this.phaseStartedAt),
      currentSegmentStartedAt: clearCurrentSegment
          ? null
          : (currentSegmentStartedAt ?? this.currentSegmentStartedAt),
      remainingMilliseconds: clearRemainingMilliseconds
          ? null
          : (remainingMilliseconds ?? this.remainingMilliseconds),
      targetEndAt:
          clearTargetEndAt ? null : (targetEndAt ?? this.targetEndAt),
      expiredInBackgroundAt: clearExpiredInBackground
          ? expiredInBackgroundAt
          : (expiredInBackgroundAt ?? this.expiredInBackgroundAt),
    );
  }
}

class FocusSessionModel {
  final String id;
  final String? subjectId;
  final String? academicEventId;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationSeconds;

  FocusSessionModel({
    required this.id,
    this.subjectId,
    this.academicEventId,
    required this.startedAt,
    required this.completedAt,
    required this.durationSeconds,
  });

  /// Total wall-clock seconds spent paused between [startedAt] and [completedAt].
  int get pausedSeconds {
    final wallSeconds = completedAt.difference(startedAt).inSeconds;
    final diff = wallSeconds - durationSeconds;
    return diff > 0 ? diff : 0;
  }

  FocusSessionModel copyWith({
    String? id,
    String? subjectId,
    String? academicEventId,
    DateTime? startedAt,
    DateTime? completedAt,
    int? durationSeconds,
    bool clearSubject = false,
    bool clearEvent = false,
  }) {
    return FocusSessionModel(
      id: id ?? this.id,
      subjectId: clearSubject ? null : (subjectId ?? this.subjectId),
      academicEventId: clearEvent ? null : (academicEventId ?? this.academicEventId),
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'academicEventId': academicEventId,
    'startedAt': startedAt.toIso8601String(),
    'completedAt': completedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
  };

  factory FocusSessionModel.fromJson(Map<String, dynamic> json) =>
      FocusSessionModel(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String?,
        academicEventId: json['academicEventId'] as String?,
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedAt: DateTime.parse(json['completedAt'] as String),
        durationSeconds: json['durationSeconds'] as int,
      );
}

enum ActiveSessionMode { pomodoro, unbounded }

class UnboundedSessionState {
  final int elapsedSeconds;
  final int? elapsedMilliseconds;
  final DateTime? sessionStartedAt;
  final bool isRunning;
  final String? activeSubjectId;
  final String? activeEventId;
  final ActiveSessionMode selectedMode;

  const UnboundedSessionState({
    this.elapsedSeconds = 0,
    this.elapsedMilliseconds,
    this.sessionStartedAt,
    this.isRunning = false,
    this.activeSubjectId,
    this.activeEventId,
    this.selectedMode = ActiveSessionMode.pomodoro,
  });

  bool get isPaused => !isRunning && elapsedSeconds > 0;
  bool get hasProgress => isRunning || elapsedSeconds > 0;

  UnboundedSessionState copyWith({
    int? elapsedSeconds,
    int? elapsedMilliseconds,
    DateTime? sessionStartedAt,
    bool? isRunning,
    String? activeSubjectId,
    String? activeEventId,
    ActiveSessionMode? selectedMode,
    bool clearActiveSubject = false,
    bool clearActiveEvent = false,
    bool clearElapsedMilliseconds = false,
    bool clearSessionStartedAt = false,
  }) {
    return UnboundedSessionState(
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      elapsedMilliseconds: clearElapsedMilliseconds
          ? null
          : (elapsedMilliseconds ?? this.elapsedMilliseconds),
      sessionStartedAt: clearSessionStartedAt
          ? null
          : (sessionStartedAt ?? this.sessionStartedAt),
      isRunning: isRunning ?? this.isRunning,
      activeSubjectId:
          clearActiveSubject ? null : (activeSubjectId ?? this.activeSubjectId),
      activeEventId:
          clearActiveEvent ? null : (activeEventId ?? this.activeEventId),
      selectedMode: selectedMode ?? this.selectedMode,
    );
  }
}
