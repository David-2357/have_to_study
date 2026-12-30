import '../../../shared/utils/time_utils.dart';
import '../../pomodoro/domain/pomodoro_models.dart';
import '../../subjects/domain/subject_model.dart';

class RankedSubjectMetric {
  final int rank;
  final SubjectModel subject;
  final int totalSeconds;
  final int sessionCount;
  final int sharePercent;

  const RankedSubjectMetric({
    required this.rank,
    required this.subject,
    required this.totalSeconds,
    required this.sessionCount,
    required this.sharePercent,
  });
}

class TotalStatisticsMetrics {
  /// Highest study duration recorded on a single local calendar day (`0` when empty).
  final int singleDayRecordSeconds;

  /// Local calendar day on which [singleDayRecordSeconds] was achieved (`null` when empty).
  final DateTime? singleDayRecordDate;

  /// ISO weekday (`1 = Monday .. 7 = Sunday`) with the highest average study duration (`null` when empty).
  final int? bestWeekday;

  /// Average study duration in seconds on [bestWeekday] across elapsed occurrences (`0` when empty).
  final int bestWeekdayAverageSeconds;

  /// Total accumulated study duration in seconds on [bestWeekday] (`0` when empty).
  final int bestWeekdayTotalSeconds;

  /// ISO weekday (`1 = Monday .. 7 = Sunday`) with the lowest average study duration across elapsed weekdays (`null` when fewer than 2 distinct weekdays have elapsed).
  final int? worstWeekday;

  /// Average study duration in seconds on [worstWeekday] across elapsed occurrences (`0` when empty).
  final int worstWeekdayAverageSeconds;

  /// Total accumulated study duration in seconds on [worstWeekday] (`0` when empty).
  final int worstWeekdayTotalSeconds;

  /// Hour of the day (`0..23`) on which the user studies on the most distinct days (`null` when empty).
  final int? mostStudiedHour;

  /// Percentage (`1..100`, or `0` when empty) of active study days that included study during [mostStudiedHour].
  final int mostStudiedHourDayPercent;

  /// Number of distinct study days that included study during [mostStudiedHour].
  final int mostStudiedHourDaysCount;

  /// Total number of distinct calendar days with recorded study time.
  final int totalActiveStudyDays;

  /// Complete ranking of all subjects ordered by total study time descending.
  final List<RankedSubjectMetric> subjectRanking;

  const TotalStatisticsMetrics({
    required this.singleDayRecordSeconds,
    required this.singleDayRecordDate,
    required this.bestWeekday,
    required this.bestWeekdayAverageSeconds,
    required this.bestWeekdayTotalSeconds,
    this.worstWeekday,
    this.worstWeekdayAverageSeconds = 0,
    this.worstWeekdayTotalSeconds = 0,
    required this.mostStudiedHour,
    required this.mostStudiedHourDayPercent,
    required this.mostStudiedHourDaysCount,
    required this.totalActiveStudyDays,
    required this.subjectRanking,
  });

  bool get hasStudyHistory => singleDayRecordSeconds > 0;
  bool get hasRankedSubjectActivity =>
      subjectRanking.any((entry) => entry.totalSeconds > 0);
}

class TotalStatisticsCalculator {
  const TotalStatisticsCalculator._();

