import '../../../features/reminders/domain/reminder_model.dart';
import '../app_database.dart';

class RemindersDao {
  final AppDatabase _db;

  RemindersDao(this._db);

  Future<List<ReminderModel>> getAllReminders() async {
    final rows = await _db
        .customSelect(
          'SELECT id, title, subject_id, date_ms FROM reminders ORDER BY date_ms ASC, title ASC',
        )
        .get();
    return rows.map((row) {
      final dateMs = row.read<int>('date_ms');
      return ReminderModel(
        id: row.read<String>('id'),
        title: row.read<String>('title'),
        subjectId: row.readNullable<String>('subject_id'),
        date: DateTime.fromMillisecondsSinceEpoch(dateMs),
      );
    }).toList();
  }

  Future<void> insertReminder(ReminderModel reminder) async {
    final normalized = ReminderModel.normalizeDate(reminder.date);
    await _db.customStatement(
      'INSERT INTO reminders (id, title, subject_id, date_ms) VALUES (?, ?, ?, ?)',
      [
        reminder.id,
        reminder.title,
        reminder.subjectId,
        normalized.millisecondsSinceEpoch,
      ],
    );
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    final normalized = ReminderModel.normalizeDate(reminder.date);
    await _db.customStatement(
      'UPDATE reminders SET title = ?, subject_id = ?, date_ms = ? WHERE id = ?',
      [
        reminder.title,
        reminder.subjectId,
        normalized.millisecondsSinceEpoch,
        reminder.id,
      ],
    );
  }

  Future<void> deleteReminder(String id) async {
    await _db.customStatement(
      'DELETE FROM reminders WHERE id = ?',
      [id],
    );
  }
}
