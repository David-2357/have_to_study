import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

class SubjectModel {
  final String id;
  final String name;
  final String code;
  final String period;
  final String iconKey;
  final int colorValue;
  final bool isArchived;
  final bool isPassed;
  final bool isAnnual;
  final DateTime? startDate;
  final DateTime? endDate;
  final int totalStudySeconds;
  final DateTime? lastStudiedAt;
  final int completedPomodoros;
  final int weeklyGoalMinutes;

  SubjectModel({
    required this.id,
    required this.name,
    this.code = '',
    this.period = '',
    this.iconKey = 'book',
    required this.colorValue,
    this.isArchived = false,
    this.isPassed = false,
    this.isAnnual = false,
    this.startDate,
    this.endDate,
    this.totalStudySeconds = 0,
    this.lastStudiedAt,
    this.completedPomodoros = 0,
    int weeklyGoalMinutes = 120,
  }) : weeklyGoalMinutes = weeklyGoalMinutes.clamp(5, 3600);

  bool get isUpcoming {
    if (startDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = startDate!.toLocal();
    final startDay = DateTime(start.year, start.month, start.day);
    return today.isBefore(startDay);
  }

  bool get isExpired {
    if (endDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = endDate!.toLocal();
    final endDay = DateTime(end.year, end.month, end.day);
    return today.isAfter(endDay);
  }

  bool get isInCurrentPeriod => !isUpcoming && !isExpired;
  bool get isActive => !isArchived && !isPassed && isInCurrentPeriod;

  static int compareUpcomingByStartDateAsc(SubjectModel a, SubjectModel b) {
    final aStart = a.startDate;
    final bStart = b.startDate;
    if (aStart == null && bStart == null) {
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    }
    if (aStart == null) return 1;
    if (bStart == null) return -1;
    final cmp = aStart.compareTo(bStart);
    return cmp != 0
        ? cmp
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  /// Returns a start-date-accurate label for upcoming subjects:
  /// - "Next term" for subjects starting in the next semester
  /// - "Next year" for subjects starting next year (beyond the next semester)
  /// - "In X years" for subjects starting 2+ years from now
  String localizedUpcomingLabel(AppLocalizations l10n, {DateTime? now}) {
    final start = startDate?.toLocal();
    if (start == null) return l10n.studiesStatusUpcoming;
    final ref = (now ?? DateTime.now()).toLocal();
    final today = DateTime(ref.year, ref.month, ref.day);
    final startDay = DateTime(start.year, start.month, start.day);
    final daysAhead = startDay.difference(today).inDays;

    final bool inNextAcademicSemester;
    if (today.month >= 9) {
      inNextAcademicSemester = startDay.year == today.year + 1 &&
          startDay.month >= 2 &&
          startDay.month <= 8;
    } else if (today.month == 1) {
      inNextAcademicSemester = startDay.year == today.year &&
          startDay.month >= 2 &&
          startDay.month <= 8;
    } else {
      inNextAcademicSemester =
          (startDay.year == today.year && startDay.month >= 9) ||
              (startDay.year == today.year + 1 && startDay.month == 1);
    }

    if (daysAhead <= 185 || inNextAcademicSemester) {
      return l10n.studiesStatusUpcoming;
    }

    final monthsAhead = (startDay.year - today.year) * 12 +
        (startDay.month - today.month) -
        (startDay.day < today.day ? 1 : 0);
    final yearDiff = startDay.year - today.year;
    final years = monthsAhead >= 24
        ? monthsAhead ~/ 12
        : (yearDiff >= 2 && monthsAhead >= 18 ? yearDiff : 1);

    if (years >= 2) {
      return l10n.studiesStatusInYears(years);
    }
    return l10n.studiesStatusNextYear;
  }

  Color get color => Color(colorValue);

  /// Devuelve una variante con contraste optimizado cuando el modo oscuro está activo.
  Color displayColor(bool isDark) {
    if (!isDark) return Color(colorValue);
    switch (colorValue) {
      case 0xFF4F46E5: // Índigo / Azul -> Azul índigo luminoso (Indigo 400)
        return const Color(0xFF818CF8);
      case 0xFF16A085: // Verde esmeralda -> Esmeralda 400
        return const Color(0xFF34D399);
      case 0xFF8E44AD: // Morado -> Violeta 400
        return const Color(0xFFA78BFA);
      case 0xFFB74134: // Terracota -> Coral 400
        return const Color(0xFFF87171);
      case 0xFFE67E22: // Naranja -> Naranja 400
        return const Color(0xFFFB923C);
      case 0xFF1E3A8A: // Azul marino -> Azul cielo 400
        return const Color(0xFF60A5FA);
      case 0xFF2980B9: // Azul petróleo -> Celeste 400
        return const Color(0xFF38BDF8);
      default:
        final hsl = HSLColor.fromColor(Color(colorValue));
        if (hsl.lightness < 0.60) {
          return hsl.withLightness((hsl.lightness + 0.28).clamp(0.60, 0.78)).toColor();
        }
        return Color(colorValue);
    }
  }

  IconData get iconData => iconForKey(iconKey);

  static IconData iconForKey(String key) {
    switch (key) {
      case 'sigma':
      case 'math':
        return Icons.functions;
      case 'book':
        return Icons.menu_book_rounded;
      case 'code':
        return Icons.integration_instructions_rounded;
      case 'science':
      case 'flask':
        return Icons.science_rounded;
      case 'pencil':
        return Icons.edit_rounded;
      case 'gear':
      case 'psychology':
        return Icons.psychology_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'calculate':
        return Icons.calculate_rounded;
      case 'palette':
      case 'art':
        return Icons.palette_rounded;
      case 'music':
        return Icons.music_note_rounded;
      case 'translate':
      case 'language':
        return Icons.translate_rounded;
      case 'balance':
      case 'law':
        return Icons.account_balance_rounded;
      case 'health':
      case 'medicine':
        return Icons.health_and_safety_rounded;
      case 'globe':
      case 'geo':
        return Icons.public_rounded;
      case 'chart':
      case 'economy':
        return Icons.insert_chart_rounded;
      case 'biotech':
      case 'bio':
        return Icons.biotech_rounded;
      case 'desktop':
        return Icons.computer_rounded;
      case 'rocket':
        return Icons.rocket_launch_rounded;
      case 'architecture':
      case 'engineering':
        return Icons.precision_manufacturing_rounded;
      case 'fitness':
      case 'sports':
        return Icons.fitness_center_rounded;
      case 'history':
        return Icons.hourglass_bottom_rounded;
      case 'camera':
        return Icons.camera_alt_rounded;
      case 'terminal':
        return Icons.terminal_rounded;
      case 'astronomy':
        return Icons.nights_stay_rounded;
      case 'network':
        return Icons.lan_rounded;
      case 'electronics':
        return Icons.electrical_services_rounded;
      case 'philosophy':
        return Icons.lightbulb_outline_rounded;
      case 'ecology':
        return Icons.eco_rounded;
      case 'drama':
        return Icons.theater_comedy_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  static String formatPeriodString({
    required bool isAnnual,
    required DateTime? endDate,
    required bool isPassed,
    DateTime? startDate,
  }) {
    final type = isAnnual ? 'annual' : 'semester';
    final endStr = endDate?.toIso8601String() ?? '';
    final passedStr = isPassed ? 'PASSED' : '';
    final startStr = startDate?.toIso8601String() ?? '';
    return '$type|$endStr|$passedStr|$startStr';
  }

  static ({bool isAnnual, DateTime? endDate, bool isPassed, DateTime? startDate}) parsePeriodString(String raw) {
    if (raw.isEmpty) {
      return (isAnnual: false, endDate: null, isPassed: false, startDate: null);
    }
    final isPassed = raw.contains('PASSED');
    final isAnnual = raw.startsWith('annual');
    final parts = raw.split('|');
    DateTime? endDate;
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      endDate = DateTime.tryParse(parts[1]);
    }
    DateTime? startDate;
    if (parts.length >= 4 && parts[3].isNotEmpty) {
      startDate = DateTime.tryParse(parts[3]);
    }
    return (isAnnual: isAnnual, endDate: endDate, isPassed: isPassed, startDate: startDate);
  }

  SubjectModel copyWith({
    String? id,
    String? name,
    String? code,
    String? period,
    String? iconKey,
    int? colorValue,
    bool? isArchived,
    bool? isPassed,
    bool? isAnnual,
    DateTime? startDate,
    DateTime? endDate,
    int? totalStudySeconds,
    DateTime? lastStudiedAt,
    int? completedPomodoros,
    int? weeklyGoalMinutes,
    bool clearLastStudiedAt = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    final nextPassed = isPassed ?? this.isPassed;
    final nextAnnual = isAnnual ?? this.isAnnual;
    final nextStartDate =
        clearStartDate ? null : (startDate ?? this.startDate);
    final nextEndDate = clearEndDate ? null : (endDate ?? this.endDate);
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      period: period ??
          formatPeriodString(
            isAnnual: nextAnnual,
            endDate: nextEndDate,
            isPassed: nextPassed,
            startDate: nextStartDate,
          ),
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isArchived: isArchived ?? this.isArchived,
      isPassed: nextPassed,
      isAnnual: nextAnnual,
      startDate: nextStartDate,
      endDate: nextEndDate,
      totalStudySeconds: totalStudySeconds ?? this.totalStudySeconds,
      lastStudiedAt:
          clearLastStudiedAt ? null : (lastStudiedAt ?? this.lastStudiedAt),
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      weeklyGoalMinutes: weeklyGoalMinutes ?? this.weeklyGoalMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'period': period,
    'iconKey': iconKey,
    'colorValue': colorValue,
    'isArchived': isArchived,
    'isPassed': isPassed,
    'isAnnual': isAnnual,
    'startDate': startDate?.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'totalStudySeconds': totalStudySeconds,
    'lastStudiedAt': lastStudiedAt?.toIso8601String(),
    'completedPomodoros': completedPomodoros,
    'weeklyGoalMinutes': weeklyGoalMinutes,
  };

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    final rawPeriod = json['period'] as String? ?? '';
    final parsed = parsePeriodString(rawPeriod);
    return SubjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String? ?? '',
      period: rawPeriod,
      iconKey: json['iconKey'] as String? ?? 'book',
      colorValue: json['colorValue'] as int? ?? 0xFFB74134,
      isArchived: json['isArchived'] as bool? ?? false,
      isPassed: json['isPassed'] as bool? ?? parsed.isPassed,
      isAnnual: json['isAnnual'] as bool? ?? parsed.isAnnual,
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'] as String)
          : parsed.startDate,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String)
          : parsed.endDate,
      totalStudySeconds: json['totalStudySeconds'] as int? ?? 0,
      lastStudiedAt: json['lastStudiedAt'] != null
          ? DateTime.tryParse(json['lastStudiedAt'] as String)
          : null,
      completedPomodoros: json['completedPomodoros'] as int? ?? 0,
      weeklyGoalMinutes: json['weeklyGoalMinutes'] as int? ?? 120,
    );
  }
}
