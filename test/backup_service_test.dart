import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/backup_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';

void main() {
  group('BackupService transactional export & restore', () {
    late AppDatabase inMemoryDb;
    late ProviderContainer container;

    setUp(() {
      inMemoryDb = AppDatabase(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(inMemoryDb),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await inMemoryDb.close();
    });

    test('exports JSON and restores data cleanly while removing post-backup zombie records', () async {
      final createdSubject = await container.read(subjectsProvider.notifier).createSubject(
        name: 'Inteligencia Artificial',
        code: 'IA-401',
        period: '2025-I',
        iconKey: 'code',
        colorValue: 0xFF2563EB,
        weeklyGoalMinutes: 185,
      );

      await container.read(academicEventsProvider.notifier).createEvent(
        subjectId: createdSubject.id,
        title: 'Entrega Agentes',
        type: EventType.assignment,
        dueAt: DateTime(2026, 12, 15, 18, 0),
        targetMinutes: 15,
      );

      final jsonStr = await BackupService.getBackupJsonString(WidgetRefStub(container));
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

      expect(decoded['version'], 1);
      expect(decoded['subjects'], isA<List>());
      expect((decoded['subjects'] as List).any((s) => s['name'] == 'Inteligencia Artificial'), isTrue);

      // Crear asignatura extra posterior al backup (registro zombie que debe desaparecer al restaurar)
      await container.read(subjectsProvider.notifier).createSubject(
        name: 'Asignatura Zombie',
        code: 'ZOM-999',
        period: '2025-I',
        iconKey: 'book',
        colorValue: 0xFFDC2626,
      );
      expect(container.read(subjectsProvider).any((s) => s.name == 'Asignatura Zombie'), isTrue);

      final backupModified = Map<String, dynamic>.from(decoded);
      backupModified['profile'] = {
        'displayName': 'Carlos Santana',
        'degreeName': 'Ingeniería de Software',
        'academicPeriod': '2025-I',
        'semester': '6° Semestre',
        'avatarPath': null,
      };

      await BackupService.restoreFromJsonString(
        WidgetRefStub(container),
        jsonEncode(backupModified),
      );

      final updatedProfile = container.read(profileProvider);
      expect(updatedProfile.displayName, 'Carlos Santana');
      expect(updatedProfile.degreeName, 'Ingeniería de Software');

      final restoredSubjects = container.read(subjectsProvider);
      expect(restoredSubjects.any((s) => s.name == 'Asignatura Zombie'), isFalse);
      final ia = restoredSubjects.singleWhere((s) => s.name == 'Inteligencia Artificial');
      expect(ia.weeklyGoalMinutes, 185);

      final restoredEvents = container.read(academicEventsProvider);
      expect(restoredEvents.single.targetMinutes, 15);
    });

    test('rejects corrupted or unrelated JSON payloads without wiping existing data', () async {
      await container.read(subjectsProvider.notifier).createSubject(
        name: 'Física Cuántica',
        code: 'FIS-300',
        period: '2025-I',
        iconKey: 'science',
        colorValue: 0xFF0D9488,
      );

      // 1. Elemento corrupto en mitad del listado de asignaturas
      final corruptedPayload = jsonEncode({
        'version': 1,
        'subjects': [
          {
            'id': 'valid-1',
            'name': 'Temporal',
            'code': 'TMP',
            'colorValue': 0xFF000000,
          },
          'NOT_A_MAP_ELEMENT',
        ],
      });

      await expectLater(
        BackupService.restoreFromJsonString(WidgetRefStub(container), corruptedPayload),
        throwsA(isA<FormatException>()),
      );

      // 2. Archivo JSON ajeno a la app (p.ej. package.json) no debe borrar la base de datos
      final unrelatedJson = jsonEncode({
        'name': 'unrelated-project',
        'dependencies': {'flutter': '3.0.0'},
      });

      await expectLater(
        BackupService.restoreFromJsonString(WidgetRefStub(container), unrelatedJson),
        throwsA(isA<FormatException>()),
      );

      await container.read(subjectsProvider.notifier).reload();
      final survivingSubjects = container.read(subjectsProvider);
      expect(survivingSubjects.length, 1);
      expect(survivingSubjects.single.name, 'Física Cuántica');
    });

    test('sanitizes dangling foreign keys during restore instead of crashing or creating orphans', () async {
      final nowIso = DateTime.utc(2026, 11, 20, 10, 0).toIso8601String();
      final payloadWithDanglingRefs = jsonEncode({
        'version': 1,
        'subjects': [
          {
            'id': 'sub-real',
            'name': 'Álgebra Lineal',
            'code': 'ALG-101',
            'period': 'Semestral',
            'iconKey': 'calculate',
            'colorValue': 0xFF4F46E5,
          },
        ],
        'academicEvents': [
          {
            'id': 'evt-orphan',
            'subjectId': 'sub-deleted-long-ago',
            'title': 'Evento Huérfano',
            'type': 'examen',
            'dueAt': nowIso,
            'targetMinutes': 50,
          },
        ],
        'focusSessions': [
          {
            'id': 'ses-dangling',
            'subjectId': 'sub-deleted-long-ago',
            'academicEventId': 'evt-orphan',
            'startedAt': nowIso,
            'completedAt': nowIso,
            'durationSeconds': 1500,
          },
        ],
      });

      await BackupService.restoreFromJsonString(
        WidgetRefStub(container),
        payloadWithDanglingRefs,
      );

      expect(container.read(subjectsProvider).length, 1);
      // Orphan event with nonexistent subjectId is dropped cleanly
      expect(container.read(academicEventsProvider), isEmpty);
      // Historical session is preserved with sanitized null FKs
      final sessions = container.read(focusSessionsProvider);
      expect(sessions.length, 1);
      expect(sessions.single.subjectId, isNull);
      expect(sessions.single.academicEventId, isNull);
      expect(sessions.single.durationSeconds, 1500);
    });
  });

  group('BackupService local backup retention', () {
    test('retains only the 5 most recent backups ordered newest first', () async {
      final tempDir = await Directory.systemTemp.createTemp('hts_backup_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final baseTime = DateTime(2026, 12, 10, 10, 0, 0);
      for (var i = 0; i < 7; i++) {
        await BackupService.saveLocalBackupToDirectory(
          tempDir,
          '{"index": $i}',
          now: baseTime.add(Duration(minutes: i)),
        );
      }

      final backups = await BackupService.listLocalBackupsInDirectory(tempDir);
      expect(backups.length, 5);
      expect(
        backups.map((b) => jsonDecode(b.file.readAsStringSync())['index']),
        [6, 5, 4, 3, 2],
      );
    });
  });
}

class WidgetRefStub implements WidgetRef {
  final ProviderContainer container;
  WidgetRefStub(this.container);

  @override
  BuildContext get context => throw UnimplementedError();

  @override
  T read<T>(ProviderListenable<T> provider) => container.read(provider);

  @override
  T watch<T>(ProviderListenable<T> provider) => container.read(provider);

  @override
  bool exists(ProviderBase<Object?> provider) => container.exists(provider);

  @override
  void invalidate(ProviderOrFamily provider) => container.invalidate(provider);

  @override
  void listen<T>(
    ProviderListenable<T> provider,
    void Function(T? previous, T next) listener, {
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    container.listen(provider, listener, onError: onError);
  }

  @override
  ProviderSubscription<T> listenManual<T>(
    ProviderListenable<T> provider,
    void Function(T? previous, T next) listener, {
    void Function(Object error, StackTrace stackTrace)? onError,
    bool fireImmediately = false,
  }) {
    return container.listen(
      provider,
      listener,
      onError: onError,
      fireImmediately: fireImmediately,
    );
  }

  @override
  T refresh<T>(Refreshable<T> provider) => container.refresh(provider);
}
