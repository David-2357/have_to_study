import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/audio_feedback_service.dart';
import 'package:have_to_study/core/services/notification_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';

class _OngoingNotificationSnapshot {
  final String sessionKey;
  final int seconds;
  final String pausedTimeText;
  final bool countDown;
  final bool isPaused;

  const _OngoingNotificationSnapshot({
    required this.sessionKey,
    required this.seconds,
    required this.pausedTimeText,
    required this.countDown,
    required this.isPaused,
  });
}

class _SpyNotificationService implements NotificationService {
  void Function(String action)? _handler;
  final List<_OngoingNotificationSnapshot> shown = [];
  bool isVisible = false;
  int cancelCount = 0;

  void simulateAction(String payload) {
    _handler?.call(payload);
  }

  @override
  void bindOngoingActionHandler(void Function(String action) handler) {
    _handler = handler;
  }

  @override
  void setLanguageCode(String? code) {}

  @override
  Future<void> showOngoingSessionNotification({
    required String title,
    required String subtitle,
    required String sessionKey,
    required IconData subjectIcon,
    required Color subjectColor,
    required Color accentColor,
    required int seconds,
    int? exactMilliseconds,
    required String pausedTimeText,
    required bool countDown,
    bool isPaused = false,
  }) async {
    isVisible = true;
    shown.add(
      _OngoingNotificationSnapshot(
        sessionKey: sessionKey,
        seconds: seconds,
        pausedTimeText: pausedTimeText,
        countDown: countDown,
        isPaused: isPaused,
      ),
    );
  }

  @override
  Future<void> cancelOngoingSessionNotification() async {
    isVisible = false;
    cancelCount++;
  }

  @override
  Future<void> schedulePomodoroCompletion({
    required DateTime scheduledTime,
    required PomodoroPhase phase,
    String? subjectName,
  }) async {}

  @override
  Future<void> cancelPomodoroNotification() async {}

  @override
  Future<void> cancelAllPomodoroNotifications() async {}

  @override
  Future<void> showImmediateCompletionNotification({
    required PomodoroPhase phase,
    String? subjectName,
  }) async {}

  @override
  Future<void> schedulePriorityEventNotification({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    bool use24HourFormat = true,
  }) async {}

  @override
  Future<void> cancelEventNotification(String eventId) async {}

  @override
  Future<void> scheduleUnattendedSubjectNotification({
    required SubjectModel subject,
    required int thresholdDays,
  }) async {}

  @override
  Future<void> cancelSubjectNotification(String subjectId) async {}

  @override
  Future<void> cancelReminderNotification(String reminderId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubAudioService implements AudioFeedbackService {
  @override
  Future<void> playCompletionAlert(String soundName) async {}

  @override
  Future<void> stop() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('en', null);
  });

