import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../academic_events/domain/academic_event_model.dart';
import '../../../subjects/domain/subject_model.dart';
import '../../domain/pomodoro_models.dart';

/// Deletes [session] and shows a floating [SnackBar] with an Undo action that
/// restores the session and recalculates subject & activity study statistics.
Future<void> deleteFocusSessionWithUndo({
  required BuildContext context,
  required WidgetRef ref,
  required FocusSessionModel session,
  ScaffoldMessengerState? messengerOverride,
  VoidCallback? onDeletedBeforeToast,
}) async {
  HapticFeedback.lightImpact();
  final notifier = ref.read(focusSessionsProvider.notifier);
  final messenger = messengerOverride ?? ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;

  await notifier.deleteSession(session.id);
  onDeletedBeforeToast?.call();

  if (messenger == null || !messenger.mounted) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        persist: false,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        dismissDirection: DismissDirection.horizontal,
        content: Text(l10n.historyDeletedSnackbar),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () {
            unawaited(notifier.restoreSession(session));
          },
        ),
      ),
    );
}

/// Bottom sheet for editing a recorded focus session.
class EditSessionSheet extends ConsumerStatefulWidget {
  final FocusSessionModel session;
  final ScaffoldMessengerState? messengerOverride;

  const EditSessionSheet({
    super.key,
    required this.session,
    this.messengerOverride,
  });

  static Future<void> show(
    BuildContext context,
    FocusSessionModel session, {
    ScaffoldMessengerState? messengerOverride,
  }) {
    final resolvedMessenger =
        messengerOverride ?? ScaffoldMessenger.maybeOf(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditSessionSheet(
        session: session,
        messengerOverride: resolvedMessenger,
      ),
    );
  }

  @override
  ConsumerState<EditSessionSheet> createState() => _EditSessionSheetState();
}

class _EditSessionSheetState extends ConsumerState<EditSessionSheet> {
  late final TextEditingController _durationMinutesController;
  late final int _initialMinutes;
  String? _selectedSubjectId;
  String? _selectedEventId;
  late DateTime _startedAt;
  late DateTime _completedAt;
  late bool _splitDates;
  bool _isSaving = false;

  static const List<int> _quickMinutes = [15, 25, 30, 45, 50, 60, 90];

