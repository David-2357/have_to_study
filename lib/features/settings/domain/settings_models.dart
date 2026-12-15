import '../../../l10n/generated/app_localizations.dart';

enum AppThemePreference {
  light,
  dark,
  system;

  String get displayName {
    switch (this) {
      case AppThemePreference.light:
        return 'Claro';
      case AppThemePreference.dark:
        return 'Oscuro';
      case AppThemePreference.system:
        return 'Auto';
    }
  }

  String localizedName(AppLocalizations l10n) {
    switch (this) {
      case AppThemePreference.light:
        return l10n.themeLight;
      case AppThemePreference.dark:
        return l10n.themeDark;
      case AppThemePreference.system:
        return l10n.themeAuto;
    }
  }
}

enum AppLanguagePreference {
  system,
  en,
  es;

  String? get languageCode {
    switch (this) {
      case AppLanguagePreference.system:
        return null;
      case AppLanguagePreference.en:
        return 'en';
      case AppLanguagePreference.es:
        return 'es';
    }
  }

  String get displayName {
    switch (this) {
      case AppLanguagePreference.system:
        return 'Sistema';
      case AppLanguagePreference.en:
        return 'English';
      case AppLanguagePreference.es:
        return 'Español';
    }
  }

  String localizedName(AppLocalizations l10n) {
    switch (this) {
      case AppLanguagePreference.system:
        return l10n.langSystem;
      case AppLanguagePreference.en:
        return l10n.langEnglish;
      case AppLanguagePreference.es:
        return l10n.langSpanish;
    }
  }

  static AppLanguagePreference fromCode(String? code) {
    switch (code) {
      case 'en':
        return AppLanguagePreference.en;
      case 'es':
        return AppLanguagePreference.es;
      default:
        return AppLanguagePreference.system;
    }
  }
}

class PomodoroSettingsModel {
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int cyclesBeforeLongBreak;
  final bool autoStartBreaks;
  final bool autoStartFocus;
  final bool preventScreenLock;
  final int dailyGoalHours;
  final int weeklyGoalDays;
  final String completionSound;
  final String breakCompletionSound;
  final AppThemePreference themePreference;
  final bool use24HourFormat;
  final String weekStartDay;
  final bool notifyUnattendedSubjects;
  final int unattendedDaysThreshold;
  final int priorityEventNoticeDays;
  final bool usePercentageStats;
  final bool enableSubjectWeeklyGoal;
  final bool persistentPomodoroNotification;
  final bool muteMobileSoundsDuringLocalCast;
  final int reminderNotificationHour;
  final String? languageCode;

  PomodoroSettingsModel({
    int focusMinutes = 25,
    int shortBreakMinutes = 5,
    int longBreakMinutes = 15,
    int cyclesBeforeLongBreak = 4,
    this.autoStartBreaks = false,
    this.autoStartFocus = false,
    this.preventScreenLock = true,
    int dailyGoalHours = 2,
    int weeklyGoalDays = 5,
    this.completionSound = 'Cuenco tibetano',
    this.breakCompletionSound = 'Tono suave',
    this.themePreference = AppThemePreference.system,
    this.use24HourFormat = true,
    this.weekStartDay = 'Lunes',
    this.notifyUnattendedSubjects = false,
    int unattendedDaysThreshold = 5,
    int priorityEventNoticeDays = 2,
    this.usePercentageStats = false,
    this.enableSubjectWeeklyGoal = false,
    this.persistentPomodoroNotification = true,
    this.muteMobileSoundsDuringLocalCast = true,
    int reminderNotificationHour = 9,
    String? languageCode,
  })  : languageCode = (languageCode == 'en' || languageCode == 'es')
            ? languageCode
            : null,
        focusMinutes = focusMinutes.clamp(5, 180),
        shortBreakMinutes = shortBreakMinutes.clamp(1, 60),
        longBreakMinutes = longBreakMinutes.clamp(5, 120),
        cyclesBeforeLongBreak = cyclesBeforeLongBreak.clamp(1, 16),
        dailyGoalHours = dailyGoalHours.clamp(1, 24),
        weeklyGoalDays = weeklyGoalDays.clamp(1, 7),
        unattendedDaysThreshold = unattendedDaysThreshold.clamp(1, 30),
        priorityEventNoticeDays = priorityEventNoticeDays.clamp(1, 14),
        reminderNotificationHour = reminderNotificationHour.clamp(0, 23);

  AppLanguagePreference get languagePreference =>
      AppLanguagePreference.fromCode(languageCode);

