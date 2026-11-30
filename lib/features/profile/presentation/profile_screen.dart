import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/errors/app_error_models.dart';
import '../../../core/providers.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/student_avatar.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_modal.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../domain/profile_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final profile = ref.watch(profileProvider);
    final subjects = ref.watch(subjectsProvider).where((s) => s.isActive).toList();
    final sessions = ref.watch(focusSessionsProvider);
    final events = ref.watch(academicEventsProvider);

    final totalSeconds = sessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final completedEvents = events.where((e) => e.isCompleted).length;
    final totalEvents = events.length;

    // Calcular racha actual y récord histórico de días consecutivos con sesiones
    int currentStreak = 0;
    int maxStreak = 0;
    if (sessions.isNotEmpty) {
      final now = DateTime.now();
      final studyDays = sessions
          .map((s) {
            final local = s.completedAt.toLocal();
            return DateTime(local.year, local.month, local.day);
          })
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a));

      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);

      if (studyDays.contains(today) || studyDays.contains(yesterday)) {
        var checkDay = studyDays.contains(today) ? today : yesterday;
        while (studyDays.contains(checkDay)) {
          currentStreak++;
          checkDay = DateTime(checkDay.year, checkDay.month, checkDay.day - 1);
        }
      }

      final sortedAsc = studyDays.toList()..sort((a, b) => a.compareTo(b));
      int tempStreak = 0;
      DateTime? prevDay;
      for (final day in sortedAsc) {
        final gap = prevDay == null ? 1 : TimeUtils.calendarDaysBetween(prevDay, day);
        if (gap == 1) {
          tempStreak++;
        } else if (gap > 1) {
          tempStreak = 1;
        }
        if (tempStreak > maxStreak) {
          maxStreak = tempStreak;
        }
        prevDay = day;
      }
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/pomodoro'),
        ),
        title: const Text('Perfil de estudiante'),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            icon: Icon(Icons.settings_outlined, color: colors.textPrimary),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Tarjeta Superior de Usuario
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    StudentAvatar(
                      profile: profile,
                      size: 68,
                      borderRadius: 22,
                      showEditBadge: true,
                      onTap: () => _showAvatarPicker(context, ref, profile),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showEditProfileDialog(context, ref, profile),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF0D9488)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.degreeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: colors.textSecondary),
                            ),
                            if (profile.semester.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  AppChip(
                                    label: profile.semester.toUpperCase(),
                                    variant: AppChipVariant.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    borderRadius: BorderRadius.circular(6),
                                    textStyle: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_outlined, color: colors.textSecondary, size: 20),
                      onPressed: () => _showEditProfileDialog(context, ref, profile),
                      tooltip: 'Editar información',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Desempeño Académico
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Desempeño Académico',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    'HISTÓRICO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: colors.textSecondary.withValues(alpha: 0.8),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 2x2 Grid de Desempeño
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatCard(
                      isExpanded: true,
                      title: 'TIEMPO TOTAL',
                      value: '${(totalSeconds ~/ 3600)}h ${(totalSeconds % 3600) ~/ 60}m',
                      subtitle: '✓ Enfoque concentrado',
                      icon: Icons.access_time_rounded,
                      iconColor: AppColors.primary,
                      subtitleColor: colors.isDark ? const Color(0xFF5EEAD4) : AppColors.teal,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      isExpanded: true,
                      title: 'CICLOS FOCUS',
                      value: '${sessions.length}',
                      subtitle: 'Sesiones realizadas',
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: AppColors.teal,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatCard(
                      isExpanded: true,
                      title: 'EVALUACIONES',
                      value: '$completedEvents / $totalEvents',
                      subtitle: '${totalEvents > 0 ? ((completedEvents / totalEvents) * 100).round() : 0}% Completado',
                      icon: Icons.checklist_rounded,
                      iconColor: const Color(0xFF4F46E5),
                      hasBadge: true,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      isExpanded: true,
                      title: 'CONSTANCIA',
                      value: '$currentStreak ${currentStreak == 1 ? "día" : "días"}',
                      subtitle: maxStreak > 0 ? 'Récord: $maxStreak ${maxStreak == 1 ? "día" : "días"}' : 'Sin racha activa',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: const Color(0xFFEA580C),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Asignaturas Activas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Asignaturas Activas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Distribución del tiempo por materia',
                        style: TextStyle(fontSize: 11, color: colors.textSecondary),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      ref.read(studiesActiveTabProvider.notifier).state = 0;
                      context.go('/studies');
                    },
                    icon: const Text('Gestionar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    label: const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Lista de Asignaturas Activas
              if (subjects.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AppEmptyState(
                    compact: true,
                    icon: Icons.school_outlined,
                    title: 'Sin asignaturas activas',
                    description:
                        'Añade o activa asignaturas para visualizar su progreso aquí.',
                    actionLabel: 'Ver asignaturas',
                    actionIcon: Icons.menu_book_rounded,
                    onAction: () {
                      ref.read(studiesActiveTabProvider.notifier).state = 0;
                      context.go('/studies');
                    },
                  ),
                )
              else
                ...subjects.map((sub) {
                  final subColor = sub.displayColor(colors.isDark);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: colors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/subject-detail?id=${sub.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: subColor.withValues(
                                    alpha: colors.isDark ? 0.25 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(sub.iconData, color: subColor, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sub.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${sub.code.isNotEmpty ? "${sub.code} · " : ""}${(sub.totalStudySeconds ~/ 3600)}h acumuladas',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.isDark
                                      ? const Color(0xFF4F46E5).withValues(alpha: 0.22)
                                      : const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.timer_outlined,
                                      size: 12,
                                      color: colors.isDark
                                          ? const Color(0xFF818CF8)
                                          : const Color(0xFF4F46E5),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${sub.completedPomodoros} ciclos',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: colors.isDark
                                            ? const Color(0xFF818CF8)
                                            : const Color(0xFF4F46E5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              if (subjects.isEmpty)
                AppEmptyState(
                  compact: true,
                  icon: Icons.school_outlined,
                  iconColor: AppColors.primary,
                  title: 'Sin asignaturas activas',
                  description:
                      'Añade tus materias en Estudios para ver aquí tu inversión de tiempo.',
                  actionLabel: 'Ir a Estudios',
                  onAction: () => context.go('/studies'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  }

  void _showEditProfileDialog(BuildContext context, WidgetRef ref, StudentProfileModel profile) {
    showDialog(
      context: context,
      builder: (_) => _EditProfileDialog(
        profile: profile,
        onOpenAvatarPicker: () => _showAvatarPicker(context, ref, profile),
        onSave: (updated) async {
          await ref.read(profileProvider.notifier).updateProfile(updated);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil actualizado correctamente')),
            );
          }
        },
      ),
    );
  }

  void _showAvatarPicker(BuildContext context, WidgetRef ref, StudentProfileModel profile) {
    final colors = context.colors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (sheetContext, scrollController) {
            final isInitialsSelected = profile.avatarPath == null || profile.avatarPath!.isEmpty;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: ListView(
                controller: scrollController,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Elige tu avatar de estudiante',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Opción: Iniciales del nombre
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isInitialsSelected ? AppColors.primary : colors.border,
                        width: isInitialsSelected ? 2 : 1,
                      ),
                    ),
                    tileColor: isInitialsSelected
                        ? (colors.isDark
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.primaryLight.withValues(alpha: 0.4))
                        : colors.surface,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        profile.initials,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    title: Text(
                      'Usar mis iniciales',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colors.textPrimary),
                    ),
                    subtitle: Text(
                      'Mostrar iniciales "${profile.initials}" con fondo terracota',
                      style: TextStyle(fontSize: 11, color: colors.textSecondary),
                    ),
                    trailing: isInitialsSelected
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22)
                        : null,
                    onTap: () async {
                      await ref
                          .read(profileProvider.notifier)
                          .updateProfile(profile.copyWith(clearAvatar: true));
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),

                  const SizedBox(height: 18),
                  Text(
                    'AVATARES ACADÉMICOS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Grilla de avatares
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: kAvatarPresets.length,
                    itemBuilder: (gridCtx, index) {
                      final preset = kAvatarPresets[index];
                      final isSelected = profile.avatarPath == preset.key;

                      return GestureDetector(
                        onTap: () async {
                          await ref
                              .read(profileProvider.notifier)
                              .updateProfile(profile.copyWith(avatarPath: preset.key));
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: preset.backgroundColor,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(color: AppColors.primary, width: 3)
                                    : null,
                                boxShadow: [
                                  if (isSelected)
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(preset.icon, color: preset.iconColor, size: 26),
                                  if (isSelected)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 10),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preset.name,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.primary : colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                  Text(
                    'IMAGEN PERSONALIZADA (LOCAL)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final List<PlatformFile> files;
                        try {
                          files = await FilePicker.pickFiles(
                            type: FileType.image,
                          );
                        } catch (e) {
                          throw AppException(
                            AppErrorCode.fil301,
                            origin: AppErrorOrigin.profile,
                            cause: e,
                          );
                        }
                        if (files.isEmpty) return;
                        final selectedPath = files.first.path;
                        if (selectedPath == null || selectedPath.isEmpty) {
                          throw const AppException(
                            AppErrorCode.fil302,
                            origin: AppErrorOrigin.profile,
                          );
                        }

                        final appDir =
                            await getApplicationDocumentsDirectory();
                        final avatarsDir =
                            Directory(p.join(appDir.path, 'avatars'));
                        if (!await avatarsDir.exists()) {
                          await avatarsDir.create(recursive: true);
                        }
                        final ext = p.extension(selectedPath).isNotEmpty
                            ? p.extension(selectedPath)
                            : '.jpg';
                        final targetFile = File(
                          p.join(avatarsDir.path, 'profile_avatar$ext'),
                        );
                        await File(selectedPath).copy(targetFile.path);

                        await ref
                            .read(profileProvider.notifier)
                            .updateProfile(
                              profile.copyWith(avatarPath: targetFile.path),
                            );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      } catch (e, st) {
                        if (!sheetContext.mounted) return;
                        await AppErrorModal.showFromException(
                          sheetContext,
                          e,
                          st,
                          origin: AppErrorOrigin.profile,
                          fallbackCode: AppErrorCode.fil303,
                        );
                      }
                    },
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text(
                      'Seleccionar imagen del dispositivo',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final StudentProfileModel profile;
  final VoidCallback onOpenAvatarPicker;
  final Future<void> Function(StudentProfileModel updated) onSave;

  const _EditProfileDialog({
    required this.profile,
    required this.onOpenAvatarPicker,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _degreeCtrl;
  late final TextEditingController _semesterCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.displayName);
    _degreeCtrl = TextEditingController(text: widget.profile.degreeName);
    _semesterCtrl = TextEditingController(text: widget.profile.semester);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _degreeCtrl.dispose();
    _semesterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Editar Perfil de Estudiante', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onOpenAvatarPicker();
                },
                child: Column(
                  children: [
                    StudentAvatar(
                      profile: widget.profile,
                      size: 64,
                      borderRadius: 22,
                      showEditBadge: true,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Cambiar foto de perfil',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre Completo'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _degreeCtrl,
              decoration: const InputDecoration(labelText: 'Carrera o Titulación'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _semesterCtrl,
              decoration: const InputDecoration(labelText: 'Semestre (ej. 4° Semestre)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final updated = widget.profile.copyWith(
              displayName: name,
              degreeName: _degreeCtrl.text.trim(),
              semester: _semesterCtrl.text.trim(),
              academicPeriod: '',
            );
            if (context.mounted) Navigator.of(context).pop();
            await widget.onSave(updated);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
