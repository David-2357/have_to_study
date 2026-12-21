import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../../shared/widgets/subject_status.dart';
import '../../../academic_events/domain/academic_event_model.dart';
import '../../../pomodoro/domain/pomodoro_models.dart';
import '../../domain/subject_model.dart';
import '../course_closure_screen.dart';

class TermClosureStatsController {
  Future<void> Function()? _shareHandler;

  Future<void> shareImage() async {
    await _shareHandler?.call();
  }
}

class TermClosureStatsView extends ConsumerStatefulWidget {
  final List<SubjectModel> targetSubjects;
  final Map<String, SubjectClosureDecision> decisions;
  final bool onlyExpired;
  final TermClosureStatsController? controller;

  const TermClosureStatsView({
    super.key,
    required this.targetSubjects,
    required this.decisions,
    required this.onlyExpired,
    this.controller,
  });

  @override
  ConsumerState<TermClosureStatsView> createState() =>
      _TermClosureStatsViewState();
}

class _SubjectStatRow {
  final SubjectModel? subject;
  final String name;
  final Color color;
  final int seconds;
  final int sessions;
  int percent = 0;
  final SubjectClosureDecision? decision;

  _SubjectStatRow({
    required this.subject,
    required this.name,
    required this.color,
    required this.seconds,
    required this.sessions,
    this.decision,
  });
}

class _ActivityTypeStatRow {
  final String name;
  final Color color;
  final int seconds;
  int percent = 0;

  _ActivityTypeStatRow({
    required this.name,
    required this.color,
    required this.seconds,
  });
}

