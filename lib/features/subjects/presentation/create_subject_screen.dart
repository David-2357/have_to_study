import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/app_stepper.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../domain/subject_model.dart';

class CreateSubjectScreen extends ConsumerStatefulWidget {
  final String? subjectId;

  const CreateSubjectScreen({super.key, this.subjectId});

  @override
  ConsumerState<CreateSubjectScreen> createState() =>
      _CreateSubjectScreenState();
}

class _CreateSubjectScreenState extends ConsumerState<CreateSubjectScreen> {
  AppColorTheme get colors => context.colors;
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  String _selectedIcon = 'sigma';
  int _selectedColor = 0xFFB74134;
  int _weeklyMinutes = 120;

  int get _estimatedPomos {
    final focusMins = ref.watch(settingsProvider).focusMinutes;
    final validFocusMins = focusMins > 0 ? focusMins : 25;
    return (_weeklyMinutes / validFocusMins).ceil();
  }

  bool _isAnnual = false;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isEditing = false;

  static String _normalizeIconKey(String key) {
    switch (key) {
      case 'math':
        return 'sigma';
      case 'science':
        return 'flask';
      case 'psychology':
        return 'gear';
      case 'art':
        return 'palette';
      case 'language':
        return 'translate';
      case 'law':
        return 'balance';
      case 'medicine':
        return 'health';
      case 'geo':
        return 'globe';
      case 'economy':
        return 'chart';
      case 'bio':
        return 'biotech';
      case 'engineering':
        return 'architecture';
      case 'sports':
        return 'fitness';
      default:
        return key;
    }
  }

  static String _formatWeeklyMinutes(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h ${mins}m';
  }

  static DateTime _calculateDefaultStartDate({required bool isAnnual}) {
    return TimeUtils.calculateDefaultSubjectStartDate(isAnnual: isAnnual);
  }

  static DateTime _calculateDefaultEndDate({required bool isAnnual}) {
    return TimeUtils.calculateDefaultSubjectEndDate(isAnnual: isAnnual);
  }

