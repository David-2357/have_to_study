import 'dart:async';
import 'dart:io';
import 'dart:ui' show Brightness, PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../../settings/domain/settings_models.dart';
import '../../subjects/domain/subject_model.dart';
import '../domain/local_cast_models.dart';
import '../services/local_cast_keepalive_service.dart';
import '../services/local_cast_server.dart';
import '../services/local_cast_web_app.dart';

class LocalCastNotifier extends StateNotifier<LocalCastState>
    with WidgetsBindingObserver {
  final Ref _ref;
  late final LocalCastServer _server;
  late final _audioService = _ref.read(audioFeedbackServiceProvider);
  late final _notificationService = _ref.read(notificationServiceProvider);
  final List<ProviderSubscription<dynamic>> _subscriptions = [];
  StreamSubscription<PomodoroPhaseCompletionEvent>? _completionSubscription;
  Timer? _keepAliveWatchdog;
  bool _observerAttached = false;
  bool _isDisposed = false;
  int _seq = 0;

  LocalCastNotifier(this._ref) : super(const LocalCastState()) {
    // Eagerly resolve services so dispose() never calls _ref.read on a disposed container.
    _audioService;
    _notificationService;
    _server = LocalCastServer(
      htmlBuilder: buildLocalCastWebHtml,
      buildSnapshot: _buildAuthoritativeSnapshot,
      onCommand: _handleClientCommand,
      onClientsChanged: _syncServerClientsToState,
      faviconLoader: () async {
        final data = await rootBundle.load('assets/icon/app_icon.png');
        return data.buffer.asUint8List();
      },
    );
    LocalCastKeepaliveService.bindOnStopRequested(stopServer);
    _attachStateListeners();
    _attachLifecycleObserver();
  }

  void _attachLifecycleObserver() {
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    } catch (_) {
      _observerAttached = false;
    }
  }

  void _attachStateListeners() {
    void broadcastIfActive() {
      if (_server.isRunning && _server.hasConnectedClients) {
        _server.broadcastState();
      }
    }

    void onAnyChange(dynamic _, dynamic _) => broadcastIfActive();

    void onPomodoroChange(PomodoroStateModel? prev, PomodoroStateModel next) {
      if (prev == null ||
          prev.phase != next.phase ||
          prev.status != next.status ||
          prev.totalSeconds != next.totalSeconds ||
          prev.currentCycle != next.currentCycle ||
          prev.cyclesBeforeLongBreak != next.cyclesBeforeLongBreak ||
          prev.activeSubjectId != next.activeSubjectId ||
          prev.activeEventId != next.activeEventId ||
          (prev.remainingSeconds - next.remainingSeconds).abs() > 2) {
        broadcastIfActive();
      }
    }

    void onUnboundedChange(
      UnboundedSessionState? prev,
      UnboundedSessionState next,
    ) {
      if (prev == null ||
          prev.isRunning != next.isRunning ||
          prev.selectedMode != next.selectedMode ||
          prev.activeSubjectId != next.activeSubjectId ||
          prev.activeEventId != next.activeEventId ||
          (next.elapsedSeconds - prev.elapsedSeconds).abs() > 2) {
        broadcastIfActive();
      }
    }

    _subscriptions.addAll([
      _ref.listen<PomodoroStateModel>(pomodoroProvider, onPomodoroChange),
      _ref.listen<UnboundedSessionState>(
        unboundedSessionProvider,
        onUnboundedChange,
      ),
      _ref.listen(subjectsProvider, onAnyChange),
      _ref.listen(academicEventsProvider, onAnyChange),
      _ref.listen(focusSessionsProvider, onAnyChange),
      _ref.listen(settingsProvider, onAnyChange),
      _ref.listen<PomodoroNotifier>(
        pomodoroProvider.notifier,
        (_, next) => _bindCompletionStream(next),
        fireImmediately: true,
      ),
    ]);
  }

  void _bindCompletionStream(PomodoroNotifier pomoNotifier) {
    _completionSubscription?.cancel();
    _completionSubscription = pomoNotifier.phaseCompletions.listen(
      _onPhaseCompleted,
    );
  }

  void _onPhaseCompleted(PomodoroPhaseCompletionEvent event) {
    if (!_server.isRunning || !_server.hasConnectedClients) return;
    final settings = _ref.read(settingsProvider);
    final l10n = appLocalizationsForCode(settings.languageCode);
    final subjects = _ref.read(subjectsProvider);
    final subjectName = event.subjectId == null
        ? null
        : subjects.where((s) => s.id == event.subjectId).firstOrNull?.name;

    final String title;
    final String body;
    switch (event.completedPhase) {
      case PomodoroPhase.focus:
        title = l10n.notifPomoFocusTitle;
        body = (subjectName != null && subjectName.trim().isNotEmpty)
            ? l10n.notifPomoFocusBodyNamed(subjectName)
            : l10n.notifPomoFocusBodyGeneric;
        break;
      case PomodoroPhase.shortBreak:
        title = l10n.notifPomoShortBreakTitle;
        body = l10n.notifPomoShortBreakBody;
        break;
      case PomodoroPhase.longBreak:
        title = l10n.notifPomoLongBreakTitle;
        body = l10n.notifPomoLongBreakBody;
        break;
    }

    _server.broadcastMessage({
      'type': 'phase_completed',
      'completedPhase': event.completedPhase.name,
      'title': title,
      'body': body,
      'timestampMs': event.completedAt.millisecondsSinceEpoch,
    });
  }

  void _syncMobileSoundMuteState() {
    if (_isDisposed || !mounted) return;
    final isRunning = _server.isRunning;
    _ref.read(isLocalCastActiveProvider.notifier).state = isRunning;
    final shouldMute =
        isRunning && _ref.read(settingsProvider).muteMobileSoundsDuringLocalCast;
    _audioService.setMutedByLocalCast(shouldMute);
    _notificationService.setPomodoroSoundMuted(shouldMute);
    _ref.read(pomodoroProvider.notifier).syncNotificationSoundMode();
  }

  void _syncServerClientsToState() {
    if (_isDisposed || !mounted) return;
    state = state.copyWith(
      isRunning: _server.isRunning,
      port: _server.port,
      clearPort: !_server.isRunning,
      pairingPin: _server.isRunning ? _server.pairingPin : null,
      clearPin: !_server.isRunning,
      pairedClients: _server.pairedClients,
    );
    _syncMobileSoundMuteState();
    _syncForegroundKeepaliveNotification();
  }

  void _syncForegroundKeepaliveNotification() {
    if (!_server.isRunning || !state.isRunning) return;
    final settings = _ref.read(settingsProvider);
    final l10n = appLocalizationsForCode(settings.languageCode);
    final url = state.serverUrl ?? '';
    final connected = state.connectedCount;
    final isEs = l10n.localeName.startsWith('es');
    final statusSuffix = connected > 0
        ? (isEs ? '$connected conectado(s)' : '$connected connected')
        : (isEs ? 'Esperando conexión' : 'Waiting for browser');
    unawaited(
      LocalCastKeepaliveService.startOrUpdate(
        title: l10n.localCastTitle,
        body: url.isNotEmpty ? '$url · $statusSuffix' : statusSuffix,
        stopLabel: l10n.localCastStopBtn,
      ),
    );
  }

  void _startKeepAliveWatchdog() {
    _keepAliveWatchdog?.cancel();
    _keepAliveWatchdog = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted || !_server.isRunning) return;
      final pomo = _ref.read(pomodoroProvider);
      if (pomo.isRunning) {
        await _ref
            .read(pomodoroProvider.notifier)
            .syncWithRealTime(lateAutoStart: true);
      }
      final unb = _ref.read(unboundedSessionProvider);
      if (unb.isRunning) {
        _ref.read(unboundedSessionProvider.notifier).syncWithRealTime();
      }
      if (_server.hasConnectedClients) {
        _server.broadcastState();
      }
    });
  }

  void _stopKeepAliveWatchdog() {
    _keepAliveWatchdog?.cancel();
    _keepAliveWatchdog = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_server.isRunning) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshOnResume());
    }
  }

  Future<void> _refreshOnResume() async {
    await _ref.read(pomodoroProvider.notifier).syncWithRealTime();
    _ref.read(unboundedSessionProvider.notifier).syncWithRealTime();
    final ip = await LocalCastSecurity.detectLocalLanIp();
    if (mounted && ip != null && ip != state.localIp) {
      state = state.copyWith(localIp: ip);
    }
    _server.broadcastState();
  }

  Future<bool> startServer({
    int preferredPort = LocalCastServer.defaultPreferredPort,
    InternetAddress? bindAddress,
    String? overrideDisplayIp,
  }) async {
    if (state.isStarting) return false;
    state = state.copyWith(isStarting: true, clearError: true);

    try {
      final detectedIp =
          overrideDisplayIp ?? await LocalCastSecurity.detectLocalLanIp();
      if (detectedIp == null && bindAddress == null) {
        final l10n = appLocalizationsForCode(
          _ref.read(settingsProvider).languageCode,
        );
        state = state.copyWith(
          isStarting: false,
          isRunning: false,
          errorMessage: l10n.localCastNoWifiError,
        );
        return false;
      }

      final boundPort = await _server.start(
        preferredPort: preferredPort,
        bindAddress: bindAddress,
      );
      if (!mounted) {
        await _server.stop();
        return false;
      }

      state = LocalCastState(
        isRunning: true,
        isStarting: false,
        localIp: detectedIp ?? bindAddress?.address ?? '127.0.0.1',
        port: boundPort,
        pairingPin: _server.pairingPin,
        pairedClients: _server.pairedClients,
      );
      _startKeepAliveWatchdog();
      _syncMobileSoundMuteState();
      _syncForegroundKeepaliveNotification();
      return true;
    } catch (_) {
      final l10n = appLocalizationsForCode(
        _ref.read(settingsProvider).languageCode,
      );
      if (mounted) {
        state = state.copyWith(
          isStarting: false,
          isRunning: false,
          errorMessage: l10n.localCastStartError,
        );
      }
      return false;
    }
  }

  Future<void> stopServer() async {
    _stopKeepAliveWatchdog();
    unawaited(LocalCastKeepaliveService.stop());
    await _server.stop();
    if (!mounted) return;
    _syncMobileSoundMuteState();
    state = const LocalCastState();
  }

  Future<void> regeneratePin() async {
    if (!_server.isRunning) return;
    final nextPin = await _server.rotatePinAndRevokeAll();
    if (!mounted) return;
    state = state.copyWith(
      pairingPin: nextPin,
      pairedClients: _server.pairedClients,
    );
  }

  Future<void> disconnectClient(String clientId) async {
    await _server.revokeClient(clientId);
  }

  bool _resolveIsDark(PomodoroSettingsModel settings) {
    switch (settings.themePreference) {
      case AppThemePreference.dark:
        return true;
      case AppThemePreference.light:
        return false;
      case AppThemePreference.system:
        try {
          return PlatformDispatcher.instance.platformBrightness ==
              Brightness.dark;
        } catch (_) {
          return false;
        }
    }
  }

  String _colorToCssHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }

  String _colorToCssRgba(Color color, double alpha) {
    final argb = color.toARGB32();
    final r = (argb >> 16) & 0xFF;
    final g = (argb >> 8) & 0xFF;
    final b = argb & 0xFF;
    return 'rgba($r, $g, $b, ${alpha.toStringAsFixed(2)})';
  }

  Map<String, dynamic> _buildAuthoritativeSnapshot() {
    _seq++;
    final pomodoro = _ref.read(pomodoroProvider);
    final pomodoroNotifier = _ref.read(pomodoroProvider.notifier);
    final unbounded = _ref.read(unboundedSessionProvider);
    final unboundedNotifier = _ref.read(unboundedSessionProvider.notifier);
    final subjects = _ref.read(subjectsProvider);
    final events = _ref.read(academicEventsProvider);
    final sessions = _ref.read(focusSessionsProvider);
    final settings = _ref.read(settingsProvider);
    final l10n = appLocalizationsForCode(settings.languageCode);
    final isDark = _resolveIsDark(settings);

    final activeMode = unbounded.selectedMode;
    final isFocus = pomodoro.phase == PomodoroPhase.focus;

    final activeSubjectId = activeMode == ActiveSessionMode.pomodoro
        ? pomodoro.activeSubjectId
        : (unbounded.activeSubjectId ?? pomodoro.activeSubjectId);
    final activeEventId = activeMode == ActiveSessionMode.pomodoro
        ? pomodoro.activeEventId
        : (unbounded.activeEventId ?? pomodoro.activeEventId);

    final activeSubjects = subjects.where((s) => s.isActive).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final SubjectModel? currentSubject = activeSubjectId == null
        ? null
        : activeSubjects.where((s) => s.id == activeSubjectId).firstOrNull;
    final AcademicEventModel? currentEvent =
        (currentSubject != null && activeEventId != null)
            ? events
                .where(
                  (e) =>
                      e.id == activeEventId &&
                      e.subjectId == currentSubject.id,
                )
                .firstOrNull
            : null;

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

    final String pomoPillLabel = pomodoro.isRunning
        ? (isFocus
            ? l10n.sessionActiveFocusPill
            : pomodoro.phase.localizedLabel(l10n).toUpperCase())
        : (pomodoro.isPaused
            ? l10n.sessionTimerPausedPill
            : pomodoro.phase.localizedLabel(l10n).toUpperCase());

    final String pomoPrimaryLabel = pomodoro.isRunning
        ? l10n.homeActionPause
        : (pomodoro.isPaused
            ? l10n.homeActionResume
            : (isFocus ? l10n.sessionStartFocus : l10n.sessionStartBreak));

    final liveUnboundedElapsed = unboundedNotifier.currentElapsedSeconds;
    final String unboundedPillLabel = unbounded.isRunning
        ? l10n.sessionStopwatchRunningPill
        : (unbounded.isPaused
            ? l10n.sessionStopwatchPausedPill
            : l10n.sessionUnboundedPill);

    final String unboundedPrimaryLabel = unbounded.isRunning
        ? l10n.homeActionPause
        : (liveUnboundedElapsed > 0
            ? l10n.homeActionResume
            : l10n.homeStartStopwatch);

    final phaseFg = pomodoro.phase.displayForegroundColor(isDark);
    final phaseBg = pomodoro.phase.displayBackgroundColor(isDark);

    Map<String, dynamic>? activeSubjectJson;
    if (currentSubject != null) {
      final subCol = currentSubject.displayColor(isDark);
      activeSubjectJson = {
        'id': currentSubject.id,
        'name': currentSubject.name,
        'code': currentSubject.code,
        'color': _colorToCssHex(subCol),
        'bgTint': _colorToCssRgba(subCol, isDark ? 0.22 : 0.14),
      };
    }

    Map<String, dynamic>? activeEventJson;
    if (currentEvent != null) {
      final eventSessions =
          sessions.where((s) => s.academicEventId == currentEvent.id);
      final actualSecs = eventSessions.fold<int>(
        0,
        (sum, s) => sum + s.durationSeconds,
      );
      final targetSecs = currentEvent.targetMinutes * 60;
      final pct = targetSecs > 0
          ? ((actualSecs / targetSecs).clamp(0.0, 1.0) * 100).round()
          : currentEvent.progressPercent;
      final progressLabel = currentEvent.hasGoal
          ? '${TimeUtils.formatDurationHoursMinutes(actualSecs)} / ${TimeUtils.formatDurationHoursMinutes(targetSecs)} ($pct%)'
          : TimeUtils.formatDurationHoursMinutes(actualSecs);

      activeEventJson = {
        'id': currentEvent.id,
        'title': currentEvent.title,
        'typeLabel': currentEvent.type.localizedDisplayName(l10n),
        'typeColor':
            _colorToCssHex(currentEvent.type.displayForegroundColor(isDark)),
        'typeBgColor': isDark
            ? _colorToCssRgba(currentEvent.type.color, 0.22)
            : _colorToCssHex(currentEvent.type.displayBackgroundColor(false)),
        'progressLabel': progressLabel,
        'dueLabel': l10n.sessionDueDatePrefix(
          TimeUtils.formatEventDate(
            currentEvent.dueAt,
            includeTime: currentEvent.hasDueTime,
            use24Hour: settings.use24HourFormat,
            locale: l10n.localeName,
          ),
        ),
      };
    }

    final catalogJson = activeSubjects.map((sub) {
      final subEvents = events
          .where((e) => e.subjectId == sub.id && !e.isCompleted)
          .toList()
        ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
      return {
        'id': sub.id,
        'name': sub.name,
        'color': _colorToCssHex(sub.displayColor(isDark)),
        'events': subEvents
            .map(
              (e) => {
                'id': e.id,
                'title': e.title,
                'typeLabel': e.type.localizedDisplayName(l10n),
                'dueLabel': TimeUtils.formatEventDate(
                  e.dueAt,
                  includeTime: e.hasDueTime,
                  use24Hour: settings.use24HourFormat,
                  locale: l10n.localeName,
                ),
              },
            )
            .toList(),
      };
    }).toList();

    // Template for dynamic `{count} Pomodoros ({minutes} min each)` on web
    final pomosTemplate = l10n
        .sessionPomosEach(999111, 888222)
        .replaceFirst('999111', '{count}')
        .replaceFirst('888222', '{minutes}');

    return {
      'seq': _seq,
      'serverTimeMs': DateTime.now().millisecondsSinceEpoch,
      'isDark': isDark,
      'mode': activeMode.name,
      'pomodoro': {
        'phase': pomodoro.phase.name,
        'status': pomodoro.status.name,
        'remainingSeconds': pomodoro.isRunning
            ? pomodoroNotifier.liveRemainingSeconds
            : pomodoro.remainingSeconds,
        'remainingMs': pomodoroNotifier.liveRemainingMilliseconds,
        'targetEndEpochMs': pomodoro.isRunning
            ? pomodoroNotifier.targetEndAt?.millisecondsSinceEpoch
            : null,
        'totalSeconds': pomodoro.totalSeconds,
        'segmentStartRemainingSeconds':
            pomodoro.currentSegmentStartRemainingSeconds ??
                pomodoro.totalSeconds,
        'currentCycle': pomodoro.currentCycle,
        'cyclesBeforeLongBreak': pomodoro.cyclesBeforeLongBreak,
        'pillLabel': pomoPillLabel,
        'cycleSubtitle': cycleSubtitle,
        'primaryActionLabel': pomoPrimaryLabel,
        'skipActionLabel':
            isFocus ? l10n.sessionGoToBreak : l10n.sessionGoToFocus,
        'phaseColor': _colorToCssHex(pomodoro.phase.color),
        'phaseFgColor': _colorToCssHex(phaseFg),
        'phaseBgColor': isDark
            ? _colorToCssRgba(pomodoro.phase.color, 0.22)
            : _colorToCssHex(phaseBg),
      },
      'unbounded': {
        'isRunning': unbounded.isRunning,
        'isPaused': unbounded.isPaused,
        'elapsedSeconds': liveUnboundedElapsed,
        'elapsedMs': unboundedNotifier.currentElapsedMilliseconds,
        'startedAtEpochMs': (unbounded.isRunning || liveUnboundedElapsed > 0)
            ? (unboundedNotifier.sessionStartedAt ??
                    unbounded.sessionStartedAt ??
                    DateTime.now().subtract(
                      Duration(seconds: liveUnboundedElapsed),
                    ))
                .millisecondsSinceEpoch
            : null,
        'pillLabel': unboundedPillLabel,
        'primaryActionLabel': unboundedPrimaryLabel,
      },
      'settings': {
        'focusMinutes': settings.focusMinutes,
        'shortBreakMinutes': settings.shortBreakMinutes,
        'longBreakMinutes': settings.longBreakMinutes,
        'cyclesBeforeLongBreak': settings.cyclesBeforeLongBreak,
        'use24HourFormat': settings.use24HourFormat,
        'locale': l10n.localeName,
      },
      'activeSubject': activeSubjectJson,
      'activeEvent': activeEventJson,
      'catalog': catalogJson,
      'strings': {
        'connected': l10n.localCastConnectedBadge,
        'reconnecting': l10n.localCastReconnectingBadge,
        'modePomodoro': l10n.sessionModePomodoro,
        'modeUnbounded': l10n.sessionModeUnbounded,
        'reset': l10n.sessionReset,
        'saveSession': l10n.sessionSaveSession,
        'finishAndReset': l10n.sessionFinishAndExit,
        'pomodoroFinishTitle': l10n.sessionCancelDialogTitle,
        'breakFinishTitle': l10n.sessionBreakFinishDialogTitle,
        'pomodoroFinishBodyBreak': l10n.sessionPomodoroFinishBodyBreak(
          pomodoro.phase == PomodoroPhase.longBreak
              ? 1
              : (pomodoro.phase == PomodoroPhase.shortBreak
                  ? (pomodoro.currentCycle + 1)
                  : pomodoro.currentCycle),
          settings.cyclesBeforeLongBreak,
        ),
        'breakRemainingTemplate': l10n.sessionBreakRemainingLabel('{time}'),
        'breakEndAndExit': l10n.sessionBreakEndAndExitBtn,
        'breakContinue': l10n.sessionBreakContinueBtn,
        'unboundedFinishTitle': l10n.sessionUnboundedFinishDialogTitle,
        'unboundedFinishBodySaveable': l10n.sessionUnboundedFinishBodySaveable,
        'unboundedFinishBodyUnderMin': l10n.sessionUnboundedFinishBodyUnderMin,
        'unboundedSaveAndExit': l10n.sessionUnboundedSaveAndExitBtn,
        'unboundedDiscard': l10n.sessionUnboundedDiscardBtn,
        'continueSession': l10n.sessionContinueSession,
        'change': l10n.commonChange,
        'generalFree': l10n.sessionGeneralFree,
        'generalSubjectOnly': l10n.sessionNoSpecificTask,
        'noSpecificTask': l10n.sessionNoSpecificTask,
        'selectActivity': l10n.sessionChangeActivityTooltip,
        'quickSettings': l10n.quickSettingsTitle,
        'qsFocus': l10n.quickSettingsFocusTitle,
        'qsShortBreak': l10n.quickSettingsShortBreakTitle,
        'qsLongBreak': l10n.quickSettingsLongBreakTitle,
        'qsCycles': l10n.quickSettingsCyclesTitle,
        'qsDynamicTabTitle': l10n.localeName.startsWith('es')
            ? 'Título dinámico en la pestaña'
            : 'Dynamic browser tab title',
        'qsDynamicTabSub': l10n.localeName.startsWith('es')
            ? 'Muestra el tiempo actual y el tipo de sesión en la pestaña'
            : 'Show current time and session type in the browser tab',
        'tabTypePomodoro': l10n.sessionModePomodoro,
        'tabTypeShortBreak':
            l10n.localeName.startsWith('es') ? 'Descanso corto' : 'Short Break',
        'tabTypeLongBreak':
            l10n.localeName.startsWith('es') ? 'Descanso largo' : 'Long Break',
        'tabTypeUnbounded': l10n.sessionModeUnbounded,
        'pomosEach': pomosTemplate,
        'stopAlarm': l10n.homeStopAlarmBtn,
        'estFinishRunning': l10n.sessionEstFinishRunning('{time}'),
        'estFinishPaused': l10n.sessionEstFinishPaused('{time}'),
        'estFinishIdle': l10n.sessionEstFinishIdle('{time}'),
        'unboundedStartedAt': l10n.sessionUnboundedStartedAt('{time}'),
        'unboundedNotStarted': l10n.sessionUnboundedNotStarted,
        'youtube': l10n.localeName.startsWith('es')
            ? {
                'toggleLabel': 'YouTube',
                'heading': 'YouTube',
                'modeVideo': 'Vídeo',
                'modeAudio': 'Solo audio',
                'loadBtn': 'Cargar',
                'urlPlaceholder':
                    'https://youtube.com/watch?v=... o URL de playlist',
                'emptyTitle': 'Pega una URL de vídeo o playlist de YouTube',
                'emptyDesc':
                    'La reproducción sigue automáticamente tu Pomodoro y se pausa en descansos salvo que actives la opción inferior.',
                'autoplayBlocked':
                    'El navegador bloqueó la reproducción automática. Haz clic para activarla.',
                'autoplayEnableBtn': 'Activar reproducción',
                'showVideo': 'Mostrar vídeo',
                'continueBreaksTitle': 'Seguir durante descansos',
                'continueBreaksSub':
                    'Mantener YouTube reproduciéndose cuando empiece un descanso',
                'syncIdle': 'Sincronización lista',
                'syncActive': 'Sincronizado con Pomodoro',
                'syncAutoPaused': 'Pausado por el temporizador',
                'syncManualPause': 'Pausado manualmente',
                'play': 'Reproducir',
                'pause': 'Pausar',
                'loadingTrack': 'YouTube',
                'playingAudio': 'Reproduciendo audio',
                'pausedAudio': 'En pausa',
                'errInvalidUrl':
                    'Introduce una URL válida de vídeo o playlist de YouTube.',
                'errInvalidParam': 'ID de vídeo o playlist de YouTube no válido.',
                'errHtml5':
                    'Este vídeo no se puede reproducir en el reproductor del navegador.',
                'errNotFound': 'Vídeo no encontrado (eliminado o privado).',
                'errEmbedRestricted':
                    'El propietario del vídeo no permite la reproducción integrada.',
                'skippedOne':
                    'Se omitió automáticamente 1 vídeo no disponible.',
                'skippedMany':
                    'Se omitieron automáticamente {count} vídeos no disponibles.',
                'errConfig':
                    'Error de configuración del reproductor de YouTube. Recarga la página.',
                'errApiLoad':
                    'No se pudo cargar la API oficial de YouTube. Revisa tu conexión.',
                'errGeneric': 'Error de reproducción de YouTube.',
              }
            : {
                'toggleLabel': 'YouTube',
                'heading': 'YouTube',
                'modeVideo': 'Video',
                'modeAudio': 'Audio only',
                'loadBtn': 'Load',
                'urlPlaceholder':
                    'https://youtube.com/watch?v=... or playlist URL',
                'emptyTitle': 'Paste a YouTube video or playlist URL',
                'emptyDesc':
                    'Playback follows your Pomodoro timer automatically and pauses during breaks unless enabled below.',
                'autoplayBlocked':
                    'Browser blocked autoplay. Click to enable playback.',
                'autoplayEnableBtn': 'Enable playback',
                'showVideo': 'Show video',
                'continueBreaksTitle': 'Continue during breaks',
                'continueBreaksSub':
                    'Keep YouTube playing when a Pomodoro break starts',
                'syncIdle': 'Timer sync ready',
                'syncActive': 'Synced with timer',
                'syncAutoPaused': 'Paused by timer',
                'syncManualPause': 'Paused manually',
                'play': 'Play',
                'pause': 'Pause',
                'loadingTrack': 'YouTube',
                'playingAudio': 'Playing audio',
                'pausedAudio': 'Paused',
                'errInvalidUrl':
                    'Please enter a valid YouTube video or playlist URL.',
                'errInvalidParam': 'Invalid YouTube video or playlist ID.',
                'errHtml5':
                    'This video cannot be played in this browser player.',
                'errNotFound': 'Video not found (removed or private).',
                'errEmbedRestricted':
                    'The video owner does not allow embedded playback.',
                'skippedOne':
                    '1 unavailable video was skipped automatically.',
                'skippedMany':
                    '{count} unavailable videos were skipped automatically.',
                'errConfig':
                    'YouTube player configuration error. Reload the page and try again.',
                'errApiLoad':
                    'Could not load the official YouTube IFrame API. Check your connection.',
                'errGeneric': 'YouTube playback error.',
              },
      },
    };
  }

  Future<({String? toast, bool isError})?> _handleClientCommand(
    String clientId,
    String command,
    Map<String, dynamic> payload,
  ) async {
    final pomoNotifier = _ref.read(pomodoroProvider.notifier);
    final unboundedNotifier = _ref.read(unboundedSessionProvider.notifier);
    final settings = _ref.read(settingsProvider);
    final l10n = appLocalizationsForCode(settings.languageCode);

    switch (command) {
      case 'set_mode':
        final modeStr = payload['mode']?.toString();
        if (modeStr == 'unbounded') {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.unbounded);
        } else if (modeStr == 'pomodoro') {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.pomodoro);
        }
        return null;

      case 'start_or_resume_pomodoro':
        final pomo = _ref.read(pomodoroProvider);
        if (pomo.isRunning) return null;
        unboundedNotifier.pause();
        unboundedNotifier.setSelectedMode(ActiveSessionMode.pomodoro);
        if (pomo.isPaused) {
          pomoNotifier.resume();
        } else {
          pomoNotifier.startCurrentPhase();
        }
        return null;

      case 'pause_pomodoro':
        final pomo = _ref.read(pomodoroProvider);
        if (pomo.isRunning) {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.pomodoro);
          pomoNotifier.pause();
        }
        return null;

      case 'reset_pomodoro':
        pomoNotifier.reset();
        return null;

      case 'skip_pomodoro_phase':
        pomoNotifier.skipToNextPhase();
        return null;

      case 'cancel_pomodoro':
        final shouldSave =
            !payload.containsKey('save') || payload['save'] == true;
        final res = await pomoNotifier.cancelSession(saveProgress: shouldSave);
        if (shouldSave && res.secondsSaved > 0) {
          final mins = res.secondsSaved ~/ 60;
          return (
            toast: l10n.sessionSavedSummary(mins, res.pomodorosEarned),
            isError: false,
          );
        }
        return null;

      case 'cancel_unbounded':
        final shouldSave = payload['save'] == true;
        if (shouldSave) {
          final res = await unboundedNotifier.finishAndSave();
          if (res.secondsSaved > 0) {
            final mins = res.secondsSaved ~/ 60;
            return (
              toast: l10n.sessionSavedSummary(mins, res.pomodorosEarned),
              isError: false,
            );
          }
          return null;
        }
        unboundedNotifier.reset();
        return null;

      case 'start_or_resume_unbounded':
        final unb = _ref.read(unboundedSessionProvider);
        if (unb.isRunning) return null;
        pomoNotifier.pause();
        unboundedNotifier.setSelectedMode(ActiveSessionMode.unbounded);
        if (unboundedNotifier.currentElapsedSeconds > 0) {
          unboundedNotifier.resume();
        } else {
          unboundedNotifier.start();
        }
        return null;

      case 'pause_unbounded':
        final unb = _ref.read(unboundedSessionProvider);
        if (unb.isRunning) {
          unboundedNotifier.setSelectedMode(ActiveSessionMode.unbounded);
          unboundedNotifier.pause();
        }
        return null;

      case 'reset_unbounded':
        unboundedNotifier.reset();
        return null;

      case 'save_unbounded':
        final res = await unboundedNotifier.finishAndSave();
        if (res.secondsSaved <= 0) {
          return (toast: l10n.sessionMinOneMinute, isError: true);
        }
        final mins = res.secondsSaved ~/ 60;
        return (
          toast: l10n.sessionSavedSummary(mins, res.pomodorosEarned),
          isError: false,
        );

      case 'select_activity':
        final rawSub = payload['subjectId']?.toString();
        final rawEvt = payload['eventId']?.toString();
        final subjects = _ref.read(subjectsProvider);
        final events = _ref.read(academicEventsProvider);

        final validSub = (rawSub != null &&
                rawSub.isNotEmpty &&
                subjects.any((s) => s.id == rawSub && s.isActive))
            ? rawSub
            : null;
        final validEvt = (validSub != null &&
                rawEvt != null &&
                rawEvt.isNotEmpty &&
                events.any(
                  (e) =>
                      e.id == rawEvt &&
                      e.subjectId == validSub &&
                      !e.isCompleted,
                ))
            ? rawEvt
            : null;

        await pomoNotifier.selectSubjectAndEvent(validSub, validEvt);
        await unboundedNotifier.selectSubjectAndEvent(validSub, validEvt);
        return null;

      case 'update_settings':
        final nextFocus = payload['focusMinutes'] as int?;
        final nextShort = payload['shortBreakMinutes'] as int?;
        final nextLong = payload['longBreakMinutes'] as int?;
        final nextCycles = payload['cyclesBeforeLongBreak'] as int?;
        await _ref.read(settingsProvider.notifier).updateSettings(
              settings.copyWith(
                focusMinutes: nextFocus,
                shortBreakMinutes: nextShort,
                longBreakMinutes: nextLong,
                cyclesBeforeLongBreak: nextCycles,
              ),
            );
        return null;

      case 'stop_alarm':
        unawaited(_ref.read(audioFeedbackServiceProvider).stop());
        return null;

      default:
        return null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stopKeepAliveWatchdog();
    unawaited(LocalCastKeepaliveService.stop());
    _audioService.setMutedByLocalCast(false);
    _notificationService.setPomodoroSoundMuted(false);
    _completionSubscription?.cancel();
    _completionSubscription = null;
    for (final sub in _subscriptions) {
      sub.close();
    }
    _subscriptions.clear();
    if (_observerAttached) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
    }
    unawaited(_server.stop());
    super.dispose();
  }
}

final localCastProvider =
    StateNotifierProvider<LocalCastNotifier, LocalCastState>((ref) {
  return LocalCastNotifier(ref);
});
