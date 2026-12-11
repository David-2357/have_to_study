import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/notification_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/reminders_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';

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
}
