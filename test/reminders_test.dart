import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/notification_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/reminders_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/reminders/domain/reminder_model.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';

class _RecordingNotificationService extends NotificationService {
  _RecordingNotificationService() : super.forTesting();

  final Map<String, ReminderModel> scheduledReminders = {};
  final Map<String, AcademicEventModel> scheduledPriorityEvents = {};
  final Map<String, SubjectModel> scheduledUnattendedSubjects = {};

  @override
  Future<void> scheduleReminderNotification({
    required ReminderModel reminder,
    String? subjectName,
    int? subjectColorValue,
    int notificationHour = 9,
  }) async {
    scheduledReminders[reminder.id] = reminder;
  }

  @override
  Future<void> cancelReminderNotification(String reminderId) async {
    scheduledReminders.remove(reminderId);
  }

  @override
  Future<void> cancelAllReminderNotifications() async {
    scheduledReminders.clear();
  }

  @override
  Future<void> schedulePriorityEventNotification({
    required AcademicEventModel event,
    required String subjectName,
    required int noticeDays,
    bool use24HourFormat = true,
  }) async {
    if (!event.isPriority || event.isCompleted) {
      scheduledPriorityEvents.remove(event.id);
      return;
    }
    scheduledPriorityEvents[event.id] = event;
  }

  @override
  Future<void> cancelEventNotification(String eventId) async {
    scheduledPriorityEvents.remove(eventId);
  }

  @override
  Future<void> cancelAllPriorityEventNotifications() async {
    scheduledPriorityEvents.clear();
  }

  @override
  Future<void> scheduleUnattendedSubjectNotification({
    required SubjectModel subject,
    required int thresholdDays,
  }) async {
    if (!subject.isActive) {
      scheduledUnattendedSubjects.remove(subject.id);
      return;
    }
    scheduledUnattendedSubjects[subject.id] = subject;
  }

  @override
  Future<void> cancelSubjectNotification(String subjectId) async {
    scheduledUnattendedSubjects.remove(subjectId);
  }

  @override
  Future<void> cancelAllUnattendedSubjectNotifications() async {
    scheduledUnattendedSubjects.clear();
  }
}