class _TermClosureStatsViewState extends ConsumerState<TermClosureStatsView> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  bool _isSharing = false;
  String _lastTotalFormatted = '0m';

  @override
  void initState() {
    super.initState();
    widget.controller?._shareHandler = _captureAndShareStats;
  }

  @override
  void didUpdateWidget(covariant TermClosureStatsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._shareHandler = null;
      widget.controller?._shareHandler = _captureAndShareStats;
    }
  }

  @override
  void dispose() {
    widget.controller?._shareHandler = null;
    super.dispose();
  }

  List<int> _computeNormalizedPercentages(List<int> values) {
    final total = values.fold<int>(0, (sum, v) => sum + v);
    if (total <= 0) {
      return List<int>.filled(values.length, 0);
    }
    final raw = values.map((v) => (v * 100.0) / total).toList();
    final floored = raw.map((r) => r.floor()).toList();
    int remainder = 100 - floored.fold<int>(0, (sum, v) => sum + v);

    final indices = List<int>.generate(values.length, (i) => i)
      ..sort((a, b) => (raw[b] - floored[b]).compareTo(raw[a] - floored[a]));

    for (int i = 0; i < indices.length && remainder > 0; i++) {
      if (values[indices[i]] > 0) {
        floored[indices[i]] += 1;
        remainder -= 1;
      }
    }
    return floored;
  }

  Future<void> _captureAndShareStats() async {
    if (_isSharing) return;
    HapticFeedback.lightImpact();
    setState(() => _isSharing = true);

    try {
      await precacheImage(const AssetImage('assets/icon/app_icon.png'), context);
      await WidgetsBinding.instance.endOfFrame;
      final boundaryObject = _repaintBoundaryKey.currentContext
          ?.findRenderObject();
      if (boundaryObject is! RenderRepaintBoundary) {
        throw StateError('Stats RepaintBoundary is not ready.');
      }

      final ui.Image image = await boundaryObject.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw StateError('Failed to encode stats PNG bytes.');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'have_to_study_term_stats_$stamp.png';
      final file = File(p.join(tempDir.path, fileName));
      await file.writeAsBytes(pngBytes, flush: true);

      if (!mounted) return;
      final l10n = context.l10n;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              name: fileName,
              mimeType: 'image/png',
            ),
          ],
          text: l10n.closureShareStatsText(_lastTotalFormatted),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.closureShareStatsError)),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  String _capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  String _formatMonthYear(DateTime date, String locale) {
    final formatted = DateFormat('MMM yyyy', locale)
        .format(date)
        .replaceAll('.', '');
    return _capitalize(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final isDark = colors.isDark;

    final allSessions = ref.watch(focusSessionsProvider);
    final allEvents = ref.watch(academicEventsProvider);
    final profile = ref.watch(profileProvider);

    // Filter out purely future upcoming subjects unless they already have study data
    final sessionSubjectIds = {
      for (final s in allSessions)
        if (s.subjectId != null) s.subjectId!,
    };
    final nonUpcoming = widget.targetSubjects
        .where(
          (s) =>
              !s.isUpcoming ||
              s.totalStudySeconds > 0 ||
              sessionSubjectIds.contains(s.id),
        )
        .toList();
    final termSubjects = nonUpcoming.isNotEmpty
        ? nonUpcoming
        : widget.targetSubjects;
    final termSubjectsById = {for (final s in termSubjects) s.id: s};

    DateTime? earliestStart;
    DateTime? latestEnd;
    for (final s in termSubjects) {
      if (s.startDate != null) {
        final d = DateTime(
          s.startDate!.year,
          s.startDate!.month,
          s.startDate!.day,
        );
        if (earliestStart == null || d.isBefore(earliestStart)) {
          earliestStart = d;
        }
      }
      if (s.endDate != null) {
        final d = DateTime(s.endDate!.year, s.endDate!.month, s.endDate!.day);
        if (latestEnd == null || d.isAfter(latestEnd)) {
          latestEnd = d;
        }
      }
    }

    // Collect focus sessions belonging to this term's subjects (and general free study in-window)
    final termSessions = <FocusSessionModel>[];
    for (final session in allSessions) {
      final localCompleted = session.completedAt.toLocal();
      final subId = session.subjectId;
      if (subId != null && subId.isNotEmpty) {
        final sub = termSubjectsById[subId];
        if (sub == null) continue;
        if (sub.startDate != null) {
          final startDay = DateTime(
            sub.startDate!.year,
            sub.startDate!.month,
            sub.startDate!.day,
          );
          if (localCompleted.isBefore(startDay)) continue;
        }
        termSessions.add(session);
      } else if (!widget.onlyExpired && earliestStart != null) {
        if (!localCompleted.isBefore(earliestStart)) {
          termSessions.add(session);
        }
      }
    }

    final Map<String, int> secondsBySubject = {};
    final Map<String, int> countBySubject = {};
    int freeStudySeconds = 0;
    int freeStudyCount = 0;
    final Set<DateTime> activeDaysSet = {};

    for (final s in termSessions) {
      final local = s.completedAt.toLocal();
      activeDaysSet.add(DateTime(local.year, local.month, local.day));
      final sid = s.subjectId;
      if (sid == null || sid.isEmpty) {
        freeStudySeconds += s.durationSeconds;
        freeStudyCount += 1;
      } else {
        secondsBySubject[sid] = (secondsBySubject[sid] ?? 0) + s.durationSeconds;
        countBySubject[sid] = (countBySubject[sid] ?? 0) + 1;
      }
    }

    // Fallback to stored subject totals only when no individual session rows exist
    final useStoredFallback = termSessions.isEmpty;

    final subjectRows = <_SubjectStatRow>[];
    for (final sub in termSubjects) {
      final secs = useStoredFallback
          ? sub.totalStudySeconds
          : (secondsBySubject[sub.id] ?? 0);
      final count = useStoredFallback
          ? sub.completedPomodoros
          : (countBySubject[sub.id] ?? 0);
      subjectRows.add(
        _SubjectStatRow(
          subject: sub,
          name: sub.name,
          color: sub.displayColor(isDark),
          seconds: secs,
          sessions: count,
          decision:
              widget.decisions[sub.id] ?? SubjectClosureDecision.passed,
        ),
      );
    }
    if (!useStoredFallback && freeStudySeconds > 0) {
      subjectRows.add(
        _SubjectStatRow(
          subject: null,
          name: l10n.statsFreeUnassigned,
          color: colors.textSecondary,
          seconds: freeStudySeconds,
          sessions: freeStudyCount,
        ),
      );
    }

    subjectRows.sort((a, b) {
      final cmp = b.seconds.compareTo(a.seconds);
      return cmp != 0 ? cmp : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    final subjectPercents = _computeNormalizedPercentages(
      subjectRows.map((r) => r.seconds).toList(),
    );
    for (int i = 0; i < subjectRows.length; i++) {
      subjectRows[i].percent = subjectPercents[i];
    }

    final int totalSeconds = subjectRows.fold<int>(
      0,
      (sum, r) => sum + r.seconds,
    );
    final int totalSessions = subjectRows.fold<int>(
      0,
      (sum, r) => sum + r.sessions,
    );
    final int activeDaysCount = activeDaysSet.length;

    final formattedTotalTime = TimeUtils.formatDurationHoursMinutes(
      totalSeconds,
    );
    _lastTotalFormatted = formattedTotalTime;

    // Academic events for these subjects during the term
    final termEvents = allEvents.where((e) {
      final sub = termSubjectsById[e.subjectId];
      if (sub == null) return false;
      if (sub.startDate != null) {
        final startDay = DateTime(
          sub.startDate!.year,
          sub.startDate!.month,
          sub.startDate!.day,
        );
        if (e.dueAt.toLocal().isBefore(startDay)) return false;
      }
      if (sub.endDate != null) {
        final endLimit = DateTime(
          sub.endDate!.year,
          sub.endDate!.month,
          sub.endDate!.day + 14,
        );
        if (e.dueAt.toLocal().isAfter(endLimit)) return false;
      }
      return true;
    }).toList();
    final completedEventsCount =
        termEvents.where((e) => e.isCompleted).length;

    // Activity type distribution from termSessions
    final eventsById = {for (final e in allEvents) e.id: e};
    final Map<String, int> activityTypeSeconds = {};
    for (final s in termSessions) {
      final eid = s.academicEventId;
      final String key;
      if (eid == null || eid.isEmpty) {
        key = 'no_activity';
      } else {
        final evt = eventsById[eid];
        key = evt != null ? evt.type.name : 'deleted_activity';
      }
      activityTypeSeconds[key] =
          (activityTypeSeconds[key] ?? 0) + s.durationSeconds;
    }

    final activityTypeRows = <_ActivityTypeStatRow>[];
    activityTypeSeconds.forEach((key, secs) {
      if (secs <= 0) return;
      if (key == 'no_activity') {
        activityTypeRows.add(
          _ActivityTypeStatRow(
            name: l10n.statsNoLinkedActivity,
            color: colors.textSecondary,
            seconds: secs,
          ),
        );
      } else if (key == 'deleted_activity') {
        activityTypeRows.add(
          _ActivityTypeStatRow(
            name: l10n.statsDeletedActivity,
            color: colors.textMuted,
            seconds: secs,
          ),
        );
      } else {
        final type = EventType.values.firstWhere(
          (t) => t.name == key,
          orElse: () => EventType.academicActivity,
        );
        activityTypeRows.add(
          _ActivityTypeStatRow(
            name: type.localizedDisplayName(l10n),
            color: type.displayForegroundColor(isDark),
            seconds: secs,
          ),
        );
      }
    });
    activityTypeRows.sort((a, b) => b.seconds.compareTo(a.seconds));
    final activityTypePercents = _computeNormalizedPercentages(
      activityTypeRows.map((r) => r.seconds).toList(),
    );
    for (int i = 0; i < activityTypeRows.length; i++) {
      activityTypeRows[i].percent = activityTypePercents[i];
    }

    // Classification counts across targetSubjects
    int passedCount = 0;
    int continuesCount = 0;
    int inactiveCount = 0;
    for (final s in widget.targetSubjects) {
      final d = widget.decisions[s.id] ?? SubjectClosureDecision.passed;
      switch (d) {
        case SubjectClosureDecision.passed:
          passedCount++;
        case SubjectClosureDecision.continues:
          continuesCount++;
        case SubjectClosureDecision.archived:
          inactiveCount++;
      }
    }

    // Date range label
    final now = DateTime.now();
    DateTime? minSessionDay;
    for (final d in activeDaysSet) {
      if (minSessionDay == null || d.isBefore(minSessionDay)) {
        minSessionDay = d;
      }
    }
    final rangeStart = earliestStart ?? minSessionDay;
    final rangeEnd = latestEnd != null && latestEnd.isBefore(now)
        ? latestEnd
        : (latestEnd ?? now);
    final String periodLabel;
    if (rangeStart != null) {
      final startStr = _formatMonthYear(rangeStart, locale);
      final endStr = _formatMonthYear(rangeEnd, locale);
      periodLabel = startStr == endStr ? startStr : '$startStr – $endStr';
    } else {
      periodLabel = _formatMonthYear(now, locale);
    }

    // Student footer caption (excluding debug token)
    final cleanName = profile.hasDebugUnlockName
        ? ''
        : profile.displayName.trim();
    final cleanDegree = profile.degreeName.trim();
    final String footerIdentity = [
      if (cleanName.isNotEmpty) cleanName,
      if (cleanDegree.isNotEmpty) cleanDegree,
    ].join(' · ');

    const maxSubjectsInCard = 6;
    final displayedSubjects = subjectRows.take(maxSubjectsInCard).toList();
    final extraSubjectsCount = subjectRows.length > maxSubjectsInCard
        ? subjectRows.length - maxSubjectsInCard
        : 0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: RepaintBoundary(
              key: _repaintBoundaryKey,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(_isSharing ? 14 : 18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: _isSharing ? null : BorderRadius.circular(22),
                  border: _isSharing ? null : Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Branded Summary Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HAVE TO STUDY',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  color: AppColors.primaryAdaptive(isDark),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.closureStatsTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: AppChip(
                            label: periodLabel,
                            variant: AppChipVariant.neutral,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(9),
                            textStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Classification outcome chips
                    if (passedCount > 0 ||
                        continuesCount > 0 ||
                        inactiveCount > 0) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (passedCount > 0)
                            AppChip(
                              label:
                                  '$passedCount ${l10n.closureDecisionPassed}',
                              icon: SubjectStatus.passed.icon,
                              variant: AppChipVariant.success,
                              iconSize: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          if (continuesCount > 0)
                            AppChip(
                              label:
                                  '$continuesCount ${l10n.closureDecisionContinues}',
                              icon: Icons.autorenew_rounded,
                              variant: AppChipVariant.primary,
                              iconSize: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          if (inactiveCount > 0)
                            AppChip(
                              label:
                                  '$inactiveCount ${SubjectStatus.inactive.familyTitle(l10n)}',
                              icon: SubjectStatus.inactive.icon,
                              variant: AppChipVariant.neutral,
                              iconSize: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              textStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),

                    // 2x2 KPI Grid
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StatCard(
                            isExpanded: true,
                            title: l10n.closureStatsTotalTime,
                            value: formattedTotalTime,
                            icon: Icons.timer_rounded,
                            iconColor: AppColors.primary,
                            padding: const EdgeInsets.all(12),
                            valueFontSize: 20,
                          ),
                          const SizedBox(width: 10),
                          StatCard(
                            isExpanded: true,
                            title: l10n.closureStatsSessions,
                            value: '$totalSessions',
                            icon: Icons.bolt_rounded,
                            iconColor: AppColors.warning,
                            padding: const EdgeInsets.all(12),
                            valueFontSize: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StatCard(
                            isExpanded: true,
                            title: l10n.closureStatsActiveDays,
                            value: '$activeDaysCount',
                            icon: Icons.calendar_month_rounded,
                            iconColor: AppColors.teal,
                            padding: const EdgeInsets.all(12),
                            valueFontSize: 20,
                          ),
                          const SizedBox(width: 10),
                          StatCard(
                            isExpanded: true,
                            title: l10n.closureStatsActivities,
                            value: termEvents.isNotEmpty
                                ? '$completedEventsCount / ${termEvents.length}'
                                : '$completedEventsCount',
                            icon: Icons.task_alt_rounded,
                            iconColor: AppColors.success,
                            padding: const EdgeInsets.all(12),
                            valueFontSize: 20,
                          ),
                        ],
                      ),
                    ),

                    // By Subject Breakdown
                    if (subjectRows.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        l10n.closureStatsBySubject,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSegmentedBar(
                        colors: colors,
                        segments: [
                          for (final r in subjectRows)
                            if (r.percent > 0)
                              (color: r.color, percent: r.percent),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < displayedSubjects.length; i++) ...[
                        if (i > 0) const SizedBox(height: 9),
                        _buildSubjectBreakdownRow(
                          context: context,
                          colors: colors,
                          row: displayedSubjects[i],
                          hasStudyTime: totalSeconds > 0,
                        ),
                      ],
                      if (extraSubjectsCount > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.closureStatsMoreSubjects(extraSubjectsCount),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],

                    // By Activity Type Breakdown
                    if (activityTypeRows.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Divider(height: 1, color: colors.border),
                      const SizedBox(height: 14),
                      Text(
                        l10n.closureStatsByActivityType,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < activityTypeRows.length; i++) ...[
                        if (i > 0) const SizedBox(height: 7),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: activityTypeRows[i].color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                activityTypeRows[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              TimeUtils.formatDurationHoursMinutes(
                                activityTypeRows[i].seconds,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 36,
                              child: Text(
                                '${activityTypeRows[i].percent}%',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],

                    // Subtle branded footer inside the shared image
                    const SizedBox(height: 16),
                    Divider(height: 1, color: colors.border),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            footerIdentity.isNotEmpty
                                ? footerIdentity
                                : 'Have to Study',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('d MMM yyyy', locale).format(now),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildShareBottomBar(context, colors),
      ],
    );
  }

  Widget _buildSegmentedBar({
    required AppColorTheme colors,
    required List<({Color color, int percent})> segments,
  }) {
    if (segments.isEmpty) {
      return Container(
        height: 14,
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(7),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: SizedBox(
        height: 14,
        width: double.infinity,
        child: Row(
          children: [
            for (int i = 0; i < segments.length; i++) ...[
              if (i > 0) Container(width: 2, color: colors.surface),
              Expanded(
                flex: segments[i].percent.clamp(1, 100),
                child: Container(color: segments[i].color),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectBreakdownRow({
    required BuildContext context,
    required AppColorTheme colors,
    required _SubjectStatRow row,
    required bool hasStudyTime,
  }) {
    final isDark = colors.isDark;
    final sub = row.subject;
    final IconData leadingIcon = sub?.iconData ?? Icons.timer_outlined;

    IconData? decisionIcon;
    Color? decisionColor;
    switch (row.decision) {
      case SubjectClosureDecision.passed:
        decisionIcon = SubjectStatus.passed.icon;
        decisionColor = AppColors.successAdaptive(isDark);
      case SubjectClosureDecision.continues:
        decisionIcon = Icons.autorenew_rounded;
        decisionColor = AppColors.primaryAdaptive(isDark);
      case SubjectClosureDecision.archived:
        decisionIcon = SubjectStatus.inactive.icon;
        decisionColor = colors.textMuted;
      case null:
        break;
    }

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: row.color.withValues(alpha: isDark ? 0.22 : 0.14),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(leadingIcon, size: 16, color: row.color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (decisionIcon != null && decisionColor != null) ...[
                const SizedBox(width: 5),
                Icon(decisionIcon, size: 13, color: decisionColor),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          TimeUtils.formatDurationHoursMinutes(row.seconds),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (hasStudyTime) ...[
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            child: Text(
              '${row.percent}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildShareBottomBar(BuildContext context, AppColorTheme colors) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isSharing ? null : _captureAndShareStats,
            icon: _isSharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 19),
            label: Text(
              l10n.closureShareStatsBtn,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
              disabledForegroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