  static TotalStatisticsMetrics compute({
    required List<FocusSessionModel> sessions,
    required List<SubjectModel> subjects,
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toLocal();
    final today = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    );

    final Map<(int, int, int), int> daySeconds = {};
    final List<Set<(int, int, int)>> daysByHour =
        List.generate(24, (_) => <(int, int, int)>{});
    final List<int> secondsByHour = List<int>.filled(24, 0);
    final Map<String, int> subjectSeconds = {};
    final Map<String, int> subjectSessionCounts = {};

    DateTime? earliestDay;
    DateTime? latestDay;

    for (final session in sessions) {
      final duration = session.durationSeconds;
      if (duration <= 0) continue;

      final subId = session.subjectId;
      if (subId != null && subId.isNotEmpty) {
        subjectSeconds[subId] = (subjectSeconds[subId] ?? 0) + duration;
        subjectSessionCounts[subId] = (subjectSessionCounts[subId] ?? 0) + 1;
      }

      final completedLocal = session.completedAt.toLocal();
      final rawStartLocal = session.startedAt.toLocal();
      final startLocal = rawStartLocal.isBefore(completedLocal)
          ? rawStartLocal
          : completedLocal.subtract(Duration(seconds: duration));

      final slices = _sliceAcrossHourBoundaries(
        start: startLocal,
        end: completedLocal,
        totalDurationSeconds: duration,
      );

      for (final slice in slices) {
        if (slice.attributedSeconds <= 0) continue;
        final dayKey = (
          slice.hourStart.year,
          slice.hourStart.month,
          slice.hourStart.day,
        );
        final dayDate = DateTime(dayKey.$1, dayKey.$2, dayKey.$3);
        if (earliestDay == null || dayDate.isBefore(earliestDay)) {
          earliestDay = dayDate;
        }
        if (latestDay == null || dayDate.isAfter(latestDay)) {
          latestDay = dayDate;
        }

        daySeconds[dayKey] =
            (daySeconds[dayKey] ?? 0) + slice.attributedSeconds;
        final h = slice.hourStart.hour.clamp(0, 23);
        daysByHour[h].add(dayKey);
        secondsByHour[h] += slice.attributedSeconds;
      }
    }

    // 1. Single-Day Study Record
    int recordSeconds = 0;
    DateTime? recordDate;
    daySeconds.forEach((key, secs) {
      if (secs <= 0) return;
      final candidateDate = DateTime(key.$1, key.$2, key.$3);
      if (secs > recordSeconds ||
          (secs == recordSeconds &&
              recordDate != null &&
              candidateDate.isAfter(recordDate!))) {
        recordSeconds = secs;
        recordDate = candidateDate;
      }
    });

    // 2. Most & Least Productive Weekday (average across elapsed occurrences of each weekday)
    int? bestWeekday;
    int bestWeekdayAvgSeconds = 0;
    int bestWeekdayTotalSeconds = 0;
    int? worstWeekday;
    int worstWeekdayAvgSeconds = 0;
    int worstWeekdayTotalSeconds = 0;

    if (earliestDay != null && recordSeconds > 0) {
      final effectiveEndDay =
          (latestDay != null && latestDay.isAfter(today)) ? latestDay : today;
      final weekdayTotals = List<int>.filled(8, 0); // 1..7
      daySeconds.forEach((key, secs) {
        if (secs <= 0) return;
        final wd = DateTime(key.$1, key.$2, key.$3).weekday;
        weekdayTotals[wd] += secs;
      });

      final occurrences = _countWeekdayOccurrences(
        startDay: earliestDay,
        endDay: effectiveEndDay,
      );

      double bestExactAvg = -1.0;
      for (int wd = 1; wd <= 7; wd++) {
        final total = weekdayTotals[wd];
        final count = occurrences[wd];
        if (total <= 0 || count <= 0) continue;
        final exactAvg = total / count;
        final isBetter = exactAvg > bestExactAvg + 1e-9 ||
            ((exactAvg - bestExactAvg).abs() <= 1e-9 &&
                total > bestWeekdayTotalSeconds);
        if (isBetter) {
          bestExactAvg = exactAvg;
          bestWeekday = wd;
          bestWeekdayAvgSeconds = exactAvg.round();
          bestWeekdayTotalSeconds = total;
        }
      }

      final elapsedWeekdaysCount =
          [for (int wd = 1; wd <= 7; wd++) if (occurrences[wd] > 0) wd].length;
      if (elapsedWeekdaysCount >= 2) {
        double worstExactAvg = double.infinity;
        for (int wd = 1; wd <= 7; wd++) {
          final count = occurrences[wd];
          if (count <= 0) continue;
          if (wd == bestWeekday) continue;
          final total = weekdayTotals[wd];
          final exactAvg = total / count;
          final isWorse = exactAvg < worstExactAvg - 1e-9 ||
              ((exactAvg - worstExactAvg).abs() <= 1e-9 &&
                  total < worstWeekdayTotalSeconds);
          if (isWorse) {
            worstExactAvg = exactAvg;
            worstWeekday = wd;
            worstWeekdayAvgSeconds = exactAvg.round();
            worstWeekdayTotalSeconds = total;
          }
        }
      }
    }

    // 3. Most Studied Hour & percentage of active study days
    final totalActiveStudyDays =
        daySeconds.values.where((secs) => secs > 0).length;
    int? mostStudiedHour;
    int mostStudiedHourDaysCount = 0;
    int mostStudiedHourDayPercent = 0;

    if (totalActiveStudyDays > 0) {
      int bestHourSeconds = -1;
      for (int h = 0; h < 24; h++) {
        final dayCount = daysByHour[h].length;
        final secs = secondsByHour[h];
        if (dayCount <= 0 || secs <= 0) continue;
        if (dayCount > mostStudiedHourDaysCount ||
            (dayCount == mostStudiedHourDaysCount && secs > bestHourSeconds)) {
          mostStudiedHour = h;
          mostStudiedHourDaysCount = dayCount;
          bestHourSeconds = secs;
        }
      }
      if (mostStudiedHour != null) {
        mostStudiedHourDayPercent =
            ((mostStudiedHourDaysCount / totalActiveStudyDays) * 100)
                .round()
                .clamp(1, 100);
      }
    }

    // 4. Subject Ranking (all subjects ordered by total study time)
    final rawSubjects = subjects
        .map(
          (sub) => (
            subject: sub,
            seconds: subjectSeconds[sub.id] ?? 0,
            sessions: subjectSessionCounts[sub.id] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) {
        final byTime = b.seconds.compareTo(a.seconds);
        if (byTime != 0) return byTime;
        final bySessions = b.sessions.compareTo(a.sessions);
        if (bySessions != 0) return bySessions;
        final aActive = a.subject.isActive ? 0 : 1;
        final bActive = b.subject.isActive ? 0 : 1;
        final byActive = aActive.compareTo(bActive);
        if (byActive != 0) return byActive;
        return a.subject.name
            .toLowerCase()
            .compareTo(b.subject.name.toLowerCase());
      });

    final normalizedShares = _computeNormalizedPercentages(
      rawSubjects.map((e) => e.seconds).toList(),
    );

    final subjectRanking = <RankedSubjectMetric>[
      for (int i = 0; i < rawSubjects.length; i++)
        RankedSubjectMetric(
          rank: i + 1,
          subject: rawSubjects[i].subject,
          totalSeconds: rawSubjects[i].seconds,
          sessionCount: rawSubjects[i].sessions,
          sharePercent: normalizedShares[i],
        ),
    ];

    return TotalStatisticsMetrics(
      singleDayRecordSeconds: recordSeconds,
      singleDayRecordDate: recordDate,
      bestWeekday: bestWeekday,
      bestWeekdayAverageSeconds: bestWeekdayAvgSeconds,
      bestWeekdayTotalSeconds: bestWeekdayTotalSeconds,
      worstWeekday: worstWeekday,
      worstWeekdayAverageSeconds: worstWeekdayAvgSeconds,
      worstWeekdayTotalSeconds: worstWeekdayTotalSeconds,
      mostStudiedHour: mostStudiedHour,
      mostStudiedHourDayPercent: mostStudiedHourDayPercent,
      mostStudiedHourDaysCount: mostStudiedHourDaysCount,
      totalActiveStudyDays: totalActiveStudyDays,
      subjectRanking: subjectRanking,
    );
  }

