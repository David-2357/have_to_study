import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../domain/total_statistics_calculator.dart';

/// All-time personal records & habit metrics displayed exclusively in
/// Total Statistics: Single-Day Study Record, Most Productive Weekday, and
/// Most Studied Hour.
class TotalStudyInsightsSection extends StatelessWidget {
  final TotalStatisticsMetrics metrics;
  final bool use24HourFormat;
  final int currentYear;
  final bool isSharing;

  const TotalStudyInsightsSection({
    super.key,
    required this.metrics,
    required this.use24HourFormat,
    required this.currentYear,
    this.isSharing = false,
  });

  static String _capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  String _formatRecordDate(DateTime date, String locale) {
    final pattern = date.year == currentYear ? 'd MMM' : 'd MMM y';
    return DateFormat(pattern, locale).format(date).replaceAll('.', '');
  }

  String _formatWeekdayName(int weekday, String locale) {
    // 2024-01-01 was a Monday (weekday == 1).
    final date = DateTime(2024, 1, weekday.clamp(1, 7));
    return _capitalize(DateFormat.EEEE(locale).format(date));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = l10n.localeName;

    final hasHistory = metrics.hasStudyHistory;

    final recordValue = hasHistory
        ? TimeUtils.formatDurationHoursMinutes(metrics.singleDayRecordSeconds)
        : '—';
    final recordSub = (hasHistory && metrics.singleDayRecordDate != null)
        ? l10n.statsRecordSingleDaySub(
            _formatRecordDate(metrics.singleDayRecordDate!, locale),
          )
        : l10n.statsNoTimeRecorded;

    final weekdayValue = (hasHistory && metrics.bestWeekday != null)
        ? _formatWeekdayName(metrics.bestWeekday!, locale)
        : '—';
    final weekdaySub = (hasHistory && metrics.bestWeekday != null)
        ? l10n.statsBestWeekdaySub(
            TimeUtils.formatDurationHoursMinutes(
              metrics.bestWeekdayAverageSeconds,
            ),
          )
        : l10n.statsNoTimeRecorded;

    final hourValue = (hasHistory && metrics.mostStudiedHour != null)
        ? TotalStatisticsCalculator.formatHourRange(
            metrics.mostStudiedHour!,
            use24Hour: use24HourFormat,
            locale: locale,
          )
        : '—';
    final hourSub = (hasHistory && metrics.mostStudiedHour != null)
        ? l10n.statsMostStudiedHourSub(metrics.mostStudiedHourDayPercent)
        : l10n.statsNoTimeRecorded;

    final indigoAdaptive =
        colors.isDark ? AppColors.indigoOnDark : AppColors.indigo;
    final cardPadding = EdgeInsets.all(isSharing ? 10 : 14);
    final gap = isSharing ? 8.0 : 12.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSharing ? 14 : 20),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatCard(
                  key: const ValueKey('total-stats-single-day-record'),
                  isExpanded: true,
                  title: l10n.statsRecordSingleDayTitle,
                  value: recordValue,
                  subtitle: isSharing ? null : recordSub,
                  icon: Icons.workspace_premium_rounded,
                  iconColor: AppColors.warning,
                  padding: cardPadding,
                  valueFontSize: isSharing ? 18 : 20,
                ),
                SizedBox(width: gap),
                StatCard(
                  key: const ValueKey('total-stats-best-weekday'),
                  isExpanded: true,
                  title: l10n.statsBestWeekdayTitle,
                  value: weekdayValue,
                  subtitle: isSharing ? null : weekdaySub,
                  icon: Icons.event_available_rounded,
                  iconColor: AppColors.teal,
                  padding: cardPadding,
                  valueFontSize: isSharing ? 17 : 18,
                ),
              ],
            ),
          ),
          SizedBox(height: gap),
          if (isSharing)
            Container(
              key: const ValueKey('total-stats-most-studied-hour'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: indigoAdaptive,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.statsMostStudiedHourTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textSecondary,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          hourValue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: colors.textPrimary,
                            letterSpacing: -0.3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 104,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (hasHistory && metrics.mostStudiedHour != null)
                              ? '${metrics.mostStudiedHourDayPercent}%'
                              : '—',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: indigoAdaptive,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value:
                                (hasHistory && metrics.mostStudiedHour != null)
                                    ? (metrics.mostStudiedHourDayPercent /
                                            100.0)
                                        .clamp(0.0, 1.0)
                                    : 0.0,
                            minHeight: 5,
                            backgroundColor: colors.surfaceVariant,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(indigoAdaptive),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            StatCard(
              key: const ValueKey('total-stats-most-studied-hour'),
              title: l10n.statsMostStudiedHourTitle,
              value: hourValue,
              subtitle: hourSub,
              icon: Icons.schedule_rounded,
              iconColor: AppColors.indigo,
              padding: cardPadding,
              valueFontSize: 20,
              progress: (hasHistory && metrics.mostStudiedHour != null)
                  ? (metrics.mostStudiedHourDayPercent / 100.0).clamp(0.0, 1.0)
                  : null,
              progressColor: indigoAdaptive,
            ),
        ],
      ),
    );
  }
}

