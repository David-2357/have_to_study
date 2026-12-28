import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show IconData;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/reminders/domain/reminder_model.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../l10n/l10n.dart';
import '../../shared/utils/time_utils.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  @visibleForTesting
  NotificationService.forTesting();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const int pomodoroNotificationId = 888;
  static const int pomodoroCompletionNotificationId = 889;
  static const int ongoingSessionNotificationId = 890;
  static const int _debugPomodoroTestId = 9901;
  static const int _debugUnattendedTestId = 9902;
  static const int _debugPriorityEventTestId = 9903;
  static const int _debugReminderDayBeforeTestId = 3999904;
  static const int _debugReminderSameDayTestId = 4999904;

  static const String pomodoroChannelId = 'pomodoro_timer_channel';
  static const String pomodoroChannelName = 'Temporizador Pomodoro';
  static const String pomodoroChannelDesc =
      'Notificaciones y alertas al finalizar tus sesiones de concentración y descansos';
  static const String pomodoroSilentChannelId = 'pomodoro_timer_silent_channel';
  static const String pomodoroSilentChannelName =
      'Temporizador Pomodoro (Silencioso)';

  static const MethodChannel _ongoingNativeChannel =
      MethodChannel('com.havetostudy.have_to_study/ongoing_notification');
  static const MethodChannel _reminderNativeChannel =
      MethodChannel('com.havetostudy.have_to_study/reminder_notification');

  static const String ongoingSessionChannelId = 'pomodoro_ongoing_channel';
  static const String ongoingSessionChannelName = 'Sesión en curso';
  static const String ongoingSessionChannelDesc =
      'Notificación permanente con el progreso en tiempo real del temporizador activo';

  String? _languageCode;
  bool _pomodoroSoundMuted = false;

  void setLanguageCode(String? code) {
    _languageCode = code;
  }

  void setPomodoroSoundMuted(bool muted) {
    _pomodoroSoundMuted = muted;
  }

  AppLocalizations get _l10n => appLocalizationsForCode(_languageCode);

  void Function(String action)? _onOngoingAction;

  void bindOngoingActionHandler(void Function(String action) handler) {
    _onOngoingAction = handler;
    if (!kIsWeb && Platform.isAndroid) {
      _ongoingNativeChannel.setMethodCallHandler((call) async {
        if (call.method == 'onNotificationAction') {
          final action = call.arguments as String?;
          if (action != null && action.isNotEmpty) {
            _onOngoingAction?.call(action);
          }
        }
      });
      try {
        _ongoingNativeChannel
            .invokeMethod<void>('notifyDartReady')
            .catchError((_) {});
      } catch (_) {}
    }
  }

  static const String priorityEventsChannelId = 'priority_events_channel';
  static const String priorityEventsChannelName = 'Actividades Prioritarias';
  static const String priorityEventsChannelDesc =
      'Alertas con antelación para actividades prioritarias';

  static const String unattendedSubjectsChannelId =
      'unattended_subjects_channel';
  static const String unattendedSubjectsChannelName =
      'Asignaturas Desatendidas';
  static const String unattendedSubjectsChannelDesc =
      'Alertas para asignaturas activas que llevan días sin sesiones de estudio';

  static const String remindersChannelId = 'calendar_reminders_channel';
  static const String remindersChannelName = 'Recordatorios';
  static const String remindersChannelDesc =
      'Recordatorios programados en el calendario';

  static const int _defaultReminderColorValue = 0xFFB74134;

  int _resolveReminderColorValue(int? subjectColorValue) {
    if (subjectColorValue == null || subjectColorValue == 0) {
      return _defaultReminderColorValue;
    }
    return subjectColorValue | 0xFF000000;
  }

  NotificationDetails _buildReminderDetails(
    int id, {
    int? subjectColorValue,
  }) {
    final standaloneGroup = 'hts_reminder_standalone_$id';
    final colorValue = _resolveReminderColorValue(subjectColorValue);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        remindersChannelId,
        remindersChannelName,
        channelDescription: remindersChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@drawable/ic_notification',
        color: ui.Color(colorValue),
        colorized: true,
        groupKey: standaloneGroup,
        groupAlertBehavior: GroupAlertBehavior.all,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        threadIdentifier: standaloneGroup,
      ),
    );
  }

  static const NotificationDetails _pomodoroDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      pomodoroChannelId,
      pomodoroChannelName,
      channelDescription: pomodoroChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  static const NotificationDetails _pomodoroSilentDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      pomodoroSilentChannelId,
      pomodoroSilentChannelName,
      channelDescription: pomodoroChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
      enableVibration: false,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  NotificationDetails get _activePomodoroDetails =>
      _pomodoroSoundMuted ? _pomodoroSilentDetails : _pomodoroDetails;

  static const NotificationDetails _priorityEventDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      priorityEventsChannelId,
      priorityEventsChannelName,
      channelDescription: priorityEventsChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  static const NotificationDetails _unattendedSubjectDetails =
      NotificationDetails(
    android: AndroidNotificationDetails(
      unattendedSubjectsChannelId,
      unattendedSubjectsChannelName,
      channelDescription: unattendedSubjectsChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  bool _isInitialized = false;
  bool _timeZonesInitialized = false;
  Future<void>? _initializingFuture;
  Future<void> _opQueue = Future<void>.value();
  Zone? _opQueueZone;

  Future<void> _enqueue(Future<void> Function() action) {
    if (!_isSupportedPlatform) {
      return Future<void>.value();
    }
    final currentZone = Zone.current;
    if (_opQueueZone != currentZone) {
      _opQueue = Future<void>.value();
      _opQueueZone = currentZone;
    }
    final next = _opQueue.then((_) => action()).catchError((Object e) {
      debugPrint('[NotificationService] Error en cola de notificaciones: $e');
    });
    _opQueue = next;
    return next;
  }

  static bool _isDebugTestNotificationId(int id) =>
      id == _debugPomodoroTestId ||
      id == _debugUnattendedTestId ||
      id == _debugPriorityEventTestId ||
      id == _debugReminderDayBeforeTestId ||
      id == _debugReminderSameDayTestId;

  bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  void _ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('UTC'));
      _timeZonesInitialized = true;
    } catch (_) {}
  }

  Future<bool> _ensurePluginReady() async {
    _ensureTimeZonesInitialized();
    if (!_isSupportedPlatform) return false;
    if (_isInitialized) return true;
    try {
      await initialize();
      return _isInitialized;
    } catch (_) {
      return false;
    }
  }

  Future<void> initialize() {
    if (_isInitialized) return Future<void>.value();
    final inflight = _initializingFuture;
    if (inflight != null) return inflight;
    final future = _doInitialize();
    _initializingFuture = future;
    return future.whenComplete(() {
      _initializingFuture = null;
    });
  }

  Future<void> _doInitialize() async {
    if (_isInitialized) return;
    _ensureTimeZonesInitialized();
    if (!_isSupportedPlatform) return;

    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (e) {
      debugPrint('[NotificationService] Error al configurar zona horaria: $e');
    }

    const androidSettings = AndroidInitializationSettings('@drawable/ic_notification');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _notificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          debugPrint(
            '[NotificationService] Notificación tocada: ${response.payload}',
          );
        },
      );

      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        const channel = AndroidNotificationChannel(
          pomodoroChannelId,
          pomodoroChannelName,
          description: pomodoroChannelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        const priorityChannel = AndroidNotificationChannel(
          priorityEventsChannelId,
          priorityEventsChannelName,
          description: priorityEventsChannelDesc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        const unattendedChannel = AndroidNotificationChannel(
          unattendedSubjectsChannelId,
          unattendedSubjectsChannelName,
          description: unattendedSubjectsChannelDesc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        const ongoingChannel = AndroidNotificationChannel(
          ongoingSessionChannelId,
          ongoingSessionChannelName,
          description: ongoingSessionChannelDesc,
          importance: Importance.low,
          playSound: false,
          enableVibration: false,
          showBadge: false,
        );

        const remindersChannel = AndroidNotificationChannel(
          remindersChannelId,
          remindersChannelName,
          description: remindersChannelDesc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        const silentPomodoroChannel = AndroidNotificationChannel(
          pomodoroSilentChannelId,
          pomodoroSilentChannelName,
          description: pomodoroChannelDesc,
          importance: Importance.high,
          playSound: false,
          enableVibration: false,
          showBadge: true,
        );

        await androidImplementation?.createNotificationChannel(channel);
        await androidImplementation
            ?.createNotificationChannel(silentPomodoroChannel);
        await androidImplementation?.createNotificationChannel(priorityChannel);
        await androidImplementation?.createNotificationChannel(
          unattendedChannel,
        );
        await androidImplementation?.createNotificationChannel(ongoingChannel);
        await androidImplementation?.createNotificationChannel(remindersChannel);
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('[NotificationService] Error al inicializar plugin: $e');
    }
  }

  Future<void> requestPermissions({bool requestExactAlarms = false}) async {
    if (!_isSupportedPlatform) return;
    try {
      if (Platform.isAndroid) {
        final androidImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        await androidImplementation?.requestNotificationsPermission();
        if (requestExactAlarms) {
          await androidImplementation?.requestExactAlarmsPermission();
        }
      } else if (Platform.isIOS) {
        final iosImplementation = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();

        await iosImplementation?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (e) {
      debugPrint('[NotificationService] Error solicitando permisos: $e');
    }
  }

  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
  }) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } on PlatformException {
      // Fallback si el usuario denegó alarmas exactas en Android 12+
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> _cancelPomodoroInternal() async {
    if (!_isSupportedPlatform) return;
    if (!await _ensurePluginReady()) return;
    try {
      await _notificationsPlugin.cancel(id: pomodoroNotificationId);
    } catch (e) {
      debugPrint('[NotificationService] Error al cancelar notificación: $e');
    }
  }

  Future<void> schedulePomodoroCompletion({
    required DateTime scheduledTime,
    required PomodoroPhase phase,
    String? subjectName,
  }) {
    return _enqueue(() async {
      if (!await _ensurePluginReady()) return;

      await _cancelPomodoroInternal();

      final now = DateTime.now();
      if (scheduledTime.isBefore(now.add(const Duration(seconds: 1)))) {
        return;
      }

      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);
      final (:title, :body) = _buildPomodoroCopy(phase, subjectName);

      try {
        await _zonedScheduleWithFallback(
          id: pomodoroNotificationId,
          title: title,
          body: body,
          scheduledDate: tzScheduledTime,
          notificationDetails: _activePomodoroDetails,
        );
      } catch (e) {
        debugPrint('[NotificationService] Error al programar notificación: $e');
      }
    });
  }

  ({String title, String body}) _buildPomodoroCopy(
    PomodoroPhase phase,
    String? subjectName,
  ) {
    final l10n = _l10n;
    switch (phase) {
      case PomodoroPhase.focus:
        final hasName = subjectName != null && subjectName.trim().isNotEmpty;
        return (
          title: l10n.notifPomoFocusTitle,
          body: hasName
              ? l10n.notifPomoFocusBodyNamed(subjectName)
              : l10n.notifPomoFocusBodyGeneric,
        );
      case PomodoroPhase.shortBreak:
        return (
          title: l10n.notifPomoShortBreakTitle,
          body: l10n.notifPomoShortBreakBody,
        );
      case PomodoroPhase.longBreak:
        return (
          title: l10n.notifPomoLongBreakTitle,
          body: l10n.notifPomoLongBreakBody,
        );
    }
  }

  Future<void> cancelPomodoroNotification() {
    return _enqueue(_cancelPomodoroInternal);
  }

  Future<void> cancelAllPomodoroNotifications() {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;
      try {
        if (await _ensurePluginReady()) {
          await _notificationsPlugin.cancel(id: pomodoroNotificationId);
          await _notificationsPlugin.cancel(
            id: pomodoroCompletionNotificationId,
          );
        }
        await _cancelOngoingInternal();
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al cancelar notificaciones: $e',
        );
      }
    });
  }

  /// Muestra o actualiza la notificación permanente personalizada mientras hay
  /// una sesión activa o en pausa.
  Future<void> showOngoingSessionNotification({
    required String title,
    required String subtitle,
    required String sessionKey,
    required IconData subjectIcon,
    required ui.Color subjectColor,
    required ui.Color accentColor,
    required int seconds,
    int? exactMilliseconds,
    required String pausedTimeText,
    required bool countDown,
    bool isPaused = false,
  }) {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;

      if (Platform.isAndroid) {
        final l10n = _l10n;
        try {
          await _ongoingNativeChannel.invokeMethod('showOngoing', {
            'title': title,
            'subtitle': subtitle,
            'sessionKey': sessionKey,
            'accentColor': accentColor.toARGB32(),
            'subjectColor': subjectColor.toARGB32(),
            'iconCodePoint': subjectIcon.codePoint,
            'seconds': seconds,
            'exactMilliseconds': exactMilliseconds,
            'pausedTimeText': pausedTimeText,
            'countDown': countDown,
            'isPaused': isPaused,
            'btnPauseText': l10n.notifOngoingBtnPause,
            'btnResumeText': l10n.notifOngoingBtnResume,
            'btnBreakText': l10n.notifOngoingBtnBreak,
            'btnFocusText': l10n.notifOngoingBtnFocus,
            'btnSaveText': l10n.notifOngoingBtnSave,
            'btnResetText': l10n.notifOngoingBtnReset,
          });
        } catch (e) {
          debugPrint(
            '[NotificationService] Error mostrando notificación nativa: $e',
          );
        }
        return;
      }

      if (!await _ensurePluginReady()) return;
      const iosDetails = DarwinNotificationDetails(
        presentAlert: false,
        presentBadge: false,
        presentSound: false,
        threadIdentifier: 'hts_ongoing_session_standalone',
      );
      try {
        await _notificationsPlugin.show(
          id: ongoingSessionNotificationId,
          title: title,
          body: '$subtitle · $pausedTimeText',
          notificationDetails: const NotificationDetails(iOS: iosDetails),
          payload: 'active_session',
        );
      } catch (e) {
        debugPrint(
          '[NotificationService] Error mostrando notificación iOS: $e',
        );
      }
    });
  }

  Future<void> _cancelOngoingInternal() async {
    if (!_isSupportedPlatform) return;
    try {
      if (Platform.isAndroid) {
        await _ongoingNativeChannel.invokeMethod('cancelOngoing');
      }
      if (await _ensurePluginReady()) {
        await _notificationsPlugin.cancel(id: ongoingSessionNotificationId);
      }
    } catch (e) {
      debugPrint(
        '[NotificationService] Error cancelando notificación permanente: $e',
      );
    }
  }

  Future<void> cancelOngoingSessionNotification() {
    return _enqueue(_cancelOngoingInternal);
  }

  Future<void> cancelAllNotifications() {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;
      try {
        await _cancelOngoingInternal();
        if (Platform.isAndroid) {
          try {
            await _reminderNativeChannel
                .invokeMethod<void>('cancelAllReminders');
          } catch (_) {}
        }
        if (await _ensurePluginReady()) {
          await _notificationsPlugin.cancelAll();
        }
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al cancelar todas las notificaciones: $e',
        );
      }
    });
  }

  Future<void> showImmediateCompletionNotification({
    required PomodoroPhase phase,
    String? subjectName,
  }) {
    return _enqueue(() async {
      if (!await _ensurePluginReady()) return;

      await _cancelPomodoroInternal();
      final (:title, :body) = _buildPomodoroCopy(phase, subjectName);

      try {
        await _notificationsPlugin.show(
          id: pomodoroCompletionNotificationId,
          title: title,
          body: body,
          notificationDetails: _activePomodoroDetails,
        );
      } catch (e) {
        debugPrint(
          '[NotificationService] Error mostrando notificación inmediata: $e',
        );
      }
    });
  }

  ({String title, String body}) _buildPriorityEventCopy({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    required bool use24HourFormat,
  }) {
    final l10n = _l10n;
    final localDue = event.dueAt.toLocal();
    final dayWord = l10n.statsDaysCount(noticeDays);
    final formattedDate = TimeUtils.formatEventDate(
      localDue,
      includeTime: event.hasDueTime,
      use24Hour: use24HourFormat,
      locale: l10n.localeName,
    );
    return (
      title: event.title,
      body: l10n.notifPriorityBody(subjectName, formattedDate, dayWord),
    );
  }

  ({String title, String body}) _buildUnattendedSubjectCopy({
    required String subjectName,
    required int thresholdDays,
    required bool hasPreviousSessions,
  }) {
    final l10n = _l10n;
    final dayWord = l10n.statsDaysCount(thresholdDays);
    return (
      title: l10n.notifUnattendedTitle(subjectName),
      body: !hasPreviousSessions
          ? l10n.notifUnattendedNoSessionsBody(subjectName)
          : l10n.notifUnattendedDaysBody(dayWord, subjectName),
    );
  }

  int _eventNotificationId(String eventId) {
    return 1000 + (eventId.hashCode.abs() % 1000000);
  }

  Future<void> _cancelEventInternal(String eventId) async {
    if (!_isSupportedPlatform) return;
    if (!await _ensurePluginReady()) return;
    try {
      final notifId = _eventNotificationId(eventId);
      await _notificationsPlugin.cancel(id: notifId);
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar notificación de evento: $e',
      );
    }
  }

  Future<void> schedulePriorityEventNotification({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    bool use24HourFormat = true,
  }) {
    return _enqueue(() async {
      if (!await _ensurePluginReady()) return;

      final notifId = _eventNotificationId(event.id);
      await _cancelEventInternal(event.id);

      if (!event.isPriority || event.isCompleted) {
        return;
      }

      final now = DateTime.now();
      final localDue = event.dueAt.toLocal();

      DateTime scheduledDate;
      if (event.hasDueTime) {
        scheduledDate = localDue.subtract(Duration(days: noticeDays));
      } else {
        final targetDay = DateTime(
          localDue.year,
          localDue.month,
          localDue.day - noticeDays,
          9,
          0,
        );
        scheduledDate = targetDay;
      }

      if (scheduledDate.isBefore(now)) {
        final twoHoursBefore = localDue.subtract(const Duration(hours: 2));
        if (twoHoursBefore.isAfter(now)) {
          scheduledDate = twoHoursBefore;
        } else {
          return;
        }
      }

      final tzScheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);
      final (:title, :body) = _buildPriorityEventCopy(
        event: event,
        subjectName: subjectName,
        noticeDays: noticeDays,
        use24HourFormat: use24HourFormat,
      );

      try {
        await _zonedScheduleWithFallback(
          id: notifId,
          title: title,
          body: body,
          scheduledDate: tzScheduledTime,
          notificationDetails: _priorityEventDetails,
        );
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al programar notificación de evento prioritario: $e',
        );
      }
    });
  }

  Future<void> cancelEventNotification(String eventId) {
    return _enqueue(() => _cancelEventInternal(eventId));
  }

  /// Cancels all pending priority event notifications (`[1000, 2000000)`,
  /// excluding debug test IDs) so full resyncs never leave orphaned alarms.
  Future<void> cancelAllPriorityEventNotifications() {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;
      if (!await _ensurePluginReady()) return;
      try {
        final pending = await _notificationsPlugin.pendingNotificationRequests();
        for (final request in pending) {
          if (request.id >= 1000 &&
              request.id < 2000000 &&
              !_isDebugTestNotificationId(request.id)) {
            await _notificationsPlugin.cancel(id: request.id);
          }
        }
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al cancelar todas las actividades prioritarias: $e',
        );
      }
    });
  }

  int _subjectNotificationId(String subjectId) {
    return 2000000 + (subjectId.hashCode.abs() % 1000000);
  }

  Future<void> _cancelSubjectInternal(String subjectId) async {
    if (!_isSupportedPlatform) return;
    if (!await _ensurePluginReady()) return;
    try {
      final notifId = _subjectNotificationId(subjectId);
      await _notificationsPlugin.cancel(id: notifId);
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar notificación de asignatura: $e',
      );
    }
  }

  Future<void> scheduleUnattendedSubjectNotification({
    required SubjectModel subject,
    required int thresholdDays,
  }) {
    return _enqueue(() async {
      if (!await _ensurePluginReady()) return;

      final notifId = _subjectNotificationId(subject.id);
      await _cancelSubjectInternal(subject.id);

      if (!subject.isActive) {
        return;
      }

      final now = DateTime.now();
      final DateTime baseDate = (subject.lastStudiedAt ?? now).toLocal();
      DateTime scheduledDate = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day + thresholdDays,
        18,
        0,
      );

      if (scheduledDate.isBefore(now)) {
        final daysSince = TimeUtils.calendarDaysBetween(baseDate, now);
        if (daysSince >= thresholdDays) {
          if (now.hour < 18) {
            scheduledDate = DateTime(now.year, now.month, now.day, 18, 0);
          } else {
            scheduledDate = DateTime(now.year, now.month, now.day + 1, 18, 0);
          }
        } else {
          return;
        }
      }

      final tzScheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);
      final (:title, :body) = _buildUnattendedSubjectCopy(
        subjectName: subject.name,
        thresholdDays: thresholdDays,
        hasPreviousSessions: subject.lastStudiedAt != null,
      );

      try {
        await _zonedScheduleWithFallback(
          id: notifId,
          title: title,
          body: body,
          scheduledDate: tzScheduledTime,
          notificationDetails: _unattendedSubjectDetails,
        );
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al programar notificación de asignatura desatendida: $e',
        );
      }
    });
  }

  Future<void> cancelSubjectNotification(String subjectId) {
    return _enqueue(() => _cancelSubjectInternal(subjectId));
  }

  /// Cancels all pending unattended subject notifications (`[2000000, 3000000)`)
  /// so full resyncs never leave orphaned alarms for deleted/inactive subjects.
  Future<void> cancelAllUnattendedSubjectNotifications() {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;
      if (!await _ensurePluginReady()) return;
      try {
        final pending = await _notificationsPlugin.pendingNotificationRequests();
        for (final request in pending) {
          if (request.id >= 2000000 && request.id < 3000000) {
            await _notificationsPlugin.cancel(id: request.id);
          }
        }
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al cancelar todas las asignaturas desatendidas: $e',
        );
      }
    });
  }

  int _reminderNotificationId(String reminderId) {
    return 3000000 + (reminderId.hashCode.abs() % 1000000);
  }

  int _reminderSameDayNotificationId(String reminderId) {
    return 4000000 + (reminderId.hashCode.abs() % 1000000);
  }

  /// Computes the local notification timestamp for a reminder:
  /// always fixed at [hour]:00 exactly one day before [reminderDate].
  /// Returns `null` if that timestamp is in the past (not strictly after [now]).
  static DateTime? computeReminderNotificationTime(
    DateTime reminderDate, {
    int hour = 9,
    DateTime? now,
  }) {
    final localDate = reminderDate.toLocal();
    final safeHour = hour.clamp(0, 23);
    final scheduled = DateTime(
      localDate.year,
      localDate.month,
      localDate.day - 1,
      safeHour,
      0,
    );
    final reference = now ?? DateTime.now();
    if (!scheduled.isAfter(reference)) {
      return null;
    }
    return scheduled;
  }

  /// Computes the same-day morning notification timestamp for a reminder:
  /// fixed at [hour]:00 on [reminderDate].
  /// Returns `null` if that timestamp is in the past (not strictly after [now]).
  static DateTime? computeReminderSameDayNotificationTime(
    DateTime reminderDate, {
    int hour = 9,
    DateTime? now,
  }) {
    final localDate = reminderDate.toLocal();
    final safeHour = hour.clamp(0, 23);
    final scheduled = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
      safeHour,
      0,
    );
    final reference = now ?? DateTime.now();
    if (!scheduled.isAfter(reference)) {
      return null;
    }
    return scheduled;
  }

  ({String title, String body}) _buildReminderCopy({
    required ReminderModel reminder,
    String? subjectName,
    bool isSameDay = false,
  }) {
    final isSpanish = _l10n.localeName.startsWith('es');
    final timingLabel = isSameDay
        ? (isSpanish ? 'Recordatorio para hoy' : 'Reminder today')
        : (isSpanish ? 'Recordatorio para mañana' : 'Reminder tomorrow');
    final cleanSubject = subjectName?.trim();
    final body = (cleanSubject != null && cleanSubject.isNotEmpty)
        ? '$timingLabel · $cleanSubject'
        : timingLabel;
    final prefix = isSpanish ? 'Recuerda' : 'Remember';
    return (title: '$prefix, ${reminder.title}', body: body);
  }

  Future<void> _scheduleSingleReminderSlot({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    int? subjectColorValue,
  }) async {
    final resolvedColor = _resolveReminderColorValue(subjectColorValue);
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _reminderNativeChannel.invokeMethod<void>('scheduleReminder', {
          'id': id,
          'title': title,
          'body': body,
          'triggerAtEpochMs': scheduledDate.millisecondsSinceEpoch,
          'colorValue': resolvedColor,
        });
        return;
      } catch (e) {
        debugPrint(
          '[NotificationService] Fallback a notificación estándar de recordatorio ($id): $e',
        );
      }
    }

    await _zonedScheduleWithFallback(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: _buildReminderDetails(
        id,
        subjectColorValue: resolvedColor,
      ),
    );
  }

  Future<void> _cancelReminderInternal(String reminderId) async {
    if (!_isSupportedPlatform) return;
    final dayBeforeId = _reminderNotificationId(reminderId);
    final sameDayId = _reminderSameDayNotificationId(reminderId);
    try {
      if (Platform.isAndroid) {
        try {
          await _reminderNativeChannel.invokeMethod<void>('cancelReminders', {
            'ids': <int>[dayBeforeId, sameDayId],
          });
        } catch (_) {}
      }
      if (await _ensurePluginReady()) {
        await _notificationsPlugin.cancel(id: dayBeforeId);
        await _notificationsPlugin.cancel(id: sameDayId);
      }
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar notificación de recordatorio: $e',
      );
    }
  }

  Future<void> scheduleReminderNotification({
    required ReminderModel reminder,
    String? subjectName,
    int? subjectColorValue,
    int notificationHour = 9,
  }) {
    return _enqueue(() async {
      if (!await _ensurePluginReady()) return;

      await _cancelReminderInternal(reminder.id);

      final dayBeforeDate = computeReminderNotificationTime(
        reminder.date,
        hour: notificationHour,
      );
      if (dayBeforeDate != null) {
        final (:title, :body) = _buildReminderCopy(
          reminder: reminder,
          subjectName: subjectName,
          isSameDay: false,
        );
        try {
          await _scheduleSingleReminderSlot(
            id: _reminderNotificationId(reminder.id),
            title: title,
            body: body,
            scheduledDate: dayBeforeDate,
            subjectColorValue: subjectColorValue,
          );
        } catch (e) {
          debugPrint(
            '[NotificationService] Error al programar notificación de recordatorio (día anterior): $e',
          );
        }
      }

      final sameDayDate = computeReminderSameDayNotificationTime(
        reminder.date,
        hour: notificationHour,
      );
      if (sameDayDate != null) {
        final (:title, :body) = _buildReminderCopy(
          reminder: reminder,
          subjectName: subjectName,
          isSameDay: true,
        );
        try {
          await _scheduleSingleReminderSlot(
            id: _reminderSameDayNotificationId(reminder.id),
            title: title,
            body: body,
            scheduledDate: sameDayDate,
            subjectColorValue: subjectColorValue,
          );
        } catch (e) {
          debugPrint(
            '[NotificationService] Error al programar notificación de recordatorio (mismo día): $e',
          );
        }
      }
    });
  }

  Future<void> cancelReminderNotification(String reminderId) {
    return _enqueue(() => _cancelReminderInternal(reminderId));
  }

  /// Cancels all scheduled reminder alarms (native Android + local plugin fallback)
  /// so a subsequent full resync cannot leave orphaned or outdated notifications.
  Future<void> cancelAllReminderNotifications() {
    return _enqueue(() async {
      if (!_isSupportedPlatform) return;
      try {
        if (Platform.isAndroid) {
          try {
            await _reminderNativeChannel
                .invokeMethod<void>('cancelAllReminders');
          } catch (_) {}
        }
        if (await _ensurePluginReady()) {
          final pending =
              await _notificationsPlugin.pendingNotificationRequests();
          for (final request in pending) {
            if (request.id >= 3000000 && request.id < 5000000) {
              await _notificationsPlugin.cancel(id: request.id);
            }
          }
        }
      } catch (e) {
        debugPrint(
          '[NotificationService] Error al cancelar todos los recordatorios: $e',
        );
      }
    });
  }

  Future<void> _debugDispatch({
    required int id,
    required String title,
    required String body,
    required NotificationDetails details,
    Duration? delay,
    bool isUnlocked = false,
  }) async {
    if (!kDebugMode && !isUnlocked) return;
    if (!await _ensurePluginReady()) return;
    await requestPermissions(requestExactAlarms: delay != null);
    try {
      await _notificationsPlugin.cancel(id: id);
      if (delay == null || delay <= Duration.zero) {
        await _notificationsPlugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: details,
        );
      } else {
        final target = tz.TZDateTime.from(DateTime.now().add(delay), tz.local);
        await _zonedScheduleWithFallback(
          id: id,
          title: title,
          body: body,
          scheduledDate: target,
          notificationDetails: details,
        );
      }
    } catch (e) {
      debugPrint('[NotificationService] Error en prueba debug ($id): $e');
    }
  }

  Future<void> debugTriggerPomodoroAlert({
    required PomodoroPhase phase,
    String? subjectName,
    Duration? delay,
    bool isUnlocked = false,
  }) async {
    if (!kDebugMode && !isUnlocked) return;
    final (:title, :body) = _buildPomodoroCopy(phase, subjectName);
    await _debugDispatch(
      id: _debugPomodoroTestId + phase.index,
      title: title,
      body: body,
      details: _pomodoroDetails,
      delay: delay,
      isUnlocked: isUnlocked,
    );
  }

  Future<void> debugTriggerUnattendedSubjectAlert({
    required String subjectName,
    required int thresholdDays,
    required bool hasPreviousSessions,
    Duration? delay,
    bool isUnlocked = false,
  }) async {
    if (!kDebugMode && !isUnlocked) return;
    final (:title, :body) = _buildUnattendedSubjectCopy(
      subjectName: subjectName,
      thresholdDays: thresholdDays,
      hasPreviousSessions: hasPreviousSessions,
    );
    await _debugDispatch(
      id: _debugUnattendedTestId + (hasPreviousSessions ? 0 : 1),
      title: title,
      body: body,
      details: _unattendedSubjectDetails,
      delay: delay,
      isUnlocked: isUnlocked,
    );
  }

  Future<void> debugTriggerPriorityEventAlert({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    bool use24HourFormat = true,
    Duration? delay,
    bool isUnlocked = false,
  }) async {
    if (!kDebugMode && !isUnlocked) return;
    final (:title, :body) = _buildPriorityEventCopy(
      event: event,
      subjectName: subjectName,
      noticeDays: noticeDays,
      use24HourFormat: use24HourFormat,
    );
    await _debugDispatch(
      id: _debugPriorityEventTestId,
      title: title,
      body: body,
      details: _priorityEventDetails,
      delay: delay,
      isUnlocked: isUnlocked,
    );
  }

  Future<void> debugTriggerReminderAlert({
    required ReminderModel reminder,
    String? subjectName,
    int? subjectColorValue,
    bool isSameDay = false,
    Duration? delay,
    bool isUnlocked = false,
  }) async {
    if (!kDebugMode && !isUnlocked) return;
    final notifId = isSameDay
        ? _debugReminderSameDayTestId
        : _debugReminderDayBeforeTestId;
    final (:title, :body) = _buildReminderCopy(
      reminder: reminder,
      subjectName: subjectName,
      isSameDay: isSameDay,
    );
    final resolvedColor = _resolveReminderColorValue(subjectColorValue);
    if (!kIsWeb && Platform.isAndroid) {
      if (!await _ensurePluginReady()) return;
      await requestPermissions(requestExactAlarms: delay != null);
      try {
        await _reminderNativeChannel.invokeMethod<void>('cancelReminders', {
          'ids': <int>[notifId],
        });
        if (delay == null || delay <= Duration.zero) {
          await _reminderNativeChannel.invokeMethod<void>('showReminderNow', {
            'id': notifId,
            'title': title,
            'body': body,
            'colorValue': resolvedColor,
          });
        } else {
          final target = DateTime.now().add(delay);
          await _reminderNativeChannel.invokeMethod<void>('scheduleReminder', {
            'id': notifId,
            'title': title,
            'body': body,
            'triggerAtEpochMs': target.millisecondsSinceEpoch,
            'colorValue': resolvedColor,
          });
        }
        return;
      } catch (e) {
        debugPrint(
          '[NotificationService] Error en prueba nativa de recordatorio: $e',
        );
      }
    }
    await _debugDispatch(
      id: notifId,
      title: title,
      body: body,
      details: _buildReminderDetails(
        notifId,
        subjectColorValue: resolvedColor,
      ),
      delay: delay,
      isUnlocked: isUnlocked,
    );
  }
}
