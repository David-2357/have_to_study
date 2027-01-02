import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/errors/app_error_models.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/audio_feedback_service.dart';
import '../../../core/services/error_reporter_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/demo/demo_data_seeder.dart';
import '../../../shared/widgets/activity_goal_achieved_dialog.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_error_modal.dart';
import '../../../shared/widgets/app_stepper.dart';
import '../../../shared/widgets/app_top_toast.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/support_developer_card.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../../reminders/domain/reminder_model.dart';
import '../domain/settings_models.dart';
import 'audio_segment_picker_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  AppColorTheme get colors => context.colors;
  bool _autoBackupEnabled = true;
  int _autoBackupDays = 10;
  DateTime? _lastAutoBackupDate;
  List<LocalBackupEntry> _localBackups = const [];

  @override
  void initState() {
    super.initState();
    _loadBackupSettings();
  }

  String _formatReminderHour(int hour, bool use24HourFormat) {
    final sample = DateTime(2026, 1, 1, hour.clamp(0, 23), 0);
    return DateFormat(use24HourFormat ? 'HH:mm' : 'h:mm a').format(sample);
  }

  Widget _buildReminderHourChip(
    BuildContext sheetCtx, {
    required int hour,
    required bool isSelected,
    required bool use24HourFormat,
  }) {
    return Material(
      color: isSelected ? AppColors.primary : colors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : colors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(sheetCtx).pop(hour),
        child: Center(
          child: Text(
            _formatReminderHour(hour, use24HourFormat),
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? Colors.white : colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSelectReminderHour(
    PomodoroSettingsModel settings,
    SettingsNotifier notifier,
  ) async {
    final l10n = context.l10n;
    final columns = settings.use24HourFormat ? 4 : 3;
    final selectedHour = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.settingsReminderHourDialogTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.settingsReminderHourSub,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 44,
                  children: [
                    for (var hour = 0; hour < 24; hour++)
                      _buildReminderHourChip(
                        sheetCtx,
                        hour: hour,
                        isSelected: hour == settings.reminderNotificationHour,
                        use24HourFormat: settings.use24HourFormat,
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selectedHour != null &&
        selectedHour != settings.reminderNotificationHour) {
      HapticFeedback.lightImpact();
      await notifier.updateSettings(
        settings.copyWith(reminderNotificationHour: selectedHour),
      );
    }
  }

  Future<void> _loadBackupSettings() async {
    final enabled = await BackupService.isAutoBackupEnabled();
    final days = await BackupService.getAutoBackupDays();
    final lastDate = await BackupService.getLastAutoBackupDate();
    final backups = await BackupService.getLocalBackups();
    if (mounted) {
      setState(() {
        _autoBackupEnabled = enabled;
        _autoBackupDays = days;
        _lastAutoBackupDate = lastDate;
        _localBackups = backups;
      });
    }
  }

  Future<void> _handleCreateLocalBackup() async {
    try {
      await BackupService.createLocalBackup(ref);
      await _loadBackupSettings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.settingsLocalBackupCreated(
                DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
              ),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF0D9488),
          ),
        );
      }
    } catch (e, st) {
      if (mounted) {
        await AppErrorModal.showFromException(
          context,
          e,
          st,
          origin: AppErrorOrigin.settings,
          fallbackCode: AppErrorCode.bkp205,
          onRetry: _handleCreateLocalBackup,
        );
      }
    }
  }

  Future<void> _showNoLocalBackupsError() async {
    if (!mounted) return;
    await AppErrorModal.showFromException(
      context,
      const AppException(
        AppErrorCode.bkp204,
        origin: AppErrorOrigin.settings,
      ),
      StackTrace.current,
      origin: AppErrorOrigin.settings,
    );
  }

  Future<void> _handleRestoreLocalBackup([LocalBackupEntry? targetEntry]) async {
    LocalBackupEntry? entry = targetEntry;
    if (entry == null) {
      final backups = await BackupService.getLocalBackups();
      if (backups.isNotEmpty) {
        entry = backups.first;
      }
    }

    if (entry == null || !await entry.file.exists()) {
      await _showNoLocalBackupsError();
      return;
    }

    final selectedEntry = entry;
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(selectedEntry.createdAt);

    if (!mounted) return;
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            l10n.settingsRestoreLocalTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            l10n.settingsRestoreLocalBody(
              formattedDate,
              selectedEntry.fileName,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                try {
                  await BackupService.restoreFromLocalBackupFile(
                    ref,
                    selectedEntry.file,
                  );
                  await _loadBackupSettings();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.settingsLocalRestoredSnackbar),
                      backgroundColor: const Color(0xFF0D9488),
                    ),
                  );
                } catch (e, st) {
                  if (!mounted) return;
                  await AppErrorModal.showFromException(
                    context,
                    e,
                    st,
                    origin: AppErrorOrigin.settings,
                    fallbackCode: AppErrorCode.bkp207,
                    onRetry: () => _handleRestoreLocalBackup(selectedEntry),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.settingsRestoreAction),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleChooseLocalBackup() async {
    final backups = await BackupService.getLocalBackups();
    if (backups.isEmpty) {
      await _showNoLocalBackupsError();
      return;
    }
    if (!mounted) return;

    final l10n = context.l10n;
    final selected = await showModalBottomSheet<LocalBackupEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.settingsChooseBackupSheetTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.settingsChooseBackupSheetSubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: backups.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final entry = backups[index];
                      final isLatest = index == 0;
                      final dateLabel = DateFormat(
                        'dd/MM/yyyy · HH:mm:ss',
                      ).format(entry.createdAt);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colors.isDark
                                ? const Color(0xFF4F46E5).withValues(alpha: 0.22)
                                : const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.restore_rounded,
                            color: colors.isDark
                                ? const Color(0xFF818CF8)
                                : const Color(0xFF4F46E5),
                            size: 20,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dateLabel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            if (isLatest)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  l10n.settingsLatestBackupBadge,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          entry.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: colors.textSecondary,
                        ),
                        onTap: () => Navigator.of(sheetCtx).pop(entry),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      await _handleRestoreLocalBackup(selected);
    }
  }

  Future<void> _handleExportJson() async {
    try {
      await BackupService.exportAndShareJson(ref);
    } catch (e, st) {
      if (mounted) {
        await AppErrorModal.showFromException(
          context,
          e,
          st,
          origin: AppErrorOrigin.settings,
          fallbackCode: AppErrorCode.bkp206,
          onRetry: _handleExportJson,
        );
      }
    }
  }

  Future<void> _handleImportJson() async {
    try {
      final result = await BackupService.pickJsonFile();
      if (result == null) return;

      final fileName = result['name'] as String? ?? 'archivo.json';
      final jsonStr = result['json'] as String;
      final data = result['data'] as Map<String, dynamic>;

      final subjectsCount = (data['subjects'] as List?)?.length ?? 0;
      final eventsCount = (data['academicEvents'] as List?)?.length ?? 0;
      final sessionsCount = (data['focusSessions'] as List?)?.length ?? 0;

      if (!mounted) return;
      final l10n = context.l10n;
      showDialog(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              l10n.settingsImportDialogTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsFileLabel(fileName),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Text(l10n.settingsDetectedContent),
                const SizedBox(height: 6),
                Text(l10n.settingsImportSubjectsCount(subjectsCount)),
                Text(l10n.settingsImportEventsCount(eventsCount)),
                Text(l10n.settingsImportSessionsCount(sessionsCount)),
                const SizedBox(height: 14),
                Text(
                  l10n.settingsImportConfirmPrompt,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.commonCancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  try {
                    await BackupService.restoreFromJsonString(ref, jsonStr);
                    await _loadBackupSettings();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.settingsImportedSnackbar(fileName)),
                        backgroundColor: const Color(0xFF0D9488),
                      ),
                    );
                  } catch (e, st) {
                    if (!mounted) return;
                    await AppErrorModal.showFromException(
                      context,
                      e,
                      st,
                      origin: AppErrorOrigin.settings,
                      fallbackCode: AppErrorCode.bkp207,
                      onRetry: _handleImportJson,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.settingsImportBtn),
              ),
            ],
          );
        },
      );
    } catch (e, st) {
      if (mounted) {
        await AppErrorModal.showFromException(
          context,
          e,
          st,
          origin: AppErrorOrigin.settings,
          fallbackCode: AppErrorCode.bkp201,
          onRetry: _handleImportJson,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDebugUnlocked = ref.watch(isDebugModeUnlockedProvider);

    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/pomodoro'),
        ),
        title: Text(l10n.commonSettings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Sección: Metas y Estadísticas
              _buildSectionHeader(
                Icons.flag_rounded,
                l10n.settingsGoalsSection,
                AppColors.primary,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsDailyGoalTitle,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.settingsDailyGoalSub,
                                style: TextStyle(fontSize: 11, color: colors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildStepper(
                          value: '${settings.dailyGoalHours} h',
                          onDecrement: () {
                            if (settings.dailyGoalHours > 1) {
                              notifier.updateSettings(settings.copyWith(dailyGoalHours: settings.dailyGoalHours - 1));
                            }
                          },
                          onIncrement: () {
                            if (settings.dailyGoalHours < 24) {
                              notifier.updateSettings(settings.copyWith(dailyGoalHours: settings.dailyGoalHours + 1));
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsWeeklyDaysTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.settingsWeeklyDaysSub,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildStepper(
                          value: l10n.statsDaysCount(settings.weeklyGoalDays),
                          onDecrement: () {
                            if (settings.weeklyGoalDays > 1) {
                              notifier.updateSettings(
                                settings.copyWith(
                                  weeklyGoalDays: settings.weeklyGoalDays - 1,
                                ),
                              );
                            }
                          },
                          onIncrement: () {
                            if (settings.weeklyGoalDays < 7) {
                              notifier.updateSettings(
                                settings.copyWith(
                                  weeklyGoalDays: settings.weeklyGoalDays + 1,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.insights_rounded,
                            size: 16,
                            color: AppColors.primaryAdaptive(colors.isDark),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: colors.textSecondary,
                                  height: 1.3,
                                ),
                                children: [
                                  TextSpan(
                                    text: l10n.settingsWeeklyRefPrefix,
                                  ),
                                  TextSpan(
                                    text: l10n.settingsWeeklyRefValue(
                                      settings.dailyGoalHours *
                                          settings.weeklyGoalDays,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: l10n.settingsWeeklyRefFormula(
                                      settings.dailyGoalHours,
                                      settings.weeklyGoalDays,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 24),
                    _buildSettingSwitchRow(
                      title: l10n.settingsSubjectWeeklyGoalTitle,
                      subtitle: l10n.settingsSubjectWeeklyGoalSub,
                      value: settings.enableSubjectWeeklyGoal,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(enableSubjectWeeklyGoal: val),
                        );
                      },
                    ),
                    const Divider(height: 24),
                    _buildSettingSwitchRow(
                      title: l10n.settingsPercentageStatsTitle,
                      subtitle: l10n.settingsPercentageStatsSub,
                      value: settings.usePercentageStats,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(usePercentageStats: val),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Temporizador de Enfoque
              _buildSectionHeader(
                Icons.timer_outlined,
                l10n.settingsTimerSection,
                AppColors.primary,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _buildSettingStepperRow(
                      title: l10n.quickSettingsFocusTitle,
                      subtitle: l10n.settingsFocusSub,
                      value: l10n.commonMinutesShort(settings.focusMinutes),
                      onDecrement: () {
                        if (settings.focusMinutes > 5) {
                          notifier.updateSettings(settings.copyWith(focusMinutes: settings.focusMinutes - 5));
                        }
                      },
                      onIncrement: () {
                        if (settings.focusMinutes < 180) {
                          notifier.updateSettings(settings.copyWith(focusMinutes: settings.focusMinutes + 5));
                        }
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingStepperRow(
                      title: l10n.quickSettingsShortBreakTitle,
                      subtitle: l10n.settingsShortBreakSub,
                      value:
                          l10n.commonMinutesShort(settings.shortBreakMinutes),
                      onDecrement: () {
                        if (settings.shortBreakMinutes > 1) {
                          notifier.updateSettings(settings.copyWith(shortBreakMinutes: settings.shortBreakMinutes - 1));
                        }
                      },
                      onIncrement: () {
                        if (settings.shortBreakMinutes < 60) {
                          notifier.updateSettings(settings.copyWith(shortBreakMinutes: settings.shortBreakMinutes + 1));
                        }
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingStepperRow(
                      title: l10n.quickSettingsLongBreakTitle,
                      subtitle: l10n.settingsLongBreakSub,
                      value: l10n.commonMinutesShort(settings.longBreakMinutes),
                      onDecrement: () {
                        if (settings.longBreakMinutes > 5) {
                          notifier.updateSettings(settings.copyWith(longBreakMinutes: settings.longBreakMinutes - 5));
                        }
                      },
                      onIncrement: () {
                        if (settings.longBreakMinutes < 120) {
                          notifier.updateSettings(settings.copyWith(longBreakMinutes: settings.longBreakMinutes + 5));
                        }
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingStepperRow(
                      title: l10n.quickSettingsCyclesTitle,
                      subtitle: l10n.settingsCyclesSub,
                      value: '${settings.cyclesBeforeLongBreak}',
                      onDecrement: () {
                        if (settings.cyclesBeforeLongBreak > 1) {
                          notifier.updateSettings(settings.copyWith(cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak - 1));
                        }
                      },
                      onIncrement: () {
                        if (settings.cyclesBeforeLongBreak < 16) {
                          notifier.updateSettings(settings.copyWith(cyclesBeforeLongBreak: settings.cyclesBeforeLongBreak + 1));
                        }
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingSwitchRow(
                      title: l10n.quickSettingsAutoBreaksTitle,
                      subtitle: l10n.settingsAutoBreaksSub,
                      value: settings.autoStartBreaks,
                      onChanged: (val) {
                        notifier.updateSettings(settings.copyWith(autoStartBreaks: val));
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingSwitchRow(
                      title: l10n.settingsAutoFocusTitle,
                      subtitle: l10n.settingsAutoFocusSub,
                      value: settings.autoStartFocus,
                      onChanged: (val) {
                        notifier.updateSettings(settings.copyWith(autoStartFocus: val));
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingSwitchRow(
                      title: l10n.settingsKeepAwakeTitle,
                      subtitle: l10n.settingsKeepAwakeSub,
                      value: settings.preventScreenLock,
                      onChanged: (val) {
                        notifier.updateSettings(settings.copyWith(preventScreenLock: val));
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Sonidos y Notificaciones
              _buildSectionHeader(
                Icons.volume_up_rounded,
                l10n.settingsSoundsSection,
                const Color(0xFF4F46E5),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAlarmSoundSelector(
                      alarmId: 'focus_alarm',
                      title: l10n.settingsCompletionAlarm,
                      currentSound: settings.completionSound,
                      onSelectSound: (sound) {
                        notifier.updateSettings(
                          settings.copyWith(completionSound: sound),
                        );
                      },
                      onPickCustom: () => _pickCustomAlarmSound(
                        settings,
                        notifier,
                        isBreakAlarm: false,
                      ),
                    ),
                    const Divider(height: 28),
                    _buildAlarmSoundSelector(
                      alarmId: 'break_alarm',
                      title: l10n.settingsBreakCompletionAlarm,
                      currentSound: settings.breakCompletionSound,
                      onSelectSound: (sound) {
                        notifier.updateSettings(
                          settings.copyWith(breakCompletionSound: sound),
                        );
                      },
                      onPickCustom: () => _pickCustomAlarmSound(
                        settings,
                        notifier,
                        isBreakAlarm: true,
                      ),
                    ),
                    const Divider(height: 28),
                    _buildSettingSwitchRow(
                      title: l10n.settingsMuteLocalCastTitle,
                      subtitle: l10n.settingsMuteLocalCastSub,
                      value: settings.muteMobileSoundsDuringLocalCast,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(
                            muteMobileSoundsDuringLocalCast: val,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 24),
                    _buildSettingSwitchRow(
                      title: l10n.settingsLiveNotifTitle,
                      subtitle: l10n.settingsLiveNotifSub,
                      value: settings.persistentPomodoroNotification,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(
                            persistentPomodoroNotification: val,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 24),
                    _buildSettingSwitchRow(
                      title: l10n.settingsUnattendedTitle,
                      subtitle: l10n.settingsUnattendedSub,
                      value: settings.notifyUnattendedSubjects,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(notifyUnattendedSubjects: val),
                        );
                      },
                    ),
                    if (settings.notifyUnattendedSubjects) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [3, 5, 7, 12].map((days) {
                          final isSelected = settings.unattendedDaysThreshold == days;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ElevatedButton(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  notifier.updateSettings(settings.copyWith(unattendedDaysThreshold: days));
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isSelected
                                      ? AppColors.primary
                                      : colors.surfaceVariant,
                                  foregroundColor: isSelected
                                      ? Colors.white
                                      : colors.textPrimary,
                                  minimumSize: const Size(0, 38),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                child: Text(
                                  l10n.statsDaysCount(days),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const Divider(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsPriorityNoticeTitle,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.settingsPriorityNoticeSub,
                                style: TextStyle(fontSize: 11, color: colors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStepper(
                          value: '${settings.priorityEventNoticeDays} d',
                          onDecrement: () {
                            if (settings.priorityEventNoticeDays > 1) {
                              notifier.updateSettings(settings.copyWith(
                                priorityEventNoticeDays: settings.priorityEventNoticeDays - 1,
                              ));
                            }
                          },
                          onIncrement: () {
                            if (settings.priorityEventNoticeDays < 14) {
                              notifier.updateSettings(settings.copyWith(
                                priorityEventNoticeDays: settings.priorityEventNoticeDays + 1,
                              ));
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [1, 2, 3, 5, 7].map((days) {
                        final isSelected = settings.priorityEventNoticeDays == days;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                notifier.updateSettings(settings.copyWith(priorityEventNoticeDays: days));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isSelected
                                    ? AppColors.primary
                                    : colors.surfaceVariant,
                                foregroundColor: isSelected
                                    ? Colors.white
                                    : colors.textPrimary,
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              child: Text(
                                l10n.statsDaysCount(days),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Divider(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsReminderHourTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.settingsReminderHourSub,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _handleSelectReminderHour(settings, notifier),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppColors.primaryAdaptive(colors.isDark),
                          ),
                          label: Text(
                            _formatReminderHour(
                              settings.reminderNotificationHour,
                              settings.use24HourFormat,
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Gestión Académica y Fin de Curso
              _buildSectionHeader(
                Icons.school_rounded,
                l10n.settingsAcademicSection,
                const Color(0xFF4F46E5),
              ),
              const SizedBox(height: 12),
              Material(
                color: colors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colors.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF4F46E5).withValues(alpha: 0.22)
                              : const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.fact_check_rounded,
                          color: colors.isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        l10n.settingsCourseClosureTitle,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        l10n.settingsCourseClosureSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: colors.textSecondary),
                      onTap: () => context.push('/course-closure'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Copias de Seguridad y Almacenamiento
              _buildSectionHeader(
                Icons.backup_rounded,
                l10n.settingsBackupSection,
                const Color(0xFF0F766E),
              ),
              const SizedBox(height: 12),
              Material(
                color: colors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colors.border),
                ),
                child: Column(
                  children: [
                    // --- 1. COPIA AUTOMÁTICA PERIÓDICA ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: colors.isDark
                                            ? const Color(0xFF0D9488).withValues(alpha: 0.22)
                                            : const Color(0xFFE6FFFA),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.sync_rounded,
                                        color: colors.isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.settingsAutoBackupTitle,
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            _autoBackupEnabled
                                                ? l10n.settingsAutoBackupOnSub(
                                                    _autoBackupDays,
                                                  )
                                                : l10n.settingsAutoBackupOffSub,
                                            style: TextStyle(fontSize: 11, color: colors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Switch(
                                value: _autoBackupEnabled,
                                activeThumbColor: Colors.white,
                                activeTrackColor: AppColors.primary,
                                onChanged: (val) async {
                                  await BackupService.setAutoBackupEnabled(val);
                                  setState(() => _autoBackupEnabled = val);
                                },
                              ),
                            ],
                          ),
                          if (_autoBackupEnabled) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: colors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.settingsBackupFreqTitle,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          _lastAutoBackupDate != null
                                              ? l10n.settingsLastBackupDate(
                                                  DateFormat('dd/MM/yyyy HH:mm')
                                                      .format(
                                                    _lastAutoBackupDate!,
                                                  ),
                                                )
                                              : l10n.settingsFirstBackupPending,
                                          style: TextStyle(fontSize: 10, color: colors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildStepper(
                                    value: '$_autoBackupDays d',
                                    onDecrement: () async {
                                      if (_autoBackupDays > 5) {
                                        final newDays = _autoBackupDays - 5;
                                        await BackupService.setAutoBackupDays(newDays);
                                        setState(() => _autoBackupDays = newDays);
                                      }
                                    },
                                    onIncrement: () async {
                                      if (_autoBackupDays < 90) {
                                        final newDays = _autoBackupDays + 5;
                                        await BackupService.setAutoBackupDays(newDays);
                                        setState(() => _autoBackupDays = newDays);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // --- 2. COPIA DE SEGURIDAD LOCAL (MANTENIDA) ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF16A34A).withValues(alpha: 0.22)
                              : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.save_rounded,
                          color: colors.isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsCreateLocalBackup,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        _localBackups.isNotEmpty
                            ? l10n.settingsSnapshotSavedCount(_localBackups.length)
                            : l10n.settingsCreateLocalBackupSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleCreateLocalBackup,
                    ),

                    const Divider(height: 1),

                    // --- 3. RESTAURAR ÚLTIMA COPIA LOCAL ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF4F46E5).withValues(alpha: 0.22)
                              : const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.settings_backup_restore_rounded,
                          color: colors.isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsRestoreLocalTile,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        l10n.settingsRestoreLocalSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: () => _handleRestoreLocalBackup(),
                    ),

                    const Divider(height: 1),

                    // --- 3b. ELEGIR COPIA LOCAL PARA RESTAURAR ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF0284C7).withValues(alpha: 0.22)
                              : const Color(0xFFF0F9FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.history_rounded,
                          color: colors.isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsChooseBackupTile,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        _localBackups.isNotEmpty
                            ? l10n.settingsChooseBackupSub(_localBackups.length)
                            : l10n.settingsChooseBackupEmptySub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleChooseLocalBackup,
                    ),

                    const Divider(height: 1),

                    // --- 4. EXPORTAR DATOS A JSON (.JSON) CON SHARE ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF9333EA).withValues(alpha: 0.22)
                              : const Color(0xFFFAF5FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.file_download_outlined,
                          color: colors.isDark ? const Color(0xFFC084FC) : const Color(0xFF9333EA),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsExportJsonTile,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        l10n.settingsExportJsonSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleExportJson,
                    ),

                    const Divider(height: 1),

                    // --- 6. IMPORTAR DATOS DESDE JSON (.JSON) ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark ? const Color(0xFFF59E0B).withValues(alpha: 0.18) : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.file_upload_outlined,
                          color: colors.isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsImportJsonTile,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        l10n.settingsImportJsonSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleImportJson,
                    ),

                    const Divider(height: 1),

                    // --- 7. BORRAR TODOS LOS DATOS LOCALES ---
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark ? const Color(0xFFEF4444).withValues(alpha: 0.18) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.delete_forever_rounded,
                          color: colors.isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.settingsDeleteAllTile,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        l10n.settingsDeleteAllSub,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: () => _confirmResetAll(context, ref),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Preferencias de Sistema
              _buildSectionHeader(
                Icons.tune_rounded,
                l10n.settingsSystemPrefsSection,
                colors.textPrimary,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _buildAdaptiveChoiceRow(
                      title: l10n.settingsThemeTitle,
                      subtitle: l10n.settingsThemeSub,
                      stackBelowWidth: 400,
                      options: AppThemePreference.values
                          .map(
                            (pref) => (
                              label: pref.localizedName(l10n),
                              isSelected: settings.themePreference == pref,
                              onTap: () => notifier.updateSettings(
                                settings.copyWith(themePreference: pref),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const Divider(height: 24),
                    _buildAdaptiveChoiceRow(
                      title: l10n.settingsLanguageTitle,
                      subtitle: l10n.settingsLanguageSub,
                      stackBelowWidth: 420,
                      options: AppLanguagePreference.values
                          .map(
                            (pref) => (
                              label: pref.localizedName(l10n),
                              isSelected: settings.languagePreference == pref,
                              onTap: () =>
                                  notifier.setLanguagePreference(pref),
                            ),
                          )
                          .toList(),
                    ),
                    const Divider(height: 24),
                    _buildAdaptiveChoiceRow(
                      title: l10n.settingsTimeFormatTitle,
                      subtitle: l10n.settingsTimeFormatSub,
                      stackBelowWidth: 300,
                      options: [
                        (
                          label: l10n.settingsTime24h,
                          isSelected: settings.use24HourFormat,
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(use24HourFormat: true),
                          ),
                        ),
                        (
                          label: l10n.settingsTime12h,
                          isSelected: !settings.use24HourFormat,
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(use24HourFormat: false),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildAdaptiveChoiceRow(
                      title: l10n.settingsWeekStartTitle,
                      subtitle: l10n.settingsWeekStartSub,
                      stackBelowWidth: 340,
                      options: [
                        (
                          label: l10n.settingsMonday,
                          isSelected:
                              settings.weekStartDay.toLowerCase() != 'domingo',
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(weekStartDay: 'Lunes'),
                          ),
                        ),
                        (
                          label: l10n.settingsSunday,
                          isSelected:
                              settings.weekStartDay.toLowerCase() == 'domingo',
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(weekStartDay: 'Domingo'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Botón para restablecer ajustes predeterminados
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmResetDefaults(context, ref),
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: Text(
                    l10n.settingsResetDefaultsBtn,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Diagnóstico y Soporte (Códigos de error para Testers)
              _buildDiagnosticSupportSection(context, ref),

              if (isDebugUnlocked) ...[
                const SizedBox(height: 24),
                _buildDebugDemoSection(context, ref, isDebugUnlocked),
              ],

              const SizedBox(height: 24),

              // Privacidad y almacenamiento local
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? const Color(0xFF0D2924)
                      : const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.isDark
                        ? const Color(0xFF115E59)
                        : const Color(0xFF99F6E4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: colors.isDark
                                    ? const Color(0xFF2DD4BF)
                                    : const Color(0xFF0F766E),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.settingsPrivacyTitle,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: colors.isDark
                                        ? const Color(0xFF5EEAD4)
                                        : const Color(0xFF134E4A),
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppChip(
                          label: l10n.settingsPrivacyBadge,
                          variant: AppChipVariant.teal,
                          customBackgroundColor: colors.isDark
                              ? const Color(0xFF115E59)
                              : const Color(0xFFCCFBF1),
                          customForegroundColor: colors.isDark
                              ? const Color(0xFF5EEAD4)
                              : const Color(0xFF115E59),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(20),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.settingsPrivacyBody,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.isDark
                            ? const Color(0xFFCCFBF1)
                            : const Color(0xFF115E59),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Información del desarrollador
              _buildDeveloperSection(context),

              const SizedBox(height: 24),

              // Agradecimientos especiales
              _buildSpecialThanksSection(context),

              const SizedBox(height: 20),

              // Footer con Versión
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: colors.isDark
                        ? colors.surfaceVariant
                        : const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'HAVE TO STUDY · v2.1.2',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: colors.isDark
                                ? const Color(0xFF818CF8)
                                : const Color(0xFF4F46E5),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildDeveloperSection(BuildContext context) {
    final l10n = context.l10n;
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.favorite_outline_rounded,
          l10n.settingsDevSection,
          accent,
        ),
        const SizedBox(height: 12),
        const SupportDeveloperCard(),
      ],
    );
  }

  Future<void> _launchSpecialThanksUrl(
    BuildContext context,
    String url,
  ) async {
    HapticFeedback.lightImpact();
    final uri = Uri.parse(url);
    var launched = false;
    try {
      launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }
    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.settingsSpecialThanksLinkCopied),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Widget _buildSpecialThanksSection(BuildContext context) {
    final l10n = context.l10n;
    final indigoAccent =
        colors.isDark ? AppColors.indigoOnDark : AppColors.indigo;
    const pescaleragPortfolioUrl = 'https://design.pescalerag.com/';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.auto_awesome_outlined,
          l10n.settingsSpecialThanksSection,
          indigoAccent,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.isDark
                          ? AppColors.indigo.withValues(alpha: 0.22)
                          : AppColors.indigoLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.palette_outlined,
                      color: indigoAccent,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pescalerag',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.settingsSpecialThanksPescaleragSub,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _launchSpecialThanksUrl(
                    context,
                    pescaleragPortfolioUrl,
                  ),
                  icon: Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: indigoAccent,
                  ),
                  label: Text(
                    l10n.settingsSpecialThanksPortfolioBtn,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: indigoAccent,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: indigoAccent.withValues(alpha: 0.45),
                    ),
                    backgroundColor: colors.isDark
                        ? AppColors.indigo.withValues(alpha: 0.10)
                        : AppColors.indigoLight.withValues(alpha: 0.45),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDebugDemoSection(
    BuildContext context,
    WidgetRef ref,
    bool isDebugUnlocked,
  ) {
    if (!isDebugUnlocked) return const SizedBox.shrink();
    final purpleAccent =
        colors.isDark ? AppColors.purpleOnDark : AppColors.purple;
    final tealAccent = AppColors.tealAdaptive(colors.isDark);
    final warningAccent = AppColors.warningAdaptive(colors.isDark);
    final primaryAccent = AppColors.primaryAdaptive(colors.isDark);
    final indigoAccent =
        colors.isDark ? AppColors.indigoOnDark : AppColors.indigo;

    final settings = ref.watch(settingsProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final activeSubjects = subjects.where((s) => s.isActive).toList();
    final sampleSubjectName = activeSubjects.isNotEmpty
        ? activeSubjects.first.name
        : 'Estructura de Datos';

    final l10n = context.l10n;
    void notifyTriggered(String label) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.settingsDebugTriggeredToast(label)),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.auto_fix_high_rounded,
          l10n.settingsDebugSection,
          purpleAccent,
        ),
        const SizedBox(height: 12),
        Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.isDark
                    ? AppColors.purple.withValues(alpha: 0.22)
                    : AppColors.purpleLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.science_outlined,
                color: purpleAccent,
                size: 20,
              ),
            ),
            title: Text(
              l10n.settingsLoadDemoTitle,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              l10n.settingsLoadDemoSub,
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colors.textSecondary,
            ),
            onTap: () async {
              HapticFeedback.lightImpact();
              final selectedLang = await showDialog<String>(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Text(
                    l10n.settingsLoadDemoTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.settingsLoadDemoLanguageBody),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(dialogCtx, 'es'),
                              child: Text(l10n.langSpanish),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(dialogCtx, 'en'),
                              child: Text(l10n.langEnglish),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: Text(l10n.commonCancel),
                    ),
                  ],
                ),
              );
              if (selectedLang == null || !context.mounted) return;
              await DemoDataSeeder.seedAndReload(
                ref,
                languageCode: selectedLang,
              );
              await _loadBackupSettings();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.settingsDemoLoadedSnackbar),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDebugAlertTile(
                icon: Icons.check_circle_outline_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: l10n.settingsDebugPomoFocusTitle,
                subtitle: l10n.settingsDebugPomoFocusSub(
                  AudioFeedbackService.isCustomSound(settings.completionSound)
                      ? AudioFeedbackService.customFileName(
                          settings.completionSound,
                        )
                      : (settings.completionSound == 'Campana zen'
                          ? l10n.settingsSoundZen
                          : (settings.completionSound == 'Cuenco tibetano'
                              ? l10n.settingsSoundBowl
                              : l10n.settingsSoundSoft)),
                  sampleSubjectName,
                ),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await AudioFeedbackService()
                      .playCompletionAlert(settings.completionSound);
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.focus,
                    subjectName: sampleSubjectName,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugPomoFocusTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.coffee_outlined,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: l10n.settingsDebugShortBreakTitle,
                subtitle: l10n.settingsDebugShortBreakSub,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await AudioFeedbackService()
                      .playCompletionAlert(settings.breakCompletionSound);
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.shortBreak,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugShortBreakTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.self_improvement_rounded,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: l10n.settingsDebugLongBreakTitle,
                subtitle: l10n.settingsDebugLongBreakSub,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await AudioFeedbackService()
                      .playCompletionAlert(settings.breakCompletionSound);
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.longBreak,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugLongBreakTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.timelapse_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: l10n.settingsDebugCountdownTitle,
                subtitle: l10n.settingsDebugCountdownSub,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await ref
                      .read(pomodoroProvider.notifier)
                      .debugStartCountdownAtSeconds(
                        seconds: 5,
                        phase: PomodoroPhase.focus,
                      );
                  if (!context.mounted) return;
                  context.push('/session');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.free_breakfast_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: l10n.settingsDebugShortBreakCountdownTitle,
                subtitle: l10n.settingsDebugBreakCountdownSub,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await ref
                      .read(pomodoroProvider.notifier)
                      .debugStartCountdownAtSeconds(
                        seconds: 5,
                        phase: PomodoroPhase.shortBreak,
                      );
                  if (!context.mounted) return;
                  context.push('/session');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.weekend_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: l10n.settingsDebugLongBreakCountdownTitle,
                subtitle: l10n.settingsDebugBreakCountdownSub,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await ref
                      .read(pomodoroProvider.notifier)
                      .debugStartCountdownAtSeconds(
                        seconds: 5,
                        phase: PomodoroPhase.longBreak,
                      );
                  if (!context.mounted) return;
                  context.push('/session');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.notifications_paused_outlined,
                accent: warningAccent,
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: l10n.settingsDebugUnattendedTitle,
                subtitle: l10n.settingsDebugUnattendedSub(
                  settings.unattendedDaysThreshold,
                  sampleSubjectName,
                ),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await NotificationService()
                      .debugTriggerUnattendedSubjectAlert(
                    subjectName: sampleSubjectName,
                    thresholdDays: settings.unattendedDaysThreshold,
                    hasPreviousSessions: true,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugUnattendedTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.bookmark_added_outlined,
                accent: warningAccent,
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: l10n.settingsDebugNoSessionTitle,
                subtitle: l10n.settingsDebugNoSessionSub(sampleSubjectName),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await NotificationService()
                      .debugTriggerUnattendedSubjectAlert(
                    subjectName: sampleSubjectName,
                    thresholdDays: settings.unattendedDaysThreshold,
                    hasPreviousSessions: false,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugNoSessionTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.priority_high_rounded,
                accent: indigoAccent,
                tint: colors.isDark
                    ? AppColors.indigo.withValues(alpha: 0.22)
                    : AppColors.indigoLight,
                title: l10n.settingsDebugPriorityTitle,
                subtitle: l10n.settingsDebugPrioritySub(
                  settings.priorityEventNoticeDays,
                ),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final realPriority = events
                      .where((e) => e.isPriority && !e.isCompleted)
                      .firstOrNull;
                  final sampleEvent = realPriority ??
                      AcademicEventModel(
                        id: 'debug-priority-preview',
                        subjectId: activeSubjects.firstOrNull?.id ?? 'debug-sub',
                        title: 'Examen Parcial: Grafos y Árboles',
                        type: EventType.exam,
                        dueAt: DateTime.now().add(
                          Duration(days: settings.priorityEventNoticeDays),
                        ),
                        hasDueTime: true,
                        isPriority: true,
                      );
                  final eventSubjectName = subjects
                          .where((s) => s.id == sampleEvent.subjectId)
                          .firstOrNull
                          ?.name ??
                      sampleSubjectName;
                  await NotificationService().debugTriggerPriorityEventAlert(
                    event: sampleEvent,
                    subjectName: eventSubjectName,
                    noticeDays: settings.priorityEventNoticeDays,
                    use24HourFormat: settings.use24HourFormat,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugPriorityTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.notifications_active_outlined,
                accent: AppColors.warningAdaptive(colors.isDark),
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: l10n.settingsDebugReminderTitle,
                subtitle: l10n.settingsDebugReminderSub,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final reminders = ref.read(remindersProvider);
                  final sampleReminder = reminders.firstOrNull ??
                      ReminderModel(
                        id: 'debug-reminder',
                        title: 'Repasar apuntes de laboratorio',
                        subjectId: subjects.firstOrNull?.id,
                        date: DateTime.now().add(const Duration(days: 1)),
                      );
                  final reminderSubject = sampleReminder.subjectId == null
                      ? null
                      : subjects
                          .where((s) => s.id == sampleReminder.subjectId)
                          .firstOrNull;
                  await NotificationService().debugTriggerReminderAlert(
                    reminder: sampleReminder,
                    subjectName: reminderSubject?.name,
                    subjectColorValue: reminderSubject?.colorValue,
                    isSameDay: false,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugReminderTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.today_rounded,
                accent: AppColors.warningAdaptive(colors.isDark),
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: l10n.settingsDebugReminderSameDayTitle,
                subtitle: l10n.settingsDebugReminderSameDaySub,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final reminders = ref.read(remindersProvider);
                  final sampleReminder = reminders.firstOrNull ??
                      ReminderModel(
                        id: 'debug-reminder',
                        title: 'Repasar apuntes de laboratorio',
                        subjectId: subjects.firstOrNull?.id,
                        date: DateTime.now(),
                      );
                  final reminderSubject = sampleReminder.subjectId == null
                      ? null
                      : subjects
                          .where((s) => s.id == sampleReminder.subjectId)
                          .firstOrNull;
                  await NotificationService().debugTriggerReminderAlert(
                    reminder: sampleReminder,
                    subjectName: reminderSubject?.name,
                    subjectColorValue: reminderSubject?.colorValue,
                    isSameDay: true,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered(l10n.settingsDebugReminderSameDayTitle);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.history_edu_rounded,
                accent: indigoAccent,
                tint: colors.isDark
                    ? AppColors.indigo.withValues(alpha: 0.22)
                    : AppColors.indigoLight,
                title: l10n.settingsDebugClosureTitle,
                subtitle: l10n.settingsDebugClosureSub,
                trailingIcon: Icons.open_in_new_rounded,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final hasExpired = subjects.any(
                    (s) => !s.isArchived && !s.isPassed && s.isExpired,
                  );
                  if (!hasExpired) {
                    final now = DateTime.now();
                    await ref.read(subjectsProvider.notifier).createSubject(
                          name: 'Asignatura Demo Vencida',
                          code: 'DBG-01',
                          iconKey: 'school',
                          colorValue: AppColors.indigo.toARGB32(),
                          startDate: now.subtract(const Duration(days: 120)),
                          endDate: now.subtract(const Duration(days: 2)),
                        );
                  }
                  if (!context.mounted) return;
                  context.push('/course-closure?onlyExpired=true');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.fast_forward_rounded,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: l10n.settingsDebugTimerJumpTitle,
                subtitle: l10n.settingsDebugTimerJumpSub,
                trailingIcon: Icons.tune_rounded,
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showDebugTimerJumpDialog(context, ref);
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.verified_user_rounded,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: l10n.settingsDebugAutoBackupToastTitle,
                subtitle: l10n.settingsDebugAutoBackupToastSub,
                trailingIcon: Icons.visibility_outlined,
                onTap: () {
                  HapticFeedback.lightImpact();
                  AppTopToast.showOnNavigator(
                    rootNavigatorKey,
                    title: l10n.autoBackupToastTitle,
                    subtitle: l10n.autoBackupToastSubtitle,
                  );
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.emoji_events_rounded,
                accent: AppColors.successAdaptive(colors.isDark),
                tint: colors.isDark
                    ? AppColors.success.withValues(alpha: 0.22)
                    : AppColors.successLight,
                title: l10n.settingsDebugGoalModalTitle,
                subtitle: l10n.settingsDebugGoalModalSub,
                trailingIcon: Icons.visibility_outlined,
                onTap: () {
                  HapticFeedback.lightImpact();
                  final allEvents = ref.read(academicEventsProvider);
                  final sampleEvent = allEvents
                          .where((e) => !e.isCompleted && e.hasGoal)
                          .firstOrNull ??
                      allEvents.firstOrNull;
                  final sampleSubject = sampleEvent != null
                      ? subjects
                          .where((s) => s.id == sampleEvent.subjectId)
                          .firstOrNull
                      : subjects.firstOrNull;
                  final targetMinutes =
                      (sampleEvent != null && sampleEvent.targetMinutes > 0)
                          ? sampleEvent.targetMinutes
                          : 120;
                  final previewPrompt = GoalAchievedPrompt(
                    eventId: sampleEvent?.id ?? 'debug-preview-event',
                    eventTitle: sampleEvent?.title ??
                        l10n.settingsDebugGoalModalSampleTitle,
                    eventType: sampleEvent?.type ?? EventType.assignment,
                    subjectId: sampleSubject?.id ?? 'debug-preview-subject',
                    targetMinutes: targetMinutes,
                    dedicatedSeconds: targetMinutes * 60 + 300,
                  );
                  showDialog<bool>(
                    context: context,
                    barrierDismissible: true,
                    builder: (_) => ActivityGoalAchievedDialog(
                      prompt: previewPrompt,
                      subjectName: sampleSubject?.name ??
                          l10n.settingsDebugGoalModalSampleSubject,
                      subjectColor:
                          sampleSubject?.displayColor(colors.isDark) ??
                              AppColors.primaryAdaptive(colors.isDark),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.error_outline_rounded,
                accent: AppColors.dangerAdaptive(colors.isDark),
                tint: colors.isDark
                    ? AppColors.danger.withValues(alpha: 0.22)
                    : AppColors.dangerLight,
                title: l10n.settingsDebugErrorModalTitle,
                subtitle: l10n.settingsDebugErrorModalSub,
                trailingIcon: Icons.visibility_outlined,
                onTap: () {
                  HapticFeedback.lightImpact();
                  final previewReport = AppErrorReport(
                    errorCode: AppErrorCode.ntf403,
                    origin: AppErrorOrigin.settings,
                    signature: 'DBG0',
                    exceptionType: 'DebugPreviewException',
                    location: 'settings_screen.dart:debug',
                    occurredAt: DateTime.now(),
                    route: '/settings',
                  );
                  AppErrorModal.show(context, previewReport);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDebugAlertTile({
    required IconData icon,
    required Color accent,
    required Color tint,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    IconData trailingIcon = Icons.play_arrow_rounded,
  }) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: accent, size: 19),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11, color: colors.textSecondary),
      ),
      trailing: Icon(trailingIcon, size: 19, color: accent),
      onTap: onTap,
    );
  }

  Future<void> _showDebugTimerJumpDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final result = await showDialog<({ActiveSessionMode mode, int seconds})>(
      context: context,
      builder: (_) => const _DebugTimerJumpDialog(),
    );
    if (result == null || !context.mounted) return;

    if (result.mode == ActiveSessionMode.pomodoro) {
      ref.read(pomodoroProvider.notifier).debugSetRemainingSeconds(
            result.seconds,
          );
    } else {
      ref.read(unboundedSessionProvider.notifier).debugSetElapsedSeconds(
            result.seconds,
          );
    }
    final modeLabel = result.mode == ActiveSessionMode.pomodoro
        ? l10n.sessionModePomodoro
        : l10n.sessionModeUnbounded;
    final timeLabel = result.seconds < 60
        ? '${result.seconds}s'
        : '${result.seconds ~/ 60}m';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$modeLabel → $timeLabel'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Widget _buildDiagnosticSupportSection(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(errorHistoryProvider);
    final reports =
        historyAsync.valueOrNull ?? ErrorReporterService().recentReports;
    final infoAccent = AppColors.infoAdaptive(colors.isDark);

    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.bug_report_outlined,
          l10n.settingsDiagnosticsSection,
          infoAccent,
        ),
        const SizedBox(height: 12),
        Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.isDark
                        ? AppColors.info.withValues(alpha: 0.20)
                        : AppColors.infoLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.rate_review_outlined,
                    color: infoAccent,
                    size: 20,
                  ),
                ),
                title: Text(
                  l10n.settingsFeedbackTileTitle,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    l10n.settingsFeedbackTileSub,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: colors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: colors.textSecondary,
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  FeedbackScreen.open(context);
                },
              ),
              const Divider(height: 1),
              if (reports.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? AppColors.teal.withValues(alpha: 0.20)
                              : AppColors.tealLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.verified_outlined,
                          color: AppColors.tealAdaptive(colors.isDark),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.settingsNoErrorsTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.settingsNoErrorsSub,
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.settingsTapReportHint,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          await ErrorReporterService().clearHistory();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: colors.textSecondary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                        child: Text(
                          l10n.settingsClearBtn,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...reports.take(5).map((report) {
                  final isWarn =
                      report.errorCode.severity == AppErrorSeverity.warning;
                  final itemColor = isWarn
                      ? AppColors.warningAdaptive(colors.isDark)
                      : AppColors.dangerAdaptive(colors.isDark);
                  return Column(
                    children: [
                      const Divider(height: 1),
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: Icon(
                          isWarn
                              ? Icons.warning_amber_rounded
                              : Icons.error_outline_rounded,
                          color: itemColor,
                          size: 20,
                        ),
                        title: Text(
                          report.fullCode,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${report.errorCode.localized(l10n).title} · ${DateFormat('dd/MM HH:mm').format(report.occurredAt.toLocal())}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        onTap: () => AppErrorModal.show(context, report),
                      ),
                    ],
                  );
                }),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepper({
    required String value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return AppStepper(
      valueLabel: value,
      onDecrement: onDecrement,
      onIncrement: onIncrement,
    );
  }

  Widget _buildSettingStepperRow({
    required String title,
    required String subtitle,
    required String value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.textPrimary)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 11, color: colors.textSecondary)),
            ],
          ),
        ),
        _buildStepper(value: value, onDecrement: onDecrement, onIncrement: onIncrement),
      ],
    );
  }

  Widget _buildAlarmSoundSelector({
    required String alarmId,
    required String title,
    required String currentSound,
    required ValueChanged<String> onSelectSound,
    required VoidCallback onPickCustom,
  }) {
    final l10n = context.l10n;
    final isCustom = AudioFeedbackService.isCustomSound(currentSound);
    final customName = AudioFeedbackService.customFileName(currentSound);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<String?>(
              valueListenable: AudioFeedbackService().activeSoundNotifier,
              builder: (context, activeSound, _) {
                final isPlaying = activeSound == alarmId;
                return AppChip(
                  label: isPlaying
                      ? l10n.settingsStopSound
                      : l10n.settingsTestSound,
                  icon: isPlaying
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  variant:
                      isPlaying ? AppChipVariant.error : AppChipVariant.primary,
                  iconSize: 16,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (isPlaying) {
                      AudioFeedbackService().stop();
                    } else {
                      AudioFeedbackService()
                          .playTone(currentSound, sourceId: alarmId);
                    }
                  },
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  borderRadius: BorderRadius.circular(12),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: ['Campana zen', 'Cuenco tibetano', 'Tono suave'].map((sound) {
            final isSelected = currentSound == sound;
            final soundLabel = sound == 'Campana zen'
                ? l10n.settingsSoundZen
                : (sound == 'Cuenco tibetano'
                    ? l10n.settingsSoundBowl
                    : l10n.settingsSoundSoft);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onSelectSound(sound);
                    AudioFeedbackService().playTone(sound, sourceId: alarmId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSelected ? AppColors.primary : colors.surfaceVariant,
                    foregroundColor:
                        isSelected ? Colors.white : colors.textPrimary,
                    minimumSize: const Size(0, 40),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text(
                    soundLabel,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onPickCustom,
            icon: Icon(
              isCustom ? Icons.music_note_rounded : Icons.audio_file_outlined,
              size: 18,
              color: isCustom
                  ? Colors.white
                  : AppColors.primaryAdaptive(colors.isDark),
            ),
            label: Text(
              isCustom
                  ? l10n.settingsSoundCustomSelected(customName)
                  : l10n.settingsSoundCustomBtn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: isCustom ? AppColors.primary : null,
              foregroundColor: isCustom ? Colors.white : colors.textPrimary,
              side: BorderSide(
                color: isCustom ? AppColors.primary : colors.border,
              ),
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickCustomAlarmSound(
    PomodoroSettingsModel settings,
    SettingsNotifier notifier, {
    required bool isBreakAlarm,
  }) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.audio,
      );
      final pickedPath = result.firstOrNull?.path;
      if (pickedPath == null || !mounted) return;

      final duration =
          await AudioFeedbackService().getAudioDuration(pickedPath);
      if (!mounted) return;

      int? startMs;
      int? endMs;
      bool cameFromTrimmer = false;
      if (duration != null &&
          duration > AudioFeedbackService.customSoundTrimThreshold) {
        final segment =
            await Navigator.of(context).push<({int startMs, int endMs})>(
          MaterialPageRoute(
            builder: (_) => AudioSegmentPickerScreen(
              filePath: pickedPath,
              fileName: p.basename(pickedPath),
              totalDuration: duration,
            ),
          ),
        );
        if (segment == null || !mounted) return;
        startMs = segment.startMs;
        endMs = segment.endMs;
        cameFromTrimmer = true;
      }

      final appDir = await getApplicationDocumentsDirectory();
      final subFolder = isBreakAlarm ? 'break' : 'focus';
      final soundsDir =
          Directory(p.join(appDir.path, 'custom_sounds', subFolder));
      if (await soundsDir.exists()) {
        await for (final entity in soundsDir.list()) {
          if (entity is File) {
            try {
              await entity.delete();
            } catch (_) {}
          }
        }
      } else {
        await soundsDir.create(recursive: true);
      }

      final destFile = File(p.join(soundsDir.path, p.basename(pickedPath)));
      await File(pickedPath).copy(destFile.path);
      final customValue = AudioFeedbackService.encodeCustomSound(
        destFile.path,
        startMs: startMs,
        endMs: endMs,
      );
      await notifier.updateSettings(
        isBreakAlarm
            ? settings.copyWith(breakCompletionSound: customValue)
            : settings.copyWith(completionSound: customValue),
      );
      if (!cameFromTrimmer) {
        await AudioFeedbackService().playTone(
          customValue,
          sourceId: isBreakAlarm ? 'break_alarm' : 'focus_alarm',
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.settingsSoundInvalid),
            duration: const Duration(seconds: 3),
          ),
        );
    }
  }

  Widget _buildSettingSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.textPrimary)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 11, color: colors.textSecondary)),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primary,
          onChanged: (val) {
            HapticFeedback.lightImpact();
            onChanged(val);
          },
        ),
      ],
    );
  }

  Widget _buildAdaptiveChoiceRow({
    required String title,
    required String subtitle,
    required List<({String label, bool isSelected, VoidCallback onTap})> options,
    required double stackBelowWidth,
  }) {
    Widget buildSelector({required bool expandItems}) {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: expandItems ? MainAxisSize.max : MainAxisSize.min,
          children: options.map((opt) {
            final pill = GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                opt.onTap();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: opt.isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  opt.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                        opt.isSelected ? FontWeight.bold : FontWeight.w500,
                    color: opt.isSelected ? Colors.white : colors.textPrimary,
                  ),
                ),
              ),
            );
            return expandItems ? Expanded(child: pill) : pill;
          }).toList(),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < stackBelowWidth;
        final labelBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
          ],
        );

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelBlock,
              const SizedBox(height: 10),
              buildSelector(expandItems: true),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: labelBlock),
            const SizedBox(width: 12),
            buildSelector(expandItems: false),
          ],
        );
      },
    );
  }

  void _confirmResetDefaults(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            l10n.settingsResetDefaultsTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(l10n.settingsResetDefaultsBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonCancel),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(settingsProvider.notifier).resetToDefaults();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.settingsResetSnackbar),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.settingsResetAction),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetAll(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            l10n.settingsDeleteAllDialogTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(l10n.settingsDeleteAllDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(l10n.commonCancel),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogCtx);
                try {
                  // 1. Limpiar completamente la base de datos y notificaciones activas
                  await ref
                      .read(notificationServiceProvider)
                      .cancelAllNotifications();
                  await ref.read(appDatabaseProvider).clearAllData();

                  // 2. Eliminar marcas de Onboarding y preferencias guardadas
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  await ErrorReporterService().clearHistory();

                  // 3. Recargar notifiers para reflejar el estado limpio
                  await ref.read(subjectsProvider.notifier).reload();
                  await ref.read(academicEventsProvider.notifier).reload();
                  await ref.read(remindersProvider.notifier).reload();
                  await ref.read(focusSessionsProvider.notifier).reload();
                  await ref.read(settingsProvider.notifier).reload();
                  await ref.read(profileProvider.notifier).reload();
                  await ref.read(pomodoroProvider.notifier).reload();
                  ref.read(unboundedSessionProvider.notifier).reset();

                  // 4. Redirigir a la pantalla que sale al abrir por primera vez la app
                  if (context.mounted) {
                    context.go('/splash');
                  }
                } catch (e, st) {
                  if (context.mounted) {
                    await AppErrorModal.showFromException(
                      context,
                      e,
                      st,
                      origin: AppErrorOrigin.settings,
                      fallbackCode: AppErrorCode.db105,
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
              child: Text(l10n.settingsDeleteAllBtn),
            ),
          ],
        );
      },
    );
  }
}

class _DebugTimerJumpDialog extends ConsumerStatefulWidget {
  const _DebugTimerJumpDialog();

  @override
  ConsumerState<_DebugTimerJumpDialog> createState() =>
      _DebugTimerJumpDialogState();
}

class _DebugTimerJumpDialogState extends ConsumerState<_DebugTimerJumpDialog> {
  late ActiveSessionMode _selectedMode;
  late final TextEditingController _minutesController;

  @override
  void initState() {
    super.initState();
    _selectedMode = ref.read(unboundedSessionProvider).selectedMode;
    final initialMinutes = _selectedMode == ActiveSessionMode.pomodoro
        ? (ref.read(pomodoroProvider).remainingSeconds / 60).ceil().clamp(1, 1440)
        : (ref.read(unboundedSessionProvider).elapsedSeconds ~/ 60)
            .clamp(0, 1440);
    _minutesController = TextEditingController(
      text: initialMinutes.toString(),
    );
  }

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isPomodoro = _selectedMode == ActiveSessionMode.pomodoro;
    final accent = isPomodoro
        ? AppColors.primaryAdaptive(colors.isDark)
        : (colors.isDark ? AppColors.infoOnDark : AppColors.info);
    final presets = isPomodoro
        ? const <({String label, int seconds})>[
            (label: '0:05', seconds: 5),
            (label: '1m', seconds: 60),
            (label: '5m', seconds: 300),
            (label: '10m', seconds: 600),
            (label: '25m', seconds: 1500),
          ]
        : const <({String label, int seconds})>[
            (label: '1m', seconds: 60),
            (label: '25m', seconds: 1500),
            (label: '60m', seconds: 3600),
            (label: '120m', seconds: 7200),
          ];

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      title: Text(
        l10n.settingsDebugTimerJumpTitle,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        l10n.sessionModePomodoro,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isPomodoro ? Colors.white : colors.textPrimary,
                        ),
                      ),
                    ),
                    selected: isPomodoro,
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    backgroundColor: colors.surfaceVariant,
                    side: BorderSide(
                      color: isPomodoro ? AppColors.primary : colors.border,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedMode = ActiveSessionMode.pomodoro;
                        final mins =
                            (ref.read(pomodoroProvider).remainingSeconds / 60)
                                .ceil()
                                .clamp(1, 1440);
                        _minutesController.text = mins.toString();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        l10n.sessionModeUnbounded,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color:
                              !isPomodoro ? Colors.white : colors.textPrimary,
                        ),
                      ),
                    ),
                    selected: !isPomodoro,
                    showCheckmark: false,
                    selectedColor: AppColors.info,
                    backgroundColor: colors.surfaceVariant,
                    side: BorderSide(
                      color: !isPomodoro ? AppColors.info : colors.border,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedMode = ActiveSessionMode.unbounded;
                        final mins = (ref
                                    .read(unboundedSessionProvider)
                                    .elapsedSeconds ~/
                                60)
                            .clamp(0, 1440);
                        _minutesController.text = mins.toString();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isPomodoro
                  ? l10n.settingsDebugTimerJumpPomodoroHint
                  : l10n.settingsDebugTimerJumpUnboundedHint,
              style: TextStyle(
                fontSize: 12,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _minutesController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: l10n.settingsDebugTimerJumpMinutesLabel,
                suffixText: 'min',
                filled: true,
                fillColor: colors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final preset in presets)
                  ActionChip(
                    label: Text(
                      preset.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                        fontFeatures: const [
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    backgroundColor: colors.surfaceVariant,
                    side: BorderSide(color: colors.border),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      if (preset.seconds < 60) {
                        Navigator.of(context).pop((
                          mode: _selectedMode,
                          seconds: preset.seconds,
                        ));
                      } else {
                        setState(() {
                          _minutesController.text =
                              (preset.seconds ~/ 60).toString();
                        });
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          onPressed: () {
            final parsed = int.tryParse(_minutesController.text.trim()) ??
                (isPomodoro ? 1 : 0);
            final minAllowed = isPomodoro ? 1 : 0;
            final mins = parsed.clamp(minAllowed, 1440);
            Navigator.of(context).pop((
              mode: _selectedMode,
              seconds: mins * 60,
            ));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(l10n.settingsDebugTimerJumpApplyBtn),
        ),
      ],
    );
  }
}
