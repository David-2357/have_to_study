import 'package:drift/drift.dart';
import '../app_database.dart';
import '../../../features/academic_events/domain/academic_event_model.dart';

class AcademicEventsDao {
  final AppDatabase _db;

  AcademicEventsDao(this._db);

  AcademicEventModel _toModel(
    AcademicEvent row, {
    DateTime? completedAt,
    bool hasGoal = true,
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
      hasGoal: hasGoal,
      targetMinutes: row.targetMinutes,
      completedPomodoros: row.completedPomodoros,
      isCompleted: row.isCompleted,
      completedAt: row.isCompleted ? completedAt : null,
      academicWeight: row.academicWeight,
      isPriority: row.isPriority,
    );
  }

  Future<Map<String, ({DateTime? completedAt, bool hasGoal})>>
      _loadEventExtrasMap() async {
    final rows = await _db
        .customSelect(
          'SELECT id, completed_at_ms, has_goal FROM academic_events',
        )
        .get();
    final result = <String, ({DateTime? completedAt, bool hasGoal})>{};
    for (final row in rows) {
      final id = row.read<String>('id');
      final ms = row.readNullable<int>('completed_at_ms');
      final hasGoalInt = row.readNullable<int>('has_goal') ?? 1;
      result[id] = (
        completedAt:
            ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null,
        hasGoal: hasGoalInt != 0,
      );
    }
    return result;
  }

  Future<void> _writeEventExtras(AcademicEventModel event) async {
    await _db.customStatement(
      'UPDATE academic_events SET completed_at_ms = ?, has_goal = ? WHERE id = ?',
      [
        event.isCompleted ? event.completedAt?.millisecondsSinceEpoch : null,
        event.hasGoal ? 1 : 0,
        event.id,
      ],
    );
  }

  Future<List<AcademicEventModel>> getAllEvents() async {
    final rows = await (_db.select(_db.academicEvents)
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .get();
    final extrasMap = await _loadEventExtrasMap();
    return rows.map((r) {
      final extras = extrasMap[r.id];
      return _toModel(
        r,
        completedAt: extras?.completedAt,
        hasGoal: extras?.hasGoal ?? true,
      );
    }).toList();
  }

  Stream<List<AcademicEventModel>> watchAllEvents() {
    return (_db.select(_db.academicEvents)
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .watch()
        .asyncMap((rows) async {
          final extrasMap = await _loadEventExtrasMap();
          return rows.map((r) {
            final extras = extrasMap[r.id];
            return _toModel(
              r,
              completedAt: extras?.completedAt,
              hasGoal: extras?.hasGoal ?? true,
            );
          }).toList();
        });
  }

  Future<AcademicEventModel?> getEventById(String id) async {
    final row = await (_db.select(_db.academicEvents)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final extraRows = await _db
        .customSelect(
          'SELECT completed_at_ms, has_goal FROM academic_events WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    final ms = extraRows.isNotEmpty
        ? extraRows.first.readNullable<int>('completed_at_ms')
        : null;
    final hasGoalInt = extraRows.isNotEmpty
        ? (extraRows.first.readNullable<int>('has_goal') ?? 1)
        : 1;
    return _toModel(
      row,
      completedAt: ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null,
      hasGoal: hasGoalInt != 0,
    );
  }

  Future<List<AcademicEventModel>> getEventsBySubject(String subjectId) async {
    final rows = await (_db.select(_db.academicEvents)
          ..where((t) => t.subjectId.equals(subjectId))
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt, mode: OrderingMode.asc)]))
        .get();
    final extrasMap = await _loadEventExtrasMap();
    return rows.map((r) {
      final extras = extrasMap[r.id];
      return _toModel(
        r,
        completedAt: extras?.completedAt,
        hasGoal: extras?.hasGoal ?? true,
      );
    }).toList();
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
    await _writeEventExtras(event);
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
    await _writeEventExtras(event);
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
