// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Have to Study';

  @override
  String get appTitleLower => 'Have to study';

  @override
  String get navPomodoro => 'Pomodoro';

  @override
  String get navStudies => 'Studies';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaveChanges => 'Save changes';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDone => 'Done';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonChange => 'Change';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonLater => 'Later';

  @override
  String get commonGeneral => 'General';

  @override
  String get commonGeneralSubject => 'General subject';

  @override
  String commonMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get commonToday => 'Today';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String commonInDays(int count) {
    return 'In $count days';
  }

  @override
  String commonDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get commonNever => 'Never';

  @override
  String get commonAllDay => 'All day';

  @override
  String get commonPriority => 'Priority';

  @override
  String get commonPriorityActivity => 'Priority activity';

  @override
  String get pickerSelectDate => 'SELECT DATE';

  @override
  String get pickerSelectTime => 'SELECT TIME';

  @override
  String get pickerAccept => 'OK';

  @override
  String get pickerCancel => 'CANCEL';

  @override
  String get pickerSet => 'SET';

  @override
  String get pickerDateHint => 'mm/dd/yyyy';

  @override
  String get pickerDateLabel => 'Date';

  @override
  String get pickerStartDateLabel => 'Start date';

  @override
  String get pickerEndDateLabel => 'End date';

  @override
  String get pickerStartDateTitle => 'START DATE';

  @override
  String get pickerEndDateTitle => 'END DATE';

  @override
  String get pickerNextTermTitle => 'NEXT TERM PERIOD';

  @override
  String get pickerHourLabel => 'Hour';

  @override
  String get pickerMinuteLabel => 'Minute';

  @override
  String get pickerInvalidFormat => 'Invalid date format (dd/mm/yyyy)';

  @override
  String get pickerOutOfRange => 'Date out of allowed range';

  @override
  String get pickerInvalidRange => 'Date range is not valid';

  @override
  String get pickerInvalidTime => 'Enter a valid time';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeAuto => 'Auto';

  @override
  String get langSystem => 'System';

  @override
  String get langEnglish => 'English';

  @override
  String get langSpanish => 'Español';

  @override
  String get phaseFocusUpper => 'PHASE: FOCUS';

  @override
  String get phaseShortBreakUpper => 'SHORT BREAK';

  @override
  String get phaseLongBreakUpper => 'LONG BREAK';

  @override
  String get eventTypeExam => 'Exam';

  @override
  String get eventTypeAssignment => 'Assignment';

  @override
  String get eventTypeActivity => 'Homework';

  @override
  String get eventTypeExamUpper => 'EXAM';

  @override
  String get eventTypeAssignmentUpper => 'ASSIGNMENT';

  @override
  String get eventTypeActivityUpper => 'HOMEWORK';

  @override
  String get splashTagline =>
      'Organize your subjects, deliverables, and focus sessions';

  @override
  String get onboardingStep1Title => 'Step 1 of 3 · Your profile';

  @override
  String get onboardingStep2Title => 'Step 2 of 3 · Your subjects';

  @override
  String get onboardingStep3Title => 'Step 3 of 3 · Preferences';

  @override
  String get onboardingPreviousStep => 'Previous step';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingWelcomeTitle => 'Welcome!';

  @override
  String get onboardingWelcomeSubtitle =>
      'Organize your subjects, deliverables, and study blocks 100% privately on your device.';

  @override
  String get onboardingNameLabel => 'Your name or nickname';

  @override
  String get onboardingNameHint => 'e.g. Alex, Sofia, David...';

  @override
  String get onboardingDegreeLabel => 'Degree or grade (optional)';

  @override
  String get onboardingDegreeHint => 'e.g. Computer Science, High School...';

  @override
  String get onboardingContinueSubjects => 'Continue to my subjects';

  @override
  String get onboardingSubjectsTitle => 'Your subjects';

  @override
  String get onboardingSubjectsSubtitle =>
      'Select your current subjects with a tap or type your own below:';

  @override
  String get onboardingAddSubjectHint => 'Add another subject...';

  @override
  String get onboardingAddSubjectTooltip => 'Add subject';

  @override
  String get onboardingSelectedTitle => 'Selected';

  @override
  String onboardingStartWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'subjects',
      one: 'subject',
    );
    return 'Start with $count $_temp0';
  }

  @override
  String get onboardingStartStudying => 'Start studying';

  @override
  String get onboardingAddMoreLater => 'Add more subjects later';

  @override
  String get onboardingContinueSettings => 'Continue to preferences';

  @override
  String get onboardingSettingsTitle => 'Personalize your experience';

  @override
  String get onboardingSettingsSubtitle =>
      'Choose how you\'d like the app to work. Sensible defaults are already set for you.';

  @override
  String get onboardingSettingsLaterNote =>
      'All of these settings can be changed at any time later in Settings.';

  @override
  String get onboardingDailyGoalTitle => 'Daily study goal';

  @override
  String get onboardingDailyGoalDesc =>
      'Your target study time per day to track daily progress and statistics.';

  @override
  String get onboardingAutoStartFocusTitle => 'Automatically start Pomodoros';

  @override
  String get onboardingAutoStartFocusDesc =>
      'Begins the next study session automatically as soon as a break finishes.';

  @override
  String get onboardingAutoStartBreaksTitle => 'Automatically start breaks';

  @override
  String get onboardingAutoStartBreaksDesc =>
      'Starts your short or long break automatically when a study block ends.';

  @override
  String get onboardingUnattendedTitle => 'Unattended subject notifications';

  @override
  String get onboardingUnattendedDesc =>
      'Alerts you when an active subject hasn\'t been studied for several days.';

  @override
  String get onboardingBackupFreqTitle => 'Backup frequency';

  @override
  String get onboardingBackupFreqDesc =>
      'How often automatic local backups are saved, in days. Up to 5 are kept and they take up very little space.';

  @override
  String onboardingBackupDaysValue(int days) {
    return 'Every ${days}d';
  }

  @override
  String get onboardingThemeTitle => 'App theme';

  @override
  String get onboardingThemeDesc =>
      'Pick light mode, dark mode, or follow your device\'s system theme.';

  @override
  String get presetMath => 'Mathematics';

  @override
  String get presetPhysics => 'Physics';

  @override
  String get presetProgramming => 'Programming';

  @override
  String get presetHistory => 'History';

  @override
  String get presetChemistry => 'Chemistry';

  @override
  String get presetLanguages => 'Languages';

  @override
  String get presetEconomics => 'Economics';

  @override
  String get presetLaw => 'Law';

  @override
  String get presetBiology => 'Biology';

  @override
  String get presetDesign => 'Design';

  @override
  String get homeSubtitle => 'Home dashboard';

  @override
  String get homeStopwatchRunning => 'STOPWATCH RUNNING';

  @override
  String get homePausedUnbounded => 'PAUSED · UNBOUNDED';

  @override
  String get homeUnboundedLabel => 'UNBOUNDED';

  @override
  String get homePausedLabel => 'PAUSED';

  @override
  String get homeReadyToStart => 'READY TO START';

  @override
  String homeUnboundedPomosSuffix(int count) {
    return '· $count pomos';
  }

  @override
  String get homeLongBreakSuffix => '· Long break';

  @override
  String homeCycleSuffix(int current, int total) {
    return '· Cycle $current/$total';
  }

  @override
  String get homeFreeStudySession => 'Free study session';

  @override
  String get homeRunningTapToOpen => 'Running · Tap to open';

  @override
  String get homePausedTapToOpen => 'Paused · Tap to open';

  @override
  String get homeTapForFullscreen => 'Tap for full screen';

  @override
  String get homePauseTimer => 'Pause timer';

  @override
  String get homeResumeTimer => 'Resume timer';

  @override
  String get homeStartStopwatch => 'Start stopwatch';

  @override
  String get homeStartFocus => 'Start focus';

  @override
  String get homeStartBreak => 'Start break';

  @override
  String get homeActionPause => 'Pause';

  @override
  String get homeActionResume => 'Resume';

  @override
  String get homeActionStart => 'Start';

  @override
  String get homeActionBreak => 'Break';

  @override
  String get homeUpcomingActivities => 'Upcoming activities';

  @override
  String get homeAllCaughtUpTitle => 'You\'re all caught up!';

  @override
  String get homeAllCaughtUpDesc =>
      'You have no pending deliverables or exams right now.';

  @override
  String get homeCreateActivity => 'Create activity';

  @override
  String homeShowMoreRemaining(int count) {
    return 'Show more ($count left)';
  }

  @override
  String get homeShowLess => 'Show less';

  @override
  String homeMarkCompletedLabel(String title) {
    return 'Mark \"$title\" as completed';
  }

  @override
  String get homeCompleteActivityTooltip => 'Complete activity';

  @override
  String homePrepPercent(int percent) {
    return '· Prep: $percent%';
  }

  @override
  String homeGoalDuration(String duration) {
    return '· Goal: $duration';
  }

  @override
  String homeStudyWithPomodoroTooltip(String title) {
    return 'Study \"$title\" with Pomodoro';
  }

  @override
  String get homeTodayProgress => 'Today\'s progress';

  @override
  String get homeDailyGoalTitle => 'DAILY GOAL';

  @override
  String get homeNoProgressToday => 'No progress today yet';

  @override
  String get homeDailyGoalCompleted => 'Daily goal completed!';

  @override
  String homeVeryCloseRemaining(int percent) {
    return 'Almost there · $percent% left';
  }

  @override
  String homeRemainingToday(int percent) {
    return '$percent% left for today';
  }

  @override
  String get homeRelativePaceTitle => 'RELATIVE PACE';

  @override
  String get homeNoActivityTodayYesterday => 'No activity today or yesterday';

  @override
  String get homeMoreActiveThanYesterday => 'More active than yesterday';

  @override
  String get homeReadyToMatchYesterday => 'Ready to match yesterday';

  @override
  String get homeAboutSameYesterday => '≈ Same';

  @override
  String get homeAlmostSameYesterday => 'About the same as yesterday';

  @override
  String homeMoreThanYesterday(int percent) {
    return '$percent% more than yesterday';
  }

  @override
  String homeLessThanYesterday(int percent) {
    return '$percent% less than yesterday';
  }

  @override
  String get homeTodayActivity => 'Today\'s activity';

  @override
  String get homeBlocksTodayTitle => 'BLOCKS TODAY';

  @override
  String homeBlocksValue(int count) {
    return '$count blocks';
  }

  @override
  String get homeBlockSingular => 'block';

  @override
  String get homeBlockPlural => 'blocks';

  @override
  String homePercentOfDailyGoal(int percent) {
    return '$percent% of your daily goal';
  }

  @override
  String get homeTimeTodayTitle => 'TIME TODAY';

  @override
  String get homeFocusedTime => 'Focused time';

  @override
  String get homeNoSessionsToday => 'No sessions today';

  @override
  String get homeCompletedToday => 'Completed today';

  @override
  String homeCompletedAtTime(String time) {
    return 'Completed at $time';
  }

  @override
  String get homeStopAlarmBtn => 'Stop alarm';

  @override
  String get sessionTitle => 'Focus session';

  @override
  String sessionLongBreakAfterCycles(int cycles) {
    return 'Long break after $cycles cycles';
  }

  @override
  String sessionShortBreakAfterCycle(int cycle) {
    return 'Short break after cycle $cycle';
  }

  @override
  String sessionCycleOf(int current, int total) {
    return 'Cycle $current of $total';
  }

  @override
  String get sessionStartFocus => 'Start focus';

  @override
  String get sessionStartBreak => 'Start break';

  @override
  String get sessionChangeActivityTooltip => 'Change activity';

  @override
  String get sessionQuickSettingsTooltip => 'Quick timer settings';

  @override
  String get sessionModePomodoro => 'Pomodoro';

  @override
  String get sessionModeUnbounded => 'Unbounded';

  @override
  String get sessionActiveFocusPill => 'IN ACTIVE FOCUS';

  @override
  String get sessionTimerPausedPill => 'TIMER PAUSED';

  @override
  String get sessionReset => 'Reset';

  @override
  String get sessionGoToBreak => 'Go to break';

  @override
  String get sessionGoToFocus => 'Go to focus';

  @override
  String get sessionFinishAndExit => 'Finish and exit';

  @override
  String get sessionCancelDialogTitle => 'Finish study session?';

  @override
  String get sessionCancelDialogBody =>
      'If you have studied for at least 1 minute, the elapsed time will be saved to your statistics before closing.';

  @override
  String get sessionContinueSession => 'Continue session';

  @override
  String get sessionCancelSessionBtn => 'Cancel session';

  @override
  String get sessionUnboundedFinishDialogTitle => 'Finish unbounded session?';

  @override
  String get sessionUnboundedFinishBodySaveable =>
      'Choose whether to save your elapsed study time to your statistics or discard this session.';

  @override
  String get sessionUnboundedFinishBodyUnderMin =>
      'Sessions shorter than 1 minute cannot be saved to your statistics. You can discard this session or continue studying.';

  @override
  String get sessionUnboundedElapsedLabel => 'Elapsed time';

  @override
  String get sessionUnboundedSaveAndExitBtn => 'Save and exit';

  @override
  String get sessionUnboundedDiscardBtn => 'Discard session';

  @override
  String sessionPomodoroFinishBodyBreak(int nextCycle, int totalCycles) {
    return 'You are currently on a break. Ending now will stop the break and leave Cycle $nextCycle of $totalCycles ready in focus mode.';
  }

  @override
  String get sessionBreakFinishDialogTitle => 'End break and exit?';

  @override
  String sessionBreakRemainingLabel(String time) {
    return '$time left';
  }

  @override
  String get sessionBreakEndAndExitBtn => 'End break and exit';

  @override
  String get sessionBreakContinueBtn => 'Continue break';

  @override
  String sessionBreakNextCycleChip(int nextCycle, int totalCycles) {
    return 'Next: Cycle $nextCycle of $totalCycles';
  }

  @override
  String get sessionStopwatchRunningPill => 'STOPWATCH RUNNING';

  @override
  String get sessionStopwatchPausedPill => 'STOPWATCH PAUSED';

  @override
  String get sessionUnboundedPill => 'UNBOUNDED SESSION';

  @override
  String sessionPomosEach(int count, int mins) {
    return '$count pomodoros (~${mins}m each)';
  }

  @override
  String get sessionSaveSession => 'Save session';

  @override
  String get sessionMinOneMinute =>
      'A session must last at least 1 minute to be recorded.';

  @override
  String sessionSavedSummary(int minutes, int pomodoros) {
    return 'Session saved: $minutes min ($pomodoros pomodoros)';
  }

  @override
  String get sessionGeneralFree => 'General free session';

  @override
  String sessionDueDatePrefix(String date) {
    return 'Due date: $date';
  }

  @override
  String get sessionNoSpecificTask =>
      'General study without a linked deliverable';

  @override
  String timerSemanticLabel(String phase, String time, String subtitle) {
    return 'Timer $phase: $time$subtitle';
  }

  @override
  String get historyTitle => 'Session history';

  @override
  String historyBlocksSummary(int count, String duration) {
    return '$count blocks · $duration';
  }

  @override
  String historyFilterToday(int count) {
    return 'Today ($count)';
  }

  @override
  String historyFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String get historyEmptyToday => 'No sessions recorded today yet';

  @override
  String get historyEmptyAll => 'Your session history is empty';

  @override
  String get historyEmptySubtitle =>
      'Each completed block will appear here to edit or review.';

  @override
  String get historyFreeSubject => 'Free session';

  @override
  String get historyDeleteDialogTitle => 'Delete recorded session?';

  @override
  String historyDeleteDialogBody(String duration, String subject) {
    return 'This $duration block ($subject) will be deleted and its duration subtracted from your statistics.';
  }

  @override
  String get historyDeletedSnackbar => 'Session removed from history';

  @override
  String get historyEditTooltip => 'Edit session';

  @override
  String get historyDeleteTooltip => 'Delete session';

  @override
  String historyViewAllBtn(int count) {
    return 'View all ($count)';
  }

  @override
  String get historyShowLessBtn => 'Show less';

  @override
  String get historyFilterAllSubjects => 'All subjects';

  @override
  String get historyNoSubjectFilterResults =>
      'No sessions recorded for this subject yet.';

  @override
  String historyPausedDuration(String duration) {
    return '$duration paused';
  }

  @override
  String get editSessionTitle => 'Edit session';

  @override
  String get editSessionDurationLabel => 'Session duration';

  @override
  String get editSessionMinutesSuffix => 'minutes';

  @override
  String get editSessionSubjectLabel => 'Subject';

  @override
  String get editSessionGeneralNone => 'General / No subject';

  @override
  String get editSessionActivityLabel => 'Linked activity';

  @override
  String get editSessionFreeNoActivity => 'Free session (no specific activity)';

  @override
  String get editSessionCompletedAtLabel => 'Date & completion time';

  @override
  String get editSessionStartAtLabel => 'Start date & time';

  @override
  String get editSessionDateLabel => 'Date';

  @override
  String get editSessionTimeLabel => 'Start & end time';

  @override
  String get editSessionSplitDatesTooltip => 'Use separate start and end dates';

  @override
  String get editSessionMergeDatesTooltip => 'Use same date for start and end';

  @override
  String get editSessionSplitDatesBtn => 'Different days';

  @override
  String get editSessionMergeDatesBtn => 'Same day';

  @override
  String get editSessionEndTimeLabel => 'End time';

  @override
  String editSessionTimePreview(String range) {
    return 'Time range: $range';
  }

  @override
  String get editSessionInvalidDuration =>
      'Please enter a valid duration in minutes.';

  @override
  String get editSessionSaved => 'Session updated successfully.';

  @override
  String get quickSettingsTitle => 'Pomodoro settings';

  @override
  String get quickSettingsSubtitle => 'Block duration, breaks, and cycles';

  @override
  String get quickSettingsFocusTitle => 'Study session';

  @override
  String get quickSettingsFocusSub => 'Focus block';

  @override
  String get quickSettingsShortBreakTitle => 'Short break';

  @override
  String get quickSettingsShortBreakSub => 'Brief pause between blocks';

  @override
  String get quickSettingsLongBreakTitle => 'Long break';

  @override
  String get quickSettingsLongBreakSub => 'Recovery after a round';

  @override
  String get quickSettingsCyclesTitle => 'Cycles per round';

  @override
  String get quickSettingsCyclesSub => 'Blocks before long break';

  @override
  String get quickSettingsAutoBreaksTitle => 'Auto-start breaks';

  @override
  String get quickSettingsAutoBreaksSub => 'Move to break when block ends';

  @override
  String get quickSettingsAutoFocusTitle => 'Auto-start study';

  @override
  String get quickSettingsAutoFocusSub => 'Start next cycle after break';

  @override
  String get quickSettingsKeepAwakeTitle => 'Keep screen awake';

  @override
  String get quickSettingsKeepAwakeSub =>
      'Prevent screen lock while timer runs';

  @override
  String get selectActivityTitle => 'Change activity';

  @override
  String get selectActivityMidSessionHint =>
      'Accumulated time will be saved to the current activity and you will continue with the remaining minutes.';

  @override
  String get selectActivityIdleHint =>
      'Link your session to a specific deliverable or study freely by subject.';

  @override
  String get selectActivityNewActivity => 'New activity';

  @override
  String get selectActivityFreeGeneral => 'General free session (no subject)';

  @override
  String get selectActivityNoSubjectsTitle => 'No subjects yet';

  @override
  String get selectActivityNoSubjectsDesc =>
      'Create a subject to organize your study blocks by course.';

  @override
  String get selectActivityCreateSubject => 'Create subject';

  @override
  String selectActivityUpcomingStarts(String date) {
    return 'Next term · Starts $date';
  }

  @override
  String selectActivityPendingCount(int count) {
    return '$count remaining';
  }

  @override
  String get selectActivityNoPending => 'None remaining';

  @override
  String selectActivityContinuingIn(String title) {
    return 'Continuing in: $title';
  }

  @override
  String selectActivityCreatedLinked(String title) {
    return 'Activity created and linked: $title';
  }

  @override
  String selectActivityFreeSubject(String subject) {
    return 'Free study in $subject';
  }

  @override
  String get selectActivityGeneralOption =>
      'General without specific deliverable';

  @override
  String get selectActivitySearchHint => 'Search activity or subject...';

  @override
  String get selectActivityFilterAll => 'All';

  @override
  String get selectActivityFilterPending => 'Pending';

  @override
  String get selectActivityFilterGeneral => 'Free study';

  @override
  String get selectActivitySectionDueSoon => 'Due soon';

  @override
  String get selectActivitySectionSubjects => 'By subject';

  @override
  String get selectActivitySectionActivities => 'Pending activities';

  @override
  String get selectActivityStudySubjectBtn => 'Press here to free study';

  @override
  String get selectActivityOverdueShort => 'Overdue';

  @override
  String get selectActivityNoSearchResultsTitle => 'No matching activities';

  @override
  String get selectActivityNoSearchResultsDesc =>
      'Try another search term or clear the filter.';

  @override
  String selectActivityProgressSummary(String studied, String target) {
    return '$studied / $target';
  }

  @override
  String selectActivityDedicatedSummary(String studied) {
    return '$studied studied';
  }

  @override
  String get studiesNewSubject => 'New subject';

  @override
  String get studiesNewActivity => 'New activity';

  @override
  String studiesActiveSubjectsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'active subjects',
      one: 'active subject',
    );
    return '$count $_temp0';
  }

  @override
  String studiesPendingActivitiesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pending activities',
      one: 'pending activity',
    );
    return '$count $_temp0';
  }

  @override
  String get studiesTabSubjects => 'Subjects';

  @override
  String get studiesTabActivities => 'Activities';

  @override
  String get studiesSearchSubjectsHint => 'Search by name or code...';

  @override
  String get studiesSearchEventsHint => 'Search exam, project, or homework...';

  @override
  String get studiesClearSearch => 'Clear search';

  @override
  String studiesFilterAllSubjects(int count) {
    return 'All ($count)';
  }

  @override
  String studiesFilterActive(int count) {
    return 'Active ($count)';
  }

  @override
  String studiesFilterWithEvents(int count) {
    return 'With deliverables ($count)';
  }

  @override
  String studiesFilterUpcoming(int count) {
    return 'Upcoming ($count)';
  }

  @override
  String studiesFilterExpired(int count) {
    return 'Ended unresolved ($count)';
  }

  @override
  String studiesFilterPassed(int count) {
    return 'Passed ($count)';
  }

  @override
  String studiesFilterArchived(int count) {
    return 'Inactive ($count)';
  }

  @override
  String studiesFilterAllEvents(int count) {
    return 'All ($count)';
  }

  @override
  String studiesFilterExams(int count) {
    return 'Exams ($count)';
  }

  @override
  String studiesFilterAssignments(int count) {
    return 'Assignments ($count)';
  }

  @override
  String studiesFilterHomework(int count) {
    return 'Homework ($count)';
  }

  @override
  String get studiesEmptyTitle => 'No subjects yet';

  @override
  String get studiesEmptyDesc =>
      'Add your term subjects to organize deliverables and track your weekly consistency.';

  @override
  String get studiesCreateFirstSubject => 'Create first subject';

  @override
  String get studiesNoFilterResultsTitle => 'No results for this filter';

  @override
  String studiesNoSearchMatchDesc(String query) {
    return 'We couldn\'t find subjects matching \"$query\".';
  }

  @override
  String get studiesNoCategoryItemsDesc =>
      'No subjects in this category right now.';

  @override
  String get studiesShowAllActive => 'Show all active';

  @override
  String get studiesNoSearchActiveTitle => 'No matches in active';

  @override
  String get studiesNoActiveTitle => 'No active subjects';

  @override
  String get studiesNoSearchActiveDesc =>
      'Try another term or clear the search.';

  @override
  String get studiesNoActiveDesc =>
      'Create a new subject for this term or reactivate one from the sections below.';

  @override
  String get studiesSectionActive => 'Active';

  @override
  String get studiesSectionExpired => 'Ended unresolved';

  @override
  String get studiesSectionPaused => 'Inactive';

  @override
  String get studiesSectionPassed => 'Passed';

  @override
  String get studiesSectionUpcoming => 'Upcoming';

  @override
  String get studiesNoPaused => 'No paused subjects.';

  @override
  String get studiesNoPassed =>
      'You haven\'t marked any subjects as passed yet.';

  @override
  String studiesEndedOn(String date) {
    return 'Ended on $date';
  }

  @override
  String get studiesPeriodEnded => 'Period ended';

  @override
  String get studiesResolve => 'Resolve';

  @override
  String get studiesResolveCourse => 'Resolve term';

  @override
  String get studiesReactivate => 'Reactivate';

  @override
  String studiesReactivatedSnackbar(String name) {
    return '$name reactivated';
  }

  @override
  String studiesReactivatedActiveSnackbar(String name) {
    return '$name reactivated in active term';
  }

  @override
  String studiesWeeklyGoalLine(String done, String target) {
    return 'Weekly goal: $done / $target';
  }

  @override
  String studiesLastStudied(String date) {
    return 'Last studied: $date';
  }

  @override
  String studiesStartsOn(String date) {
    return 'Starts $date';
  }

  @override
  String studiesPendingDeliverables(int count) {
    return '$count pending';
  }

  @override
  String studiesExamChip(String date) {
    return 'Exam: $date';
  }

  @override
  String get studiesAllCaughtUpChip => 'All caught up';

  @override
  String get studiesModalityAnnual => 'Annual';

  @override
  String get studiesModalitySemester => 'Semester';

  @override
  String get studiesStatusPassed => 'Passed';

  @override
  String get studiesStatusPaused => 'Inactive';

  @override
  String get subjectStatusActiveShort => 'Active';

  @override
  String get subjectStatusFamilyUpcoming => 'Upcoming';

  @override
  String get subjectStatusSheetTitle => 'Subject status';

  @override
  String get subjectStatusSheetAutoNote =>
      'Upcoming and Ended states are set automatically from the subject\'s start and end dates.';

  @override
  String get subjectStatusDescActive =>
      'Included in Pomodoro sessions, calendar deliverables, and study reminders.';

  @override
  String get subjectStatusDescUpcoming =>
      'Scheduled for a future term. Activates automatically on its start date.';

  @override
  String get subjectStatusDescEnded =>
      'Its term end date has passed. Review whether it continues, was passed, or becomes inactive.';

  @override
  String get subjectStatusDescInactive =>
      'On hold and hidden from Pomodoro, active lists, and reminders. History is preserved.';

  @override
  String get subjectStatusDescPassed =>
      'Completed subject kept as read-only study history and statistics.';

  @override
  String get subjectStatusActionSetActive => 'Set as active';

  @override
  String get subjectStatusActionEditDates => 'Edit term dates';

  @override
  String get subjectStatusActionResolve => 'Resolve ended term';

  @override
  String studiesCaptionUpcoming(String date, int days) {
    return 'Starts $date · in $days d';
  }

  @override
  String get studiesCaptionInactive =>
      'Hidden from active lists · reactivate anytime';

  @override
  String get studiesCaptionPassed => 'Completed · kept as read-only history';

  @override
  String get studiesStatusUpcoming => 'Next term';

  @override
  String get studiesStatusNextYear => 'Next year';

  @override
  String studiesStatusInYears(int years) {
    return 'In $years years';
  }

  @override
  String get studiesStatusEnded => 'Ended';

  @override
  String studiesPomosShort(int count) {
    return '$count pomos';
  }

  @override
  String studiesPomosFull(int count) {
    return '$count pomodoros';
  }

  @override
  String get studiesEventsNeedSubjectDesc =>
      'First create or activate a subject to add exams, projects, or homework.';

  @override
  String get studiesNoFilteredEventsTitle => 'No activities in this filter';

  @override
  String get studiesNoPendingEventsTitle => 'No pending activities';

  @override
  String get studiesNoFilteredEventsDesc =>
      'Clear active filters to see all your deliverables and exams.';

  @override
  String get studiesNoPendingEventsDesc =>
      'Add an exam, project, or deliverable to plan your preparation.';

  @override
  String get studiesClearFilters => 'Clear filters';

  @override
  String get subjectDetailDeleteTitle => 'Delete subject?';

  @override
  String subjectDetailDeleteBody(String name) {
    return '\"$name\" and its associated activities will be deleted. Completed study sessions will be kept in your general history.';
  }

  @override
  String get subjectDetailFallbackTitle => 'Subject';

  @override
  String get subjectDetailNotAvailable => 'Subject not available';

  @override
  String get subjectDetailNoLongerExists => 'This subject no longer exists.';

  @override
  String get subjectDetailBackToStudies => 'Back to Studies';

  @override
  String get subjectDetailEditTooltip => 'Edit subject';

  @override
  String get subjectDetailMoreOptions => 'More options';

  @override
  String subjectDetailMarkedPassed(String name) {
    return 'You marked $name as passed';
  }

  @override
  String get subjectDetailArchived => 'Subject deactivated';

  @override
  String get subjectDetailUnmarkPassed => 'Unmark passed';

  @override
  String get subjectDetailMarkPassed => 'Mark as passed';

  @override
  String get subjectDetailUnarchive => 'Reactivate';

  @override
  String get subjectDetailArchive => 'Deactivate';

  @override
  String get subjectDetailDeleteSubject => 'Delete subject';

  @override
  String subjectDetailEndsOn(String date) {
    return 'Ends: $date';
  }

  @override
  String subjectDetailStartsOn(String date) {
    return 'Starts: $date';
  }

  @override
  String subjectDetailLastLabel(String date) {
    return 'Last: $date';
  }

  @override
  String get subjectDetailNoSessionsYet => 'No sessions yet';

  @override
  String get subjectDetailStatusUpcoming => 'Next period';

  @override
  String get subjectDetailStatusExpired => 'Period ended';

  @override
  String get subjectDetailStatusActive => 'Active course';

  @override
  String get subjectDetailCardDedicated => 'DEDICATED';

  @override
  String subjectDetailWeekGoalSub(String done, String target) {
    return '$done / $target wk.';
  }

  @override
  String subjectDetailTotalSessionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'total sessions',
      one: 'total session',
    );
    return '$count $_temp0';
  }

  @override
  String get subjectDetailCardPomodoros => 'POMODOROS';

  @override
  String get subjectDetailCardPending => 'PENDING';

  @override
  String subjectDetailActivityCountSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'activities',
      one: 'activity',
    );
    return '$_temp0';
  }

  @override
  String get subjectDetailCardCompleted => 'COMPLETED';

  @override
  String get subjectDetailNoActivitiesSub => 'no activities';

  @override
  String subjectDetailOfDeliverablesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'deliverables',
      one: 'deliverable',
    );
    return 'of $count $_temp0';
  }

  @override
  String subjectDetailStudyCta(String name, int minutes) {
    return 'Study $name ($minutes min)';
  }

  @override
  String get subjectDetailNextExamBadge => 'NEXT EXAM';

  @override
  String subjectDetailAcademicWeight(int weight) {
    return 'Weight $weight%';
  }

  @override
  String get subjectDetailAccumulatedPrep => 'Accumulated preparation';

  @override
  String get subjectDetailTabHistory => 'History';

  @override
  String get subjectDetailReadOnlyPassedTitle =>
      'Passed subject · View-only mode';

  @override
  String get subjectDetailReadOnlyPassedSub =>
      'You can review your statistics, completed deliverables, and session history.';

  @override
  String get subjectDetailReadOnlyPausedTitle =>
      'Inactive subject · View-only mode';

  @override
  String get subjectDetailReadOnlyPausedSub =>
      'Hidden from new activities, reminders, and Pomodoro sessions while inactive.';

  @override
  String get subjectDetailReadOnlyUpcomingTitle =>
      'Pending start · View-only mode';

  @override
  String get subjectDetailReadOnlyUpcomingSub =>
      'It will activate automatically when its term begins.';

  @override
  String get subjectDetailReadOnlyExpiredTitle =>
      'Period ended · View-only mode';

  @override
  String get subjectDetailReadOnlyExpiredSub =>
      'Review your accumulated summary or resolve the course status.';

  @override
  String get subjectDetailReactivateActive => 'Reactivate in active course';

  @override
  String get subjectDetailNoRecordedActivities => 'No activities recorded';

  @override
  String subjectDetailCreateActivityHint(String name) {
    return 'Create an exam, project, or deliverable to track your preparation in $name.';
  }

  @override
  String get subjectDetailNoActivitiesInSubject =>
      'No activities were recorded in this subject.';

  @override
  String subjectDetailCompletedActivitiesCount(int count) {
    return 'Completed activities ($count)';
  }

  @override
  String subjectDetailUncompletedCount(int count) {
    return 'Incomplete ($count)';
  }

  @override
  String get subjectDetailAddActivityBtn => 'Add activity';

  @override
  String subjectDetailCompletedGroupCount(int count) {
    return 'Completed ($count)';
  }

  @override
  String get subjectDetailNoHistoryTitle => 'No sessions yet';

  @override
  String get subjectDetailNoHistoryDesc =>
      'Completed study blocks for this subject will appear here.';

  @override
  String get subjectDetailGeneralStudy => 'General study';

  @override
  String get createSubjectEditTitle => 'Edit subject';

  @override
  String get createSubjectNewTitle => 'New subject';

  @override
  String get createSubjectPreviewTitle => 'Subject preview';

  @override
  String createSubjectPreviewWithGoal(
    String duration,
    int pomos,
    String modality,
  ) {
    return '$duration/wk (~$pomos pomos) · $modality';
  }

  @override
  String get createSubjectAnnualModality => 'Annual mode';

  @override
  String get createSubjectSemesterModality => 'Semester mode';

  @override
  String get createSubjectIdentitySection => 'Academic identity';

  @override
  String get createSubjectNameLabel => 'Subject name';

  @override
  String get createSubjectNameHint => 'e.g. Quantum Physics';

  @override
  String get createSubjectCodeLabel => 'Code or abbreviation (optional)';

  @override
  String get createSubjectCodeHint => 'e.g. PHY-201';

  @override
  String get createSubjectIconLabel => 'Representative icon';

  @override
  String get createSubjectColorLabel => 'Identification color';

  @override
  String get createSubjectColorSemantic => 'Subject color';

  @override
  String get createSubjectPlanningGoalsSection => 'Planning and goals';

  @override
  String get createSubjectTermSection => 'Academic period';

  @override
  String get createSubjectWeeklyGoal => 'Weekly goal';

  @override
  String createSubjectEstPomos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'estimated pomodoros',
      one: 'estimated pomodoro',
    );
    return '~$count $_temp0';
  }

  @override
  String get createSubjectTermDuration => 'Period duration';

  @override
  String get createSubjectStartDate => 'Start date';

  @override
  String get createSubjectEndDate => 'End date';

  @override
  String get createSubjectWeeklyResetInfo =>
      'Your weekly progress resets every week to help you maintain a steady pace.';

  @override
  String get createSubjectNameRequired => 'Enter the subject name';

  @override
  String get createSubjectDateOrderError =>
      'Start date must be before or equal to end date';

  @override
  String get createSubjectSaveBtn => 'Save subject';

  @override
  String get iconMath => 'Mathematics';

  @override
  String get iconReading => 'Reading';

  @override
  String get iconCode => 'Programming';

  @override
  String get iconChemistry => 'Chemistry';

  @override
  String get iconWriting => 'Writing';

  @override
  String get iconPsychology => 'Psychology';

  @override
  String get iconAcademic => 'Academic';

  @override
  String get iconCalculus => 'Calculus';

  @override
  String get iconDesign => 'Design';

  @override
  String get iconMusic => 'Music';

  @override
  String get iconLanguages => 'Languages';

  @override
  String get iconLaw => 'Law';

  @override
  String get iconHealth => 'Health';

  @override
  String get iconGeography => 'Geography';

  @override
  String get iconEconomics => 'Economics';

  @override
  String get iconBiology => 'Biology';

  @override
  String get iconComputing => 'Computing';

  @override
  String get iconPhysics => 'Physics';

  @override
  String get iconEngineering => 'Engineering';

  @override
  String get iconSports => 'Sports';

  @override
  String get iconHistory => 'History';

  @override
  String get iconAudiovisual => 'Audiovisual';

  @override
  String get iconSystems => 'Systems';

  @override
  String get iconAstronomy => 'Astronomy';

  @override
  String get iconNetworks => 'Networks';

  @override
  String get iconElectronics => 'Electronics';

  @override
  String get iconPhilosophy => 'Philosophy';

  @override
  String get iconEcology => 'Ecology';

  @override
  String get iconPerformingArts => 'Performing Arts';

  @override
  String closureAppliedSnackbar(int passed, int continues, int archived) {
    return 'Closure applied: $passed passed, $continues continuing, $archived archived.';
  }

  @override
  String get closureExpiredTitle => 'End of academic period';

  @override
  String get closureManualTitle => 'End-of-term closure';

  @override
  String closureExpiredBannerTitle(int count) {
    return '$count subjects have reached their end date';
  }

  @override
  String closureManualBannerTitle(int count) {
    return 'Subject classification ($count active)';
  }

  @override
  String get closureExpiredBannerSub =>
      'Choose whether each ended subject continues, is passed, or is set to inactive.';

  @override
  String get closureManualBannerSub =>
      'Choose whether each active subject continues, is passed, or is set to inactive.';

  @override
  String closureEndedLabel(String date) {
    return 'Ended: $date';
  }

  @override
  String get closureDecisionPassed => 'Passed';

  @override
  String get closureResultLabel => 'Result:';

  @override
  String get closureDecisionContinues => 'Continues';

  @override
  String get closureDecisionNoContinues => 'Ends';

  @override
  String get closurePassedInfo =>
      'Stats and history remain available in Studies.';

  @override
  String get closureArchiveInfo => 'Can be restored anytime in Studies.';

  @override
  String closureNextTermRange(String start, String end) {
    return 'Next term: $start – $end';
  }

  @override
  String closureInactiveUntil(String date) {
    return 'Inactive until $date';
  }

  @override
  String closureConfirmBtn(int count) {
    return 'Confirm Classification ($count)';
  }

  @override
  String get closureEmptyExpiredDesc =>
      'There are no subjects whose end date has expired.';

  @override
  String get closureEmptyManualDesc =>
      'You have no active subjects pending closure.';

  @override
  String get closureTabSubjects => 'Subjects';

  @override
  String get closureTabStats => 'Term stats';

  @override
  String get closureStatsTitle => 'Term summary';

  @override
  String closureStatsPassedChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passed',
      one: '1 passed',
    );
    return '$_temp0';
  }

  @override
  String closureStatsContinuesChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count continue',
      one: '1 continues',
    );
    return '$_temp0';
  }

  @override
  String closureStatsInactiveChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inactive',
      one: '1 inactive',
    );
    return '$_temp0';
  }

  @override
  String get closureStatsTotalTime => 'Study time';

  @override
  String get closureStatsSessions => 'Focus sessions';

  @override
  String get closureStatsActiveDays => 'Active days';

  @override
  String closureStatsAvgPerDay(String duration) {
    return '$duration / day';
  }

  @override
  String get closureStatsActivities => 'Completed activities';

  @override
  String get closureStatsBySubject => 'By subject';

  @override
  String get closureStatsByActivityType => 'By activity type';

  @override
  String closureStatsMoreSubjects(int count) {
    return '+$count more subjects';
  }

  @override
  String get closureShareStatsBtn => 'Share stats image';

  @override
  String closureShareStatsText(String duration) {
    return 'My term summary on Have to Study ($duration studied)';
  }

  @override
  String get closureShareStatsError => 'Could not generate stats image.';

  @override
  String get calendarHeaderSubtitle => 'Academic calendar';

  @override
  String get calendarAddOnDayTooltip => 'Add activity on selected day';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String calendarTodayChip(int day) {
    return 'Today ($day)';
  }

  @override
  String calendarPendingBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pending',
      one: 'pending',
    );
    return '$count $_temp0';
  }

  @override
  String calendarCompletedBadge(int count) {
    return '$count completed';
  }

  @override
  String get calendarClearDayTitle => 'Clear day';

  @override
  String get calendarClearDayDesc =>
      'There are no deliverables or exams scheduled for this date.';

  @override
  String get calendarNeedSubjectDesc =>
      'Create or activate a subject in Studies to schedule deliverables and exams on the calendar.';

  @override
  String get calendarAddOnThisDay => 'Add activity this day';

  @override
  String get createEventInactiveTitle => 'Subject inactive';

  @override
  String get createEventNeedSubjectTitle => 'You need an active subject';

  @override
  String get createEventInactiveDesc =>
      'You can only edit activities belonging to active subjects.';

  @override
  String get createEventNeedSubjectDesc =>
      'Create or reactivate at least one subject in Studies before adding exams, deliverables, or homework.';

  @override
  String get createEventEditTitle => 'Edit activity';

  @override
  String get createEventNewTitle => 'New activity';

  @override
  String get createEventTypeLabel => 'Activity type';

  @override
  String get createEventSubjectLabel => 'Linked subject';

  @override
  String get createEventCreateSubjectFirst =>
      'Create an active subject first to link this activity.';

  @override
  String get createEventTitleLabel => 'Activity title';

  @override
  String get createEventTitleHint => 'e.g. Calculus Midterm Exam';

  @override
  String get createEventNotesLabel => 'Syllabus or key notes (optional)';

  @override
  String get createEventNotesHint =>
      'Included topics, room, or allowed materials...';

  @override
  String get createEventDueDateLabel => 'Due date';

  @override
  String get createEventDueTimeLabel => 'Due time';

  @override
  String get createEventStudyGoal => 'Study goal';

  @override
  String get createEventNoStudyGoalSub => 'No study time goal';

  @override
  String createEventEstPomos(String count) {
    return '~$count estimated pomodoros';
  }

  @override
  String get createEventWeightLabel => 'Final grade weight (optional)';

  @override
  String get createEventPriorityActiveSub =>
      'You will receive a reminder before the deadline';

  @override
  String get createEventPriorityInactiveSub =>
      'Enable to receive an advance reminder';

  @override
  String get createEventTitleRequired => 'Enter a title for the activity';

  @override
  String get createEventSubjectRequired =>
      'Create a subject before saving an activity.';

  @override
  String get createEventSaveBtn => 'Save activity';

  @override
  String get eventCardDueToday => 'Due today';

  @override
  String get eventCardNoSessions => 'No sessions';

  @override
  String eventCardPercentPrepared(int percent) {
    return '$percent% prepared';
  }

  @override
  String eventCardPercentShort(int percent) {
    return '$percent% prep.';
  }

  @override
  String eventCardTargetAchieved(String duration) {
    return '$duration achieved';
  }

  @override
  String eventCardReopenLabel(String title) {
    return 'Reopen activity $title';
  }

  @override
  String eventCardCompleteLabel(String title) {
    return 'Mark activity $title as completed';
  }

  @override
  String get eventCardMarkPendingTooltip => 'Mark as pending';

  @override
  String get eventCardMarkCompletedTooltip => 'Mark as completed';

  @override
  String get eventCardCollapseDetails => 'Collapse details';

  @override
  String get eventCardViewDetails => 'View details';

  @override
  String eventCardGradeWeight(int weight) {
    return '$weight% of grade';
  }

  @override
  String get eventCardPrepProgress => 'Preparation progress';

  @override
  String eventCardPercentCompleted(int percent) {
    return '$percent% completed';
  }

  @override
  String eventCardCompletedOnDate(String date) {
    return 'Completed $date';
  }

  @override
  String get eventCardLastDay => 'Last studied';

  @override
  String get eventCardStudied => 'Dedicated';

  @override
  String get eventCardRemaining => 'Remaining';

  @override
  String get eventCardGoalAchieved => 'Goal achieved';

  @override
  String get eventCardToComplete => 'Remaining';

  @override
  String get eventCardProgressTitle => 'Progress';

  @override
  String get eventCardGoalTitle => 'Goal';

  @override
  String eventCardSessionsCount(int count) {
    return '$count sessions';
  }

  @override
  String get eventCardDeleteTooltip => 'Delete activity';

  @override
  String get eventCardDeleteTitle => 'Delete activity?';

  @override
  String eventCardDeleteBody(String title) {
    return '\"$title\" will be deleted. Already completed study sessions will remain in your history.';
  }

  @override
  String get eventCardStudyBtn => 'Study';

  @override
  String eventUndoReopened(String title) {
    return 'Activity \"$title\" reopened';
  }

  @override
  String eventUndoCompleted(String title) {
    return 'Activity \"$title\" completed';
  }

  @override
  String get statsHeaderRelative => 'Relative statistics (%)';

  @override
  String get statsHeaderDefault => 'Performance and consistency';

  @override
  String get statsTabWeek => 'Week';

  @override
  String get statsTabMonth => 'Month';

  @override
  String get statsTabGlobal => 'All-time';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsLastWeek => 'Last week';

  @override
  String statsWeekOf(String range) {
    return 'Week of $range';
  }

  @override
  String statsWeekShort(String range, int year) {
    return 'Wk. $range $year';
  }

  @override
  String get statsCurrentMonth => 'Current month';

  @override
  String get statsPrevWeekAction => 'Previous week';

  @override
  String get statsNextWeekAction => 'Next week';

  @override
  String get statsBackToThisWeek => 'Back to this week';

  @override
  String get statsBackToThisMonth => 'Back to this month';

  @override
  String statsUpToDayPrev(String day) {
    return 'up to prev $day';
  }

  @override
  String get statsPrevWeekAbbr => 'prev wk.';

  @override
  String statsUpToMonthDay(int day, String month) {
    return 'up to $day $month';
  }

  @override
  String statsPrevMonthAbbr(String month) {
    return 'prev $month';
  }

  @override
  String get statsNoTimeRecorded => 'No time recorded';

  @override
  String get statsNoTimeThisMonth => 'No time this month';

  @override
  String statsEqualPeriod(String suffix) {
    return 'Same ($suffix)';
  }

  @override
  String statsAccumulatedSessions(int count) {
    return '$count accumulated sessions';
  }

  @override
  String statsWeeklyGoalCycles(int count) {
    return 'Weekly goal: $count cycles';
  }

  @override
  String statsMonthlyGoalCycles(int count) {
    return 'Monthly goal: $count cycles';
  }

  @override
  String statsAvgMinsPerCycle(int minutes) {
    return 'Average: $minutes min / cycle';
  }

  @override
  String get statsNoCompletedCycles => 'No completed cycles';

  @override
  String statsDaysInGoal(int done, int target) {
    return '$done of $target days on goal';
  }

  @override
  String get statsNoSessionsInPeriod => 'No sessions in this period';

  @override
  String statsDailyGoalMetSubtitle(int hours) {
    return 'Daily ${hours}h goal reached';
  }

  @override
  String get statsCardTotalTime => 'TOTAL TIME';

  @override
  String get statsCardCompletedCycles => 'COMPLETED CYCLES';

  @override
  String get statsCardDailyAverage => 'DAILY AVERAGE';

  @override
  String statsDailyGoalSubtitle(int hours) {
    return 'Daily goal: ${hours}h';
  }

  @override
  String get statsCardDaysOnGoal => 'DAYS ON GOAL';

  @override
  String get statsCardEfficiency => 'EFFICIENCY';

  @override
  String get statsCardCompliance => 'COMPLIANCE';

  @override
  String get statsCardVariation => 'VARIATION';

  @override
  String statsDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$count $_temp0';
  }

  @override
  String get statsZoneMorning => 'Morning';

  @override
  String get statsZoneAfternoon => 'Afternoon';

  @override
  String get statsZoneEvening => 'Evening';

  @override
  String get statsProductiveSlotTitle => 'Most productive time slot';

  @override
  String statsProductiveSlotPct(int percent, String slot) {
    return 'You concentrated $percent% of your study in the $slot.';
  }

  @override
  String statsProductiveSlotHours(String hours, int percent) {
    return '$hours · You concentrated $percent% of your study time in this slot.';
  }

  @override
  String statsDailyGoalLineCaption(int hours) {
    return 'DAILY GOAL LINE: ${hours}H';
  }

  @override
  String get statsThisWeekPaceTitle => 'This week\'s pace';

  @override
  String get statsThatWeekPaceTitle => 'That week\'s pace';

  @override
  String statsWeeklyGoalCaption(int hours) {
    return 'Daily goal set at ${hours}h';
  }

  @override
  String statsGoalFraction(int done, int target) {
    return 'Goal $done/$target';
  }

  @override
  String get statsPctDailyTitle => 'Daily breakdown';

  @override
  String get statsPctDailySub =>
      'How 100% of your week is split across each day';

  @override
  String get statsPctWeekChip => '100% wk.';

  @override
  String statsWeeklyTargetCaption(int days, int hours) {
    return 'WEEKLY GOAL (${days}D): ${hours}H';
  }

  @override
  String get statsThisMonthPaceTitle => 'This month\'s pace';

  @override
  String statsMonthPaceTitle(String month) {
    return 'Pace in $month';
  }

  @override
  String statsMonthWeeklySub(String month, int year) {
    return 'Weekly evolution in $month $year';
  }

  @override
  String statsMonthGoalChip(int done) {
    return 'Goal $done/4 wks.';
  }

  @override
  String get statsPctMonthTitle => 'Weekly breakdown';

  @override
  String get statsPctThisMonthSub => 'How 100% of this month is split by week';

  @override
  String statsPctMonthSub(String month) {
    return 'How 100% of $month is split by week';
  }

  @override
  String get statsPctMonthChip => '100% mo.';

  @override
  String get statsGlobalChartTitle => 'Monthly evolution (last 10 mo.)';

  @override
  String get statsGlobalChartSub => 'Time spent in each of the last 10 months';

  @override
  String statsGlobalActiveChip(int count) {
    return '$count/10 active';
  }

  @override
  String get statsPctGlobalTitle => 'Monthly breakdown (last 10 mo.)';

  @override
  String get statsPctGlobalSub => 'How 100% is split across the last 10 months';

  @override
  String get statsPctGlobalChip => '100% (10m)';

  @override
  String get statsDistributionTitle => 'Distribution by subject';

  @override
  String get statsDistributionPctSub => 'Share of 100% divided by subject';

  @override
  String get statsDistributionHoursSub =>
      'Accumulated time per subject in the period';

  @override
  String get statsActivityTypeDistributionTitle =>
      'Distribution by activity type';

  @override
  String get statsActivityTypeDistributionPctSub =>
      'Share of 100% divided by activity type';

  @override
  String get statsActivityTypeDistributionHoursSub =>
      'Accumulated time per activity type in the period';

  @override
  String get statsNoLinkedActivity => 'General study (no activity)';

  @override
  String get statsDeletedActivity => 'Deleted activity';

  @override
  String get statsEmptyPeriodTitle => 'No activity in this period';

  @override
  String get statsEmptyPastDesc =>
      'No study sessions were recorded in this period.';

  @override
  String get statsEmptyCurrentDesc =>
      'Complete study sessions to view the breakdown by subject.';

  @override
  String get statsEmptyNoSubjectsDesc =>
      'Create or activate a subject to start recording study sessions.';

  @override
  String get statsStartStudySession => 'Start study session';

  @override
  String get statsFreeUnassigned => 'Free sessions (no subject)';

  @override
  String get statsDeletedSubject => 'Deleted subject';

  @override
  String get statsRelCompTitle => 'Relative comparison';

  @override
  String get statsRelNoHistory => 'No relative history to compare yet.';

  @override
  String get statsRelNoGlobal => 'No all-time activity';

  @override
  String get statsRelFirstWeekBadge => '1st wk.';

  @override
  String get statsRelFirstWeekHeadline =>
      'This is your first recorded week; keep building your weekly average.';

  @override
  String get statsRelBuildingAvg => 'Building average';

  @override
  String statsRelAheadAvgHeadline(String day) {
    return 'This week (up to $day) you are ahead of your previous weekly average.';
  }

  @override
  String statsRelAheadAvgSub(String day) {
    return 'Ahead of avg ($day)';
  }

  @override
  String statsRelNoPriorUpToDay(String day) {
    return 'No activity in previous weeks up to $day.';
  }

  @override
  String get statsRelNoPriorRef => 'No prior reference';

  @override
  String statsRelSteadyAvgHeadline(String day) {
    return 'This week (up to $day) you are right around your weekly average.';
  }

  @override
  String statsRelSteadyAvgSub(String day) {
    return 'Steady pace (up to $day)';
  }

  @override
  String statsRelMoreAvgHeadline(String day, int percent) {
    return 'This week (up to $day) you have studied $percent% more than your weekly average.';
  }

  @override
  String statsRelMoreAvgSub(int percent, String day) {
    return '+$percent% vs avg (up to $day)';
  }

  @override
  String statsRelLessAvgHeadline(String day, int percent) {
    return 'This week (up to $day) you have studied $percent% less than your weekly average.';
  }

  @override
  String statsRelLessAvgSub(int percent, String day) {
    return '$percent% vs avg (up to $day)';
  }

  @override
  String get statsRelPrevWeekLabel => 'the previous week';

  @override
  String get statsRelPrevMonthLabel => 'the previous month';

  @override
  String statsRelNoDataHeadline(String period) {
    return 'No activity recorded yet to compare with $period.';
  }

  @override
  String get statsRelNoPriorData => 'No prior data';

  @override
  String statsRelNewPaceHeadline(String period) {
    return 'You have studied more than $period, setting a new pace.';
  }

  @override
  String statsRelSurpassingSub(String label) {
    return 'Ahead of $label';
  }

  @override
  String statsRelNoSessionsVsPeriod(String period) {
    return 'You haven\'t recorded any sessions yet compared to $period.';
  }

  @override
  String get statsRelPendingStart => 'Pending start';

  @override
  String statsRelSimilarHeadline(String period) {
    return 'You have studied almost the same as $period.';
  }

  @override
  String statsRelSimilarSub(String label) {
    return 'Similar ($label)';
  }

  @override
  String statsRelMorePeriodHeadline(int percent, String period) {
    return 'You have studied $percent% more than $period.';
  }

  @override
  String statsRelLessPeriodHeadline(int percent, String period) {
    return 'You have studied $percent% less than $period.';
  }

  @override
  String statsChartBarLabel(String label, String hours) {
    return '$label · ${hours}h';
  }

  @override
  String statsChartWeekTooltip(int week, String start, String end) {
    return 'Week $week ($start–$end)';
  }

  @override
  String statsChartWeekShort(int week) {
    return 'Week $week';
  }

  @override
  String get profileDefaultName => 'Student';

  @override
  String get profileTitle => 'Student profile';

  @override
  String get profileEditTooltip => 'Edit info';

  @override
  String get profileSectionPerformance => 'Academic Performance';

  @override
  String get profileAllTimeBadge => 'ALL-TIME';

  @override
  String profileSinceDate(String date) {
    return 'Since $date';
  }

  @override
  String get profileNoRecordsYet => 'No records yet';

  @override
  String get profileFocusCyclesTitle => 'FOCUS CYCLES';

  @override
  String get profileCompletedSessionsSub => 'Sessions completed';

  @override
  String get profileEvaluationsTitle => 'EVALUATIONS';

  @override
  String profileCompletedPctSub(int percent) {
    return '$percent% Completed';
  }

  @override
  String get profileStreakTitle => 'CONSISTENCY';

  @override
  String profileRecordSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Record: $count $_temp0';
  }

  @override
  String get profileNoActiveStreak => 'No active streak';

  @override
  String get profileActiveSubjectsSection => 'Active Subjects';

  @override
  String get profileDistributionSub => 'Time distribution by subject';

  @override
  String get profileManageBtn => 'Manage';

  @override
  String get profileNoActiveSubjectsTitle => 'No active subjects';

  @override
  String get profileNoActiveSubjectsDesc =>
      'Add or activate subjects to view their progress here.';

  @override
  String get profileViewSubjectsBtn => 'View subjects';

  @override
  String profileAccumulatedHours(int hours) {
    return '${hours}h accumulated';
  }

  @override
  String profileCyclesCount(int count) {
    return '$count cycles';
  }

  @override
  String get profileUpdatedSnackbar => 'Profile updated successfully';

  @override
  String get profileAvatarPickerTitle => 'Choose your student avatar';

  @override
  String get profileUseInitialsTitle => 'Use my initials';

  @override
  String profileUseInitialsSub(String initials) {
    return 'Show initials \"$initials\" on terracotta background';
  }

  @override
  String get profileAcademicAvatarsHeader => 'ACADEMIC AVATARS';

  @override
  String get profileCustomImageHeader => 'CUSTOM IMAGE (LOCAL)';

  @override
  String get profilePickDeviceImage => 'Select image from device';

  @override
  String get profileEditDialogTitle => 'Edit Student Profile';

  @override
  String get profileChangePhoto => 'Change profile photo';

  @override
  String get profileFullNameField => 'Full Name';

  @override
  String get profileDegreeField => 'Degree or Program';

  @override
  String avatarSemanticOpen(String name) {
    return 'Open student profile ($name)';
  }

  @override
  String avatarSemanticDefault(String name) {
    return 'Avatar of $name';
  }

  @override
  String avatarSemanticChange(String name) {
    return 'Change avatar of $name';
  }

  @override
  String avatarSemanticProfile(String name) {
    return 'Profile of $name';
  }

  @override
  String get avatarGrad => 'Teacher';

  @override
  String get avatarCode => 'Developer';

  @override
  String get avatarZen => 'Doctor';

  @override
  String get avatarBooks => 'Reader';

  @override
  String get avatarRocket => 'Engineer';

  @override
  String get avatarScience => 'Scientist';

  @override
  String get avatarCoffee => 'Chef';

  @override
  String get avatarMusic => 'Musician';

  @override
  String get avatarArt => 'Designer';

  @override
  String get avatarFire => 'Architect';

  @override
  String get avatarLaptop => 'Lawyer';

  @override
  String get avatarStar => 'Psychologist';

  @override
  String get settingsGoalsSection => 'Goals & Statistics';

  @override
  String get settingsDailyGoalTitle => 'Daily study goal';

  @override
  String get settingsDailyGoalSub =>
      'Daily target to measure your progress today';

  @override
  String get settingsWeeklyDaysTitle => 'Study days per week';

  @override
  String get settingsWeeklyDaysSub =>
      'Multiplies your daily goal to calculate global Statistics targets';

  @override
  String get settingsWeeklyRefPrefix => 'Weekly reference in Statistics: ';

  @override
  String settingsWeeklyRefValue(int hours) {
    return '$hours h/wk.';
  }

  @override
  String settingsWeeklyRefFormula(int dailyHours, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return ' ($dailyHours h × $days $_temp0)';
  }

  @override
  String get settingsSubjectWeeklyGoalTitle => 'Weekly goal per subject';

  @override
  String get settingsSubjectWeeklyGoalSub =>
      'Show and configure a weekly target on each subject';

  @override
  String get settingsPercentageStatsTitle => 'Percentage statistics';

  @override
  String get settingsPercentageStatsSub =>
      'Use relative comparisons and percentages in Home and Statistics without showing accumulated hours';

  @override
  String get settingsTimerSection => 'Focus Timer';

  @override
  String get settingsFocusSub => 'Deep concentration block';

  @override
  String get settingsShortBreakSub => 'Pause for hydration or stretching';

  @override
  String get settingsLongBreakSub => 'Deep recovery from mental fatigue';

  @override
  String get settingsCyclesSub => 'Sessions before long break';

  @override
  String get settingsAutoBreaksSub =>
      'Immediate transition without touching screen';

  @override
  String get settingsAutoFocusTitle => 'Auto-start next pomodoro';

  @override
  String get settingsAutoFocusSub => 'Keep a continuous study momentum';

  @override
  String get settingsKeepAwakeTitle => 'Prevent screen lock';

  @override
  String get settingsKeepAwakeSub =>
      'Keeps the timer dial visible during the cycle';

  @override
  String get settingsSoundsSection => 'Sounds & Notifications';

  @override
  String get settingsCompletionAlarm => 'Pomodoro end alarm';

  @override
  String get settingsBreakCompletionAlarm => 'Break end alarm';

  @override
  String get settingsTestSound => 'Test sound';

  @override
  String get settingsStopSound => 'Stop';

  @override
  String get settingsSoundZen => 'Zen bell';

  @override
  String get settingsSoundBowl => 'Chime';

  @override
  String get settingsSoundSoft => 'Soft tone';

  @override
  String get settingsSoundCustomBtn => 'Choose audio file';

  @override
  String settingsSoundCustomSelected(String name) {
    return 'Custom: $name';
  }

  @override
  String get settingsSoundTooLong =>
      'Audio file must be 30 seconds or shorter.';

  @override
  String get settingsSoundInvalid => 'Could not load the selected audio file.';

  @override
  String get settingsAudioTrimTitle => 'Select alarm segment';

  @override
  String settingsAudioTrimSubtitle(String name, String duration) {
    return 'Choose up to 30 seconds from \"$name\" ($duration).';
  }

  @override
  String get settingsAudioTrimStart => 'Start';

  @override
  String get settingsAudioTrimEnd => 'End';

  @override
  String settingsAudioTrimDuration(int seconds) {
    return 'Segment: ${seconds}s (max 30s)';
  }

  @override
  String get settingsAudioTrimLoop => 'Repeat segment';

  @override
  String get settingsAudioTrimPlay => 'Play';

  @override
  String get settingsAudioTrimPause => 'Pause';

  @override
  String get settingsAudioTrimSave => 'Use this segment';

  @override
  String get settingsLiveNotifTitle => 'Live notification during session';

  @override
  String get settingsLiveNotifSub =>
      'Shows the active task and timer pinned in the notification bar';

  @override
  String get settingsUnattendedTitle => 'Unattended subject alert';

  @override
  String get settingsUnattendedSub =>
      'Alert when days pass without sessions in an active subject';

  @override
  String get settingsPriorityNoticeTitle => 'Priority activity notice';

  @override
  String get settingsPriorityNoticeSub =>
      'Days in advance to notify priority activities';

  @override
  String get settingsAcademicSection => 'Academic & Term Closure';

  @override
  String get settingsCourseClosureTitle => 'End-of-Term Closure';

  @override
  String get settingsCourseClosureSub =>
      'Review and classify your subjects to decide which continue next term and which are passed or finished.';

  @override
  String get settingsBackupSection => 'Backups & Storage';

  @override
  String get settingsAutoBackupTitle => 'Periodic automatic backup';

  @override
  String settingsAutoBackupOnSub(int days) {
    return 'Every $days days an internal backup will be created';
  }

  @override
  String get settingsAutoBackupOffSub => 'Automatic backup disabled';

  @override
  String get settingsBackupFreqTitle => 'Backup frequency';

  @override
  String settingsLastBackupDate(String date) {
    return 'Last: $date';
  }

  @override
  String get settingsFirstBackupPending => 'First backup pending';

  @override
  String get settingsCreateLocalBackup => 'Create local backup';

  @override
  String get settingsSnapshotSaved => 'Snapshot saved on device';

  @override
  String settingsSnapshotSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count snapshots saved on device (max 5)',
      one: '1 snapshot saved on device (max 5)',
    );
    return '$_temp0';
  }

  @override
  String get settingsCreateLocalBackupSub =>
      'Create an internal restore point on your phone';

  @override
  String settingsLocalBackupCreated(String date) {
    return 'Local backup created ($date).';
  }

  @override
  String get autoBackupToastTitle => 'Automatic backup saved';

  @override
  String get autoBackupToastSubtitle =>
      'Your study data is safely backed up on this device.';

  @override
  String get settingsRestoreLocalTitle => 'Restore Local Backup';

  @override
  String settingsRestoreLocalBody(String date, String file) {
    return 'Data will be restored from the selected local backup:\n\n• Date: $date\n• File: $file\n\nDo you want to overwrite current data?';
  }

  @override
  String get settingsRestoreAction => 'Restore';

  @override
  String get settingsLocalRestoredSnackbar =>
      'Local backup restored successfully!';

  @override
  String get settingsRestoreLocalTile => 'Restore latest backup';

  @override
  String get settingsRestoreLocalSub =>
      'Restore the most recent snapshot saved in the app';

  @override
  String get settingsChooseBackupTile => 'Choose backup to restore';

  @override
  String settingsChooseBackupSub(int count) {
    return 'Select from your saved local backups ($count/5)';
  }

  @override
  String get settingsChooseBackupEmptySub => 'No local backups saved yet';

  @override
  String get settingsChooseBackupSheetTitle => 'Choose backup to restore';

  @override
  String get settingsChooseBackupSheetSubtitle =>
      'The 5 most recent local backups are kept';

  @override
  String get settingsLatestBackupBadge => 'Latest';

  @override
  String get settingsExportJsonTile => 'Export as JSON file (.json)';

  @override
  String get settingsExportJsonSub =>
      'Export subjects, tasks, and sessions in portable JSON format';

  @override
  String get settingsImportJsonTile => 'Import from JSON file (.json)';

  @override
  String get settingsImportJsonSub =>
      'Select a .json file from your explorer to load data';

  @override
  String get settingsImportDialogTitle => 'Import JSON File';

  @override
  String settingsFileLabel(String name) {
    return 'File: $name';
  }

  @override
  String get settingsDetectedContent => 'Detected content:';

  @override
  String settingsImportSubjectsCount(int count) {
    return '• $count subjects';
  }

  @override
  String settingsImportEventsCount(int count) {
    return '• $count activities';
  }

  @override
  String settingsImportSessionsCount(int count) {
    return '• $count study sessions';
  }

  @override
  String get settingsImportConfirmPrompt =>
      'Do you want to restore and import this data into the app?';

  @override
  String get settingsImportBtn => 'Import';

  @override
  String settingsImportedSnackbar(String file) {
    return 'Data imported successfully from $file!';
  }

  @override
  String get settingsDeleteAllTile => 'Delete all local data';

  @override
  String get settingsDeleteAllSub => 'Irreversible action on internal storage';

  @override
  String get settingsDeleteAllDialogTitle => 'Delete all local data?';

  @override
  String get settingsDeleteAllDialogBody =>
      'This will delete all subjects, tasks, study sessions, and settings from this device, returning the app to its initial welcome state.';

  @override
  String get settingsDeleteAllBtn => 'Delete All';

  @override
  String get settingsSystemPrefsSection => 'System Preferences';

  @override
  String get settingsThemeTitle => 'Visual appearance';

  @override
  String get settingsThemeSub => 'Designed with calm and high contrast';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSub => 'System language or manual selection';

  @override
  String get settingsTimeFormatTitle => 'Time format';

  @override
  String get settingsTimeFormatSub => 'Clock display style';

  @override
  String get settingsTime24h => '24 h';

  @override
  String get settingsTime12h => '12 h';

  @override
  String get settingsWeekStartTitle => 'Start of week';

  @override
  String get settingsWeekStartSub => 'Calendar and weekly metrics';

  @override
  String get settingsMonday => 'Monday';

  @override
  String get settingsSunday => 'Sunday';

  @override
  String get settingsResetDefaultsBtn => 'Reset default settings';

  @override
  String get settingsResetDefaultsTitle => 'Reset default settings?';

  @override
  String get settingsResetDefaultsBody =>
      'This will restore default Pomodoro values (25 min focus, 5 min short break, 15 min long break, 4 cycles per round), daily goal (3 h), sound, and system preferences.\n\nYour subjects, activities, and session history will remain intact.';

  @override
  String get settingsResetAction => 'Reset';

  @override
  String get settingsResetSnackbar => 'Settings restored to defaults.';

  @override
  String get settingsDiagnosticsSection => 'Diagnostics & Support';

  @override
  String get settingsNoErrorsTitle => 'No recorded errors';

  @override
  String get settingsNoErrorsSub =>
      'If an issue occurs, its code will appear here so you can send it to support.';

  @override
  String get settingsTapReportHint =>
      'Tap an entry to view or copy its support code';

  @override
  String get settingsClearBtn => 'Clear';

  @override
  String get settingsPrivacyTitle => 'Your data stays here';

  @override
  String get settingsPrivacyBadge => '100% local';

  @override
  String get settingsPrivacyBody =>
      'Your subjects, tasks, and sessions are stored only on this device, with no accounts or cloud. Before switching phones or uninstalling, export a backup first.';

  @override
  String get settingsDebugSection => 'Developer Tools (Debug)';

  @override
  String get settingsLoadDemoTitle => 'Load demo data';

  @override
  String get settingsLoadDemoSub =>
      'Populates sample subjects, deliverables, and sessions (saves a local backup first).';

  @override
  String get settingsLoadDemoLanguageBody =>
      'Choose the language for the sample data.';

  @override
  String get settingsDemoLoadedSnackbar => 'Demo data loaded.';

  @override
  String get settingsDebugAlertsTitle => 'Test alerts and notifications';

  @override
  String get settingsDebugAlertsDelayedSub =>
      'Schedules the real alarm 5 seconds ahead to test lock screen or background.';

  @override
  String get settingsDebugAlertsInstantSub =>
      'Fires the system notification immediately (and sound for timer alerts).';

  @override
  String get settingsDebugInstant => 'Instant';

  @override
  String get settingsDebugIn5s => 'In 5s (bg)';

  @override
  String settingsDebugScheduledToast(String label) {
    return '$label scheduled in 5s (you can lock the screen).';
  }

  @override
  String settingsDebugTriggeredToast(String label) {
    return 'Alert triggered: $label';
  }

  @override
  String get settingsDebugPomoFocusTitle => 'Pomodoro end (focus)';

  @override
  String settingsDebugPomoFocusSub(String sound, String subject) {
    return 'Notification and \"$sound\" alarm on $subject';
  }

  @override
  String get settingsDebugShortBreakTitle => 'Short break end';

  @override
  String get settingsDebugShortBreakSub =>
      'Short pause end alert and return to study';

  @override
  String get settingsDebugLongBreakTitle => 'Long break end';

  @override
  String get settingsDebugLongBreakSub =>
      'Alert after completing a full round of cycles';

  @override
  String get settingsDebugCountdownTitle => 'Real countdown at 5s from end';

  @override
  String get settingsDebugShortBreakCountdownTitle =>
      'Short break at 5s from end';

  @override
  String homeBlocksAverageSub(String duration) {
    return 'Avg. $duration per block';
  }

  @override
  String homeBlocksGlobalAverageSub(String duration) {
    return 'Global avg. $duration';
  }

  @override
  String get settingsDebugLongBreakCountdownTitle =>
      'Long break at 5s from end';

  @override
  String get settingsDebugBreakCountdownSub =>
      'Opens active session at 00:05 to test the break end transition';

  @override
  String get settingsDebugCountdownSub =>
      'Opens active session at 00:05 to test real transition without fake hours';

  @override
  String get settingsDebugUnattendedTitle =>
      'Unattended subject (with days without study)';

  @override
  String settingsDebugUnattendedSub(int days, String subject) {
    return 'Simulates more than $days days without studying $subject';
  }

  @override
  String get settingsDebugNoSessionTitle =>
      'Unattended subject (no first session)';

  @override
  String settingsDebugNoSessionSub(String subject) {
    return 'Variant when $subject has no recorded pomodoros yet';
  }

  @override
  String get settingsDebugPriorityTitle => 'Upcoming priority activity';

  @override
  String settingsDebugPrioritySub(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Reminder $days $_temp0 in advance';
  }

  @override
  String get settingsDebugClosureTitle => 'Term Closure (expired subject)';

  @override
  String get settingsDebugClosureSub =>
      'Opens the expired period resolution screen';

  @override
  String get settingsDebugErrorModalTitle => 'Diagnostic alert modal (HTS-*)';

  @override
  String get settingsDebugErrorModalSub =>
      'Previews support dialog without saving errors to history';

  @override
  String get settingsDebugGoalModalTitle => 'Completed activity modal';

  @override
  String get settingsDebugGoalModalSub =>
      'Previews the goal-achieved dialog without modifying activities';

  @override
  String get settingsDebugGoalModalSampleTitle => 'Problem Set 3';

  @override
  String get settingsDebugGoalModalSampleSubject => 'Calculus II';

  @override
  String get settingsDebugTimerJumpTitle => 'Set timer minute';

  @override
  String get settingsDebugTimerJumpSub =>
      'Jump Pomodoro (remaining) or Unbounded (elapsed) to any minute';

  @override
  String get settingsDebugTimerJumpMinutesLabel => 'Minutes';

  @override
  String get settingsDebugTimerJumpPomodoroHint =>
      'Sets remaining time on the current Pomodoro phase.';

  @override
  String get settingsDebugTimerJumpUnboundedHint =>
      'Sets elapsed time on the Unbounded stopwatch.';

  @override
  String get settingsDebugTimerJumpApplyBtn => 'Apply';

  @override
  String get settingsDebugAutoBackupToastTitle => 'Automatic backup top toast';

  @override
  String get settingsDebugAutoBackupToastSub =>
      'Previews the top backup toast without writing a backup file';

  @override
  String get notifChannelPomoName => 'Pomodoro Timer';

  @override
  String get notifChannelPomoDesc =>
      'Notifications and alerts when focus sessions and breaks finish';

  @override
  String get notifChannelOngoingName => 'Ongoing session';

  @override
  String get notifChannelOngoingDesc =>
      'Persistent notification with real-time progress of the active timer';

  @override
  String get notifChannelPriorityName => 'Priority Activities';

  @override
  String get notifChannelPriorityDesc =>
      'Advance alerts for priority activities';

  @override
  String get notifChannelUnattendedName => 'Unattended Subjects';

  @override
  String get notifChannelUnattendedDesc =>
      'Alerts for active subjects with days without study sessions';

  @override
  String get notifPomoFocusTitle => 'Pomodoro completed!';

  @override
  String notifPomoFocusBodyNamed(String subject) {
    return 'You completed your $subject session. Time for a break!';
  }

  @override
  String get notifPomoFocusBodyGeneric =>
      'Great job! You completed your study block. Take a break!';

  @override
  String get notifPomoShortBreakTitle => 'Break finished!';

  @override
  String get notifPomoShortBreakBody =>
      'Your short break is over. Ready to focus again?';

  @override
  String get notifPomoLongBreakTitle => 'Long break finished!';

  @override
  String get notifPomoLongBreakBody =>
      'You\'ve recharged your energy. Time to start a new focus round!';

  @override
  String notifPriorityBody(String subject, String date, String days) {
    return '$subject activity due on $date ($days notice). Don\'t leave it for the last minute!';
  }

  @override
  String notifUnattendedTitle(String subject) {
    return 'Don\'t neglect $subject!';
  }

  @override
  String notifUnattendedNoSessionsBody(String subject) {
    return 'You haven\'t recorded any sessions in $subject yet. Dedicate a pomodoro today!';
  }

  @override
  String notifUnattendedDaysBody(String days, String subject) {
    return 'You\'ve gone over $days without studying $subject. Keep the pace with a session!';
  }

  @override
  String notifOngoingStartPrefix(String time) {
    return 'Started $time';
  }

  @override
  String notifOngoingPausedPrefix(String time) {
    return 'Paused · Started $time';
  }

  @override
  String get notifOngoingShortBreak => 'Short break';

  @override
  String get notifOngoingLongBreak => 'Long break';

  @override
  String get notifOngoingBtnPause => 'Pause';

  @override
  String get notifOngoingBtnResume => 'Resume';

  @override
  String get notifOngoingBtnBreak => 'Break';

  @override
  String get notifOngoingBtnFocus => 'Focus';

  @override
  String get notifOngoingBtnSave => 'Save';

  @override
  String get notifOngoingBtnReset => 'Reset';

  @override
  String backupShareSubject(String date) {
    return 'Have to Study Backup ($date)';
  }

  @override
  String get backupShareText =>
      'Full data export from Have to Study in JSON format.';

  @override
  String get errorModalCloseTooltip => 'Close alert';

  @override
  String get errorModalSupportCodeLabel =>
      'Support code (send it along with what you were doing)';

  @override
  String get errorModalCopied => 'Copied';

  @override
  String get errorModalCopy => 'Copy';

  @override
  String get errorModalHideDetails => 'Hide technical details';

  @override
  String get errorModalShowDetails => 'View technical details';

  @override
  String get errorModalModule => 'Module';

  @override
  String get errorModalException => 'Exception';

  @override
  String get errorModalOrigin => 'Origin';

  @override
  String get errorModalTime => 'Time';

  @override
  String get errorModalReportCopied => 'Report copied';

  @override
  String get errorModalCopyReport => 'Copy report';

  @override
  String get errorModalSendSupport => 'Send to support';

  @override
  String get errorModalSendCode => 'Send error';

  @override
  String get errorSummaryCode => 'Code';

  @override
  String get errorSummaryCategory => 'Category';

  @override
  String get errorSummaryModule => 'Module';

  @override
  String get errorSummaryException => 'Exception';

  @override
  String get errorSummaryLocation => 'Location';

  @override
  String get errorSummaryDate => 'Date';

  @override
  String errorModalShareSubject(String code) {
    return 'Have to Study Error Report · $code';
  }

  @override
  String errorModalShareBody(String summary) {
    return '$summary\n\nWhat I was doing when it happened:\n[Briefly describe the steps here]';
  }

  @override
  String get errOriginApp => 'Startup & Core';

  @override
  String get errOriginPomodoro => 'Pomodoro Timer';

  @override
  String get errOriginActiveSession => 'Active Session';

  @override
  String get errOriginSubjects => 'Subjects & Term';

  @override
  String get errOriginEvents => 'Activities & Deliverables';

  @override
  String get errOriginCalendar => 'Calendar';

  @override
  String get errOriginStatistics => 'Statistics';

  @override
  String get errOriginProfile => 'Profile & Avatar';

  @override
  String get errOriginSettings => 'Settings & Backups';

  @override
  String get errOriginOnboarding => 'Welcome';

  @override
  String get errOriginDatabase => 'Local Database';

  @override
  String get errDb101Title => 'Could not open your local database';

  @override
  String get errDb101Msg =>
      'The app\'s internal storage did not respond while starting or updating data.';

  @override
  String get errDb101Rec =>
      'Close the app completely and reopen it. If it persists, check that your phone has free space.';

  @override
  String get errDb102Title => 'Could not save changes';

  @override
  String get errDb102Msg =>
      'A reference to a subject or activity that no longer exists was detected.';

  @override
  String get errDb102Rec =>
      'Go back to the previous screen to refresh the list and try again.';

  @override
  String get errDb103Title => 'Could not write to device storage';

  @override
  String get errDb103Msg =>
      'The system blocked local saving or there is no storage space left.';

  @override
  String get errDb103Rec =>
      'Free up storage space on your device and repeat the action.';

  @override
  String get errDb104Title => 'Could not load your saved data';

  @override
  String get errDb104Msg =>
      'A problem occurred while reading your subjects, deliverables, or study history.';

  @override
  String get errDb104Rec =>
      'Restart the app. If you have a local backup, you can restore it from Settings.';

  @override
  String get errDb105Title => 'Data reset did not complete';

  @override
  String get errDb105Msg =>
      'An active operation prevented clearing internal storage completely.';

  @override
  String get errDb105Rec =>
      'Stop any active study session and try again from Settings.';

  @override
  String get errBkp201Title => 'The selected file is not valid JSON';

  @override
  String get errBkp201Msg =>
      'The file is incomplete or its text format has been altered.';

  @override
  String get errBkp201Rec =>
      'Select a .json file generated from \"Export\" in Have to Study without editing it manually.';

  @override
  String get errBkp202Title => 'This file is not a Have to Study backup';

  @override
  String get errBkp202Msg =>
      'The document lacks the expected subject or session sections, or contains corrupted items.';

  @override
  String get errBkp202Rec =>
      'Choose a backup file exported from the application.';

  @override
  String get errBkp203Title => 'This backup requires updating the app';

  @override
  String get errBkp203Msg =>
      'The backup was created with a newer version of Have to Study.';

  @override
  String get errBkp203Rec =>
      'Update the app from Google Play and import the file again.';

  @override
  String get errBkp204Title => 'No saved local backup was found';

  @override
  String get errBkp204Msg =>
      'An internal backup has not been generated on this device yet or was deleted.';

  @override
  String get errBkp204Rec =>
      'Create a local backup in Settings first or use \"Import from JSON file\".';

  @override
  String get errBkp205Title => 'Could not save the local backup';

  @override
  String get errBkp205Msg =>
      'The system prevented writing the backup file in the internal directory.';

  @override
  String get errBkp205Rec => 'Check your phone\'s free space and try again.';

  @override
  String get errBkp206Title => 'Could not export the JSON file';

  @override
  String get errBkp206Msg =>
      'Preparing the temporary document or opening the share sheet failed.';

  @override
  String get errBkp206Rec =>
      'Tap export again and pick a destination app or folder on your device.';

  @override
  String get errBkp207Title => 'Restore stopped to protect your data';

  @override
  String get errBkp207Msg =>
      'A problem occurred while importing records. Your current data has not been modified.';

  @override
  String get errBkp207Rec => 'Verify the backup file is intact and try again.';

  @override
  String get errFil301Title => 'Could not open the file picker';

  @override
  String get errFil301Msg =>
      'Android\'s file explorer or gallery did not respond in time.';

  @override
  String get errFil301Rec => 'Close other background apps and try again.';

  @override
  String get errFil302Title => 'Could not read the selected file';

  @override
  String get errFil302Msg =>
      'The file may only be in the cloud or Android did not grant access.';

  @override
  String get errFil302Rec =>
      'Save a copy of the file in your phone\'s internal storage and select it again.';

  @override
  String get errFil303Title => 'Could not update your profile picture';

  @override
  String get errFil303Msg =>
      'Saving the selected image in the app\'s private storage failed.';

  @override
  String get errFil303Rec =>
      'Try another JPG or PNG image from your local gallery.';

  @override
  String get errNtf401Title => 'Could not prepare local alerts';

  @override
  String get errNtf401Msg =>
      'The device notification service did not respond during setup.';

  @override
  String get errNtf401Rec =>
      'You can keep studying normally; restart the app if you need to enable alerts.';

  @override
  String get errNtf402Title => 'Notifications are disabled on your phone';

  @override
  String get errNtf402Msg =>
      'Android has blocked notifications for Have to Study.';

  @override
  String get errNtf402Rec =>
      'Enable them in System Settings → Apps → Have to Study → Notifications.';

  @override
  String get errNtf403Title => 'Could not schedule the reminder';

  @override
  String get errNtf403Msg =>
      'The operating system rejected scheduling the background alert.';

  @override
  String get errNtf403Rec =>
      'Your data was saved anyway; edit the activity later if you want to reschedule the alert.';

  @override
  String get errTmr501Title => 'Could not update timer state';

  @override
  String get errTmr501Msg =>
      'An error occurred while saving the active study block\'s progress.';

  @override
  String get errTmr501Rec => 'Pause and resume the timer to resynchronize it.';

  @override
  String get errTmr502Title => 'Could not record the completed session';

  @override
  String get errTmr502Msg =>
      'The study block finished, but saving it to your local history failed.';

  @override
  String get errTmr502Rec =>
      'Tap Retry to save the session without losing your progress.';

  @override
  String get errVal601Title => 'Check the entered details';

  @override
  String get errVal601Msg =>
      'One of the values or dates is outside the allowed range.';

  @override
  String get errVal601Rec =>
      'Check start dates, end dates, and goals before saving again.';

  @override
  String get errVal602Title => 'This action is no longer available';

  @override
  String get errVal602Msg =>
      'The subject or activity status changed before completing the operation.';

  @override
  String get errVal602Rec =>
      'Refresh the screen and make sure the subject is still active.';

  @override
  String get errUi901Title => 'A problem occurred showing this section';

  @override
  String get errUi901Msg =>
      'A visual component hit an unexpected state, but your data is intact.';

  @override
  String get errUi901Rec => 'Close this alert or reopen the screen.';

  @override
  String get errSys902Title => 'An unexpected error occurred';

  @override
  String get errSys902Msg => 'An internal operation did not complete properly.';

  @override
  String get errSys902Rec =>
      'Your data is safe; if it repeats, copy the code and send it to support.';

  @override
  String errorFallbackWidgetTitle(String code) {
    return 'Error code: $code';
  }

  @override
  String get statsPctEmptyHint =>
      'Complete sessions in this period to see how 100% is split.';

  @override
  String get createSubjectPeriodSectionLabel => 'Academic period';

  @override
  String get createSubjectPeriodPrevTooltip => 'Previous period';

  @override
  String get createSubjectPeriodNextTooltip => 'Next period';

  @override
  String get createSubjectPeriodCustom => 'Custom';

  @override
  String get createSubjectSemCurrent => 'Current semester';

  @override
  String get createSubjectSemFirstThisYear =>
      'First semester of this academic year';

  @override
  String get createSubjectSemSecondThisYear =>
      'Second semester of this academic year';

  @override
  String get createSubjectSemFirstNextYear =>
      'First semester of next academic year';

  @override
  String get createSubjectSemSecondNextYear =>
      'Second semester of next academic year';

  @override
  String get createSubjectSemFirstPrevYear =>
      'First semester of previous academic year';

  @override
  String get createSubjectSemSecondPrevYear =>
      'Second semester of previous academic year';

  @override
  String createSubjectSemFirstOfYear(String year) {
    return 'First semester $year';
  }

  @override
  String createSubjectSemSecondOfYear(String year) {
    return 'Second semester $year';
  }

  @override
  String get createSubjectYearThis => 'This academic year';

  @override
  String get createSubjectYearNext => 'Next academic year';

  @override
  String get createSubjectYearPrev => 'Previous academic year';

  @override
  String createSubjectYearOfYear(String year) {
    return 'Academic year $year';
  }

  @override
  String get calendarLegendReminder => 'Reminder';

  @override
  String get calendarAddReminder => 'Add reminder';

  @override
  String get calendarRemindersSection => 'Reminders';

  @override
  String get calendarActivitiesSection => 'Activities';

  @override
  String get reminderCreateTitle => 'New reminder';

  @override
  String get reminderEditTitle => 'Edit reminder';

  @override
  String get reminderFieldTitleLabel => 'Title';

  @override
  String get reminderFieldTitleHint =>
      'e.g., Bring lab coat or review chapter 3';

  @override
  String get reminderFieldTitleRequired => 'Please enter a title';

  @override
  String get reminderFieldSubjectLabel => 'Subject (optional)';

  @override
  String get reminderNoSubject => 'No subject';

  @override
  String get reminderFieldDateLabel => 'Date';

  @override
  String get reminderDeleteTitle => 'Delete reminder?';

  @override
  String get reminderDeleteBody =>
      'This reminder and its scheduled notification will be removed.';

  @override
  String get reminderBadgeLabel => 'Reminder';

  @override
  String get reminderNotifOneDayBefore => 'Notifies 1 day before';

  @override
  String reminderAlertDayBeforeAt(String time) {
    return 'Alert day before, $time';
  }

  @override
  String reminderAlertSameDayAt(String time) {
    return 'Alert today, $time';
  }

  @override
  String get settingsDebugReminderTitle => 'Reminder (1 day before)';

  @override
  String get settingsDebugReminderSub =>
      'Simulates the 1-day-before reminder alert';

  @override
  String get settingsDebugReminderSameDayTitle => 'Reminder (same day)';

  @override
  String get settingsDebugReminderSameDaySub =>
      'Simulates the same-day reminder alert (replaces day-before)';

  @override
  String reminderUndoDeleted(String title) {
    return 'Reminder \"$title\" deleted';
  }

  @override
  String get settingsReminderHourTitle => 'Reminder notification time';

  @override
  String get settingsReminderHourSub =>
      'Hour for calendar reminder alerts (1 day before & same day)';

  @override
  String get settingsReminderHourDialogTitle => 'Select reminder hour';

  @override
  String get localCastTooltip => 'Local Cast';

  @override
  String get localCastTitle => 'Local Cast';

  @override
  String get localCastSubtitle =>
      'Control your session from a browser on the same Wi-Fi';

  @override
  String get localCastStartBtn => 'Start Local Cast';

  @override
  String get localCastStopBtn => 'Stop Local Cast';

  @override
  String get localCastInactiveDesc =>
      'Host an offline web controller on your local Wi-Fi network. Only devices paired with your 3-digit PIN can connect.';

  @override
  String get localCastUrlLabel => 'WEB ADDRESS (SAME WI-FI)';

  @override
  String get localCastCopyUrlTooltip => 'Copy URL';

  @override
  String get localCastUrlCopied => 'Local Cast URL copied to clipboard';

  @override
  String get localCastPinLabel => 'PAIRING PIN';

  @override
  String get localCastRotatePinTooltip => 'New PIN & revoke devices';

  @override
  String localCastPairedDevicesLabel(int count) {
    return 'PAIRED DEVICES ($count)';
  }

  @override
  String get localCastNoDevicesYet =>
      'Open the address above in a browser and enter the PIN to pair.';

  @override
  String get localCastConnectedBadge => 'Connected';

  @override
  String get localCastOfflineBadge => 'Offline';

  @override
  String get localCastReconnectingBadge => 'Reconnecting…';

  @override
  String get localCastRevokeTooltip => 'Disconnect device';

  @override
  String get localCastNoWifiError =>
      'Connect to a local Wi-Fi network to start Local Cast.';

  @override
  String get localCastStartError =>
      'Could not start the Local Cast server on this device.';

  @override
  String get settingsMuteLocalCastTitle =>
      'Mute mobile sounds during Local Cast';

  @override
  String get settingsMuteLocalCastSub =>
      'Disable all audio alerts on this phone while Local Cast is active so sounds play only on your computer';

  @override
  String get goalAchievedDialogTitle => 'Study goal achieved!';

  @override
  String goalAchievedDialogBody(String goal, String title) {
    return 'You have reached the $goal study goal for \"$title\". Would you like to mark this activity as completed?';
  }

  @override
  String get goalAchievedKeepPendingBtn => 'Keep pending';

  @override
  String get goalAchievedMarkCompletedBtn => 'Mark as completed';

  @override
  String get settingsDevSection => 'Developer & Support';

  @override
  String get settingsDevBio =>
      'I\'m passionate about programming and love turning ideas into real projects, experimenting, and learning.';

  @override
  String get settingsDevBadgeIndie => 'Indie developer';

  @override
  String get settingsDevPillarFree => '100% free';

  @override
  String get settingsDevPillarNoAds => 'No ads';

  @override
  String get settingsDevPillarOffline => '100% offline';

  @override
  String get settingsDevSupportPitch =>
      'If Have to Study helps you focus and stay on top of your coursework, buying me a coffee directly helps me build new ideas and updates.';

  @override
  String get settingsDevBuyMeACoffee => 'Buy me a coffee';

  @override
  String get settingsDevCopyLinkBtn => 'Copy link';

  @override
  String get settingsDevCopiedBtn => 'Copied';

  @override
  String get settingsDevLinkCopied =>
      'Support link copied: buymeacoffee.com/david2357';

  @override
  String get settingsSpecialThanksSection => 'Special thanks';

  @override
  String get settingsSpecialThanksPescaleragSub =>
      'For the design and visual presentation of the Google Play Store screenshots.';

  @override
  String get settingsSpecialThanksPortfolioBtn => 'Visit portfolio';

  @override
  String get settingsSpecialThanksLinkCopied =>
      'Portfolio link copied: design.pescalerag.com';

  @override
  String get settingsDevExternalHint =>
      'Opens buymeacoffee.com/david2357 in your browser';

  @override
  String get profileSupportBannerTitle => 'Enjoying Have to Study?';

  @override
  String get profileSupportBannerSub =>
      'Built independently by me · Free, offline & ad-free';

  @override
  String get profileSupportSheetTitle => 'Support Have to Study';

  @override
  String get settingsFeedbackTileTitle => 'Send feedback or report a bug';

  @override
  String get settingsFeedbackTileSub =>
      'Report issues, suggest improvements, or share feedback via email';

  @override
  String get feedbackScreenTitle => 'Send feedback';

  @override
  String get feedbackScreenSubtitle =>
      'Help improve Have to Study by reporting a bug or sharing an idea.';

  @override
  String get feedbackCategoryLabel => 'Feedback type';

  @override
  String get feedbackTypeBug => 'Bug';

  @override
  String get feedbackTypeSuggestion => 'Suggestion';

  @override
  String get feedbackTypeOther => 'Other';

  @override
  String get feedbackEmailTagBug => 'Bug Report';

  @override
  String get feedbackEmailTagSuggestion => 'Suggestion';

  @override
  String get feedbackEmailTagOther => 'Other Feedback';

  @override
  String get feedbackAttachedErrorTitle => 'Error report attached';

  @override
  String feedbackAttachedErrorSub(String code) {
    return 'Diagnostic details for $code are pre-filled below. Feel free to add what you were doing.';
  }

  @override
  String get feedbackSubjectLabel => 'Subject';

  @override
  String get feedbackSubjectHintBug => 'Briefly summarize what went wrong...';

  @override
  String get feedbackSubjectHintSuggestion =>
      'What would you like to see improved?';

  @override
  String get feedbackSubjectHintOther => 'What is your message about?';

  @override
  String get feedbackSubjectRequired => 'Please enter a subject.';

  @override
  String get feedbackDescriptionLabel => 'Detailed description';

  @override
  String get feedbackDescriptionHintBug =>
      'Describe what happened and the steps to reproduce it...';

  @override
  String get feedbackDescriptionHintSuggestion =>
      'Explain your idea and how it would help your study workflow...';

  @override
  String get feedbackDescriptionHintOther => 'Write your feedback in detail...';

  @override
  String get feedbackDescriptionRequired => 'Please enter a description.';

  @override
  String feedbackErrorPrefillPrompt(String summary) {
    return 'What I was doing when it happened:\n\n\n--- Error Diagnostics ---\n$summary';
  }

  @override
  String get feedbackEmailLabel => 'Email for follow-up (optional)';

  @override
  String get feedbackEmailHint => 'you@example.com';

  @override
  String get feedbackEmailHelper =>
      'Optional — only include if you\'d like a reply. No account is required.';

  @override
  String get feedbackEmailInvalid =>
      'Enter a valid email address or leave this field blank.';

  @override
  String get feedbackTechInfoTitle => 'Technical info included in the email';

  @override
  String get feedbackTechInfoRecipient => 'Recipient';

  @override
  String get feedbackTechInfoAppVersion => 'App version';

  @override
  String get feedbackTechInfoPlatform => 'Platform';

  @override
  String get feedbackTechInfoOsVersion => 'OS version';

  @override
  String get feedbackPrivacyNotice =>
      'Nothing is sent automatically. Tapping below opens your email app with a pre-filled draft so you can review and send it yourself. No study data or personal records are collected.';

  @override
  String get feedbackSubmitBtn => 'Open in email app';

  @override
  String get feedbackEmailBodyCategory => 'Type';

  @override
  String get feedbackEmailBodySubject => 'Subject';

  @override
  String get feedbackEmailBodyReplyEmail => 'Follow-up email';

  @override
  String get feedbackEmailBodyDescription => 'Description';

  @override
  String get feedbackEmailBodyTechHeader => 'Technical Information';

  @override
  String get feedbackEmailOpenedSnack =>
      'Draft opened in your email app. Send it when ready.';

  @override
  String feedbackFallbackShareSnack(String email) {
    return 'No email app could be opened directly. Choose an app to send your message to $email.';
  }

  @override
  String feedbackFallbackCopiedSnack(String email) {
    return 'No email or share app available. Feedback copied to clipboard (send to $email).';
  }

  @override
  String sessionEstFinishRunning(String time) {
    return 'Ends at $time';
  }

  @override
  String sessionEstFinishPaused(String time) {
    return 'Ends at $time if you resume now';
  }

  @override
  String sessionEstFinishIdle(String time) {
    return 'Ends at $time if you start now';
  }

  @override
  String sessionUnboundedStartedAt(String time) {
    return 'Started at $time';
  }

  @override
  String get sessionUnboundedNotStarted => 'Not started yet';

  @override
  String get statsRecordSingleDayTitle => 'Single-day record';

  @override
  String statsRecordSingleDaySub(String date) {
    return 'Set on $date';
  }

  @override
  String get statsBestWeekdayTitle => 'Most productive day';

  @override
  String get statsWorstWeekdayTitle => 'Least productive day';

  @override
  String statsBestWeekdaySub(String duration) {
    return '$duration avg';
  }

  @override
  String get statsMostStudiedHourTitle => 'Most studied hour';

  @override
  String statsMostStudiedHourSub(int percent) {
    return '$percent% of study days';
  }

  @override
  String get statsSubjectRankingTitle => 'Subject ranking';

  @override
  String get statsSubjectRankingSub =>
      'All-time study time across all subjects';

  @override
  String statsSubjectRankingCountChip(int count) {
    return '$count subjects';
  }

  @override
  String get statsSubjectRankingEmptyTitle => 'No ranked subjects yet';

  @override
  String get statsSubjectRankingEmptyDesc =>
      'Complete study sessions on your subjects to build your all-time podium.';

  @override
  String statsSubjectRankingShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get statsSubjectRankingShowLess => 'Collapse ranking';

  @override
  String get statsSubjectRankingCollapseShort => 'Collapse';

  @override
  String statsDailyAvgSinceSub(String date) {
    return 'Since $date';
  }
}
