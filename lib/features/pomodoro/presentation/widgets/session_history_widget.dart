import 'package:flutter/material.dart';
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
  bool _showOnlyToday = true;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FocusSessionModel session,
    SubjectModel? subject,
    AcademicEventModel? event,
  ) async {
    final l10n = context.l10n;
    final durationStr =
        TimeUtils.formatDurationHoursMinutes(session.durationSeconds);
    final subjectName = subject?.name ?? l10n.historyFreeSubject;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.historyDeleteDialogTitle),
        content: Text(
          l10n.historyDeleteDialogBody(durationStr, subjectName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(focusSessionsProvider.notifier).deleteSession(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.historyDeletedSnackbar),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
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

    final todaySessions = allSessions.where((s) {
      final local = s.completedAt.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    }).toList();

    final displayedSessions = _showOnlyToday ? todaySessions : allSessions;
    final totalSeconds =
        displayedSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);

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
                  mainAxisSize: stackFilter ? MainAxisSize.max : MainAxisSize.min,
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
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedSessions.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final session = displayedSessions[index];
                final subject = session.subjectId != null
                    ? subjects
                        .where((s) => s.id == session.subjectId)
                        .firstOrNull
                    : null;
                final event = session.academicEventId != null
                    ? events
                        .where((e) => e.id == session.academicEventId)
                        .firstOrNull
                    : null;

                final subjectColor = subject?.displayColor(colors.isDark) ??
                    AppColors.primaryAdaptive(colors.isDark);
                final subjectName = subject?.name ?? l10n.sessionGeneralFree;
                final subjectCode = subject?.code ?? '';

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

                final localCompleted = session.completedAt.toLocal();
                final isToday = localCompleted.year == now.year &&
                    localCompleted.month == now.month &&
                    localCompleted.day == now.day;
                final dateHeaderStr = isToday
                    ? ''
                    : '${DateFormat("d MMM", l10n.localeName).format(localCompleted)} · ';
                final durationStr = TimeUtils.formatDurationHoursMinutes(
                  session.durationSeconds,
                );

                return Material(
                  color: colors.surfaceVariant.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: colors.border),
                  ),
                  child: InkWell(
                    onTap: () => EditSessionSheet.show(context, session),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: subjectColor.withValues(
                                alpha: colors.isDark ? 0.22 : 0.14,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              subject?.iconData ?? Icons.timer_rounded,
                              color: subjectColor,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      subjectName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    if (subjectCode.isNotEmpty) ...[
                                      Text(
                                        '·',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                      Text(
                                        subjectCode,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                if (event != null)
                                  Text(
                                    event.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '$dateHeaderStr$startTimeStr – $endTimeStr',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colors.textSecondary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    AppChip(
                                      label: durationStr,
                                      variant: AppChipVariant.teal,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                      textStyle: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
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
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            color: colors.textSecondary,
                            tooltip: l10n.historyEditTooltip,
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            onPressed: () =>
                                EditSessionSheet.show(context, session),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            color: colors.isDark
                                ? AppColors.dangerOnDark
                                : AppColors.danger,
                            tooltip: l10n.historyDeleteTooltip,
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            onPressed: () => _confirmDelete(
                              context,
                              ref,
                              session,
                              subject,
                              event,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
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
