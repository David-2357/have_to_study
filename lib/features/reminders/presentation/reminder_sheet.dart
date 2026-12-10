import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../subjects/domain/subject_model.dart';
import '../domain/reminder_model.dart';
import 'reminder_delete_snackbar.dart';

class ReminderSheet extends ConsumerStatefulWidget {
  final DateTime initialDate;
  final ReminderModel? reminder;

  const ReminderSheet({
    super.key,
    required this.initialDate,
    this.reminder,
  });

  @override
  ConsumerState<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<ReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  String? _selectedSubjectId;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.reminder?.title ?? '');
    _selectedSubjectId = widget.reminder?.subjectId;
    _selectedDate = ReminderModel.normalizeDate(
      widget.reminder?.date ?? widget.initialDate,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2040, 12, 31),
      locale: Localizations.localeOf(context),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = ReminderModel.normalizeDate(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(remindersProvider.notifier);
      if (_isEditing) {
        await notifier.updateReminder(
          widget.reminder!.copyWith(
            title: _titleController.text.trim(),
            subjectId: _selectedSubjectId,
            clearSubject: _selectedSubjectId == null,
            date: _selectedDate,
          ),
        );
      } else {
        await notifier.createReminder(
          title: _titleController.text.trim(),
          subjectId: _selectedSubjectId,
          date: _selectedDate,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteWithUndo() async {
    final reminder = widget.reminder;
    if (reminder == null || _isSaving) return;
    await deleteReminderWithUndo(
      context: context,
      ref: ref,
      reminder: reminder,
      onDeletedBeforeToast: () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final allSubjects = ref.watch(subjectsProvider);
    final availableSubjects = <SubjectModel>[
      ...allSubjects.where((s) => s.isActive),
      if (_selectedSubjectId != null &&
          !allSubjects.any((s) => s.id == _selectedSubjectId && s.isActive))
        ...allSubjects.where((s) => s.id == _selectedSubjectId),
    ];

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing
                          ? l10n.reminderEditTitle
                          : l10n.reminderCreateTitle,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: l10n.commonDelete,
                      onPressed: _deleteWithUndo,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Title
              Text(
                l10n.reminderFieldTitleLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.reminderFieldTitleHint,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.reminderFieldTitleRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // 2. Optional Subject
              Text(
                l10n.reminderFieldSubjectLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: availableSubjects.any((s) => s.id == _selectedSubjectId)
                    ? _selectedSubjectId
                    : null,
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      l10n.reminderNoSubject,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                  for (final subject in availableSubjects)
                    DropdownMenuItem<String?>(
                      value: subject.id,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: subject.displayColor(colors.isDark),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              subject.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) {
                  setState(() => _selectedSubjectId = value);
                },
              ),
              const SizedBox(height: 14),

              // 3. Date
              Text(
                l10n.reminderFieldDateLabel,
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
                  onTap: _pickDate,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppColors.primaryAdaptive(colors.isDark),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              TimeUtils.formatFullDate(
                                _selectedDate,
                                locale: l10n.localeName,
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.edit_calendar_rounded,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text(
                    _isEditing ? l10n.commonSaveChanges : l10n.commonSave,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
