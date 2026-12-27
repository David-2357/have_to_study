import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_stepper.dart';
import '../domain/academic_event_model.dart';

class CreateEventSheet extends ConsumerStatefulWidget {
  final String? preselectedSubjectId;
  final AcademicEventModel? eventToEdit;
  final DateTime? initialDate;

  const CreateEventSheet({
    super.key,
    this.preselectedSubjectId,
    this.eventToEdit,
    this.initialDate,
  });

  @override
  ConsumerState<CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends ConsumerState<CreateEventSheet> {
  AppColorTheme get colors => context.colors;
  late EventType _selectedType;
  late String _selectedSubjectId;
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _weightController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _includeTime;
  late bool _hasGoal;
  late int _targetMinutes;
  late bool _isPriority;

  bool get _isEditing => widget.eventToEdit != null;

  String get _estimatedPomosStr {
    final focusMins = ref.watch(settingsProvider).focusMinutes;
    final validFocusMins = focusMins > 0 ? focusMins : 25;
    final pomos = _targetMinutes / validFocusMins;
    if (pomos == pomos.roundToDouble()) {
      return pomos.toInt().toString();
    }
    return pomos.toStringAsFixed(1);
  }

  String _formatTargetMinutes(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h ${mins.toString().padLeft(2, '0')}m';
  }

  @override
  void initState() {
    super.initState();
    final event = widget.eventToEdit;
    final activeSubjects =
        ref.read(subjectsProvider).where((s) => s.isActive).toList();

    _selectedType = event?.type ?? EventType.exam;
    final preferredId = event?.subjectId ?? widget.preselectedSubjectId;
    _selectedSubjectId = (preferredId != null &&
            activeSubjects.any((s) => s.id == preferredId))
        ? preferredId
        : (activeSubjects.firstOrNull?.id ?? '');

    _titleController = TextEditingController(text: event?.title ?? '');
    _notesController = TextEditingController(text: event?.description ?? '');
    _weightController = TextEditingController(
      text: event != null && event.academicWeight > 0
          ? event.academicWeight.toString()
          : '',
    );

    _selectedDate = event?.dueAt ??
        widget.initialDate ??
        DateTime.now().add(const Duration(days: 3));
    _selectedTime = event != null
        ? TimeOfDay(hour: event.dueAt.hour, minute: event.dueAt.minute)
        : const TimeOfDay(hour: 10, minute: 0);
    final focusMins = ref.read(settingsProvider).focusMinutes;
    final validFocusMins = focusMins > 0 ? focusMins : 25;

    _includeTime = event?.hasDueTime ?? false;
    _hasGoal = event?.hasGoal ?? _selectedType.defaultHasGoal;
    _targetMinutes = event?.targetMinutes ?? (validFocusMins * 4);
    _isPriority = event?.isPriority ?? _selectedType.defaultIsPriority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final use24Hour = ref.watch(settingsProvider).use24HourFormat;
    final subjects = ref
        .watch(subjectsProvider)
        .where((s) => s.isActive)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final topPadding = MediaQuery.paddingOf(context).top;
    final availableHeight = MediaQuery.sizeOf(context).height - topPadding;

    // Bloqueo completo si no existe ninguna asignatura activa (o la actividad editada pertenece a una materia inactiva)
    final editingInactiveSubject = _isEditing &&
        widget.eventToEdit != null &&
        !subjects.any((s) => s.id == widget.eventToEdit!.subjectId);

    if (subjects.isEmpty || editingInactiveSubject) {
      return Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              AppEmptyState(
                compact: true,
                icon: Icons.school_outlined,
                iconColor: AppColors.primary,
                title: editingInactiveSubject
                    ? context.l10n.createEventInactiveTitle
                    : context.l10n.createEventNeedSubjectTitle,
                description: editingInactiveSubject
                    ? context.l10n.createEventInactiveDesc
                    : context.l10n.createEventNeedSubjectDesc,
                actionLabel: editingInactiveSubject
                    ? context.l10n.commonGotIt
                    : context.l10n.selectActivityCreateSubject,
                actionIcon:
                    editingInactiveSubject ? null : Icons.add_rounded,
                primaryAction: true,
                onAction: () {
                  Navigator.pop(context);
                  if (!editingInactiveSubject) {
                    context.push('/create-subject');
                  }
                },
              ),
            ],
          ),
        ),
      );
    }

    if (!subjects.any((s) => s.id == _selectedSubjectId)) {
      _selectedSubjectId = subjects.first.id;
    }

    final selectedDateTimePreview = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: availableHeight * 0.88,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _isEditing
                          ? context.l10n.createEventEditTitle
                          : context.l10n.createEventNewTitle,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.commonClose,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                context.l10n.createEventTypeLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTypeCard(
                      EventType.exam,
                      context.l10n.eventTypeExam,
                      Icons.edit_calendar_rounded,
                    ),
                    const SizedBox(width: 8),
                    _buildTypeCard(
                      EventType.assignment,
                      context.l10n.eventTypeAssignment,
                      Icons.folder_zip_rounded,
                    ),
                    const SizedBox(width: 8),
                    _buildTypeCard(
                      EventType.academicActivity,
                      context.l10n.eventTypeActivity,
                      Icons.checklist_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.createEventSubjectLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              if (subjects.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.createEventCreateSubjectFirst,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/create-subject');
                        },
                        child: Text(context.l10n.commonCreate),
                      ),
                    ],
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: subjects.map((sub) {
                      final isSelected = _selectedSubjectId == sub.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: isSelected,
                          showCheckmark: false,
                          avatar: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : sub.displayColor(colors.isDark),
                              shape: BoxShape.circle,
                            ),
                          ),
                          label: Text(
                            sub.code.isNotEmpty
                                ? '${sub.name} (${sub.code})'
                                : sub.name,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                isSelected ? Colors.white : colors.textPrimary,
                          ),
                          selectedColor: AppColors.primary,
                          backgroundColor: colors.surfaceVariant,
                          side: BorderSide(
                            color:
                                isSelected ? AppColors.primary : colors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedSubjectId = sub.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                context.l10n.createEventTitleLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.createEventTitleHint,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                context.l10n.createEventNotesLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _notesController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.createEventNotesHint,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.createEventDueDateLabel,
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
                            borderRadius: BorderRadius.circular(14),
                            onTap: () async {
                              final minDate = _selectedDate
                                      .isBefore(DateTime(2020))
                                  ? _selectedDate
                                      .subtract(const Duration(days: 30))
                                  : DateTime(2020);
                              final maxDate = _selectedDate
                                      .isAfter(DateTime(2040))
                                  ? _selectedDate.add(const Duration(days: 365))
                                  : DateTime(2040);
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: minDate,
                                lastDate: maxDate,
                                locale: Localizations.localeOf(context),
                              );
                              if (picked != null) {
                                setState(() => _selectedDate = picked);
                              }
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 16,
                                      color: AppColors.primaryAdaptive(
                                          colors.isDark),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        DateFormat(
                                          'EEE, d MMM',
                                          context.l10n.localeName,
                                        ).format(_selectedDate),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                context.l10n.createEventDueTimeLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 22,
                              child: Switch(
                                value: _includeTime,
                                activeThumbColor: Colors.white,
                                activeTrackColor: AppColors.primary,
                                onChanged: (val) =>
                                    setState(() => _includeTime = val),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Material(
                          color: colors.surfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: colors.border),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _includeTime
                                ? () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: _selectedTime,
                                    );
                                    if (picked != null) {
                                      setState(() => _selectedTime = picked);
                                    }
                                  }
                                : () => setState(() => _includeTime = true),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 16,
                                      color: _includeTime
                                          ? AppColors.primaryAdaptive(
                                              colors.isDark)
                                          : colors.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _includeTime
                                            ? TimeUtils.formatTime(
                                                selectedDateTimePreview,
                                                use24Hour: use24Hour,
                                                locale: context.l10n.localeName,
                                              )
                                            : context.l10n.commonAllDay,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: _includeTime
                                              ? colors.textPrimary
                                              : colors.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.flag_rounded,
                          size: 20,
                          color: _hasGoal
                              ? AppColors.primaryAdaptive(colors.isDark)
                              : colors.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.createEventStudyGoal,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (!_hasGoal)
                                Text(
                                  context.l10n.createEventNoStudyGoalSub,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _hasGoal,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                          onChanged: (val) => setState(() => _hasGoal = val),
                        ),
                      ],
                    ),
                    if (_hasGoal) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n
                                  .createEventEstPomos(_estimatedPomosStr),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppStepper(
                            valueLabel: _formatTargetMinutes(_targetMinutes),
                            onDecrement: _targetMinutes > 10
                                ? () => setState(
                                      () => _targetMinutes =
                                          (_targetMinutes - 10).clamp(10, 5940),
                                    )
                                : null,
                            onIncrement: _targetMinutes < 5940
                                ? () => setState(
                                      () => _targetMinutes =
                                          (_targetMinutes + 10).clamp(10, 5940),
                                    )
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.percent_rounded,
                      color: colors.isDark
                          ? AppColors.tealOnDark
                          : AppColors.teal,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.createEventWeightLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 78,
                      child: TextField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: colors.surface,
                          hintText: '30',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          suffixText: '%',
                          suffixStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _isPriority
                      ? (colors.isDark
                          ? AppColors.warning.withValues(alpha: 0.16)
                          : AppColors.warningLight)
                      : colors.surfaceVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isPriority
                        ? (colors.isDark
                            ? AppColors.warningOnDark.withValues(alpha: 0.6)
                            : AppColors.warning.withValues(alpha: 0.5))
                        : colors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isPriority
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _isPriority
                          ? (colors.isDark
                              ? AppColors.warningOnDark
                              : AppColors.warning)
                          : colors.textSecondary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.commonPriorityActivity,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            _isPriority
                                ? context.l10n.createEventPriorityActiveSub
                                : context.l10n.createEventPriorityInactiveSub,
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isPriority,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.warning,
                      onChanged: (val) => setState(() => _isPriority = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (_titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              context.l10n.createEventTitleRequired,
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      return;
                    }

                    final validSubjectExists =
                        subjects.any((s) => s.id == _selectedSubjectId);
                    if (_selectedSubjectId.isEmpty || !validSubjectExists) {
                      if (subjects.isNotEmpty) {
                        _selectedSubjectId = subjects.first.id;
                      } else {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.createEventSubjectRequired,
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        return;
                      }
                    }

                    final dueDateTime = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                      _selectedDate.day,
                      _includeTime ? _selectedTime.hour : 23,
                      _includeTime ? _selectedTime.minute : 59,
                    );

                    final parsedWeight =
                        (int.tryParse(_weightController.text) ?? 0)
                            .clamp(0, 100);

                    final AcademicEventModel savedEvent;
                    if (_isEditing && widget.eventToEdit != null) {
                      final updated = widget.eventToEdit!.copyWith(
                        subjectId: _selectedSubjectId,
                        title: _titleController.text.trim(),
                        type: _selectedType,
                        description: _notesController.text.trim(),
                        dueAt: dueDateTime,
                        hasDueTime: _includeTime,
                        hasGoal: _hasGoal,
                        targetMinutes: _targetMinutes,
                        academicWeight: parsedWeight,
                        isPriority: _isPriority,
                      );
                      await ref
                          .read(academicEventsProvider.notifier)
                          .updateEvent(updated);
                      savedEvent = updated;
                    } else {
                      savedEvent = await ref
                          .read(academicEventsProvider.notifier)
                          .createEvent(
                            subjectId: _selectedSubjectId,
                            title: _titleController.text.trim(),
                            type: _selectedType,
                            description: _notesController.text.trim(),
                            dueAt: dueDateTime,
                            hasDueTime: _includeTime,
                            hasGoal: _hasGoal,
                            targetMinutes: _targetMinutes,
                            academicWeight: parsedWeight,
                            isPriority: _isPriority,
                          );
                    }

                    if (context.mounted) {
                      Navigator.pop(context, savedEvent);
                    }
                  },
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text(
                    _isEditing
                        ? context.l10n.commonSaveChanges
                        : context.l10n.createEventSaveBtn,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    context.l10n.commonCancel,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard(EventType type, String label, IconData icon) {
    final isSelected = _selectedType == type;
    final fgColor = isSelected
        ? type.displayForegroundColor(colors.isDark)
        : colors.textSecondary;
    final bgColor = isSelected
        ? type.displayBackgroundColor(colors.isDark)
        : colors.surfaceVariant;
    final borderColor = isSelected ? fgColor : colors.border;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Material(
          color: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: borderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: () => setState(() {
              _selectedType = type;
              if (!_isEditing) {
                _hasGoal = type.defaultHasGoal;
                _isPriority = type.defaultIsPriority;
              }
            }),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fgColor, size: 22),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.15,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? fgColor : colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
