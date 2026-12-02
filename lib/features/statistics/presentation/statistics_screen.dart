import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../core/providers.dart';
import '../../subjects/domain/subject_model.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  AppColorTheme get colors => context.colors;
  int _selectedPeriod = 0; // 0: Esta Semana, 1: Este Mes, 2: Global

  List<Color> _dayPalette(bool isDark) {
    return [
      AppColors.primaryAdaptive(isDark),
      isDark ? AppColors.indigoOnDark : AppColors.indigo,
      isDark ? AppColors.infoOnDark : AppColors.info,
      isDark ? AppColors.tealOnDark : AppColors.teal,
      isDark ? AppColors.purpleOnDark : AppColors.purple,
      isDark ? AppColors.warningOnDark : AppColors.warning,
      isDark ? AppColors.successOnDark : AppColors.success,
    ];
  }

  /// Normalizes exact integer percentages so non-zero items sum to 100%.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sessions = ref.watch(focusSessionsProvider);
    final subjects = ref.watch(subjectsProvider);
    final settings = ref.watch(settingsProvider);
    final usePercentageStats = settings.usePercentageStats;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final thisWeekStart =
        TimeUtils.startOfWeek(now, weekStartDay: settings.weekStartDay);
    final nextWeekStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day + 7,
    );
    final lastWeekStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day - 7,
    );
    final daysElapsedInWeek =
        (TimeUtils.calendarDaysBetween(thisWeekStart, today) + 1).clamp(1, 7);
    final todayIndexInWeek =
        TimeUtils.calendarDaysBetween(thisWeekStart, today).clamp(0, 6);

    final currentMonthStart = DateTime(now.year, now.month, 1);
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);
    final previousMonthStart = DateTime(now.year, now.month - 1, 1);

    final filteredSessions = sessions.where((s) {
      final completed = s.completedAt.toLocal();
      if (_selectedPeriod == 0) {
        return !completed.isBefore(thisWeekStart) &&
            completed.isBefore(nextWeekStart);
      } else if (_selectedPeriod == 1) {
        return !completed.isBefore(currentMonthStart) &&
            completed.isBefore(nextMonthStart);
      }
      return true;
    }).toList();

    final totalSeconds =
        filteredSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final totalCycles = filteredSessions.length;

    final todaySeconds = sessions.where((s) {
      final local = s.completedAt.toLocal();
      return !local.isBefore(today) && local.isBefore(tomorrow);
    }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final dailyGoalSeconds = settings.dailyGoalHours * 3600;
    final todayGoalPercent = dailyGoalSeconds > 0
        ? ((todaySeconds / dailyGoalSeconds) * 100).clamp(0, 100).round()
        : 100;

    int previousPeriodSeconds = 0;
    if (_selectedPeriod == 0) {
      previousPeriodSeconds = sessions.where((s) {
        final completed = s.completedAt.toLocal();
        return !completed.isBefore(lastWeekStart) &&
            completed.isBefore(thisWeekStart);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    } else if (_selectedPeriod == 1) {
      previousPeriodSeconds = sessions.where((s) {
        final completed = s.completedAt.toLocal();
        return !completed.isBefore(previousMonthStart) &&
            completed.isBefore(currentMonthStart);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    }

    final diffSeconds = totalSeconds - previousPeriodSeconds;
    String timeSubText;
    IconData? timeSubIcon;
    Color timeSubColor;
    final tealAdaptive = colors.isDark ? AppColors.tealOnDark : AppColors.teal;

    if (_selectedPeriod == 0) {
      if (totalSeconds == 0 && previousPeriodSeconds == 0) {
        timeSubText = 'Sin tiempo registrado';
        timeSubIcon = null;
        timeSubColor = colors.textSecondary;
      } else if (previousPeriodSeconds == 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(totalSeconds)} vs sem. ant.';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds > 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(diffSeconds)} vs sem. ant.';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds < 0) {
        timeSubText =
            '-${TimeUtils.formatDurationHoursMinutes(-diffSeconds)} vs sem. ant.';
        timeSubIcon = Icons.trending_down_rounded;
        timeSubColor = AppColors.primaryAdaptive(colors.isDark);
      } else {
        timeSubText = 'Igual que sem. anterior';
        timeSubIcon = Icons.trending_flat_rounded;
        timeSubColor = colors.textSecondary;
      }
    } else if (_selectedPeriod == 1) {
      if (totalSeconds == 0 && previousPeriodSeconds == 0) {
        timeSubText = 'Sin tiempo registrado';
        timeSubIcon = null;
        timeSubColor = colors.textSecondary;
      } else if (previousPeriodSeconds == 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(totalSeconds)} vs mes ant.';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds > 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(diffSeconds)} vs mes ant.';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds < 0) {
        timeSubText =
            '-${TimeUtils.formatDurationHoursMinutes(-diffSeconds)} vs mes ant.';
        timeSubIcon = Icons.trending_down_rounded;
        timeSubColor = AppColors.primaryAdaptive(colors.isDark);
      } else {
        timeSubText = 'Igual que mes anterior';
        timeSubIcon = Icons.trending_flat_rounded;
        timeSubColor = colors.textSecondary;
      }
    } else {
      timeSubText = '$totalCycles sesiones acumuladas';
      timeSubIcon = Icons.all_inclusive_rounded;
      timeSubColor = colors.textSecondary;
    }

    final int daysElapsedInPeriod = _selectedPeriod == 0
        ? daysElapsedInWeek
        : (_selectedPeriod == 1
            ? now.day.clamp(1, 31)
            : (sessions.isNotEmpty
                ? (TimeUtils.calendarDaysBetween(
                          sessions
                              .map((s) => s.completedAt)
                              .reduce((a, b) => a.isBefore(b) ? a : b),
                          now,
                        ) +
                        1)
                    .clamp(1, 99999)
                : 1));
    final dailyAvgSeconds =
        daysElapsedInPeriod > 0 ? (totalSeconds ~/ daysElapsedInPeriod) : 0;

    final focusMins = settings.focusMinutes > 0 ? settings.focusMinutes : 25;
    String cyclesSubText;
    if (_selectedPeriod == 0) {
      final weeklyGoalCycles = (settings.dailyGoalHours * 7 * 60) ~/ focusMins;
      cyclesSubText = 'Meta semanal: $weeklyGoalCycles ciclos';
    } else if (_selectedPeriod == 1) {
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
      final monthlyGoalCycles =
          (settings.dailyGoalHours * daysInMonth * 60) ~/ focusMins;
      cyclesSubText = 'Meta mensual: $monthlyGoalCycles ciclos';
    } else {
      cyclesSubText = totalCycles > 0
          ? 'Promedio: ${((totalSeconds / 60) / totalCycles).round()} min / ciclo'
          : 'Sin ciclos completados';
    }

    final dailyHours = List<double>.filled(7, 0.0);
    final dailySecsList = List<int>.filled(7, 0);
    int weeklyCompletedDaysCount = 0;
    final dailyGoal = settings.dailyGoalHours.toDouble();

    for (int i = 0; i < 7; i++) {
      final targetDay = DateTime(
        thisWeekStart.year,
        thisWeekStart.month,
        thisWeekStart.day + i,
      );
      final nextDay = DateTime(
        thisWeekStart.year,
        thisWeekStart.month,
        thisWeekStart.day + i + 1,
      );
      final daySessions = sessions.where((s) {
        final local = s.completedAt.toLocal();
        return !local.isBefore(targetDay) && local.isBefore(nextDay);
      });
      final daySecs =
          daySessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
      dailySecsList[i] = daySecs;
      final hours = daySecs / 3600.0;
      dailyHours[i] = double.parse(hours.toStringAsFixed(2));
      if (daySecs >= dailyGoalSeconds && dailyGoalSeconds > 0) {
        weeklyCompletedDaysCount++;
      }
    }

    final weekTotalSeconds =
        dailySecsList.fold<int>(0, (sum, sec) => sum + sec);
    final dailyWeekPercentages = _computeNormalizedPercentages(dailySecsList);

    final maxDailyHour =
        dailyHours.fold<double>(0.0, (max, h) => h > max ? h : max);
    final chartMaxY = (maxDailyHour > dailyGoal
            ? maxDailyHour + 1.0
            : (dailyGoal > 0 ? dailyGoal + 1.5 : 4.0))
        .clamp(4.0, 24.0);

    final Map<(int, int, int), int> secondsByDayInPeriod = {};
    for (final s in filteredSessions) {
      final local = s.completedAt.toLocal();
      final key = (local.year, local.month, local.day);
      secondsByDayInPeriod[key] =
          (secondsByDayInPeriod[key] ?? 0) + s.durationSeconds;
    }
    final periodCompletedDaysCount = dailyGoalSeconds > 0
        ? secondsByDayInPeriod.values
            .where((secs) => secs >= dailyGoalSeconds)
            .length
        : 0;
    final efficiencyPercent = (totalCycles > 0 && daysElapsedInPeriod > 0)
        ? ((periodCompletedDaysCount / daysElapsedInPeriod) * 100)
            .clamp(0, 100)
            .round()
        : 0;
    final activeDaysPercent = daysElapsedInPeriod > 0
        ? ((secondsByDayInPeriod.length / daysElapsedInPeriod) * 100)
            .clamp(0, 100)
            .round()
        : 0;

    int morningSecs = 0;
    int afternoonSecs = 0;
    int eveningSecs = 0;
    for (final s in filteredSessions) {
      final h = s.startedAt.toLocal().hour;
      if (h >= 6 && h < 12) {
        morningSecs += s.durationSeconds;
      } else if (h >= 12 && h < 18) {
        afternoonSecs += s.durationSeconds;
      } else {
        eveningSecs += s.durationSeconds;
      }
    }

    String goldenZoneLabel = 'Mañana';
    String goldenZoneHours = '08:00 – 12:00';
    int goldenZonePercent = 0;
    if (totalSeconds > 0) {
      if (afternoonSecs >= morningSecs && afternoonSecs >= eveningSecs) {
        goldenZoneLabel = 'Tarde';
        goldenZoneHours = '14:00 – 18:00';
        goldenZonePercent = ((afternoonSecs / totalSeconds) * 100).round();
      } else if (eveningSecs >= morningSecs && eveningSecs >= afternoonSecs) {
        goldenZoneLabel = 'Noche';
        goldenZoneHours = '19:00 – 23:00';
        goldenZonePercent = ((eveningSecs / totalSeconds) * 100).round();
      } else {
        goldenZoneLabel = 'Mañana';
        goldenZoneHours = '08:00 – 12:00';
        goldenZonePercent = ((morningSecs / totalSeconds) * 100).round();
      }
    }

    final Map<String, int> subjectSecondsMap = {};
    for (final s in filteredSessions) {
      final key = s.subjectId ?? 'unassigned';
      subjectSecondsMap[key] =
          (subjectSecondsMap[key] ?? 0) + s.durationSeconds;
    }

    final List<Map<String, dynamic>> subjectDistribution = [];
    subjectSecondsMap.forEach((subId, sec) {
      if (subId == 'unassigned') {
        subjectDistribution.add({
          'name': 'Sesiones libres (sin asignatura)',
          'color': colors.textSecondary,
          'seconds': sec,
          'percent': 0,
        });
      } else {
        final sub = subjects.firstWhere(
          (s) => s.id == subId,
          orElse: () => SubjectModel(
            id: '',
            name: 'Asignatura eliminada',
            colorValue: AppColors.indigo.toARGB32(),
          ),
        );
        subjectDistribution.add({
          'name': sub.name,
          'color': sub.displayColor(colors.isDark),
          'seconds': sec,
          'percent': 0,
        });
      }
    });

    subjectDistribution
        .sort((a, b) => (b['seconds'] as int).compareTo(a['seconds'] as int));

    final normalizedSubjectPercents = _computeNormalizedPercentages(
      subjectDistribution.map((e) => e['seconds'] as int).toList(),
    );
    for (int i = 0; i < subjectDistribution.length; i++) {
      subjectDistribution[i]['percent'] = normalizedSubjectPercents[i];
    }

    final dayShortNames = settings.weekStartDay.toLowerCase() == 'domingo'
        ? const ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb']
        : const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final dayLetters = settings.weekStartDay.toLowerCase() == 'domingo'
        ? const ['D', 'L', 'M', 'X', 'J', 'V', 'S']
        : const ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    final relativeComparison = _buildRelativeComparison(
      selectedPeriod: _selectedPeriod,
      totalSeconds: totalSeconds,
      previousPeriodSeconds: previousPeriodSeconds,
      weekTotalSeconds: weekTotalSeconds,
      dailyAvgSeconds: dailyAvgSeconds,
      tealAdaptive: tealAdaptive,
    );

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
                  subtitle: usePercentageStats
                      ? 'Estadísticas relativas (%)'
                      : 'Rendimiento y constancia',
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: AppSegmentedControl<int>(
                    selected: _selectedPeriod,
                    onChanged: (val) => setState(() => _selectedPeriod = val),
                    segments: const [
                      AppSegment(value: 0, label: 'Esta semana'),
                      AppSegment(value: 1, label: 'Este mes'),
                      AppSegment(value: 2, label: 'Global'),
                    ],
                  ),
                ),

                if (usePercentageStats)
                  _buildPercentageStatsOverview(
                    relativeComparison: relativeComparison,
                    todayGoalPercent: todayGoalPercent,
                    todayHasActivity: todaySeconds > 0,
                    efficiencyPercent: efficiencyPercent,
                    activeDaysPercent: activeDaysPercent,
                    hasAnyActivity: totalCycles > 0,
                    tealAdaptive: tealAdaptive,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              StatCard(
                                isExpanded: true,
                                title: 'TIEMPO TOTAL',
                                value: TimeUtils.formatDurationHoursMinutes(
                                  totalSeconds,
                                ),
                                subtitle: timeSubText,
                                icon: Icons.access_time_rounded,
                                iconColor: AppColors.primary,
                                subtitleIcon: timeSubIcon,
                                subtitleColor: timeSubColor,
                              ),
                              const SizedBox(width: 12),
                              StatCard(
                                isExpanded: true,
                                title: 'CICLOS COMPLETOS',
                                value: '$totalCycles',
                                subtitle: cyclesSubText,
                                icon: Icons.check_circle_outline_rounded,
                                iconColor: AppColors.teal,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              StatCard(
                                isExpanded: true,
                                title: 'PROMEDIO DIARIO',
                                value: TimeUtils.formatDurationHoursMinutes(
                                  dailyAvgSeconds,
                                ),
                                subtitle:
                                    'Meta diaria: ${settings.dailyGoalHours}h',
                                icon: Icons.speed_rounded,
                                iconColor: AppColors.indigo,
                              ),
                              const SizedBox(width: 12),
                              StatCard(
                                isExpanded: true,
                                title: 'EFICIENCIA',
                                value: '$efficiencyPercent%',
                                subtitle: totalCycles > 0
                                    ? '$periodCompletedDaysCount de $daysElapsedInPeriod días en meta'
                                    : 'Sin sesiones aún',
                                icon: Icons.bolt_rounded,
                                iconColor: AppColors.purple,
                                subtitleColor: efficiencyPercent > 0
                                    ? tealAdaptive
                                    : colors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                if (usePercentageStats)
                  _buildPercentageWeeklyDaysCard(
                    dayShortNames: dayShortNames,
                    dailyWeekPercentages: dailyWeekPercentages,
                    weekHasData: weekTotalSeconds > 0,
                    todayIndexInWeek: todayIndexInWeek,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ritmo de esta semana',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Meta diaria fijada en ${settings.dailyGoalHours}h',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AppChip(
                                label: 'Meta $weeklyCompletedDaysCount/7',
                                variant: AppChipVariant.teal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 176,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: chartMaxY,
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (_) => colors.isDark
                                        ? colors.surfaceVariant
                                        : colors.textPrimary,
                                    tooltipRoundedRadius: 10,
                                    tooltipPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    getTooltipItem:
                                        (group, groupIndex, rod, rodIndex) {
                                      final idx = group.x.clamp(0, 6);
                                      final dur =
                                          TimeUtils.formatDurationHoursMinutes(
                                        dailySecsList[idx],
                                      );
                                      return BarTooltipItem(
                                        '${dayShortNames[idx]} · $dur',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();
                                        if (index >= 0 &&
                                            index < dayLetters.length) {
                                          final isToday =
                                              index == todayIndexInWeek;
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: Text(
                                              dayLetters[index],
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: isToday
                                                    ? FontWeight.w900
                                                    : FontWeight.w600,
                                                color: isToday
                                                    ? AppColors.primaryAdaptive(
                                                        colors.isDark)
                                                    : colors.textSecondary,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval:
                                      dailyGoal > 0 ? dailyGoal : 3,
                                  getDrawingHorizontalLine: (value) {
                                    if (dailyGoal > 0 &&
                                        (value - dailyGoal).abs() < 0.05) {
                                      return FlLine(
                                        color: colors.border,
                                        strokeWidth: 1.5,
                                        dashArray: [5, 5],
                                      );
                                    }
                                    return const FlLine(
                                      color: Colors.transparent,
                                    );
                                  },
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: List.generate(7, (i) {
                                  final hours = dailyHours[i];
                                  final isMet =
                                      dailyGoal > 0 && hours >= dailyGoal;
                                  return _makeBarGroup(
                                    i,
                                    hours,
                                    isMet,
                                    chartMaxY,
                                  );
                                }),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'LÍNEA DE META: ${settings.dailyGoalHours}H',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Distribución por asignatura',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    usePercentageStats
                                        ? 'Proporción del 100% dividida por asignatura'
                                        : 'Tiempo acumulado por materia en el periodo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (totalSeconds > 0)
                              TextButton.icon(
                                onPressed: () => context.go('/studies'),
                                icon: const Text('Estudios'),
                                label: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (totalSeconds == 0 || subjectDistribution.isEmpty)
                          Builder(
                            builder: (context) {
                              final hasActiveSubjects =
                                  subjects.any((s) => s.isActive);
                              return AppEmptyState(
                                compact: true,
                                icon: Icons.pie_chart_outline_rounded,
                                iconColor: AppColors.indigo,
                                title: usePercentageStats
                                    ? 'Sin actividad en este periodo'
                                    : 'Sin tiempo registrado',
                                description: hasActiveSubjects
                                    ? 'Completa sesiones de estudio para visualizar el reparto porcentual por asignatura.'
                                    : 'Crea o activa una asignatura para empezar a registrar tus sesiones de estudio.',
                                actionLabel: hasActiveSubjects
                                    ? 'Iniciar sesión de estudio'
                                    : 'Crear asignatura',
                                actionIcon: hasActiveSubjects
                                    ? Icons.play_arrow_rounded
                                    : Icons.add_rounded,
                                onAction: () => context.push(
                                  hasActiveSubjects
                                      ? '/session'
                                      : '/create-subject',
                                ),
                              );
                            },
                          )
                        else ...[
                          if (usePercentageStats) ...[
                            _buildFullStackedBar(
                              segments: subjectDistribution
                                  .map(
                                    (item) => (
                                      percent: item['percent'] as int,
                                      color: item['color'] as Color,
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                          ],
                          ...subjectDistribution.take(6).map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: item['color'] as Color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item['name'] as String,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (!usePercentageStats) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          TimeUtils.formatDurationHoursMinutes(
                                            item['seconds'] as int,
                                          ),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: colors.textPrimary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceVariant,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${item['percent']}%',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: usePercentageStats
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
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: (item['percent'] as int) / 100,
                                      backgroundColor: colors.surfaceVariant,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        item['color'] as Color,
                                      ),
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),

                if (totalSeconds > 0) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.isDark
                            ? AppColors.teal.withValues(alpha: 0.14)
                            : AppColors.tealLight,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.isDark
                              ? AppColors.teal.withValues(alpha: 0.35)
                              : AppColors.teal.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: AppColors.teal,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.wb_sunny_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Franja más productiva',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    AppChip(
                                      label: goldenZoneLabel,
                                      variant: AppChipVariant.teal,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  usePercentageStats
                                      ? 'Concentraste el $goldenZonePercent% de tu estudio en horario de ${goldenZoneLabel.toLowerCase()}.'
                                      : '$goldenZoneHours · Concentraste el $goldenZonePercent% de tu tiempo de estudio en este horario.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  ({
    String badgeValue,
    String headline,
    String shortSubtitle,
    IconData icon,
    Color color,
  }) _buildRelativeComparison({
    required int selectedPeriod,
    required int totalSeconds,
    required int previousPeriodSeconds,
    required int weekTotalSeconds,
    required int dailyAvgSeconds,
    required Color tealAdaptive,
  }) {
    if (selectedPeriod == 2) {
      final expectedWeeklyBaseline = dailyAvgSeconds * 7;
      if (totalSeconds == 0) {
        return (
          badgeValue: '0%',
          headline: 'Aún no hay historial relativo para comparar.',
          shortSubtitle: 'Sin actividad global',
          icon: Icons.trending_flat_rounded,
          color: colors.textSecondary,
        );
      }
      if (expectedWeeklyBaseline <= 0) {
        return (
          badgeValue: '+100%',
          headline: 'Has iniciado tu ritmo de estudio constante.',
          shortSubtitle: 'Ritmo activo',
          icon: Icons.trending_up_rounded,
          color: tealAdaptive,
        );
      }
      final diffPct =
          (((weekTotalSeconds - expectedWeeklyBaseline) /
                      expectedWeeklyBaseline) *
                  100)
              .round();
      if (diffPct.abs() <= 10) {
        return (
          badgeValue: '≈ Igual',
          headline:
              'Esta semana has estudiado casi lo mismo que tu media habitual.',
          shortSubtitle: 'Ritmo muy estable',
          icon: Icons.trending_flat_rounded,
          color: tealAdaptive,
        );
      } else if (diffPct > 10) {
        return (
          badgeValue: '+$diffPct%',
          headline:
              'Esta semana has estudiado un $diffPct% más que tu media habitual.',
          shortSubtitle: '+$diffPct% vs media',
          icon: Icons.trending_up_rounded,
          color: tealAdaptive,
        );
      } else {
        return (
          badgeValue: '$diffPct%',
          headline:
              'Esta semana llevas un ${-diffPct}% menos que tu media habitual.',
          shortSubtitle: '$diffPct% vs media',
          icon: Icons.trending_down_rounded,
          color: AppColors.primaryAdaptive(colors.isDark),
        );
      }
    }

    final periodLabel =
        selectedPeriod == 0 ? 'la semana anterior' : 'el mes anterior';
    final shortLabel = selectedPeriod == 0 ? 'sem. ant.' : 'mes ant.';

    if (totalSeconds == 0 && previousPeriodSeconds == 0) {
      return (
        badgeValue: '0%',
        headline: 'Sin actividad registrada todavía para comparar con $periodLabel.',
        shortSubtitle: 'Sin datos previos',
        icon: Icons.trending_flat_rounded,
        color: colors.textSecondary,
      );
    }
    if (previousPeriodSeconds == 0) {
      return (
        badgeValue: '+100%',
        headline: 'Has estudiado más que $periodLabel, marcando un nuevo ritmo.',
        shortSubtitle: 'Superando $shortLabel',
        icon: Icons.trending_up_rounded,
        color: tealAdaptive,
      );
    }
    if (totalSeconds == 0) {
      return (
        badgeValue: '-100%',
        headline: 'Aún no has registrado sesiones frente a $periodLabel.',
        shortSubtitle: 'Pendiente de iniciar',
        icon: Icons.trending_down_rounded,
        color: colors.textSecondary,
      );
    }

    final pctChange =
        (((totalSeconds - previousPeriodSeconds) / previousPeriodSeconds) * 100)
            .round();
    if (pctChange.abs() <= 10) {
      return (
        badgeValue: '≈ Igual',
        headline: 'Has estudiado casi lo mismo que $periodLabel.',
        shortSubtitle: 'Ritmo similar a $shortLabel',
        icon: Icons.trending_flat_rounded,
        color: tealAdaptive,
      );
    } else if (pctChange > 10) {
      return (
        badgeValue: '+$pctChange%',
        headline: 'Has estudiado un $pctChange% más que $periodLabel.',
        shortSubtitle: '+$pctChange% vs $shortLabel',
        icon: Icons.trending_up_rounded,
        color: tealAdaptive,
      );
    } else {
      return (
        badgeValue: '$pctChange%',
        headline: 'Has estudiado un ${-pctChange}% menos que $periodLabel.',
        shortSubtitle: '$pctChange% vs $shortLabel',
        icon: Icons.trending_down_rounded,
        color: AppColors.primaryAdaptive(colors.isDark),
      );
    }
  }

  Widget _buildPercentageStatsOverview({
    required ({
      String badgeValue,
      String headline,
      String shortSubtitle,
      IconData icon,
      Color color,
    }) relativeComparison,
    required int todayGoalPercent,
    required bool todayHasActivity,
    required int efficiencyPercent,
    required int activeDaysPercent,
    required bool hasAnyActivity,
    required Color tealAdaptive,
  }) {
    final remainingToday = (100 - todayGoalPercent).clamp(0, 100);
    final todaySub = !todayHasActivity
        ? 'Aún sin avance hoy'
        : (todayGoalPercent >= 100
            ? '¡Meta diaria completada!'
            : 'Te falta un $remainingToday% hoy');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: relativeComparison.color.withValues(
                      alpha: colors.isDark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    relativeComparison.icon,
                    color: relativeComparison.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comparativa relativa',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        relativeComparison.headline,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatCard(
                  isExpanded: true,
                  title: 'VARIACIÓN',
                  value: relativeComparison.badgeValue,
                  subtitle: relativeComparison.shortSubtitle,
                  icon: relativeComparison.icon,
                  iconColor: relativeComparison.color,
                  subtitleColor: relativeComparison.color,
                ),
                const SizedBox(width: 12),
                StatCard(
                  isExpanded: true,
                  title: 'META DE HOY',
                  value: '$todayGoalPercent%',
                  subtitle: todaySub,
                  icon: Icons.flag_rounded,
                  iconColor: AppColors.primary,
                  progress: (todayGoalPercent / 100.0).clamp(0.0, 1.0),
                  subtitleColor:
                      todayHasActivity ? tealAdaptive : colors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatCard(
                  isExpanded: true,
                  title: 'DÍAS EN META',
                  value: '$efficiencyPercent%',
                  subtitle: hasAnyActivity
                      ? 'Del periodo con meta lograda'
                      : 'Sin actividad aún',
                  icon: Icons.bolt_rounded,
                  iconColor: AppColors.purple,
                  subtitleColor: efficiencyPercent > 0
                      ? tealAdaptive
                      : colors.textSecondary,
                ),
                const SizedBox(width: 12),
                StatCard(
                  isExpanded: true,
                  title: 'DÍAS ACTIVOS',
                  value: '$activeDaysPercent%',
                  subtitle: 'Regularidad en el periodo',
                  icon: Icons.calendar_today_rounded,
                  iconColor: AppColors.indigo,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullStackedBar({
    required List<({int percent, Color color})> segments,
  }) {
    final activeSegments = segments.where((s) => s.percent > 0).toList();
    if (activeSegments.isEmpty) {
      return Container(
        height: 22,
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(11),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox(
        height: 22,
        width: double.infinity,
        child: Row(
          children: [
            for (int i = 0; i < activeSegments.length; i++) ...[
              if (i > 0) Container(width: 2, color: colors.surface),
              Expanded(
                flex: activeSegments[i].percent.clamp(1, 100),
                child: Container(color: activeSegments[i].color),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPercentageWeeklyDaysCard({
    required List<String> dayShortNames,
    required List<int> dailyWeekPercentages,
    required bool weekHasData,
    required int todayIndexInWeek,
  }) {
    final palette = _dayPalette(colors.isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Análisis diario (100% semanal)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Cómo se reparte el 100% de tu semana entre cada día',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const AppChip(
                  label: '100% sem.',
                  variant: AppChipVariant.teal,
                  padding: EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildFullStackedBar(
              segments: List.generate(
                7,
                (i) => (
                  percent: dailyWeekPercentages[i],
                  color: palette[i % palette.length],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!weekHasData)
              Text(
                'Completa sesiones esta semana para ver qué porcentaje aporta cada día.',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.textSecondary,
                ),
              )
            else
              ...List.generate(7, (i) {
                final pct = dailyWeekPercentages[i];
                final dayColor = palette[i % palette.length];
                final isToday = i == todayIndexInWeek;
                return Padding(
                  padding: EdgeInsets.only(bottom: i == 6 ? 0 : 10),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: pct > 0 ? dayColor : colors.border,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 44,
                        child: Text(
                          dayShortNames[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isToday ? FontWeight.w900 : FontWeight.w700,
                            color: isToday
                                ? AppColors.primaryAdaptive(colors.isDark)
                                : colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct / 100.0,
                            minHeight: 6,
                            backgroundColor: colors.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(dayColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '$pct%',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                pct > 0 ? FontWeight.w800 : FontWeight.w600,
                            color: pct > 0
                                ? colors.textPrimary
                                : colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(
    int x,
    double y,
    bool isHighlighted,
    double maxY,
  ) {
    final rodWidth = MediaQuery.sizeOf(context).width < 360 ? 14.0 : 20.0;
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isHighlighted
              ? AppColors.primary
              : (colors.isDark
                  ? AppColors.indigoOnDark.withValues(alpha: 0.85)
                  : AppColors.indigo.withValues(alpha: 0.7)),
          width: rodWidth,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: colors.surfaceVariant.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}
