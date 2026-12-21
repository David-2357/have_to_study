import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/student_avatar.dart';
import '../../../shared/widgets/student_avatar_picker.dart';
import '../../profile/domain/profile_model.dart';
import '../../settings/domain/settings_models.dart';
import '../../subjects/domain/subject_model.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSubjectPreset {
  final String name;
  final String iconKey;
  final int colorValue;

  const _OnboardingSubjectPreset({
    required this.name,
    required this.iconKey,
    required this.colorValue,
  });
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  AppColorTheme get colors => context.colors;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _degreeController = TextEditingController();
  final TextEditingController _customSubjectController =
      TextEditingController();

  final List<_OnboardingSubjectPreset> _presets = const [
    _OnboardingSubjectPreset(
        name: 'Matemáticas', iconKey: 'math', colorValue: 0xFF4F46E5),
    _OnboardingSubjectPreset(
        name: 'Física', iconKey: 'rocket', colorValue: 0xFF16A085),
    _OnboardingSubjectPreset(
        name: 'Programación', iconKey: 'code', colorValue: 0xFFB74134),
    _OnboardingSubjectPreset(
        name: 'Historia', iconKey: 'book', colorValue: 0xFFE67E22),
    _OnboardingSubjectPreset(
        name: 'Química', iconKey: 'science', colorValue: 0xFF27AE60),
    _OnboardingSubjectPreset(
        name: 'Idiomas', iconKey: 'translate', colorValue: 0xFF2980B9),
    _OnboardingSubjectPreset(
        name: 'Economía', iconKey: 'chart', colorValue: 0xFF8E44AD),
    _OnboardingSubjectPreset(
        name: 'Derecho', iconKey: 'balance', colorValue: 0xFF34495E),
    _OnboardingSubjectPreset(
        name: 'Biología', iconKey: 'biotech', colorValue: 0xFF00897B),
    _OnboardingSubjectPreset(
        name: 'Diseño', iconKey: 'palette', colorValue: 0xFFD81B60),
  ];

  final List<Color> _palette = const [
    Color(0xFF4F46E5),
    Color(0xFF16A085),
    Color(0xFFB74134),
    Color(0xFF8E44AD),
    Color(0xFF2980B9),
    Color(0xFFE67E22),
    Color(0xFF27AE60),
    Color(0xFFD81B60),
  ];

  final List<_OnboardingSubjectPreset> _selectedSubjects = [];
  int _autoBackupDays = 10;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _loadBackupDays();
  }

  Future<void> _loadBackupDays() async {
    final days = await BackupService.getAutoBackupDays();
    if (mounted) {
      setState(() => _autoBackupDays = days);
    }
  }

  void _goToNextPage(bool disableMotion) {
    FocusScope.of(context).unfocus();
    _pageController.nextPage(
      duration:
          disableMotion ? Duration.zero : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _degreeController.dispose();
    _customSubjectController.dispose();
    super.dispose();
  }

  void _togglePreset(_OnboardingSubjectPreset preset) {
    setState(() {
      final index = _selectedSubjects.indexWhere(
          (s) => s.name.toLowerCase() == preset.name.toLowerCase());
      if (index >= 0) {
        _selectedSubjects.removeAt(index);
      } else {
        _selectedSubjects.add(preset);
      }
    });
  }

  void _addCustomSubject() {
    final text = _customSubjectController.text.trim();
    if (text.isEmpty) return;

    if (_selectedSubjects
        .any((s) => s.name.toLowerCase() == text.toLowerCase())) {
      _customSubjectController.clear();
      return;
    }

    final color = _palette[_selectedSubjects.length % _palette.length];

    setState(() {
      _selectedSubjects.add(
        _OnboardingSubjectPreset(
          name: text,
          iconKey: 'book',
          colorValue: color.toARGB32(),
        ),
      );
    });

    _customSubjectController.clear();
  }

  Future<void> _completeOnboarding() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : l10n.profileDefaultName;
    final degree = _degreeController.text.trim();

    final currentProfile = ref.read(profileProvider);
    await ref.read(profileProvider.notifier).updateProfile(
          currentProfile.copyWith(
            displayName: name,
            degreeName: degree,
            academicPeriod: '',
            avatarPath: _avatarPath,
            clearAvatar: _avatarPath == null,
          ),
        );

    final defaultStart =
        TimeUtils.calculateDefaultSubjectStartDate(isAnnual: false);
    final defaultEnd =
        TimeUtils.calculateDefaultSubjectEndDate(isAnnual: false);
    for (final s in _selectedSubjects) {
      await ref.read(subjectsProvider.notifier).createSubject(
            name: s.name,
            code: '',
            iconKey: s.iconKey,
            colorValue: s.colorValue,
            startDate: defaultStart,
            endDate: defaultEnd,
          );
    }

    final updatedSubjects = ref.read(subjectsProvider);
    if (updatedSubjects.isNotEmpty) {
      ref.read(pomodoroProvider.notifier).selectSubject(updatedSubjects.first.id);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);

    await NotificationService().requestPermissions();

    if (mounted) {
      context.go('/pomodoro');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 560,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      IconButton(
                        tooltip: l10n.onboardingPreviousStep,
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textPrimary,
                        ),
                        onPressed: () {
                          _pageController.previousPage(
                            duration: disableMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                          );
                        },
                      )
                    else
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.timer_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentPage == 0
                                ? l10n.onboardingStep1Title
                                : (_currentPage == 1
                                    ? l10n.onboardingStep2Title
                                    : l10n.onboardingStep3Title),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (_currentPage + 1) / 3,
                              backgroundColor: colors.border,
                              color: AppColors.primary,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: Text(
                        l10n.onboardingSkip,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    _buildProfilePage(disableMotion, l10n),
                    _buildSubjectsPage(disableMotion, l10n),
                    _buildSettingsPage(l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePage(bool disableMotion, AppLocalizations l10n) {
    final enteredName = _nameController.text.trim();
    String initials = 'HS';
    if (enteredName.isNotEmpty) {
      final parts =
          enteredName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.length == 1) {
        initials = parts[0][0].toUpperCase();
      }
    }

    final previewProfile = StudentProfileModel(
      displayName: enteredName.isNotEmpty ? enteredName : l10n.profileDefaultName,
      avatarPath: _avatarPath,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          StudentAvatar(
            profile: previewProfile,
            size: 84,
            showEditBadge: true,
            onTap: () => showStudentAvatarPickerSheet(
              context: context,
              initials: initials,
              currentAvatarPath: _avatarPath,
              onSelected: (nextPath) async {
                if (mounted) {
                  setState(() => _avatarPath = nextPath);
                }
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.onboardingWelcomeTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: colors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.onboardingWelcomeSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.onboardingNameLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.onboardingNameHint,
                    prefixIcon: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primaryAdaptive(colors.isDark),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.onboardingDegreeLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _degreeController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: l10n.onboardingDegreeHint,
                    prefixIcon: Icon(
                      Icons.school_outlined,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _goToNextPage(disableMotion),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      l10n.onboardingContinueSubjects,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _localizedPresetName(_OnboardingSubjectPreset preset, AppLocalizations l10n) {
    switch (preset.iconKey) {
      case 'math':
        return l10n.presetMath;
      case 'rocket':
        return l10n.presetPhysics;
      case 'code':
        return l10n.presetProgramming;
      case 'book':
        return l10n.presetHistory;
      case 'science':
        return l10n.presetChemistry;
      case 'translate':
        return l10n.presetLanguages;
      case 'chart':
        return l10n.presetEconomics;
      case 'balance':
        return l10n.presetLaw;
      case 'biotech':
        return l10n.presetBiology;
      case 'palette':
        return l10n.presetDesign;
      default:
        return preset.name;
    }
  }

  Widget _buildSubjectsPage(bool disableMotion, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingSubjectsTitle,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: colors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.onboardingSubjectsSubtitle,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _presets.map((preset) {
              final presetName = _localizedPresetName(preset, l10n);
              final localizedPreset = _OnboardingSubjectPreset(
                name: presetName,
                iconKey: preset.iconKey,
                colorValue: preset.colorValue,
              );
              final isSelected = _selectedSubjects.any(
                  (s) => s.name.toLowerCase() == presetName.toLowerCase());
              final chipColor = Color(preset.colorValue);
              return FilterChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: Icon(
                  SubjectModel.iconForKey(preset.iconKey),
                  size: 16,
                  color: isSelected ? Colors.white : chipColor,
                ),
                label: Text(presetName),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : colors.textPrimary,
                ),
                backgroundColor: colors.surface,
                selectedColor: chipColor,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected ? chipColor : colors.border,
                  ),
                ),
                onSelected: (_) => _togglePreset(localizedPreset),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customSubjectController,
                  textCapitalization: TextCapitalization.words,
                  onSubmitted: (_) => _addCustomSubject(),
                  decoration: InputDecoration(
                    hintText: l10n.onboardingAddSubjectHint,
                    fillColor: colors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                tooltip: l10n.onboardingAddSubjectTooltip,
                onPressed: _addCustomSubject,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_selectedSubjects.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.onboardingSelectedTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                AppChip(
                  label: '${_selectedSubjects.length}',
                  variant: AppChipVariant.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedSubjects.map((s) {
                return Chip(
                  avatar: Icon(
                    SubjectModel.iconForKey(s.iconKey),
                    color: Colors.white,
                    size: 15,
                  ),
                  label: Text(s.name),
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  backgroundColor: Color(s.colorValue),
                  side: BorderSide.none,
                  deleteIcon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  onDeleted: () => _togglePreset(s),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _goToNextPage(disableMotion),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      l10n.onboardingContinueSettings,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => _goToNextPage(disableMotion),
              child: Text(
                l10n.onboardingAddMoreLater,
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSettingsPage(AppLocalizations l10n) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Text(
            l10n.onboardingSettingsTitle,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: colors.textPrimary,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.onboardingSettingsSubtitle,
            style: TextStyle(
              fontSize: 15,
              color: colors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryAdaptive(colors.isDark)
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primaryAdaptive(colors.isDark)
                    .withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: AppColors.primaryAdaptive(colors.isDark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.onboardingSettingsLaterNote,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildOnboardingSettingsCard([
            _buildStepperRow(
              icon: Icons.flag_rounded,
              iconColor: AppColors.primaryAdaptive(colors.isDark),
              title: l10n.onboardingDailyGoalTitle,
              description: l10n.onboardingDailyGoalDesc,
              valueLabel: '${settings.dailyGoalHours} h',
              canDecrement: settings.dailyGoalHours > 1,
              canIncrement: settings.dailyGoalHours < 24,
              onDecrement: () => notifier.updateSettings(
                settings.copyWith(dailyGoalHours: settings.dailyGoalHours - 1),
              ),
              onIncrement: () => notifier.updateSettings(
                settings.copyWith(dailyGoalHours: settings.dailyGoalHours + 1),
              ),
            ),
            Divider(height: 1, color: colors.border),
            _buildSwitchRow(
              icon: Icons.play_circle_outline_rounded,
              iconColor: colors.isDark ? AppColors.tealOnDark : AppColors.teal,
              title: l10n.onboardingAutoStartFocusTitle,
              description: l10n.onboardingAutoStartFocusDesc,
              value: settings.autoStartFocus,
              onChanged: (v) =>
                  notifier.updateSettings(settings.copyWith(autoStartFocus: v)),
            ),
            Divider(height: 1, color: colors.border),
            _buildSwitchRow(
              icon: Icons.coffee_outlined,
              iconColor: colors.isDark ? AppColors.infoOnDark : AppColors.info,
              title: l10n.onboardingAutoStartBreaksTitle,
              description: l10n.onboardingAutoStartBreaksDesc,
              value: settings.autoStartBreaks,
              onChanged: (v) => notifier
                  .updateSettings(settings.copyWith(autoStartBreaks: v)),
            ),
          ]),
          const SizedBox(height: 14),
          _buildOnboardingSettingsCard([
            _buildSwitchRow(
              icon: Icons.notifications_active_outlined,
              iconColor:
                  colors.isDark ? AppColors.warningOnDark : AppColors.warning,
              title: l10n.onboardingUnattendedTitle,
              description: l10n.onboardingUnattendedDesc,
              value: settings.notifyUnattendedSubjects,
              onChanged: (v) => notifier.updateSettings(
                settings.copyWith(notifyUnattendedSubjects: v),
              ),
            ),
            if (settings.notifyUnattendedSubjects)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Row(
                  children: [3, 5, 7, 12].map((days) {
                    final isSelected = settings.unattendedDaysThreshold == days;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: days == 12 ? 0 : 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => notifier.updateSettings(
                            settings.copyWith(unattendedDaysThreshold: days),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : colors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : colors.border,
                              ),
                            ),
                            child: Text(
                              l10n.statsDaysCount(days),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            Divider(height: 1, color: colors.border),
            _buildStepperRow(
              icon: Icons.backup_outlined,
              iconColor:
                  colors.isDark ? AppColors.indigoOnDark : AppColors.indigo,
              title: l10n.onboardingBackupFreqTitle,
              description: l10n.onboardingBackupFreqDesc,
              valueLabel: l10n.onboardingBackupDaysValue(_autoBackupDays),
              canDecrement: _autoBackupDays > 5,
              canIncrement: _autoBackupDays < 90,
              stackBelow: true,
              onDecrement: () async {
                final next = (_autoBackupDays - 5).clamp(5, 90);
                await BackupService.setAutoBackupDays(next);
                if (mounted) setState(() => _autoBackupDays = next);
              },
              onIncrement: () async {
                final next = (_autoBackupDays + 5).clamp(5, 90);
                await BackupService.setAutoBackupDays(next);
                if (mounted) setState(() => _autoBackupDays = next);
              },
            ),
          ]),
          const SizedBox(height: 14),
          _buildOnboardingSettingsCard([
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildIconBadge(
                        Icons.palette_outlined,
                        AppColors.primaryAdaptive(colors.isDark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.onboardingThemeTitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.onboardingThemeDesc,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: AppThemePreference.values.map((pref) {
                      final isSelected = settings.themePreference == pref;
                      final icon = switch (pref) {
                        AppThemePreference.light => Icons.light_mode_rounded,
                        AppThemePreference.dark => Icons.dark_mode_rounded,
                        AppThemePreference.system =>
                          Icons.brightness_auto_rounded,
                      };
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: pref == AppThemePreference.values.last
                                ? 0
                                : 8,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => notifier.updateSettings(
                              settings.copyWith(themePreference: pref),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : colors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : colors.border,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon,
                                    size: 16,
                                    color: isSelected
                                        ? Colors.white
                                        : colors.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      pref.localizedName(l10n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white
                                            : colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(
              top: BorderSide(color: colors.border),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _completeOnboarding,
              icon: const Icon(Icons.rocket_launch_rounded, size: 18),
              label: Text(
                _selectedSubjects.isNotEmpty
                    ? l10n.onboardingStartWithCount(_selectedSubjects.length)
                    : l10n.onboardingStartStudying,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOnboardingSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildIconBadge(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIconBadge(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildStepperRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required String valueLabel,
    required bool canDecrement,
    required bool canIncrement,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    bool stackBelow = false,
  }) {
    final stepper = Container(
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: stackBelow ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: stackBelow
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          IconButton(
            onPressed: canDecrement ? onDecrement : null,
            icon: const Icon(Icons.remove_rounded, size: 18),
            visualDensity: VisualDensity.compact,
            constraints: BoxConstraints(
              minWidth: stackBelow ? 48 : 34,
              minHeight: stackBelow ? 38 : 34,
            ),
            padding: EdgeInsets.zero,
            color: colors.textPrimary,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              valueLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            onPressed: canIncrement ? onIncrement : null,
            icon: const Icon(Icons.add_rounded, size: 18),
            visualDensity: VisualDensity.compact,
            constraints: BoxConstraints(
              minWidth: stackBelow ? 48 : 34,
              minHeight: stackBelow ? 38 : 34,
            ),
            padding: EdgeInsets.zero,
            color: colors.textPrimary,
          ),
        ],
      ),
    );

    if (stackBelow) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildIconBadge(icon, iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: stepper,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIconBadge(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          stepper,
        ],
      ),
    );
  }
}
