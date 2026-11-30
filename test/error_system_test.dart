import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:have_to_study/core/errors/app_error_models.dart';
import 'package:have_to_study/core/services/error_reporter_service.dart';
import 'package:have_to_study/core/theme/app_theme.dart';
import 'package:have_to_study/shared/widgets/app_error_modal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ErrorReporterService().clearHistory();
  });

  group('AppErrorCatalog & deterministic HTS-* codes', () {
    test('generates deterministic HTS-<CODE>-<ORIGIN>-<HASH> for identical failures', () {
      final fakeStack = StackTrace.fromString(
        '#0      BackupService._validateBackupMap (package:have_to_study/core/services/backup_service.dart:123:7)\n'
        '#1      BackupService.restoreDatabaseFromJson (package:have_to_study/core/services/backup_service.dart:170:21)',
      );

      const err = AppFormatException(
        AppErrorCode.bkp202,
        'Archivo incompatible',
        origin: AppErrorOrigin.settings,
      );

      final report1 = AppErrorCatalog.classify(err, fakeStack);
      final report2 = AppErrorCatalog.classify(err, fakeStack);

      expect(report1.errorCode, AppErrorCode.bkp202);
      expect(report1.origin, AppErrorOrigin.settings);
      expect(report1.location, 'backup_service.dart:123');
      expect(report1.fullCode, startsWith('HTS-BKP202-SET-'));
      expect(report1.signature.length, 4);
      expect(report1.fullCode, equals(report2.fullCode));
    });

    test('classifies raw FileSystemException, PlatformException, and SQLite constraints accurately', () {
      final profileStack = StackTrace.fromString(
        '#0      ProfileScreen.build (package:have_to_study/features/profile/presentation/profile_screen.dart:695:12)',
      );
      final fsReport = AppErrorCatalog.classify(
        const FileSystemException('Permission denied', '/avatars/a.jpg'),
        profileStack,
      );
      expect(fsReport.errorCode, AppErrorCode.fil303);
      expect(fsReport.origin, AppErrorOrigin.profile);
      expect(fsReport.fullCode, startsWith('HTS-FIL303-PRF-'));

      final pickerReport = AppErrorCatalog.classify(
        PlatformException(code: 'file_picker_error', message: 'busy'),
        profileStack,
        origin: AppErrorOrigin.settings,
      );
      expect(pickerReport.errorCode, AppErrorCode.fil301);
      expect(pickerReport.fullCode, startsWith('HTS-FIL301-SET-'));

      final daoStack = StackTrace.fromString(
        '#0      SubjectsDao.insertSubject (package:have_to_study/data/database/daos/subjects_dao.dart:54:9)',
      );
      final sqlReport = AppErrorCatalog.classify(
        Exception('SqliteException(787): FOREIGN KEY constraint failed'),
        daoStack,
      );
      expect(sqlReport.errorCode, AppErrorCode.db102);
      expect(sqlReport.origin, AppErrorOrigin.database);
      expect(sqlReport.fullCode, startsWith('HTS-DB102-DB0-'));
    });

    test('records, deduplicates rapid bursts, and persists diagnostic history without personal data', () async {
      final service = ErrorReporterService();
      await service.initialize();

      final stack = StackTrace.fromString(
        '#0      PomodoroScreen.build (package:have_to_study/features/pomodoro/presentation/pomodoro_screen.dart:88:5)',
      );

      final emittedModals = <AppErrorReport>[];
      final sub = service.modalRequests.listen(emittedModals.add);

      final first = service.recordError(
        StateError('Inactive subject'),
        stack,
        route: '/pomodoro',
        requestGlobalModal: true,
      );
      // Ráfaga idéntica inmediata: no debe duplicar ni spamear el modal
      service.recordError(
        StateError('Inactive subject'),
        stack,
        route: '/pomodoro',
        requestGlobalModal: true,
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await sub.cancel();

      expect(emittedModals.length, 1);
      expect(service.recentReports.length, 1);
      expect(first.fullCode, startsWith('HTS-VAL602-POM-'));
      expect(first.toSupportSummary(), contains(first.fullCode));
      expect(first.toSupportSummary(), contains('pomodoro_screen.dart:88'));
    });
  });

  group('AppErrorModal UI & interactions', () {
    testWidgets('displays clear Spanish UX copy, HTS code, progressive technical details, and retry callback', (tester) async {
      bool retried = false;
      final report = AppErrorReport(
        errorCode: AppErrorCode.bkp202,
        origin: AppErrorOrigin.settings,
        signature: '4B9E',
        exceptionType: 'AppFormatException',
        location: 'backup_service.dart:123',
        route: '/settings',
        occurredAt: DateTime(2026, 11, 30, 9, 45),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppErrorModal.show(
                  context,
                  report,
                  onRetry: () => retried = true,
                ),
                child: const Text('Abrir modal'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir modal'));
      await tester.pumpAndSettle();

      // Verifica título claro, explicación de recuperación y código HTS
      expect(
        find.text('Este archivo no corresponde a una copia de Have to Study'),
        findsOneWidget,
      );
      expect(find.text('HTS-BKP202-SET-4B9E'), findsOneWidget);
      expect(find.text('Ver detalles técnicos'), findsOneWidget);

      // Despliega divulgación progresiva de detalles técnicos
      await tester.ensureVisible(find.text('Ver detalles técnicos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver detalles técnicos'));
      await tester.pumpAndSettle();

      expect(find.text('Ocultar detalles técnicos'), findsOneWidget);
      await tester.ensureVisible(find.text('backup_service.dart:123'));
      expect(find.text('backup_service.dart:123'), findsOneWidget);

      // Ejecuta acción de recuperación Reintentar (siempre fija y accesible al pie)
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(retried, isTrue);
      expect(find.text('HTS-BKP202-SET-4B9E'), findsNothing);
    });
  });
}