void main() {
  group('Reminder notification scheduling', () {
    test('schedules exactly one day before at 09:00 when in the future', () {
      final reminderDate = DateTime(2026, 12, 15);
      final now = DateTime(2026, 12, 10, 18, 30);

      final scheduled = NotificationService.computeReminderNotificationTime(
        reminderDate,
        now: now,
      );

      expect(scheduled, DateTime(2026, 12, 14, 9, 0));
    });

    test('returns null when one day before is in the past or equal to now', () {
      final reminderDate = DateTime(2026, 12, 11);
      final lateNow = DateTime(2026, 12, 10, 10, 0);
      final exactNow = DateTime(2026, 12, 10, 9, 0);
      final pastDate = DateTime(2026, 12, 5);

      expect(
        NotificationService.computeReminderNotificationTime(
          reminderDate,
          now: lateNow,
        ),
        isNull,
      );
      expect(
        NotificationService.computeReminderNotificationTime(
          reminderDate,
          now: exactNow,
        ),
        isNull,
      );
      expect(
        NotificationService.computeReminderNotificationTime(
          pastDate,
          now: lateNow,
        ),
        isNull,
      );
    });

    test('schedules same-day morning notification at 09:00 only when in the future', () {
      final reminderDate = DateTime(2026, 12, 15);
      final earlyMorning = DateTime(2026, 12, 15, 8, 30);
      final lateMorning = DateTime(2026, 12, 15, 10, 0);

      expect(
        NotificationService.computeReminderSameDayNotificationTime(
          reminderDate,
          now: earlyMorning,
        ),
        DateTime(2026, 12, 15, 9, 0),
      );
      expect(
        NotificationService.computeReminderSameDayNotificationTime(
          reminderDate,
          now: lateMorning,
        ),
        isNull,
      );
    });

    test('respects custom notification hour for both day-before and same-day alerts', () {
      final reminderDate = DateTime(2026, 12, 15);
      final now = DateTime(2026, 12, 10, 12, 0);

      expect(
        NotificationService.computeReminderNotificationTime(
          reminderDate,
          hour: 18,
          now: now,
        ),
        DateTime(2026, 12, 14, 18, 0),
      );
      expect(
        NotificationService.computeReminderSameDayNotificationTime(
          reminderDate,
          hour: 7,
          now: now,
        ),
        DateTime(2026, 12, 15, 7, 0),
      );
    });
  });

  group('RemindersDao & RemindersNotifier CRUD', () {
    late AppDatabase db;
    late RemindersDao dao;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      dao = RemindersDao(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('creates, updates, and deletes reminders with optional subject', () async {
      await SubjectsDao(db).insertSubject(
        SubjectModel(
          id: 'sub-1',
          name: 'Physics',
          colorValue: 0xFF4F46E5,
        ),
      );

      final notifier = RemindersNotifier(dao, const []);
      final created = await notifier.createReminder(
        title: 'Bring lab notebook',
        subjectId: null,
        date: DateTime(2026, 12, 20, 15, 45),
      );

      expect(notifier.state.length, 1);
      expect(created.subjectId, isNull);
      expect(created.date, DateTime(2026, 12, 20));

      await notifier.updateReminder(
        created.copyWith(
          title: 'Bring lab coat',
          subjectId: 'sub-1',
          date: DateTime(2026, 12, 22),
        ),
      );

      final reloaded = await dao.getAllReminders();
      expect(reloaded.length, 1);
      expect(reloaded.single.title, 'Bring lab coat');
      expect(reloaded.single.subjectId, 'sub-1');
      expect(reloaded.single.date, DateTime(2026, 12, 22));

      await notifier.deleteReminder(created.id);
      expect(notifier.state, isEmpty);
      expect(await dao.getAllReminders(), isEmpty);
    });
  });

  group('End-to-end notification lifecycle synchronization', () {
    late AppDatabase db;
    late _RecordingNotificationService spyNotifications;
    late ProviderContainer container;

    Future<ProviderContainer> buildContainer(
      _RecordingNotificationService service,
    ) async {
      final subjectsDao = SubjectsDao(db);
      final eventsDao = AcademicEventsDao(db);
      final remindersDao = RemindersDao(db);
      final sessionsDao = FocusSessionsDao(db);
      final pomodoroDao = PomodoroDao(db);

      final initialSubjects = await subjectsDao.getAllSubjects();
      final initialEvents = await eventsDao.getAllEvents();
      final initialReminders = await remindersDao.getAllReminders();
      final initialSessions = await sessionsDao.getAllSessions();
      final baseSettings = await pomodoroDao.getSettings();
      final initialSettings = baseSettings.copyWith(
        notifyUnattendedSubjects: true,
      );
      await pomodoroDao.saveSettings(initialSettings);
      final initialPomo = await pomodoroDao.getStateWithDeterministicRecovery();
      final initialUnbounded =
          await pomodoroDao.getUnboundedStateWithRecovery();

      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(service),
          subjectsProvider.overrideWith(
            (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
          ),
          academicEventsProvider.overrideWith(
            (ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref),
          ),
          remindersProvider.overrideWith(
            (ref) => RemindersNotifier(remindersDao, initialReminders, ref),
          ),
          focusSessionsProvider.overrideWith(
            (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
          ),
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
          ),
          pomodoroProvider.overrideWith(
            (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomo),
          ),
          unboundedSessionProvider.overrideWith(
            (ref) => UnboundedSessionNotifier(
              ref,
              dao: pomodoroDao,
              initial: initialUnbounded,
            ),
          ),
        ],
      );
      c.read(subjectsProvider);
      c.read(academicEventsProvider);
      c.read(remindersProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      return c;
    }

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      spyNotifications = _RecordingNotificationService();
      container = await buildContainer(spyNotifications);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
      'updating reminder date reschedules without stale entry and deleting cancels it',
      () async {
        final remindersNotifier = container.read(remindersProvider.notifier);
        final originalDate = DateTime(2027, 3, 10);
        final updatedDate = DateTime(2027, 3, 18);

        final created = await remindersNotifier.createReminder(
          title: 'Submit scholarship form',
          date: originalDate,
        );
        expect(spyNotifications.scheduledReminders.keys, [created.id]);
        expect(
          spyNotifications.scheduledReminders[created.id]!.date,
          originalDate,
        );

        await remindersNotifier.updateReminder(
          created.copyWith(date: updatedDate),
        );
        expect(spyNotifications.scheduledReminders.keys, [created.id]);
        expect(
          spyNotifications.scheduledReminders[created.id]!.date,
          updatedDate,
        );

        await remindersNotifier.deleteReminder(created.id);
        expect(spyNotifications.scheduledReminders, isEmpty);
      },
    );

    test(
      'updating priority activity date reschedules and completing, deleting, or archiving subject cancels it',
      () async {
        final subjectsNotifier = container.read(subjectsProvider.notifier);
        final eventsNotifier = container.read(academicEventsProvider.notifier);

        final subject = await subjectsNotifier.createSubject(
          name: 'Algorithms',
          code: 'ALG',
          iconKey: 'code',
          colorValue: 0xFF2563EB,
        );
        expect(spyNotifications.scheduledUnattendedSubjects.keys, [subject.id]);

        final firstDue = DateTime(2027, 4, 10, 10, 0);
        final movedDue = DateTime(2027, 4, 20, 14, 30);

        final exam = await eventsNotifier.createEvent(
          subjectId: subject.id,
          title: 'Midterm',
          type: EventType.exam,
          dueAt: firstDue,
          hasDueTime: true,
          isPriority: true,
        );
        expect(spyNotifications.scheduledPriorityEvents.keys, [exam.id]);
        expect(
          spyNotifications.scheduledPriorityEvents[exam.id]!.dueAt,
          firstDue,
        );

        // Reschedule activity date -> replaces existing scheduled notification
        await eventsNotifier.updateEvent(exam.copyWith(dueAt: movedDue));
        expect(spyNotifications.scheduledPriorityEvents.keys, [exam.id]);
        expect(
          spyNotifications.scheduledPriorityEvents[exam.id]!.dueAt,
          movedDue,
        );

        // Complete activity -> cancels priority notification
        await eventsNotifier.setCompleted(exam.id, true);
        expect(spyNotifications.scheduledPriorityEvents, isEmpty);

        // Reopen activity -> reschedules priority notification
        await eventsNotifier.setCompleted(exam.id, false);
        expect(spyNotifications.scheduledPriorityEvents.keys, [exam.id]);

        // Archive subject -> cancels both subject and priority event notifications
        await subjectsNotifier.toggleArchive(subject.id);
        expect(spyNotifications.scheduledUnattendedSubjects, isEmpty);
        expect(spyNotifications.scheduledPriorityEvents, isEmpty);

        // Unarchive subject -> restores both notifications
        await subjectsNotifier.toggleArchive(subject.id);
        expect(spyNotifications.scheduledUnattendedSubjects.keys, [subject.id]);
        expect(spyNotifications.scheduledPriorityEvents.keys, [exam.id]);

        // Delete activity -> cancels its notification permanently
        await eventsNotifier.deleteEvent(exam.id);
        expect(spyNotifications.scheduledPriorityEvents, isEmpty);
      },
    );

    test(
      'simulated app restart purges orphaned alarms across all notification domains',
      () async {
        final subjectsNotifier = container.read(subjectsProvider.notifier);
        final eventsNotifier = container.read(academicEventsProvider.notifier);
        final remindersNotifier = container.read(remindersProvider.notifier);

        final subject = await subjectsNotifier.createSubject(
          name: 'Databases',
          code: 'DB',
          iconKey: 'storage',
          colorValue: 0xFF16A34A,
        );
        final event = await eventsNotifier.createEvent(
          subjectId: subject.id,
          title: 'SQL Exam',
          type: EventType.exam,
          dueAt: DateTime(2027, 5, 12, 9, 0),
          hasDueTime: true,
          isPriority: true,
        );
        final reminder = await remindersNotifier.createReminder(
          title: 'Review ER diagrams',
          subjectId: subject.id,
          date: DateTime(2027, 5, 10),
        );

        // Inject phantom/orphaned OS alarms from a stale prior run
        spyNotifications.scheduledReminders['orphan-rem'] = ReminderModel(
          id: 'orphan-rem',
          title: 'Stale reminder',
          date: DateTime(2027, 1, 5),
        );
        spyNotifications.scheduledPriorityEvents['orphan-evt'] =
            AcademicEventModel(
          id: 'orphan-evt',
          subjectId: subject.id,
          title: 'Deleted exam',
          type: EventType.exam,
          dueAt: DateTime(2027, 1, 6),
          isPriority: true,
        );
        spyNotifications.scheduledUnattendedSubjects['orphan-sub'] =
            SubjectModel(
          id: 'orphan-sub',
          name: 'Deleted subject',
          colorValue: 0xFFB74134,
        );

        // Dispose old container and boot a fresh container against the same DB
        // and the same OS notification layer (simulating app restart).
        container.dispose();
        container = await buildContainer(spyNotifications);

        expect(spyNotifications.scheduledUnattendedSubjects.keys, [subject.id]);
        expect(spyNotifications.scheduledPriorityEvents.keys, [event.id]);
        expect(spyNotifications.scheduledReminders.keys, [reminder.id]);
      },
    );
  });
}
