import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/providers.dart';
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

  static String _getMonthName(int month) {
    const months = [
      '',
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    return month >= 1 && month <= 12 ? months[month] : '';
  }

  final List<Map<String, dynamic>> _icons = const [
    {'key': 'sigma', 'icon': Icons.functions, 'label': 'Matemáticas'},
    {'key': 'book', 'icon': Icons.menu_book_rounded, 'label': 'Lectura'},
    {'key': 'code', 'icon': Icons.code_rounded, 'label': 'Programación'},
    {'key': 'flask', 'icon': Icons.science_rounded, 'label': 'Química'},
    {'key': 'pencil', 'icon': Icons.edit_rounded, 'label': 'Redacción'},
    {'key': 'gear', 'icon': Icons.psychology_rounded, 'label': 'Psicología'},
    {'key': 'school', 'icon': Icons.school_rounded, 'label': 'Académico'},
    {'key': 'calculate', 'icon': Icons.calculate_rounded, 'label': 'Cálculo'},
    {'key': 'palette', 'icon': Icons.palette_rounded, 'label': 'Diseño'},
    {'key': 'music', 'icon': Icons.music_note_rounded, 'label': 'Música'},
    {'key': 'translate', 'icon': Icons.translate_rounded, 'label': 'Idiomas'},
    {'key': 'balance', 'icon': Icons.account_balance_rounded, 'label': 'Derecho'},
    {'key': 'health', 'icon': Icons.health_and_safety_rounded, 'label': 'Salud'},
    {'key': 'globe', 'icon': Icons.public_rounded, 'label': 'Geografía'},
    {'key': 'chart', 'icon': Icons.insert_chart_rounded, 'label': 'Economía'},
    {'key': 'biotech', 'icon': Icons.biotech_rounded, 'label': 'Biología'},
    {'key': 'desktop', 'icon': Icons.computer_rounded, 'label': 'Informática'},
    {'key': 'rocket', 'icon': Icons.rocket_launch_rounded, 'label': 'Física'},
    {
      'key': 'architecture',
      'icon': Icons.architecture_rounded,
      'label': 'Ingeniería',
    },
    {
      'key': 'fitness',
      'icon': Icons.fitness_center_rounded,
      'label': 'Deporte',
    },
    {'key': 'history', 'icon': Icons.history_edu_rounded, 'label': 'Historia'},
    {'key': 'camera', 'icon': Icons.camera_alt_rounded, 'label': 'Audiovisual'},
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
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/studies'),
        ),
        title: Text(_isEditing ? 'Editar asignatura' : 'Nueva asignatura'),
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
                                  ? 'Vista previa de asignatura'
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
                                  ? '${_formatWeeklyMinutes(_weeklyMinutes)}/sem (~$_estimatedPomos pomos) · ${_isAnnual ? 'Anual' : 'Semestral'}'
                                  : (_isAnnual
                                      ? 'Modalidad anual'
                                      : 'Modalidad semestral'),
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
                        'Identidad académica',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Nombre de la asignatura',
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
                        decoration:
                            const InputDecoration(hintText: 'Ej. Física Cuántica'),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Código o abreviatura (opcional)',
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
                        decoration:
                            const InputDecoration(hintText: 'Ej. FIS-201'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Icono representativo',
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
                              message: item['label'] as String,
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
                        'Color de identificación',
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
                            label: 'Color de asignatura',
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
                            ? 'Planificación y metas'
                            : 'Periodo lectivo',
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
                                      'Meta semanal',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '~$_estimatedPomos ${_estimatedPomos == 1 ? 'pomodoro estimado' : 'pomodoros estimados'}',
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
                                onDecrement: _weeklyMinutes > 5
                                    ? () => setState(() => _weeklyMinutes -= 5)
                                    : null,
                                onIncrement: _weeklyMinutes < 3600
                                    ? () => setState(() => _weeklyMinutes += 5)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        'Duración del periodo',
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
                        segments: const [
                          AppSegment(value: false, label: 'Semestral'),
                          AppSegment(value: true, label: 'Anual'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Fecha de inicio',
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
                              locale: const Locale('es', 'ES'),
                              helpText: 'FECHA DE INICIO',
                              cancelText: 'CANCELAR',
                              confirmText: 'ACEPTAR',
                              fieldHintText: 'dd/mm/aaaa',
                              fieldLabelText: 'Fecha de inicio',
                              errorFormatText:
                                  'Formato de fecha no válido (dd/mm/aaaa)',
                              errorInvalidText:
                                  'Fecha fuera del rango permitido',
                              builder: (context, child) {
                                return Localizations.override(
                                  context: context,
                                  locale: const Locale('es', 'ES'),
                                  child: child!,
                                );
                              },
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
                                          '${_startDate.day} de ${_getMonthName(_startDate.month)} de ${_startDate.year}',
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
                                  'Cambiar',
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
                        'Fecha de finalización',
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
                              locale: const Locale('es', 'ES'),
                              helpText: 'FECHA DE FINALIZACIÓN',
                              cancelText: 'CANCELAR',
                              confirmText: 'ACEPTAR',
                              fieldHintText: 'dd/mm/aaaa',
                              fieldLabelText: 'Fecha de fin',
                              errorFormatText:
                                  'Formato de fecha no válido (dd/mm/aaaa)',
                              errorInvalidText:
                                  'Fecha fuera del rango permitido',
                              builder: (context, child) {
                                return Localizations.override(
                                  context: context,
                                  locale: const Locale('es', 'ES'),
                                  child: child!,
                                );
                              },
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
                                          '${_endDate.day} de ${_getMonthName(_endDate.month)} de ${_endDate.year}',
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
                                  'Cambiar',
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
                            'Tu progreso semanal se reinicia cada semana para ayudarte a mantener un ritmo constante.',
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
                            const SnackBar(
                              content: Text(
                                'Escribe el nombre de la asignatura',
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        return;
                      }

                      if (_startDate.isAfter(_endDate)) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'La fecha de inicio debe ser anterior o igual a la de fin',
                              ),
                              duration: Duration(seconds: 2),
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
                      _isEditing ? 'Guardar cambios' : 'Guardar asignatura',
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
}
