import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../shared/utils/time_utils.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const int pomodoroNotificationId = 888;
  static const int pomodoroCompletionNotificationId = 889;
  static const String pomodoroChannelId = 'pomodoro_timer_channel';
  static const String pomodoroChannelName = 'Temporizador Pomodoro';
  static const String pomodoroChannelDesc =
      'Notificaciones y alertas al finalizar tus sesiones de concentración y descansos';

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

  bool _isInitialized = false;
  bool _timeZonesInitialized = false;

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

  Future<void> initialize() async {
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

        await androidImplementation?.createNotificationChannel(channel);
        await androidImplementation?.createNotificationChannel(priorityChannel);
        await androidImplementation?.createNotificationChannel(
          unattendedChannel,
        );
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

  Future<void> schedulePomodoroCompletion({
    required DateTime scheduledTime,
    required PomodoroPhase phase,
    String? subjectName,
  }) async {
    if (!await _ensurePluginReady()) return;

    await cancelPomodoroNotification();

    final now = DateTime.now();
    if (scheduledTime.isBefore(now.add(const Duration(seconds: 1)))) {
      return;
    }

    final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);
    final (:title, :body) = _buildPomodoroCopy(phase, subjectName);

    const androidDetails = AndroidNotificationDetails(
      pomodoroChannelId,
      pomodoroChannelName,
      channelDescription: pomodoroChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _zonedScheduleWithFallback(
        id: pomodoroNotificationId,
        title: title,
        body: body,
        scheduledDate: tzScheduledTime,
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint('[NotificationService] Error al programar notificación: $e');
    }
  }

  ({String title, String body}) _buildPomodoroCopy(
    PomodoroPhase phase,
    String? subjectName,
  ) {
    switch (phase) {
      case PomodoroPhase.focus:
        final hasName = subjectName != null && subjectName.trim().isNotEmpty;
        return (
          title: '¡Pomodoro completado!',
          body: hasName
              ? 'Completaste tu sesión de $subjectName. ¡Momento de descansar!'
              : '¡Excelente trabajo! Has completado tu tiempo de estudio. ¡Tómate un descanso!',
        );
      case PomodoroPhase.shortBreak:
        return (
          title: '¡Descanso terminado!',
          body:
              'Tu descanso corto ha concluido. ¿Listo para concentrarte de nuevo?',
        );
      case PomodoroPhase.longBreak:
        return (
          title: '¡Descanso largo finalizado!',
          body:
              'Has recargado energías. ¡Hora de iniciar una nueva ronda de concentración!',
        );
    }
  }

  Future<void> cancelPomodoroNotification() async {
    if (!_isInitialized || !_isSupportedPlatform) return;
    try {
      await _notificationsPlugin.cancel(id: pomodoroNotificationId);
    } catch (e) {
      debugPrint('[NotificationService] Error al cancelar notificación: $e');
    }
  }

  Future<void> cancelAllPomodoroNotifications() async {
    if (!_isInitialized || !_isSupportedPlatform) return;
    try {
      await _notificationsPlugin.cancel(id: pomodoroNotificationId);
      await _notificationsPlugin.cancel(id: pomodoroCompletionNotificationId);
    } catch (e) {
      debugPrint('[NotificationService] Error al cancelar notificaciones: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!_isInitialized || !_isSupportedPlatform) return;
    try {
      await _notificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar todas las notificaciones: $e',
      );
    }
  }

  Future<void> showImmediateCompletionNotification({
    required PomodoroPhase phase,
    String? subjectName,
  }) async {
    if (!await _ensurePluginReady()) return;

    await cancelPomodoroNotification();
    final (:title, :body) = _buildPomodoroCopy(phase, subjectName);

    const androidDetails = AndroidNotificationDetails(
      pomodoroChannelId,
      pomodoroChannelName,
      channelDescription: pomodoroChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _notificationsPlugin.show(
        id: pomodoroCompletionNotificationId,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint(
        '[NotificationService] Error mostrando notificación inmediata: $e',
      );
    }
  }

  int _eventNotificationId(String eventId) {
    return 1000 + (eventId.hashCode.abs() % 1000000);
  }

  Future<void> schedulePriorityEventNotification({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    bool use24HourFormat = true,
  }) async {
    if (!await _ensurePluginReady()) return;

    final notifId = _eventNotificationId(event.id);
    await cancelEventNotification(event.id);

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

    final String dayWord = noticeDays == 1 ? '1 día' : '$noticeDays días';
    final String title = 'Actividad prioritaria: ${event.title}';
    final String formattedDate = TimeUtils.formatEventDate(
      localDue,
      includeTime: event.hasDueTime,
      use24Hour: use24HourFormat,
    );
    final String body =
        'La actividad de $subjectName vence el $formattedDate ($dayWord de antelación). ¡No la dejes para el final!';

    const androidDetails = AndroidNotificationDetails(
      priorityEventsChannelId,
      priorityEventsChannelName,
      channelDescription: priorityEventsChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _zonedScheduleWithFallback(
        id: notifId,
        title: title,
        body: body,
        scheduledDate: tzScheduledTime,
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al programar notificación de evento prioritario: $e',
      );
    }
  }

  Future<void> cancelEventNotification(String eventId) async {
    if (!_isInitialized || !_isSupportedPlatform) return;
    try {
      final notifId = _eventNotificationId(eventId);
      await _notificationsPlugin.cancel(id: notifId);
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar notificación de evento: $e',
      );
    }
  }

  int _subjectNotificationId(String subjectId) {
    return 2000000 + (subjectId.hashCode.abs() % 1000000);
  }

  Future<void> scheduleUnattendedSubjectNotification({
    required SubjectModel subject,
    required int thresholdDays,
  }) async {
    if (!await _ensurePluginReady()) return;

    if (!subject.isActive) {
      await cancelSubjectNotification(subject.id);
      return;
    }

    final notifId = _subjectNotificationId(subject.id);
    await cancelSubjectNotification(subject.id);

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

    final String dayWord = thresholdDays == 1 ? '1 día' : '$thresholdDays días';
    final String title = '¡No descuides ${subject.name}!';
    final String body = subject.lastStudiedAt == null
        ? 'Aún no has registrado sesiones en ${subject.name}. ¡Dedícale un pomodoro hoy!'
        : 'Llevas más de $dayWord sin estudiar ${subject.name}. ¡Mantén el ritmo con una sesión!';

    const androidDetails = AndroidNotificationDetails(
      unattendedSubjectsChannelId,
      unattendedSubjectsChannelName,
      channelDescription: unattendedSubjectsChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _zonedScheduleWithFallback(
        id: notifId,
        title: title,
        body: body,
        scheduledDate: tzScheduledTime,
        notificationDetails: notificationDetails,
      );
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al programar notificación de asignatura desatendida: $e',
      );
    }
  }

  Future<void> cancelSubjectNotification(String subjectId) async {
    if (!_isInitialized || !_isSupportedPlatform) return;
    try {
      final notifId = _subjectNotificationId(subjectId);
      await _notificationsPlugin.cancel(id: notifId);
    } catch (e) {
      debugPrint(
        '[NotificationService] Error al cancelar notificación de asignatura: $e',
      );
    }
  }
}