  PomodoroSettingsModel copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? cyclesBeforeLongBreak,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? preventScreenLock,
    int? dailyGoalHours,
    int? weeklyGoalDays,
    String? completionSound,
    String? breakCompletionSound,
    AppThemePreference? themePreference,
    bool? use24HourFormat,
    String? weekStartDay,
    bool? notifyUnattendedSubjects,
    int? unattendedDaysThreshold,
    int? priorityEventNoticeDays,
    bool? usePercentageStats,
    bool? enableSubjectWeeklyGoal,
    bool? persistentPomodoroNotification,
    bool? muteMobileSoundsDuringLocalCast,
    int? reminderNotificationHour,
    String? languageCode,
    bool clearLanguageCode = false,
  }) {
    return PomodoroSettingsModel(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      cyclesBeforeLongBreak:
          (cyclesBeforeLongBreak ?? this.cyclesBeforeLongBreak).clamp(1, 16),
      autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      preventScreenLock: preventScreenLock ?? this.preventScreenLock,
      dailyGoalHours: (dailyGoalHours ?? this.dailyGoalHours).clamp(1, 24),
      weeklyGoalDays: (weeklyGoalDays ?? this.weeklyGoalDays).clamp(1, 7),
      completionSound: completionSound ?? this.completionSound,
      breakCompletionSound: breakCompletionSound ?? this.breakCompletionSound,
      themePreference: themePreference ?? this.themePreference,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      notifyUnattendedSubjects:
          notifyUnattendedSubjects ?? this.notifyUnattendedSubjects,
      unattendedDaysThreshold:
          (unattendedDaysThreshold ?? this.unattendedDaysThreshold)
              .clamp(1, 30),
      priorityEventNoticeDays: (priorityEventNoticeDays ?? this.priorityEventNoticeDays).clamp(1, 14),
      usePercentageStats: usePercentageStats ?? this.usePercentageStats,
      enableSubjectWeeklyGoal:
          enableSubjectWeeklyGoal ?? this.enableSubjectWeeklyGoal,
      persistentPomodoroNotification: persistentPomodoroNotification ??
          this.persistentPomodoroNotification,
      muteMobileSoundsDuringLocalCast: muteMobileSoundsDuringLocalCast ??
          this.muteMobileSoundsDuringLocalCast,
      reminderNotificationHour:
          (reminderNotificationHour ?? this.reminderNotificationHour)
              .clamp(0, 23),
      languageCode:
          clearLanguageCode ? null : (languageCode ?? this.languageCode),
    );
  }

  Map<String, dynamic> toJson() => {
    'focusMinutes': focusMinutes,
    'shortBreakMinutes': shortBreakMinutes,
    'longBreakMinutes': longBreakMinutes,
    'cyclesBeforeLongBreak': cyclesBeforeLongBreak,
    'autoStartBreaks': autoStartBreaks,
    'autoStartFocus': autoStartFocus,
    'preventScreenLock': preventScreenLock,
    'dailyGoalHours': dailyGoalHours,
    'weeklyGoalDays': weeklyGoalDays,
    'completionSound': completionSound,
    'breakCompletionSound': breakCompletionSound,
    'themePreference': themePreference.name,
    'use24HourFormat': use24HourFormat,
    'weekStartDay': weekStartDay,
    'notifyUnattendedSubjects': notifyUnattendedSubjects,
    'unattendedDaysThreshold': unattendedDaysThreshold,
    'priorityEventNoticeDays': priorityEventNoticeDays,
    'usePercentageStats': usePercentageStats,
    'enableSubjectWeeklyGoal': enableSubjectWeeklyGoal,
    'persistentPomodoroNotification': persistentPomodoroNotification,
    'muteMobileSoundsDuringLocalCast': muteMobileSoundsDuringLocalCast,
    'reminderNotificationHour': reminderNotificationHour,
    if (languageCode != null) 'languageCode': languageCode,
  };

  factory PomodoroSettingsModel.fromJson(Map<String, dynamic> json) =>
      PomodoroSettingsModel(
        focusMinutes: json['focusMinutes'] as int? ?? 25,
        shortBreakMinutes: json['shortBreakMinutes'] as int? ?? 5,
        longBreakMinutes: json['longBreakMinutes'] as int? ?? 15,
        cyclesBeforeLongBreak: json['cyclesBeforeLongBreak'] as int? ?? 4,
        autoStartBreaks: json['autoStartBreaks'] as bool? ?? false,
        autoStartFocus: json['autoStartFocus'] as bool? ?? false,
        preventScreenLock: json['preventScreenLock'] as bool? ?? true,
        dailyGoalHours: json['dailyGoalHours'] as int? ?? 2,
        weeklyGoalDays: json['weeklyGoalDays'] as int? ?? 5,
        completionSound: json['completionSound'] as String? ?? 'Cuenco tibetano',
        breakCompletionSound:
            json['breakCompletionSound'] as String? ?? 'Tono suave',
        themePreference: AppThemePreference.values.firstWhere(
          (t) => t.name == json['themePreference'],
          orElse: () => AppThemePreference.system,
        ),
        use24HourFormat: json['use24HourFormat'] as bool? ?? true,
        weekStartDay: json['weekStartDay'] as String? ?? 'Lunes',
        notifyUnattendedSubjects:
            json['notifyUnattendedSubjects'] as bool? ?? false,
        unattendedDaysThreshold:
            json['unattendedDaysThreshold'] as int? ?? 5,
        priorityEventNoticeDays:
            json['priorityEventNoticeDays'] as int? ?? 2,
        usePercentageStats: json['usePercentageStats'] as bool? ?? false,
        enableSubjectWeeklyGoal:
            json['enableSubjectWeeklyGoal'] as bool? ?? false,
        persistentPomodoroNotification:
            json['persistentPomodoroNotification'] as bool? ?? true,
        muteMobileSoundsDuringLocalCast:
            json['muteMobileSoundsDuringLocalCast'] as bool? ?? true,
        reminderNotificationHour:
            json['reminderNotificationHour'] as int? ?? 9,
        languageCode: json['languageCode'] as String?,
      );
}