  Future<ProviderContainer> createTestContainer(
    AppDatabase db,
    _SpyNotificationService spy, {
    bool autoStartBreaks = false,
    bool autoStartFocus = false,
  }) async {
    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    await pomodoroDao.saveSettings(
      PomodoroSettingsModel(
        autoStartBreaks: autoStartBreaks,
        autoStartFocus: autoStartFocus,
        persistentPomodoroNotification: true,
        languageCode: 'en',
      ),
    );

    final initialSubjects = await subjectsDao.getAllSubjects();
    final initialEvents = await eventsDao.getAllEvents();
    final initialSessions = await sessionsDao.getAllSessions();
    final initialPomodoro =
        await pomodoroDao.getStateWithDeterministicRecovery();
    final initialUnbounded =
        await pomodoroDao.getUnboundedStateWithRecovery();
    final initialSettings = await pomodoroDao.getSettings();
    final initialProfile = await profileDao.getProfile();

    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(spy),
        audioFeedbackServiceProvider.overrideWithValue(_StubAudioService()),
        subjectsProvider.overrideWith(
          (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
        ),
        academicEventsProvider.overrideWith(
          (ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref),
        ),
        focusSessionsProvider.overrideWith(
          (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
        ),
        pomodoroProvider.overrideWith(
          (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoro),
        ),
        unboundedSessionProvider.overrideWith(
          (ref) => UnboundedSessionNotifier(
            ref,
            dao: pomodoroDao,
            initial: initialUnbounded,
          ),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, initialProfile),
        ),
      ],
    );
  }

  group('Persistent ongoing notification', () {
    test(
      'keeps persistent notification visible and paused on next phase when auto-start is disabled',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final spy = _SpyNotificationService();
        final container = await createTestContainer(
          db,
          spy,
          autoStartBreaks: false,
          autoStartFocus: false,
        );
        addTearDown(container.dispose);

        final notifier = container.read(pomodoroProvider.notifier);
        notifier.startFocus();
        expect(spy.isVisible, isTrue);
        expect(spy.shown.last.sessionKey, 'focus');
        expect(spy.shown.last.isPaused, isFalse);

        // Simulate Pomodoro expiring slightly late in background via syncWithRealTime.
        // Force a running state that started 25 minutes + 2 seconds ago.
        final expiredAt = DateTime.now().subtract(
          const Duration(minutes: 25, seconds: 2),
        );
        await PomodoroDao(db).persistState(
          state: PomodoroStateModel(
            phase: PomodoroPhase.focus,
            status: PomodoroStatus.running,
            remainingSeconds: 25 * 60,
            totalSeconds: 25 * 60,
            currentCycle: 1,
            cyclesBeforeLongBreak: 4,
            currentSegmentStartRemainingSeconds: 25 * 60,
          ),
          lastResumedAt: expiredAt,
        );
        await notifier.reload();
        // Wait for _bootstrapInitialState microtask transition
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final afterFocus = container.read(pomodoroProvider);
        expect(afterFocus.phase, PomodoroPhase.shortBreak);
        expect(afterFocus.status, PomodoroStatus.paused);
        expect(afterFocus.remainingSeconds, 5 * 60);
        expect(spy.isVisible, isTrue);
        expect(spy.shown.last.sessionKey, 'shortBreak');
        expect(spy.shown.last.isPaused, isTrue);
        expect(spy.shown.last.seconds, 5 * 60);
        expect(spy.shown.last.pausedTimeText, '05:00');
      },
    );

    test(
      'break ended in background transitions to paused Pomodoro when pausing via notification and autoStartFocus is off',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final spy = _SpyNotificationService();
        final container = await createTestContainer(
          db,
          spy,
          autoStartBreaks: false,
          autoStartFocus: false,
        );
        addTearDown(container.dispose);

        // Seed a running shortBreak that started 6 minutes ago (expired 1 min ago).
        final expiredBreakStart = DateTime.now().subtract(
          const Duration(minutes: 6),
        );
        await PomodoroDao(db).persistState(
          state: PomodoroStateModel(
            phase: PomodoroPhase.shortBreak,
            status: PomodoroStatus.running,
            remainingSeconds: 5 * 60,
            totalSeconds: 5 * 60,
            currentCycle: 1,
            cyclesBeforeLongBreak: 4,
          ),
          lastResumedAt: expiredBreakStart,
        );
        final notifier = container.read(pomodoroProvider.notifier);
        await notifier.reload();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final afterBreak = container.read(pomodoroProvider);
        expect(afterBreak.phase, PomodoroPhase.focus);
        expect(afterBreak.status, PomodoroStatus.paused);
        expect(afterBreak.remainingSeconds, 25 * 60);
        expect(spy.isVisible, isTrue);
        expect(spy.shown.last.sessionKey, 'focus');
        expect(spy.shown.last.isPaused, isTrue);
        expect(spy.shown.last.pausedTimeText, '25:00');
      },
    );

    test(
      'pausing via notification after running in background preserves accurate elapsed time',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final spy = _SpyNotificationService();
        final container = await createTestContainer(db, spy);
        addTearDown(container.dispose);

        // Seed a running Pomodoro that has been running in background for 2 minutes.
        final twoMinutesAgo = DateTime.now().subtract(
          const Duration(minutes: 2),
        );
        await PomodoroDao(db).persistState(
          state: PomodoroStateModel(
            phase: PomodoroPhase.focus,
            status: PomodoroStatus.running,
            remainingSeconds: 25 * 60,
            totalSeconds: 25 * 60,
            currentCycle: 1,
            cyclesBeforeLongBreak: 4,
            currentSegmentStartRemainingSeconds: 25 * 60,
          ),
          lastResumedAt: twoMinutesAgo,
        );

        final notifier = container.read(pomodoroProvider.notifier);
        await notifier.reload();
        // Wait for microtasks to bind handler, then pause from notification.
        await Future<void>.delayed(const Duration(milliseconds: 20));
        spy.simulateAction('pause|focus');
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final pausedState = container.read(pomodoroProvider);
        expect(pausedState.status, PomodoroStatus.paused);
        expect(pausedState.remainingSeconds, inInclusiveRange(22 * 60 + 58, 23 * 60));
        expect(spy.isVisible, isTrue);
        expect(spy.shown.last.isPaused, isTrue);
        expect(spy.shown.last.seconds, pausedState.remainingSeconds);
      },
    );

    test(
      'closing persistent notification via cross button dismisses notification, pauses active session, and restores on resume',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());
        final spy = _SpyNotificationService();
        final container = await createTestContainer(db, spy);
        addTearDown(container.dispose);

        final notifier = container.read(pomodoroProvider.notifier);
        notifier.startFocus();
        expect(container.read(pomodoroProvider).isRunning, isTrue);
        expect(spy.isVisible, isTrue);

        spy.simulateAction('close_ongoing|focus');
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(container.read(pomodoroProvider).isPaused, isTrue);
        expect(spy.isVisible, isFalse);

        // Resuming the session brings the persistent notification back.
        notifier.resume();
        expect(container.read(pomodoroProvider).isRunning, isTrue);
        expect(spy.isVisible, isTrue);
        expect(spy.shown.last.isPaused, isFalse);
      },
    );
  });
}
