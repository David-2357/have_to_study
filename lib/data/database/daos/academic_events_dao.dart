import 'package:drift/drift.dart';
import '../app_database.dart';
import '../../../features/academic_events/domain/academic_event_model.dart';

class AcademicEventsDao {
  final AppDatabase _db;

  AcademicEventsDao(this._db);

  AcademicEventModel _toModel(
    AcademicEvent row, {
    DateTime? completedAt,
  }) {
    return AcademicEventModel(
      id: row.id,
      subjectId: row.subjectId,
      title: row.title,
      type: EventType.values.firstWhere(
        (e) => e.name == row.type,
        orElse: () => EventType.exam,
      ),
      description: row.description,
      dueAt: row.dueAt,
      hasDueTime: row.hasDueTime,
      targetMinutes: row.targetMinutes,
      completedPomodoros: row.completedPomodoros,
      isCompleted: row.isCompleted,
      completedAt: row.isCompleted ? completedAt : null,
      academicWeight: row.academicWeight,
      isPriority: row.isPriority,
    );
  }

  Future<Map<String, DateTime>> _loadCompletedAtMap() async {
    final rows = await _db
        .customSelect(
          'SELECT id, completed_at_ms FROM academic_events '
          'WHERE completed_at_ms IS NOT NULL',
        )
        .get();
    final result = <String, DateTime>{};
    for (final row in rows) {
      final id = row.read<String>('id');
      final ms = row.readNullable<int>('completed_at_ms');
      if (ms != null) {
        result[id] = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    }
    return result;
  }

  Future<void> _writeCompletedAt(String id, DateTime? completedAt) async {
    await _db.customStatement(
      'UPDATE academic_events SET completed_at_ms = ? WHERE id = ?',
      [completedAt?.millisecondsSinceEpoch, id],
    );
  }

  Future<List<AcademicEventModel>> getAllEvents() async {
    final rows = await (_db.select(_db.academicEvents)
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .get();
    final completedMap = await _loadCompletedAtMap();
    return rows
        .map((r) => _toModel(r, completedAt: completedMap[r.id]))
        .toList();
  }

  Stream<List<AcademicEventModel>> watchAllEvents() {
    return (_db.select(_db.academicEvents)
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .watch()
        .asyncMap((rows) async {
          final completedMap = await _loadCompletedAtMap();
          return rows
              .map((r) => _toModel(r, completedAt: completedMap[r.id]))
              .toList();
        });
  }

  Future<AcademicEventModel?> getEventById(String id) async {
    final row = await (_db.select(_db.academicEvents)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final completedRows = await _db
        .customSelect(
          'SELECT completed_at_ms FROM academic_events WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    final ms = completedRows.isNotEmpty
        ? completedRows.first.readNullable<int>('completed_at_ms')
        : null;
    return _toModel(
      row,
      completedAt: ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null,
    );
  }

  Future<List<AcademicEventModel>> getEventsBySubject(String subjectId) async {
    final rows = await (_db.select(_db.academicEvents)
          ..where((t) => t.subjectId.equals(subjectId))
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .get();
    final completedMap = await _loadCompletedAtMap();
    return rows
        .map((r) => _toModel(r, completedAt: completedMap[r.id]))
        .toList();
  }

  Future<void> insertEvent(AcademicEventModel event) async {
    await _db.into(_db.academicEvents).insertOnConflictUpdate(
      AcademicEventsCompanion.insert(
        id: event.id,
        subjectId: event.subjectId,
        title: event.title,
        type: event.type.name,
        description: Value(event.description),
        dueAt: event.dueAt,
        hasDueTime: Value(event.hasDueTime),
        targetPomodoros: Value(event.targetPomodoros),
        targetMinutes: Value(event.targetMinutes),
        completedPomodoros: Value(event.completedPomodoros),
        isCompleted: Value(event.isCompleted),
        academicWeight: Value(event.academicWeight),
        isPriority: Value(event.isPriority),
      ),
    );
    await _writeCompletedAt(
      event.id,
      event.isCompleted ? event.completedAt : null,
    );
  }

  Future<void> updateEvent(AcademicEventModel event) async {
    await (_db.update(_db.academicEvents)..where((t) => t.id.equals(event.id))).write(
      AcademicEventsCompanion(
        subjectId: Value(event.subjectId),
        title: Value(event.title),
        type: Value(event.type.name),
        description: Value(event.description),
        dueAt: Value(event.dueAt),
        hasDueTime: Value(event.hasDueTime),
        targetPomodoros: Value(event.targetPomodoros),
        targetMinutes: Value(event.targetMinutes),
        completedPomodoros: Value(event.completedPomodoros),
        isCompleted: Value(event.isCompleted),
        academicWeight: Value(event.academicWeight),
        isPriority: Value(event.isPriority),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _writeCompletedAt(
      event.id,
      event.isCompleted ? event.completedAt : null,
    );
  }

  Future<void> toggleComplete(String id) async {
    final current = await getEventById(id);
    if (current != null) {
      final nextCompleted = !current.isCompleted;
      await updateEvent(
        current.copyWith(
          isCompleted: nextCompleted,
          completedAt: nextCompleted ? DateTime.now() : null,
          clearCompletedAt: !nextCompleted,
        ),
      );
    }
  }

  Future<void> incrementEventPomodoro(String eventId, [int amount = 1]) async {
    final current = await getEventById(eventId);
    if (current != null) {
      await updateEvent(
        current.copyWith(completedPomodoros: current.completedPomodoros + amount),
      );
    }
  }

  Future<void> deleteEvent(String id) async {
    await (_db.delete(_db.academicEvents)..where((t) => t.id.equals(id))).go();
  }
}
