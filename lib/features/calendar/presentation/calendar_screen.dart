import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../reminders/domain/reminder_model.dart';
import '../../reminders/presentation/reminder_card.dart';
import '../../reminders/presentation/reminder_delete_snackbar.dart';
import '../../reminders/presentation/reminder_sheet.dart';
import '../../subjects/domain/subject_model.dart';
import '../../academic_events/presentation/create_event_sheet.dart';
import '../../../shared/widgets/academic_event_card.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  AppColorTheme get colors => context.colors;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  void _openCreateForSelectedDay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateEventSheet(initialDate: _selectedDay),
    );
  }

  void _openCreateReminderForSelectedDay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReminderSheet(initialDate: _selectedDay),
    );
  }

  void _openEditReminder(BuildContext context, ReminderModel reminder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReminderSheet(
        initialDate: reminder.date,
        reminder: reminder,
      ),
    );
  }

  Future<void> _deleteReminderWithUndo(
    BuildContext context,
    ReminderModel reminder,
  ) async {
    await deleteReminderWithUndo(
      context: context,
      ref: ref,
      reminder: reminder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final allEvents = ref.watch(academicEventsProvider);
    final allReminders = ref.watch(remindersProvider);
    final subjects = ref.watch(subjectsProvider);
    final settings = ref.watch(settingsProvider);

    final activeSubjects = subjects.where((s) => s.isActive).toList();
    final hasActiveSubjects = activeSubjects.isNotEmpty;
    final activeSubjectIds = activeSubjects.map((s) => s.id).toSet();
    final events = allEvents
        .where((e) => activeSubjectIds.contains(e.subjectId))
        .toList();

    final StartingDayOfWeek startingDay;
    switch (settings.weekStartDay.toLowerCase()) {
      case 'domingo':
        startingDay = StartingDayOfWeek.sunday;
        break;
      case 'sábado':
      case 'sabado':
        startingDay = StartingDayOfWeek.saturday;
        break;
      default:
        startingDay = StartingDayOfWeek.monday;
        break;
    }

    final dayEvents = events.where((e) {
      final localDue = e.dueAt.toLocal();
      final localSelected = _selectedDay.toLocal();
      return localDue.year == localSelected.year &&
          localDue.month == localSelected.month &&
          localDue.day == localSelected.day;
    }).toList();

    final dayReminders = allReminders.where((r) {
      final localDate = r.date.toLocal();
      final localSelected = _selectedDay.toLocal();
      return localDate.year == localSelected.year &&
          localDate.month == localSelected.month &&
          localDate.day == localSelected.day;
    }).toList();

    final pendingDayCount = dayEvents.where((e) => !e.isCompleted).length;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHeader(
                  subtitle: context.l10n.calendarHeaderSubtitle,
                  leadingAction: hasActiveSubjects
                      ? IconButton(
                          tooltip: context.l10n.calendarAddOnDayTooltip,
                          onPressed: () => _openCreateForSelectedDay(context),
                          icon: Icon(
                            Icons.add_circle_outline_rounded,
                            color: AppColors.primaryAdaptive(colors.isDark),
                          ),
                        )
                      : null,
                ),

                const SizedBox(height: 6),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.border),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat(
                                  'MMMM yyyy',
                                  context.l10n.localeName,
                                ).format(_focusedDay).capitalize(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: colors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: context.l10n.calendarPrevMonth,
                                    constraints: const BoxConstraints(
                                      minWidth: 40,
                                      minHeight: 40,
                                    ),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.chevron_left_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      final prevMonth = DateTime(
                                        _focusedDay.year,
                                        _focusedDay.month - 1,
                                        1,
                                      );
                                      if (!prevMonth
                                          .isBefore(DateTime.utc(2020, 1, 1))) {
                                        setState(() {
                                          _focusedDay = prevMonth;
                                        });
                                      }
                                    },
                                  ),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        _focusedDay = DateTime.now();
                                        _selectedDay = DateTime.now();
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        context.l10n.calendarTodayChip(
                                          DateTime.now().day,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: context.l10n.calendarNextMonth,
                                    constraints: const BoxConstraints(
                                      minWidth: 40,
                                      minHeight: 40,
                                    ),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      final nextMonth = DateTime(
                                        _focusedDay.year,
                                        _focusedDay.month + 1,
                                        1,
                                      );
                                      if (!nextMonth.isAfter(
                                          DateTime.utc(2040, 12, 31))) {
                                        setState(() {
                                          _focusedDay = nextMonth;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TableCalendar<Object>(
                          locale: context.l10n.localeName,
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2040, 12, 31),
                          focusedDay: _focusedDay,
                          startingDayOfWeek: startingDay,
                          headerVisible: false,
                          daysOfWeekStyle: DaysOfWeekStyle(
                            weekdayStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                            weekendStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.isDark
                                  ? AppColors.primaryOnDark
                                  : AppColors.primary,
                            ),
                          ),
                          selectedDayPredicate: (day) =>
                              isSameDay(_selectedDay, day),
                          onDaySelected: (selectedDay, focusedDay) {
                            setState(() {
                              _selectedDay = selectedDay;
                              _focusedDay = focusedDay;
                            });
                          },
                          onPageChanged: (focusedDay) {
                            setState(() {
                              _focusedDay = focusedDay;
                            });
                          },
                          eventLoader: (day) {
                            final localDay = day.toLocal();
                            final dayEvs = events.where((e) {
                              final localDue = e.dueAt.toLocal();
                              return localDue.year == localDay.year &&
                                  localDue.month == localDay.month &&
                                  localDue.day == localDay.day;
                            });
                            final dayRems = allReminders.where((r) {
                              final localDate = r.date.toLocal();
                              return localDate.year == localDay.year &&
                                  localDate.month == localDay.month &&
                                  localDate.day == localDay.day;
                            });
                            return <Object>[...dayEvs, ...dayRems];
                          },
                          rowHeight: 56,
                          calendarStyle: CalendarStyle(
                            outsideDaysVisible: true,
                            cellMargin: const EdgeInsets.all(4),
                            outsideTextStyle: TextStyle(
                              color: colors.textMuted,
                              fontSize: 13,
                            ),
                            defaultTextStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: colors.textPrimary,
                            ),
                            weekendTextStyle: TextStyle(
                              color: colors.isDark
                                  ? AppColors.primaryOnDark
                                  : AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            todayDecoration: BoxDecoration(
                              color: colors.isDark
                                  ? AppColors.indigo.withValues(alpha: 0.25)
                                  : AppColors.indigoLight,
                              shape: BoxShape.circle,
                            ),
                            todayTextStyle: TextStyle(
                              color: colors.isDark
                                  ? AppColors.indigoOnDark
                                  : AppColors.indigo,
                              fontWeight: FontWeight.w800,
                            ),
                            selectedDecoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            selectedTextStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          calendarBuilders: CalendarBuilders(
                            selectedBuilder: (context, date, focusedDay) {
                              final localDay = date.toLocal();
                              final hasPendingEvent = events.any((e) {
                                if (e.isCompleted) return false;
                                final localDue = e.dueAt.toLocal();
                                return localDue.year == localDay.year &&
                                    localDue.month == localDay.month &&
                                    localDue.day == localDay.day;
                              });
                              final hasReminder = allReminders.any((r) {
                                final localDate = r.date.toLocal();
                                return localDate.year == localDay.year &&
                                    localDate.month == localDay.month &&
                                    localDate.day == localDay.day;
                              });
                              final hasMarkers = hasPendingEvent || hasReminder;
                              return Container(
                                margin: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                padding: hasMarkers
                                    ? const EdgeInsets.only(bottom: 8)
                                    : EdgeInsets.zero,
                                child: Text(
                                  '${date.day}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            },
                            markerBuilder: (context, date, dayItems) {
                              final pendingDayEvents = dayItems
                                  .whereType<AcademicEventModel>()
                                  .where((e) => !e.isCompleted)
                                  .toList();
                              final hasReminders = dayItems
                                  .whereType<ReminderModel>()
                                  .isNotEmpty;
                              if (pendingDayEvents.isEmpty && !hasReminders) {
                                return const SizedBox.shrink();
                              }

                              final isSelected = isSameDay(_selectedDay, date);
                              final reminderColor =
                                  AppColors.warningAdaptive(colors.isDark);

                              final dots = Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ...pendingDayEvents.take(3).map((e) {
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1.5,
                                      ),
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: e.type == EventType.exam
                                            ? AppColors.exam
                                            : (e.type == EventType.assignment
                                                ? AppColors.teal
                                                : AppColors.indigo),
                                        shape: BoxShape.circle,
                                      ),
                                    );
                                  }),
                                  if (hasReminders)
                                    Transform.rotate(
                                      angle: 0.785398,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: reminderColor,
                                          borderRadius:
                                              BorderRadius.circular(1),
                                        ),
                                      ),
                                    ),
                                ],
                              );

                              return Positioned(
                                bottom: isSelected ? 8 : 5,
                                child: isSelected
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surface,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: dots,
                                      )
                                    : dots,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            _LegendItem(
                              color: AppColors.exam,
                              label: context.l10n.eventTypeExam,
                            ),
                            _LegendItem(
                              color: AppColors.teal,
                              label: context.l10n.eventTypeAssignment,
                            ),
                            _LegendItem(
                              color: AppColors.indigo,
                              label: context.l10n.eventTypeActivity,
                            ),
                            _LegendItem(
                              color: AppColors.warningAdaptive(colors.isDark),
                              label: context.l10n.calendarLegendReminder,
                              isDiamond: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          TimeUtils.formatFullDate(
                            _selectedDay,
                            locale: context.l10n.localeName,
                          ).capitalize(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (dayEvents.isNotEmpty)
                        AppChip(
                          label: pendingDayCount > 0
                              ? context.l10n.calendarPendingBadge(
                                  pendingDayCount,
                                )
                              : context.l10n.calendarCompletedBadge(
                                  dayEvents.length,
                                ),
                          variant: pendingDayCount > 0
                              ? AppChipVariant.primary
                              : AppChipVariant.success,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                if (dayEvents.isEmpty && dayReminders.isEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppEmptyState(
                      compact: true,
                      icon: hasActiveSubjects
                          ? Icons.event_available_rounded
                          : Icons.school_outlined,
                      iconColor:
                          hasActiveSubjects ? AppColors.teal : AppColors.primary,
                      title: hasActiveSubjects
                          ? context.l10n.calendarClearDayTitle
                          : context.l10n.studiesNoActiveTitle,
                      description: hasActiveSubjects
                          ? context.l10n.calendarClearDayDesc
                          : context.l10n.calendarNeedSubjectDesc,
                      actionLabel: hasActiveSubjects
                          ? context.l10n.calendarAddOnThisDay
                          : context.l10n.selectActivityCreateSubject,
                      actionIcon: hasActiveSubjects ? null : Icons.add_rounded,
                      primaryAction: !hasActiveSubjects,
                      onAction: hasActiveSubjects
                          ? () => _openCreateForSelectedDay(context)
                          : () => context.push('/create-subject'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _openCreateReminderForSelectedDay(context),
                        icon: Icon(
                          Icons.notification_add_outlined,
                          size: 18,
                          color: AppColors.warningAdaptive(colors.isDark),
                        ),
                        label: Text(context.l10n.calendarAddReminder),
                      ),
                    ),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: hasActiveSubjects
                        ? Row(
                            children: [
                              Expanded(
                                flex: 60,
                                child: OutlinedButton(
                                  onPressed: () =>
                                      _openCreateForSelectedDay(context),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.add_rounded, size: 18),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          context.l10n.calendarAddOnThisDay,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 40,
                                child: OutlinedButton(
                                  onPressed: () =>
                                      _openCreateReminderForSelectedDay(
                                          context),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.warningAdaptive(
                                        colors.isDark,
                                      ).withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.notification_add_outlined,
                                        size: 18,
                                        color: AppColors.warningAdaptive(
                                          colors.isDark,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          context.l10n.calendarLegendReminder,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _openCreateReminderForSelectedDay(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 44),
                                side: BorderSide(
                                  color: AppColors.warningAdaptive(
                                    colors.isDark,
                                  ).withValues(alpha: 0.45),
                                ),
                              ),
                              icon: Icon(
                                Icons.notification_add_outlined,
                                size: 18,
                                color: AppColors.warningAdaptive(colors.isDark),
                              ),
                              label: Text(
                                context.l10n.calendarAddReminder,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (dayReminders.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Text(
                        context.l10n.calendarRemindersSection,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: dayReminders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final reminder = dayReminders[index];
                        final subject = reminder.subjectId == null
                            ? null
                            : subjects
                                .where((s) => s.id == reminder.subjectId)
                                .firstOrNull;
                        return ReminderCard(
                          key: ValueKey('rem_${reminder.id}'),
                          reminder: reminder,
                          subject: subject,
                          onEdit: () => _openEditReminder(context, reminder),
                          onDelete: () =>
                              _deleteReminderWithUndo(context, reminder),
                        );
                      },
                    ),
                    if (dayEvents.isNotEmpty) const SizedBox(height: 18),
                  ],
                  if (dayEvents.isNotEmpty) ...[
                    if (dayReminders.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Text(
                          context.l10n.calendarActivitiesSection,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: dayEvents.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final event = dayEvents[index];
                        final subject = subjects.firstWhere(
                          (s) => s.id == event.subjectId,
                          orElse: () => SubjectModel(
                            id: '',
                            name: context.l10n.commonGeneralSubject,
                            colorValue: AppColors.primary.toARGB32(),
                          ),
                        );

                        return AcademicEventCard(
                          key: ValueKey(event.id),
                          event: event,
                          subject: subject,
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDiamond;

  const _LegendItem({
    required this.color,
    required this.label,
    this.isDiamond = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        isDiamond
            ? Transform.rotate(
                angle: 0.785398,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              )
            : Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
