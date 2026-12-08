import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../data/database/daos/academic_events_dao.dart';
import '../../data/database/daos/focus_sessions_dao.dart';
import '../../data/database/daos/pomodoro_dao.dart';
import '../../data/database/daos/profile_dao.dart';
import '../../data/database/daos/subjects_dao.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/profile/domain/profile_model.dart';
import '../../features/settings/domain/settings_models.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../errors/app_error_models.dart';
import '../providers.dart';
import '../../l10n/l10n.dart';
import 'notification_service.dart';

class BackupService {
  static const String localBackupFileName = 'have_to_study_local_backup.json';
  static const String keyAutoBackupEnabled = 'auto_backup_enabled';
  static const String keyAutoBackupDays = 'auto_backup_days';
  static const String keyLastAutoBackup = 'last_auto_backup_timestamp';

  // ==========================================
  // CONFIGURACIÓN DE COPIA AUTOMÁTICA
  // ==========================================
  static Future<bool> isAutoBackupEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyAutoBackupEnabled) ?? true;
  }

  static Future<void> setAutoBackupEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyAutoBackupEnabled, enabled);
  }

  static Future<int> getAutoBackupDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyAutoBackupDays) ?? 20;
  }

  static Future<void> setAutoBackupDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyAutoBackupDays, days.clamp(1, 90));
  }

  static Future<DateTime?> getLastAutoBackupDate() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keyLastAutoBackup);
    if (str != null && str.isNotEmpty) {
      return DateTime.tryParse(str);
    }
    return null;
  }

  static Future<bool> checkAndPerformAutoBackup(WidgetRef ref) async {
    try {
      final enabled = await isAutoBackupEnabled();
      if (!enabled) return false;

      final intervalDays = await getAutoBackupDays();
      final lastBackup = await getLastAutoBackupDate();
      final now = DateTime.now();

      if (lastBackup == null ||
          now.difference(lastBackup).inDays >= intervalDays) {
        await createLocalBackup(ref);
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ==========================================
  // GENERACIÓN Y RESTAURACIÓN TRANSACCIONAL EN DB
  // ==========================================
  static Future<String> exportDatabaseToJson(AppDatabase db) async {
    final subjects = await SubjectsDao(db).getAllSubjects();
    final events = await AcademicEventsDao(db).getAllEvents();
    final sessions = await FocusSessionsDao(db).getAllSessions();
    final profile = await ProfileDao(db).getProfile();
    final settings = await PomodoroDao(db).getSettings();

    final data = {
      'app': 'Have to Study',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': subjects.map((s) => s.toJson()).toList(),
      'academicEvents': events.map((e) => e.toJson()).toList(),
      'focusSessions': sessions.map((s) => s.toJson()).toList(),
      'profile': profile.toJson(),
      'settings': settings.toJson(),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  static Map<String, dynamic> _validateBackupMap(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw const AppFormatException(
        AppErrorCode.bkp201,
        'El archivo JSON no tiene un formato válido.',
        origin: AppErrorOrigin.settings,
      );
    }

    const knownSections = {
      'subjects',
      'academicEvents',
      'focusSessions',
      'profile',
      'settings',
    };
    if (!knownSections.any(decoded.containsKey)) {
      throw const AppFormatException(
        AppErrorCode.bkp202,
        'El archivo JSON no corresponde a una copia de seguridad de Have to Study.',
        origin: AppErrorOrigin.settings,
      );
    }

    final version = decoded['version'];
    if (version is int && version > 1) {
      throw AppFormatException(
        AppErrorCode.bkp203,
        'Versión de copia de seguridad no soportada: $version.',
        origin: AppErrorOrigin.settings,
      );
    }

    for (final listKey in ['subjects', 'academicEvents', 'focusSessions']) {
      if (decoded[listKey] != null) {
        if (decoded[listKey] is! List) {
          throw AppFormatException(
            AppErrorCode.bkp202,
            'La sección "$listKey" debe ser una lista.',
            origin: AppErrorOrigin.settings,
          );
        }
        for (final item in decoded[listKey] as List) {
          if (item is! Map) {
            throw AppFormatException(
              AppErrorCode.bkp202,
              'Elemento corrupto detectado en la sección "$listKey".',
              origin: AppErrorOrigin.settings,
            );
          }
        }
      }
    }

    return decoded;
  }

  static dynamic _decodeJsonStrict(String jsonStr) {
    try {
      return jsonDecode(jsonStr);
    } on FormatException catch (e) {
      throw AppFormatException(
        AppErrorCode.bkp201,
        e.message,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }
  }

  static Future<void> restoreDatabaseFromJson(
    AppDatabase db,
    String jsonStr,
  ) async {
    final decoded = _validateBackupMap(_decodeJsonStrict(jsonStr));

    final subjectsList = (decoded['subjects'] is List)
        ? (decoded['subjects'] as List)
            .map((item) => SubjectModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList()
        : <SubjectModel>[];

    final eventsList = (decoded['academicEvents'] is List)
        ? (decoded['academicEvents'] as List)
            .map(
              (item) => AcademicEventModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList()
        : <AcademicEventModel>[];

    final sessionsList = (decoded['focusSessions'] is List)
        ? (decoded['focusSessions'] as List)
            .map(
              (item) => FocusSessionModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList()
        : <FocusSessionModel>[];

    final profile = (decoded['profile'] is Map)
        ? StudentProfileModel.fromJson(
            Map<String, dynamic>.from(decoded['profile'] as Map),
          )
        : null;

    final settings = (decoded['settings'] is Map)
        ? PomodoroSettingsModel.fromJson(
            Map<String, dynamic>.from(decoded['settings'] as Map),
          )
        : null;

    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final profileDao = ProfileDao(db);
    final pomodoroDao = PomodoroDao(db);

    try {
      await db.transaction(() async {
        await db.delete(db.focusSessions).go();
        await db.delete(db.academicEvents).go();
        await db.delete(db.subjects).go();

        final validSubjectIds = <String>{};
        for (final s in subjectsList) {
          await subjectsDao.insertSubject(s);
          validSubjectIds.add(s.id);
        }

        final validEventIds = <String>{};
        for (final e in eventsList) {
          if (validSubjectIds.contains(e.subjectId)) {
            await eventsDao.insertEvent(e);
            validEventIds.add(e.id);
          }
        }

        for (final s in sessionsList) {
          final safeSubjectId =
              (s.subjectId != null && validSubjectIds.contains(s.subjectId))
                  ? s.subjectId
                  : null;
          final safeEventId =
              (s.academicEventId != null &&
                      validEventIds.contains(s.academicEventId))
                  ? s.academicEventId
                  : null;
          await sessionsDao.insertSession(
            s.copyWith(
              subjectId: safeSubjectId,
              academicEventId: safeEventId,
              clearSubject: safeSubjectId == null,
              clearEvent: safeEventId == null,
            ),
          );
        }

        if (profile != null) {
          await profileDao.saveProfile(profile);
        }
        if (settings != null) {
          await pomodoroDao.saveSettings(settings);
        }
      });
    } catch (e) {
      if (e is AppCodedError) rethrow;
      throw AppException(
        AppErrorCode.bkp207,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }
  }

  static Future<String> getBackupJsonString(WidgetRef ref) {
    final db = ref.read(appDatabaseProvider);
    return exportDatabaseToJson(db);
  }

  static Future<void> restoreFromJsonString(
    WidgetRef ref,
    String jsonStr,
  ) async {
    final db = ref.read(appDatabaseProvider);
    await NotificationService().cancelAllNotifications();
    await restoreDatabaseFromJson(db, jsonStr);
    await _reloadAllNotifiers(ref);
  }

  static Future<void> _reloadAllNotifiers(WidgetRef ref) async {
    await ref.read(settingsProvider.notifier).reload();
    await ref.read(subjectsProvider.notifier).reload();
    await ref.read(academicEventsProvider.notifier).reload();
    await ref.read(focusSessionsProvider.notifier).reload();
    await ref.read(profileProvider.notifier).reload();
    await ref.read(pomodoroProvider.notifier).reload();
    ref.read(unboundedSessionProvider.notifier).reset();
  }

  // ==========================================
  // COPIAS DE SEGURIDAD LOCALES
  // ==========================================
  static Future<File> createLocalBackup(WidgetRef ref) async {
    try {
      final jsonStr = await getBackupJsonString(ref);
      final appDir = await getApplicationDocumentsDirectory();
      final file = File(p.join(appDir.path, localBackupFileName));
      await file.writeAsString(jsonStr);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        keyLastAutoBackup,
        DateTime.now().toIso8601String(),
      );
      return file;
    } catch (e) {
      if (e is AppCodedError) rethrow;
      throw AppException(
        AppErrorCode.bkp205,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }
  }

  static Future<File?> getLocalBackupFile() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final file = File(p.join(appDir.path, localBackupFileName));
      if (await file.exists()) {
        return file;
      }
    } catch (_) {}
    return null;
  }

  static Future<void> restoreFromLocalBackup(WidgetRef ref) async {
    final file = await getLocalBackupFile();
    if (file == null || !await file.exists()) {
      throw const AppException(
        AppErrorCode.bkp204,
        origin: AppErrorOrigin.settings,
      );
    }
    final String jsonStr;
    try {
      jsonStr = await file.readAsString();
    } catch (e) {
      throw AppException(
        AppErrorCode.fil302,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }
    await restoreFromJsonString(ref, jsonStr);
  }

  // ==========================================
  // EXPORTAR E IMPORTAR ARCHIVO JSON (.JSON)
  // ==========================================
  static Future<void> exportAndShareJson(WidgetRef ref) async {
    try {
      final jsonStr = await getBackupJsonString(ref);
      final dateStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final tempDir = await getTemporaryDirectory();
      final exportFile = File(
        p.join(tempDir.path, 'have_to_study_backup_$dateStr.json'),
      );
      await exportFile.writeAsString(jsonStr);

      final xfile = XFile(
        exportFile.path,
        name: 'have_to_study_backup_$dateStr.json',
        mimeType: 'application/json',
      );

      final l10n = appLocalizationsForCode(ref.read(settingsProvider).languageCode);
      await SharePlus.instance.share(
        ShareParams(
          files: [xfile],
          subject: l10n.backupShareSubject(dateStr),
          text: l10n.backupShareText,
        ),
      );
    } catch (e) {
      if (e is AppCodedError) rethrow;
      throw AppException(
        AppErrorCode.bkp206,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }
  }

  static Future<Map<String, dynamic>?> pickJsonFile() async {
    final List<PlatformFile> result;
    try {
      result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
    } catch (e) {
      throw AppException(
        AppErrorCode.fil301,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }

    if (result.isEmpty) {
      return null;
    }

    final path = result.first.path;
    if (path == null || path.isEmpty) {
      throw const AppException(
        AppErrorCode.fil302,
        origin: AppErrorOrigin.settings,
      );
    }

    final String jsonStr;
    try {
      final file = File(path);
      jsonStr = await file.readAsString();
    } catch (e) {
      throw AppException(
        AppErrorCode.fil302,
        origin: AppErrorOrigin.settings,
        cause: e,
      );
    }

    final decoded = _validateBackupMap(_decodeJsonStrict(jsonStr));

    return {
      'path': path,
      'name': result.first.name,
      'json': jsonStr,
      'data': decoded,
    };
  }
}