  static String _localizedIconLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'sigma':
        return l10n.iconMath;
      case 'book':
        return l10n.iconReading;
      case 'code':
        return l10n.iconCode;
      case 'flask':
        return l10n.iconChemistry;
      case 'pencil':
        return l10n.iconWriting;
      case 'gear':
        return l10n.iconPsychology;
      case 'school':
        return l10n.iconAcademic;
      case 'calculate':
        return l10n.iconCalculus;
      case 'palette':
        return l10n.iconDesign;
      case 'music':
        return l10n.iconMusic;
      case 'translate':
        return l10n.iconLanguages;
      case 'balance':
        return l10n.iconLaw;
      case 'health':
        return l10n.iconHealth;
      case 'globe':
        return l10n.iconGeography;
      case 'chart':
        return l10n.iconEconomics;
      case 'biotech':
        return l10n.iconBiology;
      case 'desktop':
        return l10n.iconComputing;
      case 'rocket':
        return l10n.iconPhysics;
      case 'architecture':
        return l10n.iconEngineering;
      case 'fitness':
        return l10n.iconSports;
      case 'history':
        return l10n.iconHistory;
      case 'camera':
        return l10n.iconAudiovisual;
      default:
        return key;
    }
  }

  final List<Map<String, dynamic>> _icons = const [
    {'key': 'sigma', 'icon': Icons.functions},
    {'key': 'book', 'icon': Icons.menu_book_rounded},
    {'key': 'code', 'icon': Icons.code_rounded},
    {'key': 'flask', 'icon': Icons.science_rounded},
    {'key': 'pencil', 'icon': Icons.edit_rounded},
    {'key': 'gear', 'icon': Icons.psychology_rounded},
    {'key': 'school', 'icon': Icons.school_rounded},
    {'key': 'calculate', 'icon': Icons.calculate_rounded},
    {'key': 'palette', 'icon': Icons.palette_rounded},
    {'key': 'music', 'icon': Icons.music_note_rounded},
    {'key': 'translate', 'icon': Icons.translate_rounded},
    {'key': 'balance', 'icon': Icons.account_balance_rounded},
    {'key': 'health', 'icon': Icons.health_and_safety_rounded},
    {'key': 'globe', 'icon': Icons.public_rounded},
    {'key': 'chart', 'icon': Icons.insert_chart_rounded},
    {'key': 'biotech', 'icon': Icons.biotech_rounded},
    {'key': 'desktop', 'icon': Icons.computer_rounded},
    {'key': 'rocket', 'icon': Icons.rocket_launch_rounded},
    {'key': 'architecture', 'icon': Icons.architecture_rounded},
    {'key': 'fitness', 'icon': Icons.fitness_center_rounded},
    {'key': 'history', 'icon': Icons.history_edu_rounded},
    {'key': 'camera', 'icon': Icons.camera_alt_rounded},
  ];

  final List<int> _colors = const [
    0xFFB74134,
    0xFF4F46E5,
    0xFF16A085,
    0xFFE67E22,
    0xFF8E44AD,
    0xFF2563EB,
    0xFF16A34A,
    0xFFD81B60,
  ];

  @override
  void initState() {
    super.initState();
    final subjects = ref.read(subjectsProvider);
    final subject = widget.subjectId != null
        ? subjects.where((s) => s.id == widget.subjectId).firstOrNull
        : null;
    _isEditing = subject != null;

    _nameController = TextEditingController(text: subject?.name ?? '');
    _codeController = TextEditingController(text: subject?.code ?? '');
    if (subject != null) {
      _selectedIcon = _normalizeIconKey(subject.iconKey);
      _selectedColor = subject.colorValue;
      _weeklyMinutes = subject.weeklyGoalMinutes;
      _isAnnual = subject.isAnnual;
      _startDate = subject.startDate ??
          _calculateDefaultStartDate(isAnnual: subject.isAnnual);
      _endDate = subject.endDate ??
          _calculateDefaultEndDate(isAnnual: subject.isAnnual);
    } else {
      _isAnnual = false;
      _startDate = _calculateDefaultStartDate(isAnnual: false);
      _endDate = _calculateDefaultEndDate(isAnnual: false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enableWeeklyGoal =
        ref.watch(settingsProvider).enableSubjectWeeklyGoal;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.commonBack,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/studies'),
        ),
        title: Text(
          _isEditing
              ? context.l10n.createSubjectEditTitle
              : context.l10n.createSubjectNewTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ResponsiveContent(
            maxWidth: 640,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Color(_selectedColor),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          SubjectModel.iconForKey(_selectedIcon),
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_codeController.text.trim().isNotEmpty) ...[
                              AppChip(
                                label: _codeController.text.trim(),
                                variant: AppChipVariant.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              const SizedBox(height: 4),
                            ],
                            Text(
                              _nameController.text.trim().isEmpty
                                  ? context.l10n.createSubjectPreviewTitle
                                  : _nameController.text.trim(),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: _nameController.text.trim().isEmpty
                                    ? colors.textSecondary
                                    : colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              enableWeeklyGoal
                                  ? context.l10n.createSubjectPreviewWithGoal(
                                      _formatWeeklyMinutes(_weeklyMinutes),
                                      _estimatedPomos,
                                      _isAnnual
                                          ? context.l10n.studiesModalityAnnual
                                          : context.l10n.studiesModalitySemester,
                                    )
                                  : (_isAnnual
                                      ? context.l10n.createSubjectAnnualModality
                                      : context
                                          .l10n.createSubjectSemesterModality),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.createSubjectIdentitySection,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.l10n.createSubjectNameLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: context.l10n.createSubjectNameHint,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.l10n.createSubjectCodeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: context.l10n.createSubjectCodeHint,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.createSubjectIconLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: _icons.map((item) {
                            final isSelected = _selectedIcon == item['key'];
                            return Tooltip(
                              message: _localizedIconLabel(
                                item['key'] as String,
                                context.l10n,
                              ),
                              child: Material(
                                color: isSelected
                                    ? colors.surface
                                    : Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: isSelected
                                      ? BorderSide(
                                          color: AppColors.primaryAdaptive(
                                              colors.isDark),
                                          width: 1.5,
                                        )
                                      : BorderSide.none,
                                ),
                                child: InkWell(
                                  onTap: () => setState(() =>
                                      _selectedIcon = item['key'] as String),
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: Icon(
                                      item['icon'] as IconData,
                                      color: isSelected
                                          ? AppColors.primaryAdaptive(
                                              colors.isDark)
                                          : colors.textSecondary,
                                      size: 21,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.createSubjectColorLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _colors.map((colorVal) {
                          final isSelected = _selectedColor == colorVal;
                          return Semantics(
                            button: true,
                            selected: isSelected,
                            label: context.l10n.createSubjectColorSemantic,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedColor = colorVal),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Color(colorVal),
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: colors.textPrimary,
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enableWeeklyGoal
                            ? context.l10n.createSubjectPlanningGoalsSection
                            : context.l10n.createSubjectTermSection,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (enableWeeklyGoal) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color:
                                colors.surfaceVariant.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.createSubjectWeeklyGoal,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.l10n.createSubjectEstPomos(
                                        _estimatedPomos,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AppStepper(
                                valueLabel:
                                    _formatWeeklyMinutes(_weeklyMinutes),
                                onDecrement: _weeklyMinutes > 20
                                    ? () => setState(
                                          () => _weeklyMinutes =
                                              (_weeklyMinutes - 20)
                                                  .clamp(20, 3600),
                                        )
                                    : null,
                                onIncrement: _weeklyMinutes < 3600
                                    ? () => setState(
                                          () => _weeklyMinutes =
                                              (_weeklyMinutes + 20)
                                                  .clamp(20, 3600),
                                        )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        context.l10n.createSubjectTermDuration,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppSegmentedControl<bool>(
                        selected: _isAnnual,
                        onChanged: (annual) {
                          setState(() {
                            _isAnnual = annual;
                            _startDate =
                                _calculateDefaultStartDate(isAnnual: annual);
                            _endDate =
                                _calculateDefaultEndDate(isAnnual: annual);
                          });
                        },
                        segments: [
                          AppSegment(
                            value: false,
                            label: context.l10n.studiesModalitySemester,
                          ),
                          AppSegment(
                            value: true,
                            label: context.l10n.studiesModalityAnnual,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildAcademicPeriodSelector(context),
                      const SizedBox(height: 14),
                      Text(
                        context.l10n.createSubjectStartDate,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Material(
                        color: colors.surfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final minDate = _startDate.isBefore(DateTime(2020))
                                ? _startDate
                                : DateTime(2020);
                            final maxDate = _startDate.isAfter(DateTime(2040))
                                ? _startDate
                                : DateTime(2040);
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: minDate,
                              lastDate: maxDate,
                              locale: Localizations.localeOf(context),
                            );
                            if (picked != null) {
                              setState(() {
                                _startDate = picked;
                                if (_endDate.isBefore(_startDate)) {
                                  _endDate = _isAnnual
                                      ? DateTime(_startDate.year + 1, 6, 30)
                                      : DateTime(
                                          _startDate.year,
                                          _startDate.month + 5,
                                          28,
                                        );
                                }
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.play_circle_outline_rounded,
                                        size: 20,
                                        color: AppColors.primaryAdaptive(
                                            colors.isDark),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          TimeUtils.formatFullDate(
                                            _startDate,
                                            locale: context.l10n.localeName,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  context.l10n.commonChange,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryAdaptive(
                                        colors.isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.l10n.createSubjectEndDate,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Material(
                        color: colors.surfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final minDate = _endDate.isBefore(DateTime(2020))
                                ? _endDate
                                : DateTime(2020);
                            final maxDate = _endDate.isAfter(DateTime(2040))
                                ? _endDate
                                : DateTime(2040);
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _endDate,
                              firstDate: minDate,
                              lastDate: maxDate,
                              locale: Localizations.localeOf(context),
                            );
                            if (picked != null) {
                              setState(() {
                                _endDate = picked;
                                if (_startDate.isAfter(_endDate)) {
                                  _startDate = _endDate
                                      .subtract(const Duration(days: 120));
                                }
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_month_rounded,
                                        size: 20,
                                        color: AppColors.primaryAdaptive(
                                            colors.isDark),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          TimeUtils.formatFullDate(
                                            _endDate,
                                            locale: context.l10n.localeName,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  context.l10n.commonChange,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryAdaptive(
                                        colors.isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (enableWeeklyGoal) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.isDark
                          ? AppColors.teal.withValues(alpha: 0.14)
                          : AppColors.tealLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.teal
                            .withValues(alpha: colors.isDark ? 0.35 : 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: colors.isDark
                              ? AppColors.tealOnDark
                              : AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.l10n.createSubjectWeeklyResetInfo,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (_nameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.createSubjectNameRequired,
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        return;
                      }

                      if (_startDate.isAfter(_endDate)) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.createSubjectDateOrderError,
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        return;
                      }

                      if (_isEditing && widget.subjectId != null) {
                        final subjects = ref.read(subjectsProvider);
                        final existing = subjects
                            .where((s) => s.id == widget.subjectId)
                            .firstOrNull;
                        if (existing != null) {
                          await ref
                              .read(subjectsProvider.notifier)
                              .updateSubject(
                                existing.copyWith(
                                  name: _nameController.text.trim(),
                                  code: _codeController.text.trim(),
                                  iconKey: _selectedIcon,
                                  colorValue: _selectedColor,
                                  isAnnual: _isAnnual,
                                  startDate: _startDate,
                                  endDate: _endDate,
                                  weeklyGoalMinutes: _weeklyMinutes,
                                ),
                              );
                        }
                      } else {
                        await ref.read(subjectsProvider.notifier).createSubject(
                              name: _nameController.text.trim(),
                              code: _codeController.text.trim(),
                              iconKey: _selectedIcon,
                              colorValue: _selectedColor,
                              isAnnual: _isAnnual,
                              startDate: _startDate,
                              endDate: _endDate,
                              weeklyGoalMinutes: _weeklyMinutes,
                            );
                      }

                      if (context.mounted) {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/studies');
                        }
                      }
                    },
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: Text(
                      _isEditing
                          ? context.l10n.commonSaveChanges
                          : context.l10n.createSubjectSaveBtn,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _stepAcademicPeriod(int delta) {
    HapticFeedback.selectionClick();
    final targetOffset = TimeUtils.stepAcademicPeriodOffset(
      isAnnual: _isAnnual,
      startDate: _startDate,
      endDate: _endDate,
      delta: delta,
    );
    final period = TimeUtils.academicPeriodForOffset(
      isAnnual: _isAnnual,
      offset: targetOffset,
    );
    setState(() {
      _startDate = period.startDate;
      _endDate = period.endDate;
    });
  }

  Widget _buildAcademicPeriodSelector(BuildContext context) {
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final match = TimeUtils.matchAcademicPeriod(
      isAnnual: _isAnnual,
      startDate: _startDate,
      endDate: _endDate,
    );
    final matchedOffset = match.matchedOffset;
    final minOff = TimeUtils.minAcademicPeriodOffset(isAnnual: _isAnnual);
    final maxOff = TimeUtils.maxAcademicPeriodOffset(isAnnual: _isAnnual);

    final canStepBack = matchedOffset == null || matchedOffset > minOff;
    final canStepForward = matchedOffset == null || matchedOffset < maxOff;
    final label = TimeUtils.localizedAcademicPeriodLabel(
      l10n: l10n,
      isAnnual: _isAnnual,
      offset: matchedOffset,
    );
    final isCustom = matchedOffset == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.createSubjectPeriodSectionLabel,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              _SubjectPeriodNavButton(
                icon: Icons.chevron_left_rounded,
                semanticLabel: l10n.createSubjectPeriodPrevTooltip,
                onTap: canStepBack ? () => _stepAcademicPeriod(-1) : null,
                colors: colors,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Padding(
                    key: ValueKey(
                      '${_isAnnual ? 'y' : 's'}_${matchedOffset ?? 'custom'}',
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: isCustom
                            ? AppColors.primaryAdaptive(colors.isDark)
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              _SubjectPeriodNavButton(
                icon: Icons.chevron_right_rounded,
                semanticLabel: l10n.createSubjectPeriodNextTooltip,
                onTap: canStepForward ? () => _stepAcademicPeriod(1) : null,
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubjectPeriodNavButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final AppColorTheme colors;

  const _SubjectPeriodNavButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 44,
              height: 40,
              child: Icon(
                icon,
                size: 22,
                color: enabled ? colors.textPrimary : colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
