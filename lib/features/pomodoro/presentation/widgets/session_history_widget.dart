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
import '../../../subjects/domain/subject_model.dart';
import '../../../academic_events/domain/academic_event_model.dart';
import '../../domain/pomodoro_models.dart';
import 'edit_session_sheet.dart';

class SessionHistoryWidget extends ConsumerStatefulWidget {
  const SessionHistoryWidget({super.key});

  @override
  ConsumerState<SessionHistoryWidget> createState() =>
      _SessionHistoryWidgetState();
}

class _SessionHistoryWidgetState extends ConsumerState<SessionHistoryWidget> {
  static const int _compactPreviewLimit = 6;
  bool _showOnlyToday = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final allSessions = ref.watch(focusSessionsProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final use24Hour = ref.watch(settingsProvider).use24HourFormat;

    final now = DateTime.now();
    final todaySessions = allSessions.where((s) {
      final local = s.completedAt.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).toList();

    final displayedSessions = _showOnlyToday ? todaySessions : allSessions;
    final totalSeconds =
        displayedSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);

    final hasMoreThanPreview = displayedSessions.length > _compactPreviewLimit;
    final previewSessions = hasMoreThanPreview
        ? displayedSessions.take(_compactPreviewLimit).toList()
        : displayedSessions;

    final groupedSections = _groupSessionsByDay(
      sessions: previewSessions,
      now: now,
      localeName: l10n.localeName,
      todayLabel: l10n.commonToday,
      yesterdayLabel: l10n.commonYesterday,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final stackFilter = constraints.maxWidth < 310;
              final titleRow = Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary
                          .withValues(alpha: colors.isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.primaryAdaptive(colors.isDark),
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.historyTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.historyBlocksSummary(
                            displayedSessions.length,
                            TimeUtils.formatDurationHoursMinutes(totalSeconds),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final filterSelector = Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize:
                      stackFilter ? MainAxisSize.max : MainAxisSize.min,
                  children: [
                    if (stackFilter)
                      Expanded(
                        child: _buildFilterTab(
                          label: l10n.historyFilterToday(todaySessions.length),
                          isSelected: _showOnlyToday,
                          onTap: () => setState(() => _showOnlyToday = true),
                        ),
                      )
                    else
                      _buildFilterTab(
                        label: l10n.historyFilterToday(todaySessions.length),
                        isSelected: _showOnlyToday,
                        onTap: () => setState(() => _showOnlyToday = true),
                      ),
                    if (stackFilter)
                      Expanded(
                        child: _buildFilterTab(
                          label: l10n.historyFilterAll(allSessions.length),
                          isSelected: !_showOnlyToday,
                          onTap: () => setState(() => _showOnlyToday = false),
                        ),
                      )
                    else
                      _buildFilterTab(
                        label: l10n.historyFilterAll(allSessions.length),
                        isSelected: !_showOnlyToday,
                        onTap: () => setState(() => _showOnlyToday = false),
                      ),
                  ],
                ),
              );

              if (stackFilter) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleRow,
                    const SizedBox(height: 10),
                    filterSelector,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: titleRow),
                  const SizedBox(width: 8),
                  filterSelector,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          if (displayedSessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 28,
                      color: colors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _showOnlyToday
                          ? l10n.historyEmptyToday
                          : l10n.historyEmptyAll,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.historyEmptySubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            for (var sIdx = 0; sIdx < groupedSections.length; sIdx++) ...[
              if (sIdx > 0) const SizedBox(height: 14),
              if (!_showOnlyToday) ...[
                _DayGroupHeader(group: groupedSections[sIdx]),
                const SizedBox(height: 8),
              ],
              for (var i = 0;
                  i < groupedSections[sIdx].sessions.length;
                  i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _SessionHistoryItemCard(
                  session: groupedSections[sIdx].sessions[i],
                  subjects: subjects,
                  events: events,
                  use24Hour: use24Hour,
                  onDelete: (session) => deleteFocusSessionWithUndo(
                    context: context,
                    ref: ref,
                    session: session,
                  ),
                ),
              ],
            ],
            if (hasMoreThanPreview || (!_showOnlyToday && allSessions.length > 3)) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _FullSessionHistorySheet.show(
                      context,
                      initialTodayOnly: _showOnlyToday && hasMoreThanPreview,
                    );
                  },
                  icon: Icon(
                    Icons.open_in_full_rounded,
                    size: 16,
                    color: AppColors.primaryAdaptive(colors.isDark),
                  ),
                  label: Text(
                    l10n.historyViewAllBtn(
                      _showOnlyToday && hasMoreThanPreview
                          ? todaySessions.length
                          : allSessions.length,
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryAdaptive(colors.isDark),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.border),
                    backgroundColor: colors.surfaceVariant.withValues(alpha: 0.45),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildFilterTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? colors.textPrimary : colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _DaySessionGroup {
  final DateTime day;
  final String label;
  final int totalSeconds;
  final List<FocusSessionModel> sessions;

  const _DaySessionGroup({
    required this.day,
    required this.label,
    required this.totalSeconds,
    required this.sessions,
  });
}

List<_DaySessionGroup> _groupSessionsByDay({
  required List<FocusSessionModel> sessions,
  required DateTime now,
  required String localeName,
  required String todayLabel,
  required String yesterdayLabel,
}) {
  if (sessions.isEmpty) return const [];

  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final groups = <_DaySessionGroup>[];

  DateTime? currentDay;
  var currentBucket = <FocusSessionModel>[];

  void flushBucket() {
    if (currentDay == null || currentBucket.isEmpty) return;
    final day = currentDay;
    final String label;
    if (day == today) {
      label = todayLabel;
    } else if (day == yesterday) {
      label = yesterdayLabel;
    } else if (day.year == today.year) {
      final raw = DateFormat('EEE, d MMM', localeName).format(day);
      label = raw.isEmpty ? raw : '${raw[0].toUpperCase()}${raw.substring(1)}';
    } else {
      final raw = DateFormat('d MMM yyyy', localeName).format(day);
      label = raw.isEmpty ? raw : '${raw[0].toUpperCase()}${raw.substring(1)}';
    }
    final totalSecs =
        currentBucket.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    groups.add(
      _DaySessionGroup(
        day: day,
        label: label,
        totalSeconds: totalSecs,
        sessions: List<FocusSessionModel>.unmodifiable(currentBucket),
      ),
    );
  }

  for (final session in sessions) {
    final local = session.completedAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (currentDay != day) {
      flushBucket();
      currentDay = day;
      currentBucket = [session];
    } else {
      currentBucket.add(session);
    }
  }
  flushBucket();

  return groups;
}

class _DayGroupHeader extends StatelessWidget {
  final _DaySessionGroup group;

  const _DayGroupHeader({required this.group});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Text(
            group.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          l10n.historyBlocksSummary(
            group.sessions.length,
            TimeUtils.formatDurationHoursMinutes(group.totalSeconds),
          ),
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: colors.textMuted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SessionHistoryItemCard extends StatelessWidget {
  final FocusSessionModel session;
  final List<SubjectModel> subjects;
  final List<AcademicEventModel> events;
  final bool use24Hour;
  final void Function(FocusSessionModel session) onDelete;
  final ScaffoldMessengerState? messengerOverride;

  const _SessionHistoryItemCard({
    required this.session,
    required this.subjects,
    required this.events,
    required this.use24Hour,
    required this.onDelete,
    this.messengerOverride,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    final subject = session.subjectId != null
        ? subjects.where((s) => s.id == session.subjectId).firstOrNull
        : null;
    final event = session.academicEventId != null
        ? events.where((e) => e.id == session.academicEventId).firstOrNull
        : null;

    final subjectColor = subject?.displayColor(colors.isDark) ??
        AppColors.primaryAdaptive(colors.isDark);
    final subjectName = subject?.name ?? l10n.sessionGeneralFree;

    final startTimeStr = TimeUtils.formatTime(
      session.startedAt,
      use24Hour: use24Hour,
      locale: l10n.localeName,
    );
    final endTimeStr = TimeUtils.formatTime(
      session.completedAt,
      use24Hour: use24Hour,
      locale: l10n.localeName,
    );
    final durationStr = TimeUtils.formatDurationHoursMinutes(
      session.durationSeconds,
    );
    final pausedSeconds = session.pausedSeconds;
    final pausedDurationStr = pausedSeconds >= 60
        ? TimeUtils.formatDurationHoursMinutes(pausedSeconds)
        : null;

    return Material(
      color: colors.surfaceVariant.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: () => EditSessionSheet.show(
          context,
          session,
          messengerOverride: messengerOverride,
        ),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 9),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: subjectColor.withValues(
                        alpha: colors.isDark ? 0.22 : 0.14,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      subject?.iconData ?? Icons.timer_rounded,
                      color: subjectColor,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subjectName,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (event != null) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: event.type
                                      .displayForegroundColor(colors.isDark),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  event.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                    decoration: event.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.dangerAdaptive(colors.isDark),
                    ),
                    tooltip: l10n.historyDeleteTooltip,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 36,
                    ),
                    onPressed: () => onDelete(session),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 12,
              endIndent: 12,
              color: colors.border.withValues(alpha: colors.isDark ? 0.55 : 0.7),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: colors.textMuted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$startTimeStr – $endTimeStr',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                            letterSpacing: -0.1,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (pausedDurationStr != null) ...[
                          AppChip(
                            label: l10n.historyPausedDuration(pausedDurationStr),
                            variant: AppChipVariant.custom,
                            customBackgroundColor: colors.isDark
                                ? colors.surface.withValues(alpha: 0.7)
                                : colors.surface,
                            customBorderColor: colors.border.withValues(
                              alpha: colors.isDark ? 0.85 : 0.9,
                            ),
                            customForegroundColor: colors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(7),
                            textStyle: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        AppChip(
                          label: durationStr,
                          variant: AppChipVariant.teal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          borderRadius: BorderRadius.circular(7),
                          textStyle: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-height browsable and filterable session history bottom sheet.
class _FullSessionHistorySheet extends ConsumerStatefulWidget {
  final bool initialTodayOnly;

  const _FullSessionHistorySheet({
    required this.initialTodayOnly,
  });

  static Future<void> show(
    BuildContext context, {
    bool initialTodayOnly = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _FullSessionHistorySheet(initialTodayOnly: initialTodayOnly),
    );
  }

  @override
  ConsumerState<_FullSessionHistorySheet> createState() =>
      _FullSessionHistorySheetState();
}

class _FullSessionHistorySheetState
    extends ConsumerState<_FullSessionHistorySheet> {
  static const String _freeSessionFilterKey = '__free__';

  final GlobalKey<ScaffoldMessengerState> _sheetMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late bool _todayOnly;
  String? _selectedSubjectFilter; // null = All, '__free__' = Free session, else subjectId

  @override
  void initState() {
    super.initState();
    _todayOnly = widget.initialTodayOnly;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final allSessions = ref.watch(focusSessionsProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final use24Hour = ref.watch(settingsProvider).use24HourFormat;
    final now = DateTime.now();

    final dateFiltered = _todayOnly
        ? allSessions.where((s) {
            final local = s.completedAt.toLocal();
            return local.year == now.year &&
                local.month == now.month &&
                local.day == now.day;
          }).toList()
        : allSessions;

    // Collect distinct subjects represented in the date-filtered list
    final hasFreeSessions = dateFiltered.any(
      (s) =>
          s.subjectId == null ||
          !subjects.any((sub) => sub.id == s.subjectId),
    );
    final usedSubjectIds = <String>{
      for (final s in dateFiltered)
        if (s.subjectId != null) s.subjectId!,
    };
    final representedSubjects = subjects
        .where((sub) => usedSubjectIds.contains(sub.id))
        .toList();

    final effectiveFilter = (_selectedSubjectFilter == _freeSessionFilterKey &&
                !hasFreeSessions) ||
            (_selectedSubjectFilter != null &&
                _selectedSubjectFilter != _freeSessionFilterKey &&
                !usedSubjectIds.contains(_selectedSubjectFilter))
        ? null
        : _selectedSubjectFilter;

    final filteredSessions = effectiveFilter == null
        ? dateFiltered
        : (effectiveFilter == _freeSessionFilterKey
            ? dateFiltered
                .where(
                  (s) =>
                      s.subjectId == null ||
                      !subjects.any((sub) => sub.id == s.subjectId),
                )
                .toList()
            : dateFiltered
                .where((s) => s.subjectId == effectiveFilter)
                .toList());

    final totalSeconds =
        filteredSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);

    final groups = _groupSessionsByDay(
      sessions: filteredSessions,
      now: now,
      localeName: l10n.localeName,
      todayLabel: l10n.commonToday,
      yesterdayLabel: l10n.commonYesterday,
    );

    final showSubjectFilterBar =
        (representedSubjects.length + (hasFreeSessions ? 1 : 0)) > 1;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (sheetCtx, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: ScaffoldMessenger(
            key: _sheetMessengerKey,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border(
                    top: BorderSide(color: colors.border),
                    left: BorderSide(color: colors.border),
                    right: BorderSide(color: colors.border),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                        child: Column(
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
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.historyTitle,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.historyBlocksSummary(
                                          filteredSessions.length,
                                          TimeUtils.formatDurationHoursMinutes(
                                            totalSeconds,
                                          ),
                                        ),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: colors.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.commonClose,
                                  onPressed: () => Navigator.of(sheetCtx).pop(),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _SubjectFilterPill(
                                    label: l10n.commonToday,
                                    isSelected: _todayOnly,
                                    onTap: () =>
                                        setState(() => _todayOnly = true),
                                  ),
                                  const SizedBox(width: 6),
                                  _SubjectFilterPill(
                                    label: l10n
                                        .historyFilterAll(allSessions.length),
                                    isSelected: !_todayOnly,
                                    onTap: () =>
                                        setState(() => _todayOnly = false),
                                  ),
                                  if (showSubjectFilterBar) ...[
                                    Container(
                                      width: 1,
                                      height: 18,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      color: colors.border,
                                    ),
                                    _SubjectFilterPill(
                                      label: l10n.historyFilterAllSubjects,
                                      isSelected: effectiveFilter == null,
                                      onTap: () => setState(
                                        () => _selectedSubjectFilter = null,
                                      ),
                                    ),
                                    for (final sub in representedSubjects) ...[
                                      const SizedBox(width: 6),
                                      _SubjectFilterPill(
                                        label: sub.name,
                                        dotColor:
                                            sub.displayColor(colors.isDark),
                                        isSelected: effectiveFilter == sub.id,
                                        onTap: () => setState(
                                          () => _selectedSubjectFilter = sub.id,
                                        ),
                                      ),
                                    ],
                                    if (hasFreeSessions) ...[
                                      const SizedBox(width: 6),
                                      _SubjectFilterPill(
                                        label: l10n.historyFreeSubject,
                                        isSelected: effectiveFilter ==
                                            _freeSessionFilterKey,
                                        onTap: () => setState(
                                          () => _selectedSubjectFilter =
                                              _freeSessionFilterKey,
                                        ),
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: groups.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    effectiveFilter != null
                                        ? l10n.historyNoSubjectFilterResults
                                        : (_todayOnly
                                            ? l10n.historyEmptyToday
                                            : l10n.historyEmptyAll),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 14, 20, 28),
                                itemCount: groups.length,
                                itemBuilder: (ctx, gIdx) {
                                  final group = groups[gIdx];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom:
                                          gIdx < groups.length - 1 ? 16 : 0,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _DayGroupHeader(group: group),
                                        const SizedBox(height: 8),
                                        for (var i = 0;
                                            i < group.sessions.length;
                                            i++) ...[
                                          if (i > 0) const SizedBox(height: 8),
                                          _SessionHistoryItemCard(
                                            session: group.sessions[i],
                                            subjects: subjects,
                                            events: events,
                                            use24Hour: use24Hour,
                                            messengerOverride:
                                                _sheetMessengerKey.currentState,
                                            onDelete: (session) =>
                                                deleteFocusSessionWithUndo(
                                              context: ctx,
                                              ref: ref,
                                              session: session,
                                              messengerOverride:
                                                  _sheetMessengerKey
                                                      .currentState,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubjectFilterPill extends StatelessWidget {
  final String label;
  final Color? dotColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectFilterPill({
    required this.label,
    this.dotColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: isSelected ? AppColors.primary : colors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary : colors.border,
        ),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
