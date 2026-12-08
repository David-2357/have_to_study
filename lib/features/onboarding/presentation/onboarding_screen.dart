import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../subjects/domain/subject_model.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSubjectPreset {
  final String name;
  final String code;
  final String iconKey;
  final int colorValue;

  const _OnboardingSubjectPreset({
    required this.name,
    required this.code,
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
        name: 'Matemáticas', code: 'MAT', iconKey: 'math', colorValue: 0xFF4F46E5),
    _OnboardingSubjectPreset(
        name: 'Física', code: 'FIS', iconKey: 'rocket', colorValue: 0xFF16A085),
    _OnboardingSubjectPreset(
        name: 'Programación', code: 'CS', iconKey: 'code', colorValue: 0xFFB74134),
    _OnboardingSubjectPreset(
        name: 'Historia', code: 'HIS', iconKey: 'book', colorValue: 0xFFE67E22),
    _OnboardingSubjectPreset(
        name: 'Química', code: 'QUI', iconKey: 'science', colorValue: 0xFF27AE60),
    _OnboardingSubjectPreset(
        name: 'Idiomas', code: 'IDI', iconKey: 'translate', colorValue: 0xFF2980B9),
    _OnboardingSubjectPreset(
        name: 'Economía', code: 'ECO', iconKey: 'chart', colorValue: 0xFF8E44AD),
    _OnboardingSubjectPreset(
        name: 'Derecho', code: 'DER', iconKey: 'balance', colorValue: 0xFF34495E),
    _OnboardingSubjectPreset(
        name: 'Biología', code: 'BIO', iconKey: 'biotech', colorValue: 0xFF00897B),
    _OnboardingSubjectPreset(
        name: 'Diseño', code: 'DIS', iconKey: 'palette', colorValue: 0xFFD81B60),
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
    final words = text.split(RegExp(r'\s+'));
    String code =
        words.map((w) => w.isNotEmpty ? w[0] : '').take(3).join().toUpperCase();
    if (code.length < 3 && text.length >= 3) {
      code = text.substring(0, 3).toUpperCase();
    }

    setState(() {
      _selectedSubjects.add(
        _OnboardingSubjectPreset(
          name: text,
          code: code,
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
          ),
        );

    final defaultStart =
        TimeUtils.calculateDefaultSubjectStartDate(isAnnual: false);
    final defaultEnd =
        TimeUtils.calculateDefaultSubjectEndDate(isAnnual: false);
    for (final s in _selectedSubjects) {
      await ref.read(subjectsProvider.notifier).createSubject(
            name: s.name,
            code: s.code,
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
                                : l10n.onboardingStep2Title,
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
                              value: _currentPage == 0 ? 0.5 : 1.0,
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
                    _buildSubjectsPage(l10n),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 82,
            height: 82,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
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
              onPressed: () {
                FocusScope.of(context).unfocus();
                _pageController.nextPage(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                );
              },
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

  Widget _buildSubjectsPage(AppLocalizations l10n) {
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
                code: preset.code,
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
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _completeOnboarding,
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
}