  bool _isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    _initialMinutes =
        (widget.session.durationSeconds / 60).round().clamp(1, 999);
    _durationMinutesController =
        TextEditingController(text: _initialMinutes.toString());
    _selectedSubjectId = widget.session.subjectId;
    _selectedEventId = widget.session.academicEventId;
    _startedAt = widget.session.startedAt.toLocal();
    _completedAt = widget.session.completedAt.toLocal();
    _splitDates = !_isSameCalendarDay(_startedAt, _completedAt);
  }

  int _durationSecondsFor(int durationMinutes) {
    return durationMinutes == _initialMinutes
        ? widget.session.durationSeconds
        : (durationMinutes * 60);
  }

  /// Keeps [_startedAt] untouched unless the `start..end` span is shorter than
  /// the selected study duration, in which case start is shifted backward.
  DateTime _resolveStartedAtFor(int durationMinutes) {
    final minSpan = Duration(seconds: _durationSecondsFor(durationMinutes));
    if (minSpan.inSeconds <= 0) return _startedAt;
    if (_completedAt.difference(_startedAt) < minSpan) {
      return _completedAt.subtract(minSpan);
    }
    return _startedAt;
  }

  int get _currentDurationMinutes =>
      (int.tryParse(_durationMinutesController.text.trim()) ?? _initialMinutes)
          .clamp(1, 999);

  @override
  void dispose() {
    _durationMinutesController.dispose();
    super.dispose();
  }

  Future<void> _dismissKeyboardAndSettle() async {
    FocusManager.instance.primaryFocus?.unfocus();
    var waited = 0;
    while (mounted &&
        MediaQuery.viewInsetsOf(context).bottom > 0 &&
        waited < 900) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      waited += 40;
    }
    if (waited > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void _stepMinutes(int delta) {
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    final current =
        int.tryParse(_durationMinutesController.text.trim()) ?? 25;
    final next = (current + delta).clamp(1, 999);
    _durationMinutesController.text = next.toString();
    setState(() {
      _startedAt = _resolveStartedAtFor(next);
    });
  }

  Future<DateTime?> _showLocalizedDatePicker(DateTime initial) async {
    await _dismissKeyboardAndSettle();
    if (!mounted) return null;
    final l10n = context.l10n;
    final activeLocale = Localizations.localeOf(context);
    final minDate = initial.isBefore(DateTime(2020)) ? initial : DateTime(2020);
    final maxDate =
        initial.isAfter(DateTime.now().add(const Duration(days: 365)))
            ? initial
            : DateTime.now().add(const Duration(days: 365));

    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
      locale: activeLocale,
      helpText: l10n.pickerSelectDate,
      cancelText: l10n.pickerCancel,
      confirmText: l10n.pickerAccept,
      fieldHintText: l10n.pickerDateHint,
      fieldLabelText: l10n.pickerDateLabel,
      errorFormatText: l10n.pickerInvalidFormat,
      errorInvalidText: l10n.pickerOutOfRange,
      builder: (context, child) {
        return Localizations.override(
          context: context,
          locale: activeLocale,
          child: Theme(data: Theme.of(context), child: child!),
        );
      },
    );
  }

  Future<TimeOfDay?> _showLocalizedTimePicker(DateTime initial) async {
    await _dismissKeyboardAndSettle();
    if (!mounted) return null;
    final l10n = context.l10n;
    final activeLocale = Localizations.localeOf(context);
    final use24Hour = ref.read(settingsProvider).use24HourFormat;

    return showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: l10n.pickerSelectTime,
      cancelText: l10n.pickerCancel,
      confirmText: l10n.pickerAccept,
      hourLabelText: l10n.pickerHourLabel,
      minuteLabelText: l10n.pickerMinuteLabel,
      errorInvalidText: l10n.pickerInvalidTime,
      builder: (context, child) {
        return Localizations.override(
          context: context,
          locale: activeLocale,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(alwaysUse24HourFormat: use24Hour),
            child: child!,
          ),
        );
      },
    );
  }

  Future<void> _pickSharedDate() async {
    final pickedDate = await _showLocalizedDatePicker(_completedAt);
    if (pickedDate == null || !mounted) return;
    setState(() {
      _startedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _startedAt.hour,
        _startedAt.minute,
      );
      _completedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _completedAt.hour,
        _completedAt.minute,
      );
      final adjustedStart = _resolveStartedAtFor(_currentDurationMinutes);
      _startedAt = adjustedStart;
      if (!_isSameCalendarDay(_startedAt, _completedAt)) {
        _splitDates = true;
      }
    });
  }

  Future<void> _pickStartDate() async {
    final pickedDate = await _showLocalizedDatePicker(_startedAt);
    if (pickedDate == null || !mounted) return;
    setState(() {
      _startedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _startedAt.hour,
        _startedAt.minute,
      );
      _startedAt = _resolveStartedAtFor(_currentDurationMinutes);
    });
  }

  Future<void> _pickStartTime() async {
    final pickedTime = await _showLocalizedTimePicker(_startedAt);
    if (pickedTime == null || !mounted) return;
    setState(() {
      _startedAt = DateTime(
        _startedAt.year,
        _startedAt.month,
        _startedAt.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _startedAt = _resolveStartedAtFor(_currentDurationMinutes);
    });
  }

  Future<void> _pickDate() async {
    final pickedDate = await _showLocalizedDatePicker(_completedAt);
    if (pickedDate == null || !mounted) return;
    setState(() {
      _completedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _completedAt.hour,
        _completedAt.minute,
      );
      _startedAt = _resolveStartedAtFor(_currentDurationMinutes);
    });
  }

  Future<void> _pickTime() async {
    final pickedTime = await _showLocalizedTimePicker(_completedAt);
    if (pickedTime == null || !mounted) return;
    setState(() {
      _completedAt = DateTime(
        _completedAt.year,
        _completedAt.month,
        _completedAt.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _startedAt = _resolveStartedAtFor(_currentDurationMinutes);
    });
  }

  Future<void> _pickSubject(
    List<SubjectModel> subjects,
    List<AcademicEventModel> events,
  ) async {
    await _dismissKeyboardAndSettle();
    if (!mounted) return;
    final colors = context.colors;
    final l10n = context.l10n;

    final result = await showModalBottomSheet<({String? id})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surface,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final sheetColors = sheetCtx.colors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.editSessionSubjectLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: sheetColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _OptionPickerTile(
                        label: l10n.editSessionGeneralNone,
                        leading: Icon(
                          Icons.school_outlined,
                          size: 18,
                          color: sheetColors.textSecondary,
                        ),
                        isSelected: _selectedSubjectId == null,
                        onTap: () =>
                            Navigator.of(sheetCtx).pop((id: null as String?)),
                      ),
                      for (final sub in subjects)
                        _OptionPickerTile(
                          label: sub.name,
                          trailingBadge: sub.code.isNotEmpty ? sub.code : null,
                          leading: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: sub.displayColor(sheetColors.isDark),
                              shape: BoxShape.circle,
                            ),
                          ),
                          isSelected: _selectedSubjectId == sub.id,
                          onTap: () =>
                              Navigator.of(sheetCtx).pop((id: sub.id)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        _selectedSubjectId = result.id;
        if (_selectedEventId != null) {
          final match =
              events.where((e) => e.id == _selectedEventId).firstOrNull;
          if (match == null || match.subjectId != result.id) {
            _selectedEventId = null;
          }
        }
      });
    }
  }

  Future<void> _pickActivity(List<AcademicEventModel> availableEvents) async {
    await _dismissKeyboardAndSettle();
    if (!mounted) return;
    final colors = context.colors;
    final l10n = context.l10n;

    final result = await showModalBottomSheet<({String? id})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surface,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final sheetColors = sheetCtx.colors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.editSessionActivityLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: sheetColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _OptionPickerTile(
                        label: l10n.editSessionFreeNoActivity,
                        leading: Icon(
                          Icons.menu_book_outlined,
                          size: 18,
                          color: sheetColors.textSecondary,
                        ),
                        isSelected: _selectedEventId == null,
                        onTap: () =>
                            Navigator.of(sheetCtx).pop((id: null as String?)),
                      ),
                      for (final evt in availableEvents)
                        _OptionPickerTile(
                          label: evt.title,
                          strikeThrough: evt.isCompleted,
                          leading: AppChip(
                            label: evt.type.localizedDisplayName(l10n),
                            variant: AppChipVariant.custom,
                            customBackgroundColor: evt.type
                                .displayBackgroundColor(sheetColors.isDark),
                            customForegroundColor: evt.type
                                .displayForegroundColor(sheetColors.isDark),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(5),
                            textStyle: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          isSelected: _selectedEventId == evt.id,
                          onTap: () =>
                              Navigator.of(sheetCtx).pop((id: evt.id)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null && mounted) {
      setState(() => _selectedEventId = result.id);
    }
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    final l10n = context.l10n;
    final parsedMinutes = int.tryParse(_durationMinutesController.text.trim());
    if (parsedMinutes == null || parsedMinutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.editSessionInvalidDuration),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSaving = true);
    try {
      final newDurationSeconds = parsedMinutes == _initialMinutes
          ? widget.session.durationSeconds
          : (parsedMinutes * 60);
      final newStartedAt = _resolveStartedAtFor(parsedMinutes);

      final updated = widget.session.copyWith(
        durationSeconds: newDurationSeconds,
        startedAt: newStartedAt,
        completedAt: _completedAt,
        subjectId: _selectedSubjectId,
        academicEventId: _selectedEventId,
        clearSubject: _selectedSubjectId == null,
        clearEvent: _selectedEventId == null,
      );

      final messenger =
          widget.messengerOverride ?? ScaffoldMessenger.maybeOf(context);
      await ref.read(focusSessionsProvider.notifier).updateSession(updated);

      if (mounted) {
        Navigator.of(context).pop();
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.editSessionSaved),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteWithUndo() async {
    if (_isSaving) return;
    await deleteFocusSessionWithUndo(
      context: context,
      ref: ref,
      session: widget.session,
      messengerOverride: widget.messengerOverride,
      onDeletedBeforeToast: () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.colors.textSecondary,
      ),
    );
  }

  Widget _selectorField({
    required VoidCallback onTap,
    required Widget leading,
    required Widget child,
    required IconData trailingIcon,
  }) {
    final colors = context.colors;
    return Material(
      color: colors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 10),
                Expanded(child: child),
                const SizedBox(width: 6),
                Icon(trailingIcon, size: 18, color: colors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final allSubjects = ref.watch(subjectsProvider);
    final subjects = <SubjectModel>[
      ...allSubjects.where((s) => s.isActive),
      if (_selectedSubjectId != null &&
          !allSubjects.any((s) => s.id == _selectedSubjectId && s.isActive))
        ...allSubjects.where((s) => s.id == _selectedSubjectId),
    ];
    final events = ref.watch(academicEventsProvider);
    final settings = ref.watch(settingsProvider);
    final use24Hour = settings.use24HourFormat;

    final selectedSubject =
        subjects.where((s) => s.id == _selectedSubjectId).firstOrNull;
    final effectiveSubjectId = selectedSubject?.id;

    final availableEvents = effectiveSubjectId != null
        ? events.where((e) => e.subjectId == effectiveSubjectId).toList()
        : <AcademicEventModel>[];
    final selectedEvent =
        availableEvents.where((e) => e.id == _selectedEventId).firstOrNull;

    final currentDurationMins =
        (int.tryParse(_durationMinutesController.text.trim()) ?? 0).clamp(0, 999);
    final previewStartedAt = _resolveStartedAtFor(currentDurationMins);
    final startStr = TimeUtils.formatTime(
      previewStartedAt,
      use24Hour: use24Hour,
      locale: l10n.localeName,
    );
    final endStr = TimeUtils.formatTime(
      _completedAt,
      use24Hour: use24Hour,
      locale: l10n.localeName,
    );
    final pomoUnitMins =
        settings.focusMinutes > 0 ? settings.focusMinutes : 25;
    final equivalentPomos = currentDurationMins > 0
        ? (currentDurationMins / pomoUnitMins).round()
        : 0;

    final datePattern =
        l10n.localeName.startsWith('es') ? 'd MMM yyyy' : 'MMM d, yyyy';
    final formattedStartDate =
        DateFormat(datePattern, l10n.localeName).format(previewStartedAt);
    final formattedDate =
        DateFormat(datePattern, l10n.localeName).format(_completedAt);

    final primaryAdaptive = AppColors.primaryAdaptive(colors.isDark);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: colors.border),
            left: BorderSide(color: colors.border),
            right: BorderSide(color: colors.border),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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

                // Header: Title + Delete (with Undo) + Close
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colors.isDark
                            ? AppColors.primary.withValues(alpha: 0.22)
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        size: 19,
                        color: primaryAdaptive,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.editSessionTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonDelete,
                      onPressed: _deleteWithUndo,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.dangerAdaptive(colors.isDark),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Live summary banner: calculated start–end range & pomodoros
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: primaryAdaptive,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.editSessionTimePreview('$startStr – $endStr'),
                              style: TextStyle(
                                fontSize: 12.5,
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
                      if (currentDurationMins > 0)
                        AppChip.label(
                          label:
                              '${TimeUtils.formatDurationHoursMinutes(currentDurationMins * 60)} · ${l10n.studiesPomosShort(equivalentPomos)}',
                          variant: AppChipVariant.teal,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 1. Duration with +/- 5m stepper & quick chips
                _fieldLabel(l10n.editSessionDurationLabel),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _DurationStepButton(
                      label: '−5',
                      onTap: currentDurationMins > 1
                          ? () => _stepMinutes(-5)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _durationMinutesController,
                        autofocus: false,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: '25',
                          suffixText: l10n.editSessionMinutesSuffix,
                          suffixStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          filled: true,
                          fillColor: colors.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DurationStepButton(
                      label: '+5',
                      onTap: currentDurationMins < 999
                          ? () => _stepMinutes(5)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _quickMinutes.map((mins) {
                    final isSelected = currentDurationMins == mins;
                    return Material(
                      color: isSelected
                          ? AppColors.primary
                          : colors.surfaceVariant,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : colors.border,
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          FocusManager.instance.primaryFocus?.unfocus();
                          _durationMinutesController.text = mins.toString();
                          setState(() {
                            _startedAt = _resolveStartedAtFor(mins);
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          child: Text(
                            l10n.commonMinutesShort(mins),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  isSelected ? FontWeight.w800 : FontWeight.w600,
                              color:
                                  isSelected ? Colors.white : colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 18),

                // 2. Subject (keyboard-safe bottom sheet selector)
                _fieldLabel(l10n.editSessionSubjectLabel),
                const SizedBox(height: 6),
                _selectorField(
                  onTap: () => _pickSubject(subjects, events),
                  leading: selectedSubject != null
                      ? Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: selectedSubject.displayColor(colors.isDark),
                            shape: BoxShape.circle,
                          ),
                        )
                      : Icon(
                          Icons.school_outlined,
                          size: 17,
                          color: colors.textSecondary,
                        ),
                  trailingIcon: Icons.unfold_more_rounded,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedSubject?.name ?? l10n.editSessionGeneralNone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: selectedSubject != null
                                ? colors.textPrimary
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                      if (selectedSubject != null &&
                          selectedSubject.code.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        AppChip.label(
                          label: selectedSubject.code,
                          variant: AppChipVariant.info,
                        ),
                      ],
                    ],
                  ),
                ),

                // 3. Linked Activity (when a subject is chosen)
                if (effectiveSubjectId != null) ...[
                  const SizedBox(height: 16),
                  _fieldLabel(l10n.editSessionActivityLabel),
                  const SizedBox(height: 6),
                  _selectorField(
                    onTap: () => _pickActivity(availableEvents),
                    leading: selectedEvent != null
                        ? AppChip(
                            label: selectedEvent.type.localizedDisplayName(l10n),
                            variant: AppChipVariant.custom,
                            customBackgroundColor: selectedEvent.type
                                .displayBackgroundColor(colors.isDark),
                            customForegroundColor: selectedEvent.type
                                .displayForegroundColor(colors.isDark),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(5),
                            textStyle: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Icon(
                            Icons.menu_book_outlined,
                            size: 17,
                            color: colors.textSecondary,
                          ),
                    trailingIcon: Icons.unfold_more_rounded,
                    child: Text(
                      selectedEvent?.title ?? l10n.editSessionFreeNoActivity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: selectedEvent != null
                            ? colors.textPrimary
                            : colors.textSecondary,
                        decoration: (selectedEvent?.isCompleted ?? false)
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // 4. Unified same-day Date + Times (default) or separated Start/End dates
                if (!_splitDates) ...[
                  _fieldLabel(l10n.editSessionDateLabel),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _selectorField(
                          onTap: _pickSharedDate,
                          leading: Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: primaryAdaptive,
                          ),
                          trailingIcon: Icons.edit_calendar_rounded,
                          child: Text(
                            formattedDate,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: l10n.editSessionSplitDatesTooltip,
                        child: Material(
                          color: colors.surfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: colors.border),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _splitDates = true);
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.call_split_rounded,
                                      size: 16,
                                      color: primaryAdaptive,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.editSessionSplitDatesBtn,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: primaryAdaptive,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _fieldLabel(l10n.editSessionTimeLabel),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final startTimeSelector = _selectorField(
                        onTap: _pickStartTime,
                        leading: Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.schedule_rounded,
                        child: Text(
                          startStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      );

                      final endTimeSelector = _selectorField(
                        onTap: _pickTime,
                        leading: Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.schedule_rounded,
                        child: Text(
                          endStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      );

                      if (constraints.maxWidth < 250) {
                        return Column(
                          children: [
                            startTimeSelector,
                            const SizedBox(height: 8),
                            endTimeSelector,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: startTimeSelector),
                          const SizedBox(width: 8),
                          Expanded(child: endTimeSelector),
                        ],
                      );
                    },
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(child: _fieldLabel(l10n.editSessionStartAtLabel)),
                      if (_isSameCalendarDay(_startedAt, _completedAt))
                        Tooltip(
                          message: l10n.editSessionMergeDatesTooltip,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _splitDates = false);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.call_merge_rounded,
                                    size: 15,
                                    color: primaryAdaptive,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.editSessionMergeDatesBtn,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: primaryAdaptive,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final startDateSelector = _selectorField(
                        onTap: _pickStartDate,
                        leading: Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.edit_calendar_rounded,
                        child: Text(
                          formattedStartDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      );

                      final startTimeSelector = _selectorField(
                        onTap: _pickStartTime,
                        leading: Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.schedule_rounded,
                        child: Text(
                          startStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      );

                      if (constraints.maxWidth < 290) {
                        return Column(
                          children: [
                            startDateSelector,
                            const SizedBox(height: 8),
                            startTimeSelector,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(flex: 6, child: startDateSelector),
                          const SizedBox(width: 8),
                          Expanded(flex: 5, child: startTimeSelector),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _fieldLabel(l10n.editSessionCompletedAtLabel),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final dateSelector = _selectorField(
                        onTap: _pickDate,
                        leading: Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.edit_calendar_rounded,
                        child: Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      );

                      final timeSelector = _selectorField(
                        onTap: _pickTime,
                        leading: Icon(
                          Icons.access_time_rounded,
                          size: 17,
                          color: primaryAdaptive,
                        ),
                        trailingIcon: Icons.schedule_rounded,
                        child: Text(
                          endStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      );

                      if (constraints.maxWidth < 290) {
                        return Column(
                          children: [
                            dateSelector,
                            const SizedBox(height: 8),
                            timeSelector,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(flex: 6, child: dateSelector),
                          const SizedBox(width: 8),
                          Expanded(flex: 5, child: timeSelector),
                        ],
                      );
                    },
                  ),
                ],

                const SizedBox(height: 24),

                // Bottom action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          l10n.commonCancel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveChanges,
                        icon: const Icon(Icons.check_rounded, size: 19),
                        label: Text(
                          l10n.commonSaveChanges,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationStepButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _DurationStepButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    final fgColor = enabled
        ? (colors.isDark ? AppColors.indigoOnDark : AppColors.primary)
        : colors.textMuted;

    return Material(
      color: colors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionPickerTile extends StatelessWidget {
  final String label;
  final Widget leading;
  final String? trailingBadge;
  final bool isSelected;
  final bool strikeThrough;
  final VoidCallback onTap;

  const _OptionPickerTile({
    required this.label,
    required this.leading,
    this.trailingBadge,
    required this.isSelected,
    this.strikeThrough = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      minLeadingWidth: 16,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: isSelected,
      selectedTileColor: AppColors.primary.withValues(alpha: 0.10),
      leading: leading,
      title: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: colors.textPrimary,
                decoration: strikeThrough ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (trailingBadge != null) ...[
            const SizedBox(width: 6),
            AppChip.label(
              label: trailingBadge!,
              variant: AppChipVariant.info,
            ),
          ],
        ],
      ),
      trailing: isSelected
          ? const Icon(Icons.check_rounded, size: 18, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}
