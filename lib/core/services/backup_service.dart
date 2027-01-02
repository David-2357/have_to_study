import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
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
import '../../data/database/daos/reminders_dao.dart';
import '../../data/database/daos/subjects_dao.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../features/pomodoro/domain/pomodoro_models.dart';
import '../../features/profile/domain/profile_model.dart';
import '../../features/reminders/domain/reminder_model.dart';
import '../../features/settings/domain/settings_models.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../errors/app_error_models.dart';
import '../providers.dart';
import '../../l10n/l10n.dart';
import 'notification_service.dart';

class LocalBackupEntry {
  final File file;
  final DateTime createdAt;

  const LocalBackupEntry({
    required this.file,
    required this.createdAt,
  });

  String get fileName => p.basename(file.path);
}

class BackupService {
  static const int maxLocalBackups = 5;
  static const String localBackupPrefix = 'have_to_study_local_backup_';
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
    return prefs.getInt(keyAutoBackupDays) ?? 10;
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
    return checkAndPerformAutoBackupWithDb(ref.read(appDatabaseProvider));
  }

  static Future<bool> checkAndPerformAutoBackupWithDb(AppDatabase db) async {
    try {
      final enabled = await isAutoBackupEnabled();
      if (!enabled) return false;

      final intervalDays = await getAutoBackupDays();
      final lastBackup = await getLastAutoBackupDate();
      final now = DateTime.now();

      if (lastBackup == null ||
          now.difference(lastBackup).inDays >= intervalDays) {
        await createLocalBackupWithDb(db);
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
    final reminders = await RemindersDao(db).getAllReminders();
    final profile = await ProfileDao(db).getProfile();
    final settings = await PomodoroDao(db).getSettings();

    final data = {
      'app': 'Have to Study',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': subjects.map((s) => s.toJson()).toList(),
      'academicEvents': events.map((e) => e.toJson()).toList(),
      'focusSessions': sessions.map((s) => s.toJson()).toList(),
      'reminders': reminders.map((r) => r.toJson()).toList(),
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
      'reminders',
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

    for (final listKey in ['subjects', 'academicEvents', 'focusSessions', 'reminders']) {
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

    final remindersList = (decoded['reminders'] is List)
        ? (decoded['reminders'] as List)
            .map(
              (item) => ReminderModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList()
        : <ReminderModel>[];

    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final remindersDao = RemindersDao(db);
    final profileDao = ProfileDao(db);
    final pomodoroDao = PomodoroDao(db);

    try {
      await db.transaction(() async {
        await db.customStatement('DELETE FROM reminders');
        await db.delete(db.focusSessions).go();
        await db.delete(db.academicEvents).go();
        await db.delete(db.subjects).go();

        final validSubjectIds = <String>{};
        for (final s in subjectsList) {
          await subjectsDao.insertSubject(s);
          validSubjectIds.add(s.id);
        }

        for (final r in remindersList) {
          final safeSubjectId =
              (r.subjectId != null && validSubjectIds.contains(r.subjectId))
                  ? r.subjectId
                  : null;
          await remindersDao.insertReminder(
            r.copyWith(
              subjectId: safeSubjectId,
              clearSubject: safeSubjectId == null,
            ),
          );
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
    await ref.read(remindersProvider.notifier).reload();
    await ref.read(focusSessionsProvider.notifier).reload();
    await ref.read(profileProvider.notifier).reload();
    await ref.read(pomodoroProvider.notifier).reload();
    ref.read(unboundedSessionProvider.notifier).reset();
  }

  // ==========================================
  // COPIAS DE SEGURIDAD LOCALES
  // ==========================================
  static final RegExp _backupTimestampPattern = RegExp(
    r'^have_to_study_local_backup_(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})(\d{2})_(\d{3})(?:_\d+)?\.json$',
  );

  static bool _isLocalBackupFileName(String name) {
    return name == localBackupFileName ||
        (name.startsWith(localBackupPrefix) && name.endsWith('.json'));
  }

  static DateTime? _parseBackupTimestamp(String fileName) {
    final match = _backupTimestampPattern.firstMatch(fileName);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
      int.parse(match.group(7)!),
    );
  }

  @visibleForTesting
  static Future<List<LocalBackupEntry>> listLocalBackupsInDirectory(
    Directory dir,
  ) async {
    if (!await dir.exists()) return const [];
    final entries = <LocalBackupEntry>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!_isLocalBackupFileName(name)) continue;
      final createdAt = _parseBackupTimestamp(name) ?? await entity.lastModified();
      entries.add(LocalBackupEntry(file: entity, createdAt: createdAt));
    }
    entries.sort((a, b) {
      final dateCmp = b.createdAt.compareTo(a.createdAt);
      if (dateCmp != 0) return dateCmp;
      return b.fileName.compareTo(a.fileName);
    });
    return entries;
  }

  @visibleForTesting
  static Future<File> saveLocalBackupToDirectory(
    Directory dir,
    String jsonStr, {
    DateTime? now,
  }) async {
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final timestamp = now ?? DateTime.now();
    final stamp = DateFormat('yyyyMMdd_HHmmss_SSS').format(timestamp);
    var fileName = '$localBackupPrefix$stamp.json';
    var file = File(p.join(dir.path, fileName));
    var collision = 1;
    while (await file.exists()) {
      fileName = '$localBackupPrefix${stamp}_$collision.json';
      file = File(p.join(dir.path, fileName));
      collision++;
    }
    await file.writeAsString(jsonStr);

    final backups = await listLocalBackupsInDirectory(dir);
    if (backups.length > maxLocalBackups) {
      for (final oldEntry in backups.skip(maxLocalBackups)) {
        try {
          if (await oldEntry.file.exists()) {
            await oldEntry.file.delete();
          }
        } catch (_) {}
      }
    }
    return file;
  }

  static Future<File> createLocalBackup(WidgetRef ref) async {
    return createLocalBackupWithDb(ref.read(appDatabaseProvider));
  }

  static Future<File> createLocalBackupWithDb(AppDatabase db) async {
    try {
      final jsonStr = await exportDatabaseToJson(db);
      final appDir = await getApplicationDocumentsDirectory();
      final file = await saveLocalBackupToDirectory(appDir, jsonStr);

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

  static Future<List<LocalBackupEntry>> getLocalBackups() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      return await listLocalBackupsInDirectory(appDir);
    } catch (_) {
      return const [];
    }
  }

  static Future<File?> getLocalBackupFile() async {
    final backups = await getLocalBackups();
    return backups.isEmpty ? null : backups.first.file;
  }

  static Future<void> restoreFromLocalBackupFile(
    WidgetRef ref,
    File file,
  ) async {
    if (!await file.exists()) {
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

  static Future<void> restoreFromLocalBackup(WidgetRef ref) async {
    final file = await getLocalBackupFile();
    if (file == null) {
      throw const AppException(
        AppErrorCode.bkp204,
        origin: AppErrorOrigin.settings,
      );
    }
    await restoreFromLocalBackupFile(ref, file);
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
