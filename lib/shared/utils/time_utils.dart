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
}