  static String formatHourRange(
    int hour, {
    required bool use24Hour,
    required String locale,
  }) {
    final safeHour = hour.clamp(0, 23);
    final start = DateTime(2026, 1, 1, safeHour, 0);
    final end = DateTime(2026, 1, 1, (safeHour + 1) % 24, 0);
    final startStr = TimeUtils.formatTime(
      start,
      use24Hour: use24Hour,
      locale: locale,
    );
    final endStr = TimeUtils.formatTime(
      end,
      use24Hour: use24Hour,
      locale: locale,
    );
    return '$startStr – $endStr';
  }

  static List<int> _countWeekdayOccurrences({
    required DateTime startDay,
    required DateTime endDay,
  }) {
    final counts = List<int>.filled(8, 0);
    final totalDays = TimeUtils.calendarDaysBetween(startDay, endDay) + 1;
    if (totalDays <= 0) return counts;

    final fullWeeks = totalDays ~/ 7;
    final extraDays = totalDays % 7;
    for (int wd = 1; wd <= 7; wd++) {
      counts[wd] = fullWeeks;
    }
    final startWd = startDay.weekday; // 1..7
    for (int offset = 0; offset < extraDays; offset++) {
      final wd = ((startWd - 1 + offset) % 7) + 1;
      counts[wd] += 1;
    }
    return counts;
  }

