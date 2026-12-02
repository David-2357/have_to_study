import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/errors/app_error_models.dart';
import '../../../core/providers.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/audio_feedback_service.dart';
import '../../../core/services/error_reporter_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/demo/demo_data_seeder.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_error_modal.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/app_stepper.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../domain/settings_models.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  AppColorTheme get colors => context.colors;
  bool _autoBackupEnabled = true;
  int _autoBackupDays = 20;
  DateTime? _lastAutoBackupDate;
  File? _localBackupFile;
  bool _debugDelayedAlert = false;

  @override
  void initState() {
    super.initState();
    _loadBackupSettings();
  }

  Future<void> _loadBackupSettings() async {
    final enabled = await BackupService.isAutoBackupEnabled();
    final days = await BackupService.getAutoBackupDays();
    final lastDate = await BackupService.getLastAutoBackupDate();
    final file = await BackupService.getLocalBackupFile();
    if (mounted) {
      setState(() {
        _autoBackupEnabled = enabled;
        _autoBackupDays = days;
        _lastAutoBackupDate = lastDate;
        _localBackupFile = file;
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
            content: Text('Copia de seguridad local creada (${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}).'),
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

  Future<void> _handleRestoreLocalBackup() async {
    final file = _localBackupFile ?? await BackupService.getLocalBackupFile();
    if (file == null || !await file.exists()) {
      if (mounted) {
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
      return;
    }

    final lastModified = await file.lastModified();
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(lastModified);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Restaurar Copia Local', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('Se restaurarán los datos desde la última copia de seguridad local guardada:\n\n• Fecha: $formattedDate\n• Archivo: ${p.basename(file.path)}\n\n¿Deseas sobreescribir los datos actuales?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                try {
                  await BackupService.restoreFromLocalBackup(ref);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('¡Copia de seguridad local restaurada exitosamente!'),
                      backgroundColor: Color(0xFF0D9488),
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
                    onRetry: _handleRestoreLocalBackup,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Restaurar'),
            ),
          ],
        );
      },
    );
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
      showDialog(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Importar Archivo JSON', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Archivo: $fileName', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                const Text('Contenido detectado:'),
                const SizedBox(height: 6),
                Text('• $subjectsCount asignaturas'),
                Text('• $eventsCount actividades'),
                Text('• $sessionsCount sesiones de estudio'),
                const SizedBox(height: 14),
                Text(
                  '¿Deseas restaurar e importar estos datos en la aplicación?',
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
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
                        content: Text('¡Datos importados con éxito desde $fileName!'),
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
                child: const Text('Importar'),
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

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/pomodoro'),
        ),
        title: const Text('Ajustes'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Privacidad Soberana Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: colors.isDark
                      ? const LinearGradient(
                          colors: [Color(0xFF0D2924), Color(0xFF133630)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFE6FFFA), Color(0xFFF0FDF4)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: colors.isDark ? const Color(0xFF115E59) : const Color(0xFFB2F5EA),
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
                                Icons.shield_rounded,
                                color: colors.isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Privacidad Soberana',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: colors.isDark ? const Color(0xFF5EEAD4) : const Color(0xFF134E4A),
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const AppChip(
                          label: 'OFFLINE',
                          variant: AppChipVariant.teal,
                          customBackgroundColor: Color(0xFF2DD4BF),
                          customForegroundColor: Color(0xFF134E4A),
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          textStyle: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tus notas, estadísticas y sesiones se guardan únicamente en el almacenamiento interno de este dispositivo. Sin servidores remotos, sin rastreo y sin conexión obligatoria.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.isDark ? const Color(0xFFCCFBF1) : const Color(0xFF115E59),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Metas y Estadísticas
              _buildSectionHeader(Icons.flag_rounded, 'Metas y Estadísticas', AppColors.primary),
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
                                'Meta diaria de estudio',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Objetivo diario para medir tu avance de hoy',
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
                                'Días de estudio por semana',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Multiplica tu meta diaria para calcular las metas globales de Estadísticas',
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
                          value:
                              '${settings.weeklyGoalDays} ${settings.weeklyGoalDays == 1 ? 'día' : 'días'}',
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
                                  const TextSpan(
                                    text: 'Referencia semanal en Estadísticas: ',
                                  ),
                                  TextSpan(
                                    text:
                                        '${settings.dailyGoalHours * settings.weeklyGoalDays} h/sem.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' (${settings.dailyGoalHours} h × ${settings.weeklyGoalDays} ${settings.weeklyGoalDays == 1 ? 'día' : 'días'})',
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
                      title: 'Meta semanal por asignatura',
                      subtitle: 'Muestra y permite configurar un objetivo semanal en cada materia',
                      value: settings.enableSubjectWeeklyGoal,
                      onChanged: (val) {
                        notifier.updateSettings(
                          settings.copyWith(enableSubjectWeeklyGoal: val),
                        );
                      },
                    ),
                    const Divider(height: 24),
                    _buildSettingSwitchRow(
                      title: 'Estadísticas en porcentajes',
                      subtitle: 'Usa comparativas relativas y porcentajes en Inicio y Estadísticas sin mostrar tiempos acumulados',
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
              _buildSectionHeader(Icons.timer_outlined, 'Temporizador de Enfoque', AppColors.primary),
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
                      title: 'Sesión de estudio',
                      subtitle: 'Bloque de alta concentración',
                      value: '${settings.focusMinutes} min',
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
                      title: 'Descanso corto',
                      subtitle: 'Pausa para hidratación o estiramiento',
                      value: '${settings.shortBreakMinutes} min',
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
                      title: 'Descanso largo',
                      subtitle: 'Recuperación profunda de fatiga cognitiva',
                      value: '${settings.longBreakMinutes} min',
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
                      title: 'Ciclos por ronda',
                      subtitle: 'Sesiones antes del descanso largo',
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
                      title: 'Iniciar descanso automáticamente',
                      subtitle: 'Transición inmediata sin tocar la pantalla',
                      value: settings.autoStartBreaks,
                      onChanged: (val) {
                        notifier.updateSettings(settings.copyWith(autoStartBreaks: val));
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingSwitchRow(
                      title: 'Iniciar siguiente pomodoro automáticamente',
                      subtitle: 'Mantén una inercia continua de estudio',
                      value: settings.autoStartFocus,
                      onChanged: (val) {
                        notifier.updateSettings(settings.copyWith(autoStartFocus: val));
                      },
                    ),
                    const Divider(height: 20),
                    _buildSettingSwitchRow(
                      title: 'Prevenir bloqueo de pantalla',
                      subtitle: 'Mantiene el dial visible durante el ciclo',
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
              _buildSectionHeader(Icons.volume_up_rounded, 'Sonidos y Notificaciones', const Color(0xFF4F46E5)),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Alarma de finalización',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppChip(
                          label: 'Probar sonido',
                          icon: Icons.play_circle_fill_rounded,
                          variant: AppChipVariant.primary,
                          iconSize: 16,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            AudioFeedbackService().playTone(settings.completionSound);
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          borderRadius: BorderRadius.circular(12),
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: ['Campana zen', 'Cuenco tibetano', 'Tono suave'].map((sound) {
                        final isSelected = settings.completionSound == sound;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                notifier.updateSettings(settings.copyWith(completionSound: sound));
                                AudioFeedbackService().playTone(sound);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isSelected ? AppColors.primary : colors.surfaceVariant,
                                foregroundColor: isSelected ? Colors.white : colors.textPrimary,
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              child: Text(
                                sound,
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
                                'Aviso de asignatura desatendida',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Alerta si pasan días sin sesiones en una materia activa',
                                style: TextStyle(fontSize: 11, color: colors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Switch.adaptive(
                          value: settings.notifyUnattendedSubjects,
                          activeThumbColor: AppColors.primary,
                          onChanged: (val) {
                            notifier.updateSettings(settings.copyWith(notifyUnattendedSubjects: val));
                          },
                        ),
                      ],
                    ),
                    if (settings.notifyUnattendedSubjects) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [3, 5, 7].map((days) {
                          final isSelected = settings.unattendedDaysThreshold == days;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ElevatedButton(
                                onPressed: () {
                                  notifier.updateSettings(settings.copyWith(unattendedDaysThreshold: days));
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isSelected
                                      ? AppColors.primary
                                      : (colors.isDark ? colors.surfaceVariant : const Color(0xFFEEF2FF)),
                                  foregroundColor: isSelected
                                      ? Colors.white
                                      : (colors.isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5)),
                                  minimumSize: const Size(0, 38),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                child: Text(
                                  '$days días',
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
                                'Aviso de actividades prioritarias',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Días de antelación para notificar actividades prioritarias',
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
                                notifier.updateSettings(settings.copyWith(priorityEventNoticeDays: days));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isSelected
                                    ? AppColors.primary
                                    : (colors.isDark ? colors.surfaceVariant : const Color(0xFFEEF2FF)),
                                foregroundColor: isSelected
                                    ? Colors.white
                                    : (colors.isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5)),
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              child: Text(
                                '$days ${days == 1 ? "día" : "días"}',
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
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Gestión Académica y Fin de Curso
              _buildSectionHeader(Icons.school_rounded, 'Gestión Académica y Fin de Curso', const Color(0xFF4F46E5)),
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
                      title: const Text(
                        'Cierre de Fin de Curso',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        'Revisa y clasifica tus asignaturas para determinar cuáles continúan el próximo ciclo y cuáles has aprobado o finalizado.',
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
              _buildSectionHeader(Icons.backup_rounded, 'Copias de Seguridad y Almacenamiento', const Color(0xFF0F766E)),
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
                                          const Text(
                                            'Copia automática periódica',
                                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            _autoBackupEnabled
                                                ? 'Cada $_autoBackupDays días se creará una copia interna'
                                                : 'Copia automática desactivada',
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
                                        const Text(
                                          'Frecuencia de respaldo',
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          _lastAutoBackupDate != null
                                              ? 'Última: ${DateFormat('dd/MM/yyyy HH:mm').format(_lastAutoBackupDate!)}'
                                              : 'Pendiente de realizar la primera copia',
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
                      title: const Text('Crear copia de seguridad local', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        _localBackupFile != null
                            ? 'Instantánea guardada en el dispositivo'
                            : 'Crea un punto de respaldo interno en tu teléfono',
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleCreateLocalBackup,
                    ),

                    const Divider(height: 1),

                    // --- 3. RESTAURAR COPIA LOCAL (MANTENIDA) ---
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
                      title: const Text('Restaurar copia de seguridad local', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text('Restaura la última instantánea guardada en la app', style: TextStyle(fontSize: 11, color: colors.textSecondary)),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: _handleRestoreLocalBackup,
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
                      title: const Text('Exportar como archivo JSON (.json)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text('Exporta asignaturas, tareas y sesiones en formato JSON transferible', style: TextStyle(fontSize: 11, color: colors.textSecondary)),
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
                      title: const Text('Importar desde archivo JSON (.json)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text('Selecciona un archivo .json desde tu explorador para cargar datos', style: TextStyle(fontSize: 11, color: colors.textSecondary)),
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
                        'Borrar todos los datos locales',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      subtitle: Text('Acción irreversible en el almacenamiento interno', style: TextStyle(fontSize: 11, color: colors.textSecondary)),
                      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: () => _confirmResetAll(context, ref),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Preferencias de Sistema
              _buildSectionHeader(Icons.tune_rounded, 'Preferencias de Sistema', colors.textPrimary),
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
                      title: 'Aspecto visual',
                      subtitle: 'Diseñado con calma y alto contraste',
                      stackBelowWidth: 400,
                      usePrimarySelectedStyle: true,
                      options: AppThemePreference.values
                          .map(
                            (pref) => (
                              label: pref.displayName,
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
                      title: 'Formato de hora',
                      subtitle: 'Estilo de registro horario',
                      stackBelowWidth: 300,
                      options: [
                        (
                          label: '24 h',
                          isSelected: settings.use24HourFormat,
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(use24HourFormat: true),
                          ),
                        ),
                        (
                          label: '12 h',
                          isSelected: !settings.use24HourFormat,
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(use24HourFormat: false),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildAdaptiveChoiceRow(
                      title: 'Inicio de semana',
                      subtitle: 'Calendario y métricas semanales',
                      stackBelowWidth: 340,
                      options: [
                        (
                          label: 'Lunes',
                          isSelected:
                              settings.weekStartDay.toLowerCase() != 'domingo',
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(weekStartDay: 'Lunes'),
                          ),
                        ),
                        (
                          label: 'Domingo',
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
                  label: const Text(
                    'Restablecer ajustes predeterminados',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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

              const SizedBox(height: 28),

              // Footer con Versión
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.isDark ? colors.surfaceVariant : const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.circle, size: 8, color: Color(0xFF10B981)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'HAVE TO STUDY · v1.1.0',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: colors.isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Diseñado para estudiantes autónomos que priorizan concentración profunda, sosiego cognitivo y soberanía total sobre sus datos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: colors.textSecondary, height: 1.3),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield_outlined, size: 14, color: AppColors.teal),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Almacenamiento 100% local en este dispositivo',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.teal),
                          ),
                        ),
                      ],
                    ),
                  ],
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
    final delay = _debugDelayedAlert ? const Duration(seconds: 5) : null;

    void notifyTriggered(String label) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _debugDelayedAlert
                  ? '$label programado en 5 s (puedes bloquear la pantalla).'
                  : 'Aviso disparado: $label',
            ),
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
          'Herramientas de Desarrollo (Debug)',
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
            title: const Text(
              'Cargar datos de demostración',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Rellena asignaturas, entregas y sesiones de prueba (guarda copia local previa).',
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colors.textSecondary,
            ),
            onTap: () async {
              HapticFeedback.lightImpact();
              await DemoDataSeeder.seedAndReload(ref);
              await _loadBackupSettings();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Datos de demostración cargados.'),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Probar avisos y notificaciones',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _debugDelayedAlert
                          ? 'Programa la alarma real a 5 segundos vista para probar pantalla bloqueada o segundo plano.'
                          : 'Dispara al instante la notificación del sistema (y sonido en avisos de temporizador).',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppSegmentedControl<bool>(
                      selected: _debugDelayedAlert,
                      onChanged: (val) =>
                          setState(() => _debugDelayedAlert = val),
                      segments: const [
                        AppSegment(
                          value: false,
                          label: 'Al instante',
                          icon: Icons.bolt_rounded,
                        ),
                        AppSegment(
                          value: true,
                          label: 'En 5 s (2º plano)',
                          icon: Icons.schedule_send_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.check_circle_outline_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: 'Fin de Pomodoro (concentración)',
                subtitle:
                    'Notificación y alarma "${settings.completionSound}" en $sampleSubjectName',
                onTap: () async {
                  HapticFeedback.lightImpact();
                  if (!_debugDelayedAlert) {
                    await AudioFeedbackService()
                        .playCompletionAlert(settings.completionSound);
                  }
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.focus,
                    subjectName: sampleSubjectName,
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Fin de Pomodoro');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.coffee_outlined,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: 'Fin de descanso corto',
                subtitle: 'Aviso de fin de pausa breve y vuelta al estudio',
                onTap: () async {
                  HapticFeedback.lightImpact();
                  if (!_debugDelayedAlert) {
                    await AudioFeedbackService()
                        .playCompletionAlert(settings.completionSound);
                  }
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.shortBreak,
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Fin de descanso corto');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.self_improvement_rounded,
                accent: tealAccent,
                tint: colors.isDark
                    ? AppColors.teal.withValues(alpha: 0.22)
                    : AppColors.tealLight,
                title: 'Fin de descanso largo',
                subtitle: 'Aviso tras completar una ronda entera de ciclos',
                onTap: () async {
                  HapticFeedback.lightImpact();
                  if (!_debugDelayedAlert) {
                    await AudioFeedbackService()
                        .playCompletionAlert(settings.completionSound);
                  }
                  await NotificationService().debugTriggerPomodoroAlert(
                    phase: PomodoroPhase.longBreak,
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Fin de descanso largo');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.timelapse_rounded,
                accent: primaryAccent,
                tint: colors.isDark
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.primaryLight,
                title: 'Cuenta atrás real a 5 s del final',
                subtitle:
                    'Abre la sesión activa en 00:05 para probar transición real sin sumar horas falsas',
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
                icon: Icons.notifications_paused_outlined,
                accent: warningAccent,
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: 'Asignatura desatendida (con días sin estudio)',
                subtitle:
                    'Simula más de ${settings.unattendedDaysThreshold} días sin estudiar $sampleSubjectName',
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await NotificationService()
                      .debugTriggerUnattendedSubjectAlert(
                    subjectName: sampleSubjectName,
                    thresholdDays: settings.unattendedDaysThreshold,
                    hasPreviousSessions: true,
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Asignatura desatendida');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.bookmark_added_outlined,
                accent: warningAccent,
                tint: colors.isDark
                    ? AppColors.warning.withValues(alpha: 0.22)
                    : AppColors.warningLight,
                title: 'Asignatura desatendida (sin primera sesión)',
                subtitle:
                    'Variante cuando $sampleSubjectName aún no registra ningún pomodoro',
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await NotificationService()
                      .debugTriggerUnattendedSubjectAlert(
                    subjectName: sampleSubjectName,
                    thresholdDays: settings.unattendedDaysThreshold,
                    hasPreviousSessions: false,
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Asignatura sin sesiones');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.priority_high_rounded,
                accent: indigoAccent,
                tint: colors.isDark
                    ? AppColors.indigo.withValues(alpha: 0.22)
                    : AppColors.indigoLight,
                title: 'Actividad prioritaria próxima',
                subtitle:
                    'Recordatorio con ${settings.priorityEventNoticeDays} ${settings.priorityEventNoticeDays == 1 ? "día" : "días"} de antelación',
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
                    delay: delay,
                    isUnlocked: isDebugUnlocked,
                  );
                  notifyTriggered('Actividad prioritaria');
                },
              ),
              const Divider(height: 1),
              _buildDebugAlertTile(
                icon: Icons.history_edu_rounded,
                accent: indigoAccent,
                tint: colors.isDark
                    ? AppColors.indigo.withValues(alpha: 0.22)
                    : AppColors.indigoLight,
                title: 'Aviso de Fin de Curso (asignatura vencida)',
                subtitle:
                    'Abre la pantalla de resolución de periodo vencido',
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
                icon: Icons.error_outline_rounded,
                accent: AppColors.dangerAdaptive(colors.isDark),
                tint: colors.isDark
                    ? AppColors.danger.withValues(alpha: 0.22)
                    : AppColors.dangerLight,
                title: 'Modal de aviso de diagnóstico (HTS-*)',
                subtitle:
                    'Previsualiza el diálogo de soporte sin guardar errores en el historial',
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

  Widget _buildDiagnosticSupportSection(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(errorHistoryProvider);
    final reports =
        historyAsync.valueOrNull ?? ErrorReporterService().recentReports;
    final infoAccent = AppColors.infoAdaptive(colors.isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.bug_report_outlined,
          'Diagnóstico y Soporte',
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
                              'Sin errores registrados',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Si ocurre algún problema, su código aparecerá aquí para que puedas enviarlo a soporte.',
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
                          'Toca un registro para ver o copiar su código de soporte',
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
                        child: const Text(
                          'Limpiar',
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
                          '${report.errorCode.title} · ${DateFormat('dd/MM HH:mm').format(report.occurredAt.toLocal())}',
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
    bool usePrimarySelectedStyle = false,
  }) {
    Widget buildSelector({required bool expandItems}) {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: usePrimarySelectedStyle
              ? colors.surfaceVariant
              : (colors.isDark ? colors.surfaceVariant : AppColors.indigoLight),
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
                  color: opt.isSelected
                      ? (usePrimarySelectedStyle
                          ? AppColors.primary
                          : colors.surface)
                      : Colors.transparent,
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
                    color: opt.isSelected
                        ? (usePrimarySelectedStyle
                            ? Colors.white
                            : (colors.isDark
                                ? AppColors.indigoOnDark
                                : AppColors.indigo))
                        : colors.textSecondary,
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
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('¿Restablecer ajustes predeterminados?', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'Esta acción restaurará los valores predeterminados de Pomodoro (25 min concentración, 5 min descanso corto, 15 min descanso largo, 4 ciclos por ronda), el objetivo diario (3 h), el sonido y las preferencias del sistema.\n\nTus asignaturas, actividades e historial de sesiones permanecerán intactos.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(settingsProvider.notifier).resetToDefaults();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ajustes restablecidos a sus valores predeterminados.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Restablecer'),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetAll(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('¿Borrar todos los datos locales?', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'Esta acción eliminará todas las asignaturas, tareas, sesiones de estudio y configuraciones de este dispositivo, devolviendo la app a su estado inicial de bienvenida.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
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
              child: const Text('Borrar Todo'),
            ),
          ],
        );
      },
    );
  }
}
