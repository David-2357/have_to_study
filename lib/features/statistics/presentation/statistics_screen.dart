import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../core/providers.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../subjects/domain/subject_model.dart';
import '../domain/total_statistics_calculator.dart';
import 'widgets/total_statistics_sections.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  AppColorTheme get colors => context.colors;
  final GlobalKey _shareBoundaryKey = GlobalKey();
  bool _isSharingStats = false;
  int _selectedPeriod = 0; // 0: Esta semana, 1: Este mes, 2: Global
  int _weekOffset = 0; // 0 = semana actual, -1 = anterior, etc.
  int _monthOffset = 0; // 0 = mes actual, -1 = anterior, etc.

  Future<void> _captureAndShareStats({
    required String periodLabel,
    required String formattedDuration,
  }) async {
    if (_isSharingStats) return;
    HapticFeedback.lightImpact();
    setState(() => _isSharingStats = true);

    try {
      await precacheImage(const AssetImage('assets/icon/app_icon.png'), context);
      await WidgetsBinding.instance.endOfFrame;
      final boundaryObject =
          _shareBoundaryKey.currentContext?.findRenderObject();
      if (boundaryObject is! RenderRepaintBoundary) {
        throw StateError('Stats RepaintBoundary is not ready.');
      }

      final boundaryHeight = boundaryObject.size.height;
      final safePixelRatio = boundaryHeight > 0
          ? (7680.0 / boundaryHeight).clamp(1.5, 3.0)
          : 3.0;
      final ui.Image image =
          await boundaryObject.toImage(pixelRatio: safePixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw StateError('Failed to encode stats PNG bytes.');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'have_to_study_stats_$stamp.png';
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
          text: '$periodLabel · ${l10n.closureShareStatsText(formattedDuration)}',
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
        setState(() => _isSharingStats = false);
      }
    }
  }

  void _stepPeriodOffset(int delta, {bool? isWeeklyOverride}) {
    final isWeekly = isWeeklyOverride ?? (_selectedPeriod == 0);
    if (!isWeekly && _selectedPeriod != 1 && isWeeklyOverride == null) return;
    final current = isWeekly ? _weekOffset : _monthOffset;
    if (delta > 0 && current >= 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (isWeekly) {
        _weekOffset = (_weekOffset + delta).clamp(-520, 0);
      } else {
        _monthOffset = (_monthOffset + delta).clamp(-120, 0);
      }
    });
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static String _monthFullName(int month, String locale) {
    final s = DateFormat.MMMM(locale).format(DateTime(2024, month, 1));
    return _capitalize(s);
  }

  static String _monthShortName(int month, String locale) {
    final s = DateFormat.MMM(locale)
        .format(DateTime(2024, month, 1))
        .replaceAll('.', '');
    return _capitalize(s);
  }

  static String _monthInitial(int month, String locale) {
    final s = DateFormat.MMMM(locale).format(DateTime(2024, month, 1));
    return s.isEmpty ? '' : s[0].toUpperCase();
  }

  static List<String> _dayShortNames(bool startsSunday, String locale) {
    final base = startsSunday ? DateTime(2024, 1, 7) : DateTime(2024, 1, 8);
    return List.generate(7, (i) {
      final d = base.add(Duration(days: i));
      final s = DateFormat.E(locale).format(d).replaceAll('.', '');
      return _capitalize(s);
    });
  }

  static List<String> _dayLetters(bool startsSunday, String locale) {
    final base = startsSunday ? DateTime(2024, 1, 7) : DateTime(2024, 1, 8);
    return List.generate(7, (i) {
      final d = base.add(Duration(days: i));
      return DateFormat.EEEEE(locale).format(d).toUpperCase();
    });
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

  String _formatDayMonth(DateTime d, String locale) {
    final day = d.day.toString().padLeft(2, '0');
    final mon = _monthShortName(d.month.clamp(1, 12), locale).toLowerCase();
    return '$day $mon';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final sessions = ref.watch(focusSessionsProvider);
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final settings = ref.watch(settingsProvider);
    final usePercentageStats = settings.usePercentageStats;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final thisWeekStart =
        TimeUtils.startOfWeek(now, weekStartDay: settings.weekStartDay);
    final daysElapsedInWeek =
        (TimeUtils.calendarDaysBetween(thisWeekStart, today) + 1).clamp(1, 7);
    final todayIndexInWeek =
        TimeUtils.calendarDaysBetween(thisWeekStart, today).clamp(0, 6);

    final isCurrentWeek = _weekOffset == 0;
    final selectedWeekStart = DateTime(
      thisWeekStart.year,
      thisWeekStart.month,
      thisWeekStart.day + (_weekOffset * 7),
    );
    final selectedWeekEnd = DateTime(
      selectedWeekStart.year,
      selectedWeekStart.month,
      selectedWeekStart.day + 7,
    );
    final prevToSelectedWeekStart = DateTime(
      selectedWeekStart.year,
      selectedWeekStart.month,
      selectedWeekStart.day - 7,
    );
    final daysElapsedInSelectedWeek = isCurrentWeek ? daysElapsedInWeek : 7;

    // "Este mes" = mes natural seleccionado (por defecto el mes actual)
    final isCurrentMonth = _monthOffset == 0;
    final selectedMonthStart = DateTime(now.year, now.month + _monthOffset, 1);
    final selectedMonthEnd =
        DateTime(now.year, now.month + _monthOffset + 1, 1);
    final daysInSelectedMonth =
        DateTime(selectedMonthStart.year, selectedMonthStart.month + 1, 0).day;
    final daysElapsedInSelectedMonth = isCurrentMonth
        ? today.day.clamp(1, daysInSelectedMonth)
        : daysInSelectedMonth;

    final prevToSelectedMonthStart =
        DateTime(selectedMonthStart.year, selectedMonthStart.month - 1, 1);
    final daysInPrevSelectedMonth =
        DateTime(selectedMonthStart.year, selectedMonthStart.month, 0).day;
    final prevComparableDays =
        daysElapsedInSelectedMonth.clamp(1, daysInPrevSelectedMonth);
    final prevMonthComparableEnd = DateTime(
      prevToSelectedMonthStart.year,
      prevToSelectedMonthStart.month,
      prevComparableDays + 1,
    );

    final DateTime? earliestSessionDay = sessions.isNotEmpty
        ? (() {
            final earliest = sessions
                .map((s) => s.completedAt.toLocal())
                .reduce((a, b) => a.isBefore(b) ? a : b);
            return DateTime(earliest.year, earliest.month, earliest.day);
          })()
        : null;

    final filteredSessions = sessions.where((s) {
      final completed = s.completedAt.toLocal();
      if (_selectedPeriod == 0) {
        return !completed.isBefore(selectedWeekStart) &&
            completed.isBefore(selectedWeekEnd);
      } else if (_selectedPeriod == 1) {
        return !completed.isBefore(selectedMonthStart) &&
            completed.isBefore(selectedMonthEnd);
      }
      return true;
    }).toList();

    final totalSeconds =
        filteredSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final totalCycles = filteredSessions.length;
    final dailyGoalSeconds = settings.dailyGoalHours * 3600;
    final todaySeconds = sessions.where((s) {
      final completed = s.completedAt.toLocal();
      return completed.year == now.year &&
          completed.month == now.month &&
          completed.day == now.day;
    }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final todayReachedDailyGoal =
        dailyGoalSeconds > 0 && todaySeconds >= dailyGoalSeconds;

    final startsSunday = settings.weekStartDay.toLowerCase() == 'domingo';
    final dayShortNames = _dayShortNames(startsSunday, locale);
    final dayLetters = _dayLetters(startsSunday, locale);
    final currentDayShortName = dayShortNames[todayIndexInWeek];

    int previousPeriodSeconds = 0;
    if (_selectedPeriod == 0) {
      final lastWeekComparableEnd = DateTime(
        prevToSelectedWeekStart.year,
        prevToSelectedWeekStart.month,
        prevToSelectedWeekStart.day + daysElapsedInSelectedWeek,
      );
      previousPeriodSeconds = sessions.where((s) {
        final completed = s.completedAt.toLocal();
        return !completed.isBefore(prevToSelectedWeekStart) &&
            completed.isBefore(lastWeekComparableEnd);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    } else if (_selectedPeriod == 1) {
      previousPeriodSeconds = sessions.where((s) {
        final completed = s.completedAt.toLocal();
        return !completed.isBefore(prevToSelectedMonthStart) &&
            completed.isBefore(prevMonthComparableEnd);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
    }

    final diffSeconds = totalSeconds - previousPeriodSeconds;
    String timeSubText;
    IconData? timeSubIcon;
    Color timeSubColor;
    final tealAdaptive = colors.isDark ? AppColors.tealOnDark : AppColors.teal;

    final selectedMonthShortLower =
        _monthShortName(selectedMonthStart.month.clamp(1, 12), locale)
            .toLowerCase();
    final selectedMonthFullName =
        _monthFullName(selectedMonthStart.month.clamp(1, 12), locale);
    final prevMonthShortLower =
        _monthShortName(prevToSelectedMonthStart.month.clamp(1, 12), locale)
            .toLowerCase();

    final weekCompareSuffix = daysElapsedInSelectedWeek < 7
        ? l10n.statsUpToDayPrev(currentDayShortName)
        : l10n.statsPrevWeekAbbr;
    final monthCompareSuffix = daysElapsedInSelectedMonth < daysInSelectedMonth
        ? l10n.statsUpToMonthDay(prevComparableDays, prevMonthShortLower)
        : l10n.statsPrevMonthAbbr(prevMonthShortLower);

    if (_selectedPeriod == 0) {
      if (totalSeconds == 0 && previousPeriodSeconds == 0) {
        timeSubText = l10n.statsNoTimeRecorded;
        timeSubIcon = null;
        timeSubColor = colors.textSecondary;
      } else if (previousPeriodSeconds == 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(totalSeconds)} vs $weekCompareSuffix';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds > 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(diffSeconds)} vs $weekCompareSuffix';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds < 0) {
        final isMinorDrop = ((-diffSeconds) / previousPeriodSeconds) <= 0.05;
        timeSubText =
            '-${TimeUtils.formatDurationHoursMinutes(-diffSeconds)} vs $weekCompareSuffix';
        timeSubIcon = isMinorDrop
            ? Icons.trending_flat_rounded
            : Icons.trending_down_rounded;
        timeSubColor = isMinorDrop
            ? colors.textSecondary
            : AppColors.primaryAdaptive(colors.isDark);
      } else {
        timeSubText = l10n.statsEqualPeriod(weekCompareSuffix);
        timeSubIcon = Icons.trending_flat_rounded;
        timeSubColor = colors.textSecondary;
      }
    } else if (_selectedPeriod == 1) {
      if (totalSeconds == 0 && previousPeriodSeconds == 0) {
        timeSubText = l10n.statsNoTimeThisMonth;
        timeSubIcon = null;
        timeSubColor = colors.textSecondary;
      } else if (previousPeriodSeconds == 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(totalSeconds)} vs $monthCompareSuffix';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds > 0) {
        timeSubText =
            '+${TimeUtils.formatDurationHoursMinutes(diffSeconds)} vs $monthCompareSuffix';
        timeSubIcon = Icons.trending_up_rounded;
        timeSubColor = tealAdaptive;
      } else if (diffSeconds < 0) {
        final isMinorDrop = ((-diffSeconds) / previousPeriodSeconds) <= 0.05;
        timeSubText =
            '-${TimeUtils.formatDurationHoursMinutes(-diffSeconds)} vs $monthCompareSuffix';
        timeSubIcon = isMinorDrop
            ? Icons.trending_flat_rounded
            : Icons.trending_down_rounded;
        timeSubColor = isMinorDrop
            ? colors.textSecondary
            : AppColors.primaryAdaptive(colors.isDark);
      } else {
        timeSubText = l10n.statsEqualPeriod(monthCompareSuffix);
        timeSubIcon = Icons.trending_flat_rounded;
        timeSubColor = colors.textSecondary;
      }
    } else {
      timeSubText = l10n.statsAccumulatedSessions(totalCycles);
      timeSubIcon = Icons.all_inclusive_rounded;
      timeSubColor = colors.textSecondary;
    }

    final int daysElapsedInPeriod = _selectedPeriod == 0
        ? daysElapsedInSelectedWeek
        : (_selectedPeriod == 1
            ? daysElapsedInSelectedMonth
            : (earliestSessionDay != null
                ? (TimeUtils.calendarDaysBetween(earliestSessionDay, today) + 1)
                    .clamp(1, 99999)
                : 1));
    final dailyAvgSeconds =
        daysElapsedInPeriod > 0 ? (totalSeconds ~/ daysElapsedInPeriod) : 0;

    final weeklyGoalDays = settings.weeklyGoalDays;
    final focusMins = settings.focusMinutes > 0 ? settings.focusMinutes : 25;
    String cyclesSubText;
    if (_selectedPeriod == 0) {
      final weeklyGoalCycles =
          (settings.dailyGoalHours * weeklyGoalDays * 60) ~/ focusMins;
      cyclesSubText = l10n.statsWeeklyGoalCycles(weeklyGoalCycles);
    } else if (_selectedPeriod == 1) {
      final targetStudyDaysInMonth = ((daysInSelectedMonth * weeklyGoalDays) / 7)
          .round()
          .clamp(1, daysInSelectedMonth);
      final monthlyGoalCycles =
          (settings.dailyGoalHours * targetStudyDaysInMonth * 60) ~/ focusMins;
      cyclesSubText = l10n.statsMonthlyGoalCycles(monthlyGoalCycles);
    } else {
      cyclesSubText = totalCycles > 0
          ? l10n.statsAvgMinsPerCycle(((totalSeconds / 60) / totalCycles).round())
          : l10n.statsNoCompletedCycles;
    }

    // ==========================================
    // SERIES TEMPORALES DINÁMICAS SEGÚN PERIODO
    // 0: 7 días de esta semana
    // 1: 4 tramos semanales de los últimos 30 días
    // 2: Últimos 10 meses (por mes)
    // ==========================================
    final dailySecsList = List<int>.filled(7, 0);
    int weeklyCompletedDaysCount = 0;
    final dailyGoal = settings.dailyGoalHours.toDouble();

    for (int i = 0; i < 7; i++) {
      final targetDay = DateTime(
        selectedWeekStart.year,
        selectedWeekStart.month,
        selectedWeekStart.day + i,
      );
      final nextDay = DateTime(
        selectedWeekStart.year,
        selectedWeekStart.month,
        selectedWeekStart.day + i + 1,
      );
      final daySecs = sessions.where((s) {
        final local = s.completedAt.toLocal();
        return !local.isBefore(targetDay) && local.isBefore(nextDay);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
      dailySecsList[i] = daySecs;
      if (daySecs >= dailyGoalSeconds && dailyGoalSeconds > 0) {
        weeklyCompletedDaysCount++;
      }
    }

    // Tramos semanales dentro del mes seleccionado (días 1-7, 8-14, 15-21, 22-fin de mes)
    final monthWeekSecs = List<int>.filled(4, 0);
    final monthWeekShortLabels = <String>[];
    final monthWeekTooltipLabels = <String>[];
    int completedWeeksInMonth = 0;
    for (int w = 0; w < 4; w++) {
      final startDay = w * 7 + 1;
      final endDay = w == 3 ? daysInSelectedMonth : (w + 1) * 7;
      final len = (endDay - startDay + 1).clamp(1, 10);
      final bucketStart = DateTime(
        selectedMonthStart.year,
        selectedMonthStart.month,
        startDay,
      );
      final bucketEndExclusive = DateTime(
        selectedMonthStart.year,
        selectedMonthStart.month,
        endDay + 1,
      );
      final bucketLastDay = DateTime(
        selectedMonthStart.year,
        selectedMonthStart.month,
        endDay,
      );

      final secs = sessions.where((s) {
        final local = s.completedAt.toLocal();
        return !local.isBefore(bucketStart) &&
            local.isBefore(bucketEndExclusive);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);

      monthWeekSecs[w] = secs;
      monthWeekShortLabels.add(l10n.statsChartWeekShort(w + 1));
      monthWeekTooltipLabels.add(
        l10n.statsChartWeekTooltip(
          w + 1,
          _formatDayMonth(bucketStart, locale),
          _formatDayMonth(bucketLastDay, locale),
        ),
      );
      final bucketGoalSecs =
          ((dailyGoalSeconds * weeklyGoalDays * len) / 7).round();
      if (dailyGoalSeconds > 0 && secs >= bucketGoalSecs) {
        completedWeeksInMonth++;
      }
    }

    // Media semanal histórica comparable hasta el mismo día de la semana (para Global relativo)
    final thisWeekUpToTodaySeconds = sessions.where((s) {
      final local = s.completedAt.toLocal();
      return !local.isBefore(thisWeekStart) && local.isBefore(tomorrow);
    }).fold<int>(0, (sum, s) => sum + s.durationSeconds);

    int prevWeeksCount = 0;
    int prevWeeksComparableSum = 0;
    if (earliestSessionDay != null) {
      var cursorWeek = TimeUtils.startOfWeek(
        earliestSessionDay,
        weekStartDay: settings.weekStartDay,
      );
      while (cursorWeek.isBefore(thisWeekStart)) {
        final sliceEnd = DateTime(
          cursorWeek.year,
          cursorWeek.month,
          cursorWeek.day + daysElapsedInWeek,
        );
        final sliceSecs = sessions.where((s) {
          final local = s.completedAt.toLocal();
          return !local.isBefore(cursorWeek) && local.isBefore(sliceEnd);
        }).fold<int>(0, (sum, s) => sum + s.durationSeconds);
        prevWeeksComparableSum += sliceSecs;
        prevWeeksCount++;
        cursorWeek = DateTime(
          cursorWeek.year,
          cursorWeek.month,
          cursorWeek.day + 7,
        );
      }
    }
    final hasPriorWeeks = prevWeeksCount > 0;
    final globalComparableWeeklyBaseline =
        hasPriorWeeks ? (prevWeeksComparableSum / prevWeeksCount).round() : 0;

    // Últimos 10 meses (del más antiguo i=0 al mes actual i=9)
    final globalMonthSecs = List<int>.filled(10, 0);
    final globalMonthAxisLabels = <String>[];
    final globalMonthCompactLabels = <String>[];
    final globalMonthFullLabels = <String>[];
    int activeMonthsCount = 0;
    for (int i = 0; i < 10; i++) {
      final monthsBack = 9 - i;
      final mStart = DateTime(now.year, now.month - monthsBack, 1);
      final mEnd = DateTime(now.year, now.month - monthsBack + 1, 1);
      final secs = sessions.where((s) {
        final local = s.completedAt.toLocal();
        return !local.isBefore(mStart) && local.isBefore(mEnd);
      }).fold<int>(0, (sum, s) => sum + s.durationSeconds);

      globalMonthSecs[i] = secs;
      final mNum = mStart.month.clamp(1, 12);
      final mShort = _monthShortName(mNum, locale);
      globalMonthAxisLabels.add(mShort);
      globalMonthCompactLabels.add(_monthInitial(mNum, locale));
      globalMonthFullLabels.add('$mShort ${mStart.year}');
      if (secs > 0) activeMonthsCount++;
    }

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
    final int targetDaysInPeriod = _selectedPeriod == 0
        ? daysElapsedInSelectedWeek.clamp(1, weeklyGoalDays)
        : ((daysElapsedInPeriod * weeklyGoalDays) / 7)
            .ceil()
            .clamp(1, daysElapsedInPeriod);
    final efficiencyPercent = (totalCycles > 0 && targetDaysInPeriod > 0)
        ? ((periodCompletedDaysCount / targetDaysInPeriod) * 100)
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

    String goldenZoneLabel = l10n.statsZoneMorning;
    String goldenZoneHours = '08:00 – 12:00';
    int goldenZonePercent = 0;
    if (totalSeconds > 0) {
      if (afternoonSecs >= morningSecs && afternoonSecs >= eveningSecs) {
        goldenZoneLabel = l10n.statsZoneAfternoon;
        goldenZoneHours = '14:00 – 18:00';
        goldenZonePercent = ((afternoonSecs / totalSeconds) * 100).round();
      } else if (eveningSecs >= morningSecs && eveningSecs >= afternoonSecs) {
        goldenZoneLabel = l10n.statsZoneEvening;
        goldenZoneHours = '19:00 – 23:00';
        goldenZonePercent = ((eveningSecs / totalSeconds) * 100).round();
      } else {
        goldenZoneLabel = l10n.statsZoneMorning;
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
          'name': l10n.statsFreeUnassigned,
          'color': colors.textSecondary,
          'seconds': sec,
          'percent': 0,
        });
      } else {
        final sub = subjects.firstWhere(
          (s) => s.id == subId,
          orElse: () => SubjectModel(
            id: '',
            name: l10n.statsDeletedSubject,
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

    final eventsById = {for (final e in events) e.id: e};
    final Map<String, int> activityTypeSecondsMap = {};
    for (final s in filteredSessions) {
      final eventId = s.academicEventId;
      final String key;
      if (eventId == null || eventId.isEmpty) {
        key = 'no_activity';
      } else {
        final evt = eventsById[eventId];
        key = evt != null ? evt.type.name : 'deleted_activity';
      }
      activityTypeSecondsMap[key] =
          (activityTypeSecondsMap[key] ?? 0) + s.durationSeconds;
    }

    final List<Map<String, dynamic>> activityTypeDistribution = [];
    activityTypeSecondsMap.forEach((key, sec) {
      if (key == 'no_activity') {
        activityTypeDistribution.add({
          'name': l10n.statsNoLinkedActivity,
          'color': colors.textSecondary,
          'seconds': sec,
          'percent': 0,
        });
      } else if (key == 'deleted_activity') {
        activityTypeDistribution.add({
          'name': l10n.statsDeletedActivity,
          'color': colors.textMuted,
          'seconds': sec,
          'percent': 0,
        });
      } else {
        final type = EventType.values.firstWhere(
          (t) => t.name == key,
          orElse: () => EventType.academicActivity,
        );
        activityTypeDistribution.add({
          'name': type.localizedDisplayName(l10n),
          'color': type.displayForegroundColor(colors.isDark),
          'seconds': sec,
          'percent': 0,
        });
      }
    });

    activityTypeDistribution
        .sort((a, b) => (b['seconds'] as int).compareTo(a['seconds'] as int));

    final normalizedActivityTypePercents = _computeNormalizedPercentages(
      activityTypeDistribution.map((e) => e['seconds'] as int).toList(),
    );
    for (int i = 0; i < activityTypeDistribution.length; i++) {
      activityTypeDistribution[i]['percent'] = normalizedActivityTypePercents[i];
    }

    final relativeComparison = _buildRelativeComparison(
      selectedPeriod: _selectedPeriod,
      totalSeconds: totalSeconds,
      previousPeriodSeconds: previousPeriodSeconds,
      thisWeekUpToTodaySeconds: thisWeekUpToTodaySeconds,
      globalComparableWeeklyBaseline: globalComparableWeeklyBaseline,
      hasPriorWeeks: hasPriorWeeks,
      daysElapsedInWeek: daysElapsedInSelectedWeek,
      daysElapsedInMonth: daysElapsedInSelectedMonth,
      daysInThisMonth: daysInSelectedMonth,
      prevComparableDays: prevComparableDays,
      prevMonthShortLower: prevMonthShortLower,
      currentDayShortName: currentDayShortName,
      tealAdaptive: tealAdaptive,
    );

    // Configurar datos activos del gráfico según _selectedPeriod
    final List<int> activeBucketSeconds;
    final List<String> activeAxisLabels;
    final List<String> activeRowLabels;
    final List<String> activeTooltipLabels;
    final int highlightedIndex;
    final double? goalLineHours;
    final String? goalLineCaption;
    final String normalChartTitle;
    final String normalChartSubtitle;
    final String normalChartChip;
    final String pctChartTitle;
    final String pctChartSubtitle;
    final String pctChartChip;

    if (_selectedPeriod == 0) {
      activeBucketSeconds = dailySecsList;
      activeAxisLabels = dayLetters;
      activeRowLabels = dayShortNames;
      activeTooltipLabels = dayShortNames;
      highlightedIndex = isCurrentWeek ? todayIndexInWeek : -1;
      goalLineHours = dailyGoal > 0 ? dailyGoal : null;
      goalLineCaption = dailyGoal > 0
          ? l10n.statsDailyGoalLineCaption(settings.dailyGoalHours)
          : null;
      normalChartTitle = isCurrentWeek
          ? l10n.statsThisWeekPaceTitle
          : l10n.statsThatWeekPaceTitle;
      normalChartSubtitle =
          l10n.statsWeeklyGoalCaption(settings.dailyGoalHours);
      normalChartChip =
          l10n.statsGoalFraction(weeklyCompletedDaysCount, weeklyGoalDays);
      pctChartTitle = l10n.statsPctDailyTitle;
      pctChartSubtitle = l10n.statsPctDailySub;
      pctChartChip = l10n.statsPctWeekChip;
    } else if (_selectedPeriod == 1) {
      activeBucketSeconds = monthWeekSecs;
      activeAxisLabels = monthWeekShortLabels;
      activeRowLabels =
          usePercentageStats ? monthWeekShortLabels : monthWeekTooltipLabels;
      activeTooltipLabels = monthWeekTooltipLabels;
      highlightedIndex =
          isCurrentMonth ? ((today.day - 1) ~/ 7).clamp(0, 3) : -1;
      final weeklyTargetH = dailyGoal * weeklyGoalDays;
      goalLineHours = weeklyTargetH > 0 ? weeklyTargetH : null;
      goalLineCaption = weeklyTargetH > 0
          ? l10n.statsWeeklyTargetCaption(
              weeklyGoalDays,
              settings.dailyGoalHours * weeklyGoalDays,
            )
          : null;
      normalChartTitle = isCurrentMonth
          ? l10n.statsThisMonthPaceTitle
          : l10n.statsMonthPaceTitle(selectedMonthFullName.toLowerCase());
      normalChartSubtitle = l10n.statsMonthWeeklySub(
        selectedMonthShortLower,
        selectedMonthStart.year,
      );
      normalChartChip = l10n.statsMonthGoalChip(completedWeeksInMonth);
      pctChartTitle = l10n.statsPctMonthTitle;
      pctChartSubtitle = isCurrentMonth
          ? l10n.statsPctThisMonthSub
          : l10n.statsPctMonthSub(selectedMonthFullName.toLowerCase());
      pctChartChip = l10n.statsPctMonthChip;
    } else {
      final isCompactAxis = MediaQuery.sizeOf(context).width < 390;
      activeBucketSeconds = globalMonthSecs;
      activeAxisLabels =
          isCompactAxis ? globalMonthCompactLabels : globalMonthAxisLabels;
      activeRowLabels = globalMonthFullLabels;
      activeTooltipLabels = globalMonthFullLabels;
      highlightedIndex = 9;
      goalLineHours = null;
      goalLineCaption = null;
      normalChartTitle = l10n.statsGlobalChartTitle;
      normalChartSubtitle = l10n.statsGlobalChartSub;
      normalChartChip = l10n.statsGlobalActiveChip(activeMonthsCount);
      pctChartTitle = l10n.statsPctGlobalTitle;
      pctChartSubtitle = l10n.statsPctGlobalSub;
      pctChartChip = l10n.statsPctGlobalChip;
    }

    final activeBucketPercentages =
        _computeNormalizedPercentages(activeBucketSeconds);
    final activeChartHasData =
        activeBucketSeconds.any((seconds) => seconds > 0);

    final String sharePeriodLabel;
    if (_selectedPeriod == 0) {
      final weekEndInclusive = selectedWeekStart.add(const Duration(days: 6));
      sharePeriodLabel =
          '${_formatDayMonth(selectedWeekStart, locale)} – ${_formatDayMonth(weekEndInclusive, locale)}';
    } else if (_selectedPeriod == 1) {
      sharePeriodLabel = '$selectedMonthFullName ${selectedMonthStart.year}';
    } else {
      sharePeriodLabel = l10n.statsTabGlobal;
    }
    final formattedTotalForShare =
        TimeUtils.formatDurationHoursMinutes(totalSeconds);
    final totalStatisticsMetrics = _selectedPeriod == 2
        ? TotalStatisticsCalculator.compute(
            sessions: sessions,
            subjects: subjects,
            now: now,
          )
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (_selectedPeriod == 0 || _selectedPeriod == 1)
              ? (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity > 220) {
                    _stepPeriodOffset(-1);
                  } else if (velocity < -220) {
                    _stepPeriodOffset(1);
                  }
                }
              : null,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHeader(
                  subtitle: usePercentageStats
                      ? l10n.statsHeaderRelative
                      : l10n.statsHeaderDefault,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    4,
                    20,
                    _selectedPeriod == 2 ? 16 : 10,
                  ),
                  child: AppSegmentedControl<int>(
                    selected: _selectedPeriod,
                    onChanged: (val) => setState(() => _selectedPeriod = val),
                    segments: [
                      AppSegment(value: 0, label: l10n.statsTabWeek),
                      AppSegment(value: 1, label: l10n.statsTabMonth),
                      AppSegment(value: 2, label: l10n.statsTabGlobal),
                    ],
                  ),
                ),

                if (_selectedPeriod == 0 || _selectedPeriod == 1)
                  _buildPeriodNavigator(
                    isWeekly: _selectedPeriod == 0,
                    selectedWeekStart: selectedWeekStart,
                    selectedMonthStart: selectedMonthStart,
                    selectedMonthFullName: selectedMonthFullName,
                    currentYear: now.year,
                  ),

                RepaintBoundary(
                  key: _shareBoundaryKey,
                  child: Container(
                    width: double.infinity,
                    color: colors.background,
                    padding: EdgeInsets.fromLTRB(
                      0,
                      _isSharingStats ? 12 : 0,
                      0,
                      _isSharingStats ? 22 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isSharingStats)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    'assets/icon/app_icon.png',
                                    width: 34,
                                    height: 34,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.school_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'HAVE TO STUDY',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.9,
                                          color: AppColors.primaryAdaptive(
                                            colors.isDark,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        sharePeriodLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                if (usePercentageStats)
                  _buildPercentageStatsOverview(
                    isGlobal: _selectedPeriod == 2,
                    relativeComparison: relativeComparison,
                    efficiencyPercent: efficiencyPercent,
                    completedDaysInPeriod: periodCompletedDaysCount,
                    targetDaysInPeriod: targetDaysInPeriod,
                    dailyGoalHours: settings.dailyGoalHours,
                    todayReachedDailyGoal: todayReachedDailyGoal,
                    hasPeriodActivity: totalCycles > 0,
                    tealAdaptive: tealAdaptive,
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isSharingStats ? 14 : 20,
                    ),
                    child: Column(
                      children: [
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              StatCard(
                                isExpanded: true,
                                title: l10n.statsCardTotalTime,
                                value: TimeUtils.formatDurationHoursMinutes(
                                  totalSeconds,
                                ),
                                subtitle: _isSharingStats ? null : timeSubText,
                                icon: Icons.access_time_rounded,
                                iconColor: AppColors.primary,
                                subtitleIcon:
                                    _isSharingStats ? null : timeSubIcon,
                                subtitleColor: timeSubColor,
                                padding: EdgeInsets.all(
                                  _isSharingStats ? 10 : 14,
                                ),
                                valueFontSize: _isSharingStats ? 19 : 22,
                              ),
                              SizedBox(width: _isSharingStats ? 8 : 12),
                              StatCard(
                                isExpanded: true,
                                title: l10n.statsCardCompletedCycles,
                                value: '$totalCycles',
                                subtitle:
                                    _isSharingStats ? null : cyclesSubText,
                                icon: Icons.check_circle_outline_rounded,
                                iconColor: AppColors.teal,
                                padding: EdgeInsets.all(
                                  _isSharingStats ? 10 : 14,
                                ),
                                valueFontSize: _isSharingStats ? 19 : 22,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: _isSharingStats ? 8 : 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              StatCard(
                                isExpanded: true,
                                title: l10n.statsCardDailyAverage,
                                value: TimeUtils.formatDurationHoursMinutes(
                                  dailyAvgSeconds,
                                ),
                                subtitle: _isSharingStats
                                    ? null
                                    : (_selectedPeriod == 2
                                        ? (totalCycles > 0 &&
                                                earliestSessionDay != null
                                            ? l10n.statsDailyAvgSinceSub(
                                                DateFormat(
                                                  earliestSessionDay.year ==
                                                          now.year
                                                      ? 'd MMM'
                                                      : 'd MMM y',
                                                  locale,
                                                )
                                                    .format(earliestSessionDay)
                                                    .replaceAll('.', ''),
                                              )
                                            : l10n.statsNoTimeRecorded)
                                        : l10n.statsDailyGoalSubtitle(
                                            settings.dailyGoalHours,
                                          )),
                                icon: Icons.speed_rounded,
                                iconColor: AppColors.indigo,
                                padding: EdgeInsets.all(
                                  _isSharingStats ? 10 : 14,
                                ),
                                valueFontSize: _isSharingStats ? 19 : 22,
                              ),
                              SizedBox(width: _isSharingStats ? 8 : 12),
                              StatCard(
                                isExpanded: true,
                                title: _selectedPeriod == 2
                                    ? l10n.statsCardDaysOnGoal
                                    : l10n.statsCardEfficiency,
                                value: _selectedPeriod == 2
                                    ? l10n.statsDaysCount(
                                        periodCompletedDaysCount,
                                      )
                                    : '$efficiencyPercent%',
                                subtitle: _isSharingStats
                                    ? null
                                    : (totalCycles > 0
                                        ? (_selectedPeriod == 2
                                            ? (todayReachedDailyGoal
                                                ? l10n
                                                    .statsDailyGoalMetSubtitle(
                                                    settings.dailyGoalHours,
                                                  )
                                                : l10n.statsDailyGoalSubtitle(
                                                    settings.dailyGoalHours,
                                                  ))
                                            : l10n.statsDaysInGoal(
                                                periodCompletedDaysCount,
                                                targetDaysInPeriod,
                                              ))
                                        : l10n.subjectDetailNoSessionsYet),
                                icon: _selectedPeriod == 2
                                    ? Icons.emoji_events_outlined
                                    : Icons.bolt_rounded,
                                iconColor: AppColors.purple,
                                padding: EdgeInsets.all(
                                  _isSharingStats ? 10 : 14,
                                ),
                                valueFontSize: _isSharingStats ? 19 : 22,
                                subtitleColor: (_selectedPeriod == 2
                                            ? todayReachedDailyGoal
                                            : efficiencyPercent > 0)
                                    ? tealAdaptive
                                    : colors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                if (_selectedPeriod == 2 && totalStatisticsMetrics != null) ...[
                  SizedBox(height: _isSharingStats ? 8 : 12),
                  TotalStudyInsightsSection(
                    metrics: totalStatisticsMetrics,
                    use24HourFormat: settings.use24HourFormat,
                    currentYear: now.year,
                    isSharing: _isSharingStats,
                  ),
                ],

                SizedBox(height: _isSharingStats ? 10 : 20),

                if (usePercentageStats)
                  _buildPercentagePeriodBreakdownCard(
                    title: pctChartTitle,
                    subtitle: pctChartSubtitle,
                    chipLabel: pctChartChip,
                    rowLabels: activeRowLabels,
                    percentages: activeBucketPercentages,
                    hasData: activeChartHasData,
                    highlightedIndex: highlightedIndex,
                  )
                else
                  _buildHoursPeriodChartCard(
                    title: normalChartTitle,
                    subtitle: normalChartSubtitle,
                    chipLabel: normalChartChip,
                    bucketSeconds: activeBucketSeconds,
                    axisLabels: activeAxisLabels,
                    tooltipLabels: activeTooltipLabels,
                    highlightedIndex: highlightedIndex,
                    goalLineHours: goalLineHours,
                    goalLineCaption: goalLineCaption,
                  ),

                if (_selectedPeriod == 2 && totalStatisticsMetrics != null) ...[
                  SizedBox(height: _isSharingStats ? 10 : 20),
                  SubjectRankingCard(
                    metrics: totalStatisticsMetrics,
                    isSharing: _isSharingStats,
                  ),
                ],

                if (_selectedPeriod != 2) ...[
                  SizedBox(height: _isSharingStats ? 10 : 20),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isSharingStats ? 14 : 20,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(_isSharingStats ? 14 : 18),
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
                                      l10n.statsDistributionTitle,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      usePercentageStats
                                          ? l10n.statsDistributionPctSub
                                          : l10n.statsDistributionHoursSub,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (totalSeconds > 0 && !_isSharingStats)
                                TextButton.icon(
                                  onPressed: () => context.go('/studies'),
                                  icon: Text(l10n.navStudies),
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
                                final isCurrentSelectedPeriod =
                                    (_selectedPeriod == 0 && isCurrentWeek) ||
                                        (_selectedPeriod == 1 &&
                                            isCurrentMonth);
                                final showAction = isCurrentSelectedPeriod ||
                                    !hasActiveSubjects;
                                return AppEmptyState(
                                  compact: true,
                                  icon: Icons.pie_chart_outline_rounded,
                                  iconColor: AppColors.indigo,
                                  title: usePercentageStats
                                      ? l10n.statsEmptyPeriodTitle
                                      : l10n.statsNoTimeRecorded,
                                  description: !isCurrentSelectedPeriod
                                      ? l10n.statsEmptyPastDesc
                                      : (hasActiveSubjects
                                          ? l10n.statsEmptyCurrentDesc
                                          : l10n.statsEmptyNoSubjectsDesc),
                                  actionLabel: showAction
                                      ? (hasActiveSubjects
                                          ? l10n.statsStartStudySession
                                          : l10n.selectActivityCreateSubject)
                                      : null,
                                  actionIcon: showAction
                                      ? (hasActiveSubjects
                                          ? Icons.play_arrow_rounded
                                          : Icons.add_rounded)
                                      : null,
                                  onAction: showAction
                                      ? () => context.push(
                                            hasActiveSubjects
                                                ? '/session'
                                                : '/create-subject',
                                          )
                                      : null,
                                );
                              },
                            )
                          else ...[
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
                            ...subjectDistribution.take(6).map(
                                  (item) => _buildDistributionItemRow(
                                    item: item,
                                    usePercentageStats: usePercentageStats,
                                  ),
                                ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],

                if (totalSeconds > 0 && activityTypeDistribution.isNotEmpty) ...[
                  SizedBox(height: _isSharingStats ? 10 : 20),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isSharingStats ? 14 : 20,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(_isSharingStats ? 14 : 20),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.statsActivityTypeDistributionTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            usePercentageStats
                                ? l10n.statsActivityTypeDistributionPctSub
                                : l10n.statsActivityTypeDistributionHoursSub,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildFullStackedBar(
                            segments: activityTypeDistribution
                                .map(
                                  (item) => (
                                    percent: item['percent'] as int,
                                    color: item['color'] as Color,
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 16),
                          ...activityTypeDistribution.map(
                            (item) => _buildDistributionItemRow(
                              item: item,
                              usePercentageStats: usePercentageStats,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                if (totalSeconds > 0) ...[
                  SizedBox(height: _isSharingStats ? 10 : 20),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isSharingStats ? 14 : 20,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(_isSharingStats ? 14 : 16),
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
                                      l10n.statsProductiveSlotTitle,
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
                                      ? l10n.statsProductiveSlotPct(
                                          goldenZonePercent,
                                          goldenZoneLabel.toLowerCase(),
                                        )
                                      : l10n.statsProductiveSlotHours(
                                          goldenZoneHours,
                                          goldenZonePercent,
                                        ),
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
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSharingStats
                          ? null
                          : () => _captureAndShareStats(
                                periodLabel: sharePeriodLabel,
                                formattedDuration: formattedTotalForShare,
                              ),
                      icon: _isSharingStats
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
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.6),
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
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

  Widget _buildPeriodNavigator({
    required bool isWeekly,
    required DateTime selectedWeekStart,
    required DateTime selectedMonthStart,
    required String selectedMonthFullName,
    required int currentYear,
  }) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final offset = isWeekly ? _weekOffset : _monthOffset;
    final canGoForward = offset < 0;
    final accent = AppColors.primaryAdaptive(colors.isDark);

    final String primaryLabel;
    final String? rangeSubtitle;
    if (isWeekly) {
      final weekEndDay = DateTime(
        selectedWeekStart.year,
        selectedWeekStart.month,
        selectedWeekStart.day + 6,
      );
      final sameMonth = selectedWeekStart.month == weekEndDay.month &&
          selectedWeekStart.year == weekEndDay.year;
      final rangeText = sameMonth
          ? '${selectedWeekStart.day.toString().padLeft(2, '0')}–${_formatDayMonth(weekEndDay, locale)}'
          : '${_formatDayMonth(selectedWeekStart, locale)} – ${_formatDayMonth(weekEndDay, locale)}';
      if (offset == 0) {
        primaryLabel = l10n.statsThisWeek;
      } else if (offset == -1) {
        primaryLabel = l10n.statsLastWeek;
      } else {
        primaryLabel = selectedWeekStart.year == currentYear
            ? l10n.statsWeekOf(rangeText)
            : l10n.statsWeekShort(rangeText, selectedWeekStart.year);
      }
      rangeSubtitle = (offset == 0 || offset == -1) ? rangeText : null;
    } else {
      primaryLabel = '$selectedMonthFullName ${selectedMonthStart.year}';
      rangeSubtitle = offset == 0 ? l10n.statsCurrentMonth : null;
    }

    void step(int delta) => _stepPeriodOffset(delta, isWeeklyOverride: isWeekly);

    void resetToCurrent() {
      HapticFeedback.selectionClick();
      setState(() {
        if (isWeekly) {
          _weekOffset = 0;
        } else {
          _monthOffset = 0;
        }
      });
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                _PeriodNavButton(
                  icon: Icons.chevron_left_rounded,
                  semanticLabel: isWeekly
                      ? l10n.statsPrevWeekAction
                      : l10n.calendarPrevMonth,
                  onTap: () => step(-1),
                  colors: colors,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: disableMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: Column(
                      key: ValueKey('${isWeekly ? 'w' : 'm'}_$offset'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          primaryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                        if (rangeSubtitle != null)
                          Text(
                            rangeSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                _PeriodNavButton(
                  icon: Icons.chevron_right_rounded,
                  semanticLabel: isWeekly
                      ? l10n.statsNextWeekAction
                      : l10n.calendarNextMonth,
                  onTap: canGoForward ? () => step(1) : null,
                  colors: colors,
                ),
              ],
            ),
          ),
          if (canGoForward) ...[
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: isWeekly
                  ? l10n.statsBackToThisWeek
                  : l10n.statsBackToThisMonth,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: resetToCurrent,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(
                        alpha: colors.isDark ? 0.16 : 0.09,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.today_rounded,
                          size: 14,
                          color: accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isWeekly
                              ? l10n.statsBackToThisWeek
                              : l10n.statsBackToThisMonth,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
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
    required int thisWeekUpToTodaySeconds,
    required int globalComparableWeeklyBaseline,
    required bool hasPriorWeeks,
    required int daysElapsedInWeek,
    required int daysElapsedInMonth,
    required int daysInThisMonth,
    required int prevComparableDays,
    required String prevMonthShortLower,
    required String currentDayShortName,
    required Color tealAdaptive,
  }) {
    final l10n = context.l10n;
    if (selectedPeriod == 2) {
      if (totalSeconds == 0) {
        return (
          badgeValue: '0%',
          headline: l10n.statsRelNoHistory,
          shortSubtitle: l10n.statsRelNoGlobal,
          icon: Icons.trending_flat_rounded,
          color: colors.textSecondary,
        );
      }
      if (!hasPriorWeeks) {
        return (
          badgeValue: l10n.statsRelFirstWeekBadge,
          headline: l10n.statsRelFirstWeekHeadline,
          shortSubtitle: l10n.statsRelBuildingAvg,
          icon: Icons.trending_up_rounded,
          color: tealAdaptive,
        );
      }
      if (globalComparableWeeklyBaseline <= 0) {
        if (thisWeekUpToTodaySeconds > 0) {
          return (
            badgeValue: '+100%',
            headline: l10n.statsRelAheadAvgHeadline(currentDayShortName),
            shortSubtitle: l10n.statsRelAheadAvgSub(currentDayShortName),
            icon: Icons.trending_up_rounded,
            color: tealAdaptive,
          );
        }
        return (
          badgeValue: '0%',
          headline: l10n.statsRelNoPriorUpToDay(currentDayShortName),
          shortSubtitle: l10n.statsRelNoPriorRef,
          icon: Icons.trending_flat_rounded,
          color: colors.textSecondary,
        );
      }
      final diffPct = (((thisWeekUpToTodaySeconds -
                  globalComparableWeeklyBaseline) /
              globalComparableWeeklyBaseline) *
          100)
          .round();
      if (diffPct.abs() <= 10) {
        return (
          badgeValue: l10n.homeAboutSameYesterday,
          headline: l10n.statsRelSteadyAvgHeadline(currentDayShortName),
          shortSubtitle: l10n.statsRelSteadyAvgSub(currentDayShortName),
          icon: Icons.trending_flat_rounded,
          color: diffPct < 0 ? colors.textSecondary : tealAdaptive,
        );
      } else if (diffPct > 10) {
        return (
          badgeValue: '+$diffPct%',
          headline: l10n.statsRelMoreAvgHeadline(currentDayShortName, diffPct),
          shortSubtitle: l10n.statsRelMoreAvgSub(diffPct, currentDayShortName),
          icon: Icons.trending_up_rounded,
          color: tealAdaptive,
        );
      } else {
        return (
          badgeValue: '$diffPct%',
          headline: l10n.statsRelLessAvgHeadline(currentDayShortName, -diffPct),
          shortSubtitle: l10n.statsRelLessAvgSub(diffPct, currentDayShortName),
          icon: Icons.trending_down_rounded,
          color: AppColors.primaryAdaptive(colors.isDark),
        );
      }
    }

    final periodLabel = selectedPeriod == 0
        ? l10n.statsRelPrevWeekLabel
        : l10n.statsRelPrevMonthLabel;
    final shortLabel = selectedPeriod == 0
        ? (daysElapsedInWeek < 7
            ? l10n.statsUpToDayPrev(currentDayShortName)
            : l10n.statsPrevWeekAbbr)
        : (daysElapsedInMonth < daysInThisMonth
            ? l10n.statsUpToMonthDay(prevComparableDays, prevMonthShortLower)
            : l10n.statsPrevMonthAbbr(prevMonthShortLower));

    if (totalSeconds == 0 && previousPeriodSeconds == 0) {
      return (
        badgeValue: '0%',
        headline: l10n.statsRelNoDataHeadline(periodLabel),
        shortSubtitle: l10n.statsRelNoPriorData,
        icon: Icons.trending_flat_rounded,
        color: colors.textSecondary,
      );
    }
    if (previousPeriodSeconds == 0) {
      return (
        badgeValue: '+100%',
        headline: l10n.statsRelNewPaceHeadline(periodLabel),
        shortSubtitle: l10n.statsRelSurpassingSub(shortLabel),
        icon: Icons.trending_up_rounded,
        color: tealAdaptive,
      );
    }
    if (totalSeconds == 0) {
      return (
        badgeValue: '-100%',
        headline: l10n.statsRelNoSessionsVsPeriod(periodLabel),
        shortSubtitle: l10n.statsRelPendingStart,
        icon: Icons.trending_down_rounded,
        color: colors.textSecondary,
      );
    }

    final pctChange =
        (((totalSeconds - previousPeriodSeconds) / previousPeriodSeconds) * 100)
            .round();
    if (pctChange.abs() <= 10) {
      return (
        badgeValue: l10n.homeAboutSameYesterday,
        headline: l10n.statsRelSimilarHeadline(periodLabel),
        shortSubtitle: l10n.statsRelSimilarSub(shortLabel),
        icon: Icons.trending_flat_rounded,
        color: pctChange < 0 ? colors.textSecondary : tealAdaptive,
      );
    } else if (pctChange > 10) {
      return (
        badgeValue: '+$pctChange%',
        headline: l10n.statsRelMorePeriodHeadline(pctChange, periodLabel),
        shortSubtitle: '+$pctChange% ($shortLabel)',
        icon: Icons.trending_up_rounded,
        color: tealAdaptive,
      );
    } else {
      return (
        badgeValue: '$pctChange%',
        headline: l10n.statsRelLessPeriodHeadline(-pctChange, periodLabel),
        shortSubtitle: '$pctChange% ($shortLabel)',
        icon: Icons.trending_down_rounded,
        color: AppColors.primaryAdaptive(colors.isDark),
      );
    }
  }

  Widget _buildPercentageStatsOverview({
    required bool isGlobal,
    required ({
      String badgeValue,
      String headline,
      String shortSubtitle,
      IconData icon,
      Color color,
    }) relativeComparison,
    required int efficiencyPercent,
    required int completedDaysInPeriod,
    required int targetDaysInPeriod,
    required int dailyGoalHours,
    required bool todayReachedDailyGoal,
    required bool hasPeriodActivity,
    required Color tealAdaptive,
  }) {
    final l10n = context.l10n;
    final complianceSub = hasPeriodActivity
        ? (isGlobal
            ? (todayReachedDailyGoal
                ? l10n.statsDailyGoalMetSubtitle(dailyGoalHours)
                : l10n.statsDailyGoalSubtitle(dailyGoalHours))
            : l10n.statsDaysInGoal(completedDaysInPeriod, targetDaysInPeriod))
        : l10n.statsNoSessionsInPeriod;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _isSharingStats ? 14 : 20),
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
                        l10n.statsRelCompTitle,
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
                  title: l10n.statsCardVariation,
                  value: relativeComparison.badgeValue,
                  subtitle: relativeComparison.shortSubtitle,
                  icon: relativeComparison.icon,
                  iconColor: relativeComparison.color,
                  subtitleColor: relativeComparison.color,
                ),
                const SizedBox(width: 12),
                StatCard(
                  isExpanded: true,
                  title: isGlobal
                      ? l10n.statsCardDaysOnGoal
                      : l10n.statsCardCompliance,
                  value: isGlobal
                      ? l10n.statsDaysCount(completedDaysInPeriod)
                      : '$efficiencyPercent%',
                  subtitle: complianceSub,
                  icon: isGlobal
                      ? Icons.emoji_events_outlined
                      : Icons.bolt_rounded,
                  iconColor: AppColors.purple,
                  progress: isGlobal
                      ? null
                      : (efficiencyPercent / 100.0).clamp(0.0, 1.0),
                  progressColor: AppColors.purple,
                  subtitleColor: (isGlobal
                              ? completedDaysInPeriod > 0
                              : efficiencyPercent > 0)
                      ? tealAdaptive
                      : colors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionItemRow({
    required Map<String, dynamic> item,
    required bool usePercentageStats,
  }) {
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
                  borderRadius: BorderRadius.circular(6),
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

  Widget _buildHoursPeriodChartCard({
    required String title,
    required String subtitle,
    required String chipLabel,
    required List<int> bucketSeconds,
    required List<String> axisLabels,
    required List<String> tooltipLabels,
    required int highlightedIndex,
    required double? goalLineHours,
    required String? goalLineCaption,
  }) {
    final bucketHours = bucketSeconds
        .map((secs) => double.parse((secs / 3600.0).toStringAsFixed(2)))
        .toList();
    final maxHour =
        bucketHours.fold<double>(0.0, (max, h) => h > max ? h : max);
    final refGoal = goalLineHours ?? 0.0;
    final chartMaxY = (maxHour > refGoal
            ? maxHour * 1.18 + 0.5
            : (refGoal > 0 ? refGoal * 1.2 + 0.5 : 4.0))
        .clamp(4.0, 400.0);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final count = bucketSeconds.length;
    final double rodWidth;
    if (count >= 10) {
      rodWidth = screenWidth < 360 ? 11.0 : 15.0;
    } else if (count <= 4) {
      rodWidth = screenWidth < 360 ? 26.0 : 34.0;
    } else {
      rodWidth = screenWidth < 360 ? 14.0 : 20.0;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _isSharingStats ? 14 : 20),
      child: Container(
        padding: EdgeInsets.all(_isSharingStats ? 12 : 18),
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
                        title,
                        style: TextStyle(
                          fontSize: _isSharingStats ? 14.5 : 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: _isSharingStats ? 11 : 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppChip(
                  label: chipLabel,
                  variant: AppChipVariant.teal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
            SizedBox(height: _isSharingStats ? 10 : 22),
            SizedBox(
              height: _isSharingStats ? 110 : 176,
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
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final idx = group.x.clamp(0, bucketSeconds.length - 1);
                        final dur = TimeUtils.formatDurationHoursMinutes(
                          bucketSeconds[idx],
                        );
                        return BarTooltipItem(
                          '${tooltipLabels[idx]} · $dur',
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
                          if (index >= 0 && index < axisLabels.length) {
                            final isCurrent = index == highlightedIndex;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                axisLabels[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: count >= 10 ? 11 : 12,
                                  fontWeight: isCurrent
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  color: isCurrent
                                      ? AppColors.primaryAdaptive(colors.isDark)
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
                    show: goalLineHours != null && goalLineHours > 0,
                    drawVerticalLine: false,
                    horizontalInterval:
                        (goalLineHours != null && goalLineHours > 0)
                            ? goalLineHours
                            : 3,
                    getDrawingHorizontalLine: (value) {
                      if (goalLineHours != null &&
                          goalLineHours > 0 &&
                          (value - goalLineHours).abs() < 0.05) {
                        return FlLine(
                          color: colors.border,
                          strokeWidth: 1.5,
                          dashArray: [5, 5],
                        );
                      }
                      return const FlLine(color: Colors.transparent);
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(count, (i) {
                    final hours = bucketHours[i];
                    final isHighlighted = goalLineHours != null
                        ? (goalLineHours > 0 && hours >= goalLineHours)
                        : (i == highlightedIndex && hours > 0);
                    return _makeBarGroup(
                      i,
                      hours,
                      isHighlighted,
                      chartMaxY,
                      rodWidth,
                    );
                  }),
                ),
              ),
            ),
            if (goalLineCaption != null) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  goalLineCaption,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPercentagePeriodBreakdownCard({
    required String title,
    required String subtitle,
    required String chipLabel,
    required List<String> rowLabels,
    required List<int> percentages,
    required bool hasData,
    required int highlightedIndex,
  }) {
    final barColor = AppColors.primaryAdaptive(colors.isDark);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _isSharingStats ? 14 : 20),
      child: Container(
        padding: EdgeInsets.all(_isSharingStats ? 14 : 18),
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
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AppChip(
                  label: chipLabel,
                  variant: AppChipVariant.teal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!hasData)
              Text(
                context.l10n.statsPctEmptyHint,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.textSecondary,
                ),
              )
            else
              ...List.generate(percentages.length, (i) {
                final pct = percentages[i];
                final isCurrent = i == highlightedIndex;
                final len = rowLabels[i].length;
                final double minLabelWidth =
                    len > 8 ? 84 : (len > 5 ? 52 : 44);
                final double maxLabelWidth =
                    len > 8 ? 140 : (len > 5 ? 68 : 54);
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i == percentages.length - 1 ? 0 : 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: pct > 0 ? barColor : colors.border,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: minLabelWidth,
                          maxWidth: maxLabelWidth,
                        ),
                        child: Text(
                          rowLabels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isCurrent ? FontWeight.w900 : FontWeight.w700,
                            color: isCurrent ? barColor : colors.textPrimary,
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
                            valueColor:
                                AlwaysStoppedAnimation<Color>(barColor),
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
    double rodWidth,
  ) {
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

class _PeriodNavButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final AppColorTheme colors;

  const _PeriodNavButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 44,
              height: 40,
              child: Icon(
                icon,
                size: 22,
                color: enabled ? colors.textPrimary : colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