  static List<({DateTime hourStart, int attributedSeconds})>
      _sliceAcrossHourBoundaries({
    required DateTime start,
    required DateTime end,
    required int totalDurationSeconds,
  }) {
    final wallMs = end.difference(start).inMilliseconds;
    if (wallMs <= 0) {
      final bucket = DateTime(start.year, start.month, start.day, start.hour);
      return [(hourStart: bucket, attributedSeconds: totalDurationSeconds)];
    }

    final rawSlices = <({DateTime hourStart, int overlapMs})>[];
    var cursor = start;
    // Cap iteration count defensively against corrupted multi-year timestamps.
    int guard = 0;
    while (cursor.isBefore(end) && guard < 240) {
      guard++;
      final bucketStart = DateTime(
        cursor.year,
        cursor.month,
        cursor.day,
        cursor.hour,
      );
      final nextHour = bucketStart.add(const Duration(hours: 1));
      final sliceEnd = nextHour.isBefore(end) ? nextHour : end;
      final overlapMs = sliceEnd.difference(cursor).inMilliseconds;
      if (overlapMs > 0) {
        rawSlices.add((hourStart: bucketStart, overlapMs: overlapMs));
      }
      cursor = sliceEnd;
    }

    if (rawSlices.isEmpty) {
      final bucket = DateTime(start.year, start.month, start.day, start.hour);
      return [(hourStart: bucket, attributedSeconds: totalDurationSeconds)];
    }

    if (rawSlices.length == 1) {
      return [
        (
          hourStart: rawSlices.single.hourStart,
          attributedSeconds: totalDurationSeconds,
        ),
      ];
    }

    final totalOverlapMs =
        rawSlices.fold<int>(0, (sum, s) => sum + s.overlapMs);
    if (totalOverlapMs <= 0) {
      return [
        (
          hourStart: rawSlices.first.hourStart,
          attributedSeconds: totalDurationSeconds,
        ),
      ];
    }

    final exactValues = rawSlices
        .map((s) => (totalDurationSeconds * s.overlapMs) / totalOverlapMs)
        .toList();
    final floored = exactValues.map((v) => v.floor()).toList();
    int remainder =
        totalDurationSeconds - floored.fold<int>(0, (sum, v) => sum + v);

    final order = List<int>.generate(rawSlices.length, (i) => i)
      ..sort(
        (a, b) =>
            (exactValues[b] - floored[b]).compareTo(exactValues[a] - floored[a]),
      );
    for (int i = 0; i < order.length && remainder > 0; i++) {
      floored[order[i]] += 1;
      remainder -= 1;
    }

    return [
      for (int i = 0; i < rawSlices.length; i++)
        (hourStart: rawSlices[i].hourStart, attributedSeconds: floored[i]),
    ];
  }

  static List<int> _computeNormalizedPercentages(List<int> values) {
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
}