/// Subject ranking card displayed exclusively in Total Statistics:
/// showcases the top 3 subjects on an Olympic podium (1st, 2nd, 3rd) followed
/// by a progressive collapsible list that reveals remaining subjects in
/// batches of 10 (positions 4–13, 14–23, etc.).
class SubjectRankingCard extends StatefulWidget {
  final TotalStatisticsMetrics metrics;
  final bool isSharing;

  const SubjectRankingCard({
    super.key,
    required this.metrics,
    this.isSharing = false,
  });

  @override
  State<SubjectRankingCard> createState() => _SubjectRankingCardState();
}

class _SubjectRankingCardState extends State<SubjectRankingCard> {
  static const int _batchSize = 10;
  int _visibleExtraCount = 0;

  @override
  void didUpdateWidget(covariant SubjectRankingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final maxExtra = (widget.metrics.subjectRanking.length - 3)
        .clamp(0, widget.metrics.subjectRanking.length);
    if (_visibleExtraCount > maxExtra) {
      _visibleExtraCount = maxExtra;
    }
  }

  void _showNextBatch(int totalRemaining) {
    HapticFeedback.selectionClick();
    setState(() {
      _visibleExtraCount =
          (_visibleExtraCount + _batchSize).clamp(0, totalRemaining);
    });
  }

  void _collapseAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _visibleExtraCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final ranking = widget.metrics.subjectRanking;
    final hasActivity = widget.metrics.hasRankedSubjectActivity;

    final podiumEntries = ranking.take(3).toList();
    final remainingEntries =
        ranking.length > 3 ? ranking.sublist(3) : const <RankedSubjectMetric>[];
    final totalRemaining = remainingEntries.length;
    final visibleExtra = _visibleExtraCount.clamp(0, totalRemaining);
    final visibleRemaining = remainingEntries.take(visibleExtra).toList();
    final hiddenRemaining = totalRemaining - visibleExtra;
    final nextBatchCount =
        hiddenRemaining >= _batchSize ? _batchSize : hiddenRemaining;
    final topSeconds = ranking.isNotEmpty ? ranking.first.totalSeconds : 0;

