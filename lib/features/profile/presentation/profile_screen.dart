import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/student_avatar.dart';
import '../../../shared/widgets/student_avatar_picker.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/support_developer_card.dart';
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
    final DateTime? trackingStartDate = sessions.isEmpty
        ? null
        : sessions
            .map((s) => s.startedAt)
            .reduce((a, b) => a.isBefore(b) ? a : b);
    final l10n = context.l10n;
    final String trackingSinceLabel = trackingStartDate != null
        ? l10n.profileSinceDate(TimeUtils.formatDateDdMmYyyy(trackingStartDate))
        : l10n.profileNoRecordsYet;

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
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/pomodoro'),
        ),
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.commonSettings,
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
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_outlined, color: colors.textSecondary, size: 20),
                      onPressed: () => _showEditProfileDialog(context, ref, profile),
                      tooltip: l10n.profileEditTooltip,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Desempeño Académico
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.profileSectionPerformance,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.profileAllTimeBadge,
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
                      title: l10n.statsCardTotalTime,
                      value: '${(totalSeconds ~/ 3600)}h ${(totalSeconds % 3600) ~/ 60}m',
                      subtitle: trackingSinceLabel,
                      icon: Icons.access_time_rounded,
                      iconColor: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      isExpanded: true,
                      title: l10n.profileFocusCyclesTitle,
                      value: '${sessions.length}',
                      subtitle: l10n.profileCompletedSessionsSub,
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
                      title: l10n.profileEvaluationsTitle,
                      value: '$completedEvents / $totalEvents',
                      subtitle: l10n.profileCompletedPctSub(
                        totalEvents > 0
                            ? ((completedEvents / totalEvents) * 100).round()
                            : 0,
                      ),
                      icon: Icons.checklist_rounded,
                      iconColor: const Color(0xFF4F46E5),
                      hasBadge: true,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      isExpanded: true,
                      title: l10n.profileStreakTitle,
                      value: l10n.statsDaysCount(currentStreak),
                      subtitle: maxStreak > 0
                          ? l10n.profileRecordSub(maxStreak)
                          : l10n.profileNoActiveStreak,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profileActiveSubjectsSection,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.profileDistributionSub,
                          style: TextStyle(fontSize: 11, color: colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      ref.read(studiesActiveTabProvider.notifier).state = 0;
                      context.go('/studies');
                    },
                    icon: Text(
                      l10n.profileManageBtn,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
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
                    title: l10n.profileNoActiveSubjectsTitle,
                    description: l10n.profileNoActiveSubjectsDesc,
                    actionLabel: l10n.profileViewSubjectsBtn,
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
                                      '${sub.code.isNotEmpty ? "${sub.code} · " : ""}${l10n.profileCyclesCount(sub.completedPomodoros)}',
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
                                      Icons.access_time_rounded,
                                      size: 12,
                                      color: colors.isDark
                                          ? const Color(0xFF818CF8)
                                          : const Color(0xFF4F46E5),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      TimeUtils.formatDurationHoursMinutes(
                                        sub.totalStudySeconds,
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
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

              const SizedBox(height: 18),

              const SupportDeveloperBanner(),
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
              SnackBar(content: Text(context.l10n.profileUpdatedSnackbar)),
            );
          }
        },
      ),
    );
  }

  void _showAvatarPicker(
    BuildContext context,
    WidgetRef ref,
    StudentProfileModel profile,
  ) {
    showStudentAvatarPickerSheet(
      context: context,
      initials: profile.initials,
      currentAvatarPath: profile.avatarPath,
      onSelected: (avatarPath) {
        return ref.read(profileProvider.notifier).updateProfile(
              avatarPath == null
                  ? profile.copyWith(clearAvatar: true)
                  : profile.copyWith(avatarPath: avatarPath),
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

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.displayName);
    _degreeCtrl = TextEditingController(text: widget.profile.degreeName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _degreeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        l10n.profileEditDialogTitle,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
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
                    Text(
                      l10n.profileChangePhoto,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.profileFullNameField),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _degreeCtrl,
              decoration: InputDecoration(labelText: l10n.profileDegreeField),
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
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final updated = widget.profile.copyWith(
              displayName: name,
              degreeName: _degreeCtrl.text.trim(),
              academicPeriod: '',
            );
            if (context.mounted) Navigator.of(context).pop();
            await widget.onSave(updated);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
