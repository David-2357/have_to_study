import 'package:intl/intl.dart';
import '../../l10n/l10n.dart';

class TimeUtils {
  static String formatSecondsToMinutesSeconds(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  static String formatDurationHoursMinutes(int totalSeconds) {
    if (totalSeconds <= 0) return '0m';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  static int calendarDaysBetween(DateTime from, DateTime to) {
    final fromLocal = from.toLocal();
    final toLocal = to.toLocal();
    final fromUtc = DateTime.utc(fromLocal.year, fromLocal.month, fromLocal.day);
    final toUtc = DateTime.utc(toLocal.year, toLocal.month, toLocal.day);
    return toUtc.difference(fromUtc).inDays;
  }

  static DateTime startOfWeek(DateTime date, {String weekStartDay = 'Lunes'}) {
    final local = date.toLocal();
    final int firstWeekday;
    switch (weekStartDay.toLowerCase()) {
      case 'domingo':
        firstWeekday = DateTime.sunday;
        break;
      case 'sábado':
      case 'sabado':
        firstWeekday = DateTime.saturday;
        break;
      default:
        firstWeekday = DateTime.monday;
        break;
    }
    final offset = (local.weekday - firstWeekday + 7) % 7;
    return DateTime(local.year, local.month, local.day - offset);
  }

  static String formatTime(
    DateTime date, {
    bool use24Hour = true,
    String? locale,
  }) {
    final local = date.toLocal();
    if (use24Hour) {
      return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    final loc = effectiveLocaleCode(locale);
    try {
      return DateFormat('h:mm a', loc).format(local);
    } catch (_) {
      final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final period = local.hour < 12 ? 'AM' : 'PM';
      return '$hour12:${local.minute.toString().padLeft(2, '0')} $period';
    }
  }

  static String formatRelativeDate(
    DateTime date, {
    DateTime? referenceDate,
    AppLocalizations? l10n,
    String? locale,
  }) {
    final now = (referenceDate ?? DateTime.now()).toLocal();
    final localDate = date.toLocal();
    final difference = calendarDaysBetween(now, localDate);
    final loc = l10n ?? appLocalizationsForCode(locale);

    if (difference == 0) return loc.commonToday;
    if (difference == 1) return loc.commonTomorrow;
    if (difference == -1) return loc.commonYesterday;
    if (difference > 1 && difference <= 7) return loc.commonInDays(difference);
    if (difference < -1 && difference >= -7) return loc.commonDaysAgo(-difference);

    final formatter = DateFormat('d MMM', loc.localeName);
    return formatter.format(localDate);
  }

  static String formatEventDate(
    DateTime date, {
    bool includeTime = false,
    bool use24Hour = true,
    String? locale,
  }) {
    final local = date.toLocal();
    final loc = effectiveLocaleCode(locale);
    final dayFormat = DateFormat('d MMM', loc);
    if (!includeTime) {
      return dayFormat.format(local);
    }
    return '${dayFormat.format(local)}, ${formatTime(local, use24Hour: use24Hour, locale: loc)}';
  }

  static String formatFullDate(DateTime date, {String? locale}) {
    final loc = effectiveLocaleCode(locale);
    final pattern = loc == 'es' ? "EEEE, d 'de' MMMM" : 'EEEE, MMMM d';
    final formatter = DateFormat(pattern, loc);
    return formatter.format(date);
  }

  static String formatDateDdMmYyyy(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date.toLocal());
  }

  static DateTime calculateDefaultSubjectStartDate({
    required bool isAnnual,
    DateTime? fromDate,
  }) {
    final base = fromDate ?? DateTime.now();
    if (isAnnual) {
      final startYear = (base.month >= 7) ? base.year : base.year - 1;
      return DateTime(startYear, 9, 1);
    } else {
      if (base.month >= 9 || base.month == 1) {
        final startYear = (base.month == 1) ? base.year - 1 : base.year;
        return DateTime(startYear, 9, 1);
      } else {
        return DateTime(base.year, 2, 1);
      }
    }
  }

  static DateTime calculateDefaultSubjectEndDate({
    required bool isAnnual,
    DateTime? fromDate,
  }) {
    final base = fromDate ?? DateTime.now();
    if (isAnnual) {
      final targetYear = (base.month >= 7) ? base.year + 1 : base.year;
      return DateTime(targetYear, 6, 30);
    } else {
      if (base.month >= 9) {
        return DateTime(base.year + 1, 1, 31);
      } else if (base.month == 1) {
        return DateTime(base.year, 1, 31);
      } else if (base.month >= 2 && base.month <= 6) {
        return DateTime(base.year, 6, 30);
      } else {
        return DateTime(base.year + 1, 1, 31);
      }
    }
  }

  static ({DateTime nextStartDate, DateTime nextEndDate}) calculateNextSubjectCycleDates({
    required bool isAnnual,
    DateTime? previousStartDate,
    DateTime? previousEndDate,
  }) {
    if (previousStartDate != null && previousEndDate != null) {
      final nextStart = DateTime(previousStartDate.year + 1, previousStartDate.month, previousStartDate.day);
      final nextEnd = DateTime(previousEndDate.year + 1, previousEndDate.month, previousEndDate.day);
      return (nextStartDate: nextStart, nextEndDate: nextEnd);
    }

    final base = (previousEndDate != null && previousEndDate.isAfter(DateTime.now()))
        ? previousEndDate
        : DateTime.now();
    if (isAnnual) {
      return (
        nextStartDate: DateTime(base.year, 9, 1),
        nextEndDate: DateTime(base.year + 1, 6, 30),
      );
    } else {
      if (base.month <= 3) {
        return (
          nextStartDate: DateTime(base.year, 9, 1),
          nextEndDate: DateTime(base.year + 1, 1, 31),
        );
      } else {
        return (
          nextStartDate: DateTime(base.year + 1, 2, 1),
          nextEndDate: DateTime(base.year + 1, 6, 30),
        );
      }
    }
  }

  static DateTime calculateNextSubjectCycleDate({
    required bool isAnnual,
    DateTime? previousEndDate,
  }) {
    return calculateNextSubjectCycleDates(
      isAnnual: isAnnual,
      previousEndDate: previousEndDate,
    ).nextEndDate;
  }

  /// Minimum and maximum predefined academic period offsets relative to the
  /// current semester/academic year (roughly 2015–2040).
  static int minAcademicPeriodOffset({required bool isAnnual}) =>
      isAnnual ? -10 : -20;

  static int maxAcademicPeriodOffset({required bool isAnnual}) =>
      isAnnual ? 15 : 30;

  /// Returns the academic year start year (September `Y` -> June `Y + 1`) and,
  /// for semester mode, whether the reference date falls in the 2nd semester
  /// (`semIndex == 1`, Feb–Jun; otherwise `semIndex == 0`, Sep–Jan, with Jul–Aug
  /// pointing to the upcoming 1st semester).
  static ({int baseAcademicYear, int currentSemesterIndex})
      currentAcademicAnchor({DateTime? referenceDate}) {
    final base = (referenceDate ?? DateTime.now()).toLocal();
    final int ay = base.month >= 7 ? base.year : base.year - 1;
    final int sem = (base.month >= 2 && base.month <= 6) ? 1 : 0;
    return (baseAcademicYear: ay, currentSemesterIndex: sem);
  }

  /// Computes the canonical `(startDate, endDate)` for a predefined academic
  /// period at [offset] steps from the current default period (`offset == 0`).
  static ({
    DateTime startDate,
    DateTime endDate,
    int yearDelta,
    int semesterInYear,
  }) academicPeriodForOffset({
    required bool isAnnual,
    required int offset,
    DateTime? referenceDate,
  }) {
    final anchor = currentAcademicAnchor(referenceDate: referenceDate);
    if (isAnnual) {
      final startYear = anchor.baseAcademicYear + offset;
      return (
        startDate: DateTime(startYear, 9, 1),
        endDate: DateTime(startYear + 1, 6, 30),
        yearDelta: offset,
        semesterInYear: 0,
      );
    }

    final totalSem = anchor.currentSemesterIndex + offset;
    final yearDelta = totalSem >= 0 ? totalSem ~/ 2 : -((-totalSem + 1) ~/ 2);
    final semInYear = totalSem - yearDelta * 2; // 0 = 1st sem, 1 = 2nd sem
    final ayStart = anchor.baseAcademicYear + yearDelta;
    if (semInYear == 0) {
      return (
        startDate: DateTime(ayStart, 9, 1),
        endDate: DateTime(ayStart + 1, 1, 31),
        yearDelta: yearDelta,
        semesterInYear: 0,
      );
    } else {
      return (
        startDate: DateTime(ayStart + 1, 2, 1),
        endDate: DateTime(ayStart + 1, 6, 30),
        yearDelta: yearDelta,
        semesterInYear: 1,
      );
    }
  }

  /// Matches [startDate] and [endDate] against predefined academic periods.
  ///
  /// Returns `matchedOffset` when both start and end dates are reasonably close
  /// to a predefined period (neither boundary differs by more than 45 days and
  /// combined deviation is at most 60 days). Always returns `nearestOffset` for
  /// directional arrow navigation from a `"Custom"` range, along with whether
  /// the custom midpoint lies after the nearest period's midpoint.
  static ({
    int? matchedOffset,
    int nearestOffset,
    bool isAfterNearest,
  }) matchAcademicPeriod({
    required bool isAnnual,
    required DateTime startDate,
    required DateTime endDate,
    DateTime? referenceDate,
  }) {
    final minOff = minAcademicPeriodOffset(isAnnual: isAnnual);
    final maxOff = maxAcademicPeriodOffset(isAnnual: isAnnual);

    int bestOffset = 0;
    int bestTotalDiff = 1 << 30;
    int bestMaxBoundaryDiff = 1 << 30;

    for (int k = minOff; k <= maxOff; k++) {
      final p = academicPeriodForOffset(
        isAnnual: isAnnual,
        offset: k,
        referenceDate: referenceDate,
      );
      final dStart = calendarDaysBetween(p.startDate, startDate).abs();
      final dEnd = calendarDaysBetween(p.endDate, endDate).abs();
      final totalDiff = dStart + dEnd;
      if (totalDiff < bestTotalDiff) {
        bestTotalDiff = totalDiff;
        bestMaxBoundaryDiff = dStart > dEnd ? dStart : dEnd;
        bestOffset = k;
      }
    }

    final isCloseMatch = bestMaxBoundaryDiff <= 45 && bestTotalDiff <= 60;
    final nearestPeriod = academicPeriodForOffset(
      isAnnual: isAnnual,
      offset: bestOffset,
      referenceDate: referenceDate,
    );

    final userSpan = calendarDaysBetween(startDate, endDate);
    final userMid = DateTime(
      startDate.year,
      startDate.month,
      startDate.day + (userSpan ~/ 2),
    );
    final periodSpan = calendarDaysBetween(
      nearestPeriod.startDate,
      nearestPeriod.endDate,
    );
    final periodMid = DateTime(
      nearestPeriod.startDate.year,
      nearestPeriod.startDate.month,
      nearestPeriod.startDate.day + (periodSpan ~/ 2),
    );
    final midDelta = calendarDaysBetween(periodMid, userMid);

    return (
      matchedOffset: isCloseMatch ? bestOffset : null,
      nearestOffset: bestOffset,
      isAfterNearest: midDelta > 0,
    );
  }

  /// Resolves the target predefined period offset when pressing the left
  /// (`delta == -1`) or right (`delta == 1`) navigation arrow.
  static int stepAcademicPeriodOffset({
    required bool isAnnual,
    required DateTime startDate,
    required DateTime endDate,
    required int delta,
    DateTime? referenceDate,
  }) {
    final minOff = minAcademicPeriodOffset(isAnnual: isAnnual);
    final maxOff = maxAcademicPeriodOffset(isAnnual: isAnnual);
    final match = matchAcademicPeriod(
      isAnnual: isAnnual,
      startDate: startDate,
      endDate: endDate,
      referenceDate: referenceDate,
    );

    final int target;
    if (match.matchedOffset != null) {
      target = match.matchedOffset! + delta;
    } else if (delta > 0) {
      // Right arrow from Custom: step to the nearest period at or after the custom range.
      target = match.isAfterNearest
          ? match.nearestOffset + 1
          : match.nearestOffset;
    } else {
      // Left arrow from Custom: step to the nearest period at or before the custom range.
      target = match.isAfterNearest
          ? match.nearestOffset
          : match.nearestOffset - 1;
    }
    return target.clamp(minOff, maxOff);
  }

  /// Formats the localized label for a predefined academic period [offset],
  /// or `"Custom"` when [offset] is `null`.
  static String localizedAcademicPeriodLabel({
    required AppLocalizations l10n,
    required bool isAnnual,
    required int? offset,
    DateTime? referenceDate,
  }) {
    if (offset == null) {
      return l10n.createSubjectPeriodCustom;
    }
    if (isAnnual) {
      if (offset == 0) return l10n.createSubjectYearThis;
      if (offset == 1) return l10n.createSubjectYearNext;
      if (offset == -1) return l10n.createSubjectYearPrev;
      final period = academicPeriodForOffset(
        isAnnual: true,
        offset: offset,
        referenceDate: referenceDate,
      );
      return l10n.createSubjectYearOfYear('${period.startDate.year}');
    }

    if (offset == 0) {
      return l10n.createSubjectSemCurrent;
    }
    final period = academicPeriodForOffset(
      isAnnual: false,
      offset: offset,
      referenceDate: referenceDate,
    );
    final isSecond = period.semesterInYear == 1;
    final y = period.yearDelta;
    if (y == 0) {
      return isSecond
          ? l10n.createSubjectSemSecondThisYear
          : l10n.createSubjectSemFirstThisYear;
    }
    if (y == 1) {
      return isSecond
          ? l10n.createSubjectSemSecondNextYear
          : l10n.createSubjectSemFirstNextYear;
    }
    if (y == -1) {
      return isSecond
          ? l10n.createSubjectSemSecondPrevYear
          : l10n.createSubjectSemFirstPrevYear;
    }
    return isSecond
        ? l10n.createSubjectSemSecondOfYear('${period.startDate.year}')
        : l10n.createSubjectSemFirstOfYear('${period.startDate.year}');
  }
}
