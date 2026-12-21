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

  /// Dismisses the keyboard and waits for the sheet to settle back in place,
  /// so any popup opened afterwards is positioned against the final layout.
  Future<void> _dismissKeyboardAndSettle() async {
    FocusManager.instance.primaryFocus?.unfocus();
    var waited = 0;
    while (mounted &&
        MediaQuery.viewInsetsOf(context).bottom > 0 &&
        waited < 1000) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      waited += 40;
    }
    if (waited > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }

  Future<void> _pickDate() async {
    await _dismissKeyboardAndSettle();
    if (!mounted) return;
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

  Future<void> _pickSubject(List<SubjectModel> subjects) async {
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
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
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
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.reminderFieldSubjectLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _SubjectOptionTile(
                        label: l10n.reminderNoSubject,
                        isSelected: _selectedSubjectId == null,
                        onTap: () =>
                            Navigator.of(sheetCtx).pop((id: null as String?)),
                      ),
                      for (final subject in subjects)
                        _SubjectOptionTile(
                          label: subject.name,
                          dotColor: subject.displayColor(colors.isDark),
                          isSelected: _selectedSubjectId == subject.id,
                          onTap: () =>
                              Navigator.of(sheetCtx).pop((id: subject.id)),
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
      setState(() => _selectedSubjectId = result.id);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    FocusManager.instance.primaryFocus?.unfocus();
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
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 10),
                Expanded(child: child),
                Icon(trailingIcon, size: 20, color: colors.textSecondary),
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
    final availableSubjects = <SubjectModel>[
      ...allSubjects.where((s) => s.isActive),
      if (_selectedSubjectId != null &&
          !allSubjects.any((s) => s.id == _selectedSubjectId && s.isActive))
        ...allSubjects.where((s) => s.id == _selectedSubjectId),
    ];
    final selectedSubject =
        availableSubjects.where((s) => s.id == _selectedSubjectId).firstOrNull;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                  _fieldLabel(l10n.reminderFieldTitleLabel),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _titleController,
                    autofocus: false,
                    textInputAction: TextInputAction.done,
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
                    onFieldSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                  ),
                  const SizedBox(height: 14),

                  // 2. Optional subject
                  _fieldLabel(l10n.reminderFieldSubjectLabel),
                  const SizedBox(height: 6),
                  _selectorField(
                    onTap: () => _pickSubject(availableSubjects),
                    leading: selectedSubject != null
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: selectedSubject.displayColor(colors.isDark),
                              shape: BoxShape.circle,
                            ),
                          )
                        : Icon(
                            Icons.menu_book_outlined,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                    trailingIcon: Icons.unfold_more_rounded,
                    child: Text(
                      selectedSubject?.name ?? l10n.reminderNoSubject,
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
                  const SizedBox(height: 14),

                  // 3. Date
                  _fieldLabel(l10n.reminderFieldDateLabel),
                  const SizedBox(height: 6),
                  _selectorField(
                    onTap: _pickDate,
                    leading: Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.primaryAdaptive(colors.isDark),
                    ),
                    trailingIcon: Icons.edit_calendar_rounded,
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
        ),
      ),
    );
  }
}

class _SubjectOptionTile extends StatelessWidget {
  final String label;
  final Color? dotColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectOptionTile({
    required this.label,
    this.dotColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      minLeadingWidth: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: isSelected,
      selectedTileColor: AppColors.primary.withValues(alpha: 0.10),
      leading: dotColor != null
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            )
          : Icon(Icons.block_rounded, size: 16, color: colors.textSecondary),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: dotColor == null && !isSelected
              ? colors.textSecondary
              : colors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_rounded, size: 18, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}