    final isSharing = widget.isSharing;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isSharing ? 14 : 20),
      child: Container(
        key: const ValueKey('total-stats-subject-ranking-card'),
        padding: EdgeInsets.all(isSharing ? 14 : 18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statsSubjectRankingTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.statsSubjectRankingSub,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ranking.isNotEmpty && hasActivity) ...[
                  const SizedBox(width: 8),
                  AppChip(
                    label: l10n.statsSubjectRankingCountChip(ranking.length),
                    variant: AppChipVariant.info,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (ranking.isEmpty || !hasActivity)
              AppEmptyState(
                compact: true,
                icon: Icons.emoji_events_outlined,
                iconColor: AppColors.warning,
                title: l10n.statsSubjectRankingEmptyTitle,
                description: l10n.statsSubjectRankingEmptyDesc,
              )
            else ...[
              _buildPodium(context, podiumEntries),
              if (totalRemaining > 0 &&
                  (!isSharing || visibleRemaining.isNotEmpty)) ...[
                const SizedBox(height: 14),
                AnimatedSize(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: visibleRemaining.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.only(
                            top: 4,
                            bottom: isSharing ? 2 : 12,
                          ),
                          child: Column(
                            children: [
                              const Divider(height: 1),
                              const SizedBox(height: 12),
                              for (int i = 0;
                                  i < visibleRemaining.length;
                                  i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == visibleRemaining.length - 1
                                        ? 0
                                        : 12,
                                  ),
                                  child: _RemainingRankRow(
                                    entry: visibleRemaining[i],
                                    topSeconds: topSeconds,
                                  ),
                                ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (!isSharing) ...[
                  if (hiddenRemaining > 0 && visibleExtra == 0)
                    _RankingActionButton(
                      buttonKey:
                          const ValueKey('total-stats-ranking-show-more'),
                      label: l10n.statsSubjectRankingShowMore(nextBatchCount),
                      icon: Icons.keyboard_arrow_down_rounded,
                      isHighlighted: false,
                      onTap: () => _showNextBatch(totalRemaining),
                    )
                  else if (hiddenRemaining > 0 && visibleExtra > 0)
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _RankingActionButton(
                            buttonKey:
                                const ValueKey('total-stats-ranking-show-more'),
                            label:
                                l10n.statsSubjectRankingShowMore(nextBatchCount),
                            icon: Icons.keyboard_arrow_down_rounded,
                            isHighlighted: true,
                            onTap: () => _showNextBatch(totalRemaining),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: _RankingActionButton(
                            buttonKey:
                                const ValueKey('total-stats-ranking-collapse'),
                            label: l10n.statsSubjectRankingCollapseShort,
                            icon: Icons.keyboard_arrow_up_rounded,
                            isHighlighted: false,
                            onTap: _collapseAll,
                          ),
                        ),
                      ],
                    )
                  else if (visibleExtra > 0)
                    _RankingActionButton(
                      buttonKey: const ValueKey('total-stats-ranking-collapse'),
                      label: l10n.statsSubjectRankingShowLess,
                      icon: Icons.keyboard_arrow_up_rounded,
                      isHighlighted: false,
                      onTap: _collapseAll,
                    ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(
    BuildContext context,
    List<RankedSubjectMetric> podiumEntries,
  ) {
    if (podiumEntries.length == 1) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: _PodiumColumn(entry: podiumEntries[0]),
        ),
      );
    }

    if (podiumEntries.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _PodiumColumn(entry: podiumEntries[0])),
          const SizedBox(width: 12),
          Expanded(child: _PodiumColumn(entry: podiumEntries[1])),
        ],
      );
    }

    // Classic Olympic podium order: 2nd (left) | 1st (center, tallest) | 3rd (right)
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _PodiumColumn(entry: podiumEntries[1])),
        const SizedBox(width: 8),
        Expanded(child: _PodiumColumn(entry: podiumEntries[0])),
        const SizedBox(width: 8),
        Expanded(child: _PodiumColumn(entry: podiumEntries[2])),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final RankedSubjectMetric entry;

  const _PodiumColumn({required this.entry});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = colors.isDark;
    final isFirst = entry.rank == 1;
    final isSecond = entry.rank == 2;
    final subjectColor = entry.subject.displayColor(isDark);

    final Color rankForeground;
    final Color pedestalFill;
    final Color pedestalBorder;
    final double pedestalHeight;

    if (isFirst) {
      rankForeground = AppColors.warningAdaptive(isDark);
      pedestalFill = isDark
          ? AppColors.warning.withValues(alpha: 0.20)
          : AppColors.warningLight;
      pedestalBorder = rankForeground.withValues(alpha: isDark ? 0.48 : 0.38);
      pedestalHeight = 76;
    } else if (isSecond) {
      rankForeground = isDark ? AppColors.indigoOnDark : AppColors.indigo;
      pedestalFill = isDark
          ? AppColors.indigo.withValues(alpha: 0.20)
          : AppColors.indigoLight;
      pedestalBorder = rankForeground.withValues(alpha: isDark ? 0.42 : 0.30);
      pedestalHeight = 54;
    } else {
      rankForeground = AppColors.primaryAdaptive(isDark);
      pedestalFill = isDark
          ? AppColors.primary.withValues(alpha: 0.20)
          : AppColors.primaryLight;
      pedestalBorder = rankForeground.withValues(alpha: isDark ? 0.42 : 0.30);
      pedestalHeight = 40;
    }

    final double iconBoxSize = isFirst ? 44 : 38;
    final double iconSize = isFirst ? 22 : 19;

    return Semantics(
      label:
          '#${entry.rank} ${entry.subject.name}, ${TimeUtils.formatDurationHoursMinutes(entry.totalSeconds)}',
      child: Column(
        key: ValueKey('podium-rank-${entry.rank}'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: entry.subject.name,
            child: Container(
              width: iconBoxSize,
              height: iconBoxSize,
              decoration: BoxDecoration(
                color: subjectColor.withValues(alpha: isDark ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(isFirst ? 13 : 11),
                border: Border.all(
                  color: isFirst
                      ? rankForeground.withValues(alpha: isDark ? 0.6 : 0.45)
                      : subjectColor.withValues(alpha: isDark ? 0.35 : 0.22),
                  width: isFirst ? 1.5 : 1.0,
                ),
              ),
              child: Icon(
                entry.subject.iconData,
                size: iconSize,
                color: subjectColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.subject.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isFirst ? 12.5 : 12,
              fontWeight: isFirst ? FontWeight.w800 : FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            TimeUtils.formatDurationHoursMinutes(entry.totalSeconds),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: isFirst ? rankForeground : colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: pedestalHeight,
            decoration: BoxDecoration(
              color: pedestalFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
                bottom: Radius.circular(8),
              ),
              border: Border.all(color: pedestalBorder),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFirst) ...[
                    Icon(
                      Icons.emoji_events_rounded,
                      size: 16,
                      color: rankForeground,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    '${entry.rank}',
                    style: TextStyle(
                      fontSize: isFirst ? 17 : (isSecond ? 15 : 14),
                      fontWeight: FontWeight.w900,
                      color: rankForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemainingRankRow extends StatelessWidget {
  final RankedSubjectMetric entry;
  final int topSeconds;

  const _RemainingRankRow({
    required this.entry,
    required this.topSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final subjectColor = entry.subject.displayColor(colors.isDark);
    final relativeProgress = topSeconds > 0
        ? (entry.totalSeconds / topSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Row(
      key: ValueKey('ranking-row-${entry.rank}'),
      children: [
        SizedBox(
          width: 30,
          child: Text(
            '#${entry.rank}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: subjectColor.withValues(alpha: colors.isDark ? 0.22 : 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            entry.subject.iconData,
            size: 16,
            color: subjectColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    TimeUtils.formatDurationHoursMinutes(entry.totalSeconds),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: relativeProgress,
                  minHeight: 4,
                  backgroundColor: colors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(subjectColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankingActionButton extends StatelessWidget {
  final Key? buttonKey;
  final String label;
  final IconData icon;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _RankingActionButton({
    this.buttonKey,
    required this.label,
    required this.icon,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final bgColor = isHighlighted
        ? (colors.isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.primaryLight)
        : colors.surfaceVariant;
    final borderColor = isHighlighted
        ? accent.withValues(alpha: colors.isDark ? 0.42 : 0.28)
        : colors.border;
    final fgColor = isHighlighted ? accent : colors.textPrimary;
    final iconColor = isHighlighted ? accent : colors.textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: fgColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                icon,
                size: 18,
                color: iconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
