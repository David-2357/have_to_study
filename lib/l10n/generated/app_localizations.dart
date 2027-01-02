import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Have to Study'**
  String get appTitle;

  /// No description provided for @appTitleLower.
  ///
  /// In en, this message translates to:
  /// **'Have to study'**
  String get appTitleLower;

  /// No description provided for @navPomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get navPomodoro;

  /// No description provided for @navStudies.
  ///
  /// In en, this message translates to:
  /// **'Studies'**
  String get navStudies;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get commonSaveChanges;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get commonChange;

  /// No description provided for @commonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLater;

  /// No description provided for @commonGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get commonGeneral;

  /// No description provided for @commonGeneralSubject.
  ///
  /// In en, this message translates to:
  /// **'General subject'**
  String get commonGeneralSubject;

  /// No description provided for @commonMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String commonMinutesShort(int minutes);

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonInDays.
  ///
  /// In en, this message translates to:
  /// **'In {count} days'**
  String commonInDays(int count);

  /// No description provided for @commonDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String commonDaysAgo(int count);

  /// No description provided for @commonNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get commonNever;

  /// No description provided for @commonAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get commonAllDay;

  /// No description provided for @commonPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get commonPriority;

  /// No description provided for @commonPriorityActivity.
  ///
  /// In en, this message translates to:
  /// **'Priority activity'**
  String get commonPriorityActivity;

  /// No description provided for @pickerSelectDate.
  ///
  /// In en, this message translates to:
  /// **'SELECT DATE'**
  String get pickerSelectDate;

  /// No description provided for @pickerSelectTime.
  ///
  /// In en, this message translates to:
  /// **'SELECT TIME'**
  String get pickerSelectTime;

  /// No description provided for @pickerAccept.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get pickerAccept;

  /// No description provided for @pickerCancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get pickerCancel;

  /// No description provided for @pickerSet.
  ///
  /// In en, this message translates to:
  /// **'SET'**
  String get pickerSet;

  /// No description provided for @pickerDateHint.
  ///
  /// In en, this message translates to:
  /// **'mm/dd/yyyy'**
  String get pickerDateHint;

  /// No description provided for @pickerDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pickerDateLabel;

  /// No description provided for @pickerStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get pickerStartDateLabel;

  /// No description provided for @pickerEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get pickerEndDateLabel;

  /// No description provided for @pickerStartDateTitle.
  ///
  /// In en, this message translates to:
  /// **'START DATE'**
  String get pickerStartDateTitle;

  /// No description provided for @pickerEndDateTitle.
  ///
  /// In en, this message translates to:
  /// **'END DATE'**
  String get pickerEndDateTitle;

  /// No description provided for @pickerNextTermTitle.
  ///
  /// In en, this message translates to:
  /// **'NEXT TERM PERIOD'**
  String get pickerNextTermTitle;

  /// No description provided for @pickerHourLabel.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get pickerHourLabel;

  /// No description provided for @pickerMinuteLabel.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get pickerMinuteLabel;

  /// No description provided for @pickerInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid date format (dd/mm/yyyy)'**
  String get pickerInvalidFormat;

  /// No description provided for @pickerOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Date out of allowed range'**
  String get pickerOutOfRange;

  /// No description provided for @pickerInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'Date range is not valid'**
  String get pickerInvalidRange;

  /// No description provided for @pickerInvalidTime.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid time'**
  String get pickerInvalidTime;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get langSystem;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get langSpanish;

  /// No description provided for @phaseFocusUpper.
  ///
  /// In en, this message translates to:
  /// **'PHASE: FOCUS'**
  String get phaseFocusUpper;

  /// No description provided for @phaseShortBreakUpper.
  ///
  /// In en, this message translates to:
  /// **'SHORT BREAK'**
  String get phaseShortBreakUpper;

  /// No description provided for @phaseLongBreakUpper.
  ///
  /// In en, this message translates to:
  /// **'LONG BREAK'**
  String get phaseLongBreakUpper;

  /// No description provided for @eventTypeExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get eventTypeExam;

  /// No description provided for @eventTypeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get eventTypeAssignment;

  /// No description provided for @eventTypeActivity.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get eventTypeActivity;

  /// No description provided for @eventTypeExamUpper.
  ///
  /// In en, this message translates to:
  /// **'EXAM'**
  String get eventTypeExamUpper;

  /// No description provided for @eventTypeAssignmentUpper.
  ///
  /// In en, this message translates to:
  /// **'ASSIGNMENT'**
  String get eventTypeAssignmentUpper;

  /// No description provided for @eventTypeActivityUpper.
  ///
  /// In en, this message translates to:
  /// **'HOMEWORK'**
  String get eventTypeActivityUpper;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Organize your subjects, deliverables, and focus sessions'**
  String get splashTagline;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3 · Your profile'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3 · Your subjects'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3 · Preferences'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingPreviousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get onboardingPreviousStep;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your subjects, deliverables, and study blocks 100% privately on your device.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name or nickname'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex, Sofia, David...'**
  String get onboardingNameHint;

  /// No description provided for @onboardingDegreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Degree or grade (optional)'**
  String get onboardingDegreeLabel;

  /// No description provided for @onboardingDegreeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Computer Science, High School...'**
  String get onboardingDegreeHint;

  /// No description provided for @onboardingContinueSubjects.
  ///
  /// In en, this message translates to:
  /// **'Continue to my subjects'**
  String get onboardingContinueSubjects;

  /// No description provided for @onboardingSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your subjects'**
  String get onboardingSubjectsTitle;

  /// No description provided for @onboardingSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your current subjects with a tap or type your own below:'**
  String get onboardingSubjectsSubtitle;

  /// No description provided for @onboardingAddSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Add another subject...'**
  String get onboardingAddSubjectHint;

  /// No description provided for @onboardingAddSubjectTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get onboardingAddSubjectTooltip;

  /// No description provided for @onboardingSelectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get onboardingSelectedTitle;

  /// No description provided for @onboardingStartWithCount.
  ///
  /// In en, this message translates to:
  /// **'Start with {count} {count, plural, =1{subject} other{subjects}}'**
  String onboardingStartWithCount(int count);

  /// No description provided for @onboardingStartStudying.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get onboardingStartStudying;

  /// No description provided for @onboardingAddMoreLater.
  ///
  /// In en, this message translates to:
  /// **'Add more subjects later'**
  String get onboardingAddMoreLater;

  /// No description provided for @onboardingContinueSettings.
  ///
  /// In en, this message translates to:
  /// **'Continue to preferences'**
  String get onboardingContinueSettings;

  /// No description provided for @onboardingSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize your experience'**
  String get onboardingSettingsTitle;

  /// No description provided for @onboardingSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you\'d like the app to work. Sensible defaults are already set for you.'**
  String get onboardingSettingsSubtitle;

  /// No description provided for @onboardingSettingsLaterNote.
  ///
  /// In en, this message translates to:
  /// **'All of these settings can be changed at any time later in Settings.'**
  String get onboardingSettingsLaterNote;

  /// No description provided for @onboardingDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily study goal'**
  String get onboardingDailyGoalTitle;

  /// No description provided for @onboardingDailyGoalDesc.
  ///
  /// In en, this message translates to:
  /// **'Your target study time per day to track daily progress and statistics.'**
  String get onboardingDailyGoalDesc;

  /// No description provided for @onboardingAutoStartFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically start Pomodoros'**
  String get onboardingAutoStartFocusTitle;

  /// No description provided for @onboardingAutoStartFocusDesc.
  ///
  /// In en, this message translates to:
  /// **'Begins the next study session automatically as soon as a break finishes.'**
  String get onboardingAutoStartFocusDesc;

  /// No description provided for @onboardingAutoStartBreaksTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically start breaks'**
  String get onboardingAutoStartBreaksTitle;

  /// No description provided for @onboardingAutoStartBreaksDesc.
  ///
  /// In en, this message translates to:
  /// **'Starts your short or long break automatically when a study block ends.'**
  String get onboardingAutoStartBreaksDesc;

  /// No description provided for @onboardingUnattendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unattended subject notifications'**
  String get onboardingUnattendedTitle;

  /// No description provided for @onboardingUnattendedDesc.
  ///
  /// In en, this message translates to:
  /// **'Alerts you when an active subject hasn\'t been studied for several days.'**
  String get onboardingUnattendedDesc;

  /// No description provided for @onboardingBackupFreqTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup frequency'**
  String get onboardingBackupFreqTitle;

  /// No description provided for @onboardingBackupFreqDesc.
  ///
  /// In en, this message translates to:
  /// **'How often automatic local backups are saved, in days. Up to 5 are kept and they take up very little space.'**
  String get onboardingBackupFreqDesc;

  /// No description provided for @onboardingBackupDaysValue.
  ///
  /// In en, this message translates to:
  /// **'Every {days}d'**
  String onboardingBackupDaysValue(int days);

  /// No description provided for @onboardingThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'App theme'**
  String get onboardingThemeTitle;

  /// No description provided for @onboardingThemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick light mode, dark mode, or follow your device\'s system theme.'**
  String get onboardingThemeDesc;

  /// No description provided for @presetMath.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get presetMath;

  /// No description provided for @presetPhysics.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get presetPhysics;

  /// No description provided for @presetProgramming.
  ///
  /// In en, this message translates to:
  /// **'Programming'**
  String get presetProgramming;

  /// No description provided for @presetHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get presetHistory;

  /// No description provided for @presetChemistry.
  ///
  /// In en, this message translates to:
  /// **'Chemistry'**
  String get presetChemistry;

  /// No description provided for @presetLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get presetLanguages;

  /// No description provided for @presetEconomics.
  ///
  /// In en, this message translates to:
  /// **'Economics'**
  String get presetEconomics;

  /// No description provided for @presetLaw.
  ///
  /// In en, this message translates to:
  /// **'Law'**
  String get presetLaw;

  /// No description provided for @presetBiology.
  ///
  /// In en, this message translates to:
  /// **'Biology'**
  String get presetBiology;

  /// No description provided for @presetDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get presetDesign;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Home dashboard'**
  String get homeSubtitle;

  /// No description provided for @homeStopwatchRunning.
  ///
  /// In en, this message translates to:
  /// **'STOPWATCH RUNNING'**
  String get homeStopwatchRunning;

  /// No description provided for @homePausedUnbounded.
  ///
  /// In en, this message translates to:
  /// **'PAUSED · UNBOUNDED'**
  String get homePausedUnbounded;

  /// No description provided for @homeUnboundedLabel.
  ///
  /// In en, this message translates to:
  /// **'UNBOUNDED'**
  String get homeUnboundedLabel;

  /// No description provided for @homePausedLabel.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get homePausedLabel;

  /// No description provided for @homeReadyToStart.
  ///
  /// In en, this message translates to:
  /// **'READY TO START'**
  String get homeReadyToStart;

  /// No description provided for @homeUnboundedPomosSuffix.
  ///
  /// In en, this message translates to:
  /// **'· {count} pomos'**
  String homeUnboundedPomosSuffix(int count);

  /// No description provided for @homeLongBreakSuffix.
  ///
  /// In en, this message translates to:
  /// **'· Long break'**
  String get homeLongBreakSuffix;

  /// No description provided for @homeCycleSuffix.
  ///
  /// In en, this message translates to:
  /// **'· Cycle {current}/{total}'**
  String homeCycleSuffix(int current, int total);

  /// No description provided for @homeFreeStudySession.
  ///
  /// In en, this message translates to:
  /// **'Free study session'**
  String get homeFreeStudySession;

  /// No description provided for @homeRunningTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Running · Tap to open'**
  String get homeRunningTapToOpen;

  /// No description provided for @homePausedTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Paused · Tap to open'**
  String get homePausedTapToOpen;

  /// No description provided for @homeTapForFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Tap for full screen'**
  String get homeTapForFullscreen;

  /// No description provided for @homePauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause timer'**
  String get homePauseTimer;

  /// No description provided for @homeResumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume timer'**
  String get homeResumeTimer;

  /// No description provided for @homeStartStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Start stopwatch'**
  String get homeStartStopwatch;

  /// No description provided for @homeStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get homeStartFocus;

  /// No description provided for @homeStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get homeStartBreak;

  /// No description provided for @homeActionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get homeActionPause;

  /// No description provided for @homeActionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get homeActionResume;

  /// No description provided for @homeActionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get homeActionStart;

  /// No description provided for @homeActionBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get homeActionBreak;

  /// No description provided for @homeUpcomingActivities.
  ///
  /// In en, this message translates to:
  /// **'Upcoming activities'**
  String get homeUpcomingActivities;

  /// No description provided for @homeAllCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get homeAllCaughtUpTitle;

  /// No description provided for @homeAllCaughtUpDesc.
  ///
  /// In en, this message translates to:
  /// **'You have no pending deliverables or exams right now.'**
  String get homeAllCaughtUpDesc;

  /// No description provided for @homeCreateActivity.
  ///
  /// In en, this message translates to:
  /// **'Create activity'**
  String get homeCreateActivity;

  /// No description provided for @homeShowMoreRemaining.
  ///
  /// In en, this message translates to:
  /// **'Show more ({count} left)'**
  String homeShowMoreRemaining(int count);

  /// No description provided for @homeShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get homeShowLess;

  /// No description provided for @homeMarkCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark \"{title}\" as completed'**
  String homeMarkCompletedLabel(String title);

  /// No description provided for @homeCompleteActivityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Complete activity'**
  String get homeCompleteActivityTooltip;

  /// No description provided for @homePrepPercent.
  ///
  /// In en, this message translates to:
  /// **'· Prep: {percent}%'**
  String homePrepPercent(int percent);

  /// No description provided for @homeGoalDuration.
  ///
  /// In en, this message translates to:
  /// **'· Goal: {duration}'**
  String homeGoalDuration(String duration);

  /// No description provided for @homeStudyWithPomodoroTooltip.
  ///
  /// In en, this message translates to:
  /// **'Study \"{title}\" with Pomodoro'**
  String homeStudyWithPomodoroTooltip(String title);

  /// No description provided for @homeTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get homeTodayProgress;

  /// No description provided for @homeDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'DAILY GOAL'**
  String get homeDailyGoalTitle;

  /// No description provided for @homeNoProgressToday.
  ///
  /// In en, this message translates to:
  /// **'No progress today yet'**
  String get homeNoProgressToday;

  /// No description provided for @homeDailyGoalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Daily goal completed!'**
  String get homeDailyGoalCompleted;

  /// No description provided for @homeVeryCloseRemaining.
  ///
  /// In en, this message translates to:
  /// **'Almost there · {percent}% left'**
  String homeVeryCloseRemaining(int percent);

  /// No description provided for @homeRemainingToday.
  ///
  /// In en, this message translates to:
  /// **'{percent}% left for today'**
  String homeRemainingToday(int percent);

  /// No description provided for @homeRelativePaceTitle.
  ///
  /// In en, this message translates to:
  /// **'RELATIVE PACE'**
  String get homeRelativePaceTitle;

  /// No description provided for @homeNoActivityTodayYesterday.
  ///
  /// In en, this message translates to:
  /// **'No activity today or yesterday'**
  String get homeNoActivityTodayYesterday;

  /// No description provided for @homeMoreActiveThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'More active than yesterday'**
  String get homeMoreActiveThanYesterday;

  /// No description provided for @homeReadyToMatchYesterday.
  ///
  /// In en, this message translates to:
  /// **'Ready to match yesterday'**
  String get homeReadyToMatchYesterday;

  /// No description provided for @homeAboutSameYesterday.
  ///
  /// In en, this message translates to:
  /// **'≈ Same'**
  String get homeAboutSameYesterday;

  /// No description provided for @homeAlmostSameYesterday.
  ///
  /// In en, this message translates to:
  /// **'About the same as yesterday'**
  String get homeAlmostSameYesterday;

  /// No description provided for @homeMoreThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than yesterday'**
  String homeMoreThanYesterday(int percent);

  /// No description provided for @homeLessThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than yesterday'**
  String homeLessThanYesterday(int percent);

  /// No description provided for @homeTodayActivity.
  ///
  /// In en, this message translates to:
  /// **'Today\'s activity'**
  String get homeTodayActivity;

  /// No description provided for @homeBlocksTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'BLOCKS TODAY'**
  String get homeBlocksTodayTitle;

  /// No description provided for @homeBlocksValue.
  ///
  /// In en, this message translates to:
  /// **'{count} blocks'**
  String homeBlocksValue(int count);

  /// No description provided for @homeBlockSingular.
  ///
  /// In en, this message translates to:
  /// **'block'**
  String get homeBlockSingular;

  /// No description provided for @homeBlockPlural.
  ///
  /// In en, this message translates to:
  /// **'blocks'**
  String get homeBlockPlural;

  /// No description provided for @homePercentOfDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your daily goal'**
  String homePercentOfDailyGoal(int percent);

  /// No description provided for @homeTimeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'TIME TODAY'**
  String get homeTimeTodayTitle;

  /// No description provided for @homeFocusedTime.
  ///
  /// In en, this message translates to:
  /// **'Focused time'**
  String get homeFocusedTime;

  /// No description provided for @homeNoSessionsToday.
  ///
  /// In en, this message translates to:
  /// **'No sessions today'**
  String get homeNoSessionsToday;

  /// No description provided for @homeCompletedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get homeCompletedToday;

  /// No description provided for @homeCompletedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Completed at {time}'**
  String homeCompletedAtTime(String time);

  /// No description provided for @homeStopAlarmBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop alarm'**
  String get homeStopAlarmBtn;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get sessionTitle;

  /// No description provided for @sessionLongBreakAfterCycles.
  ///
  /// In en, this message translates to:
  /// **'Long break after {cycles} cycles'**
  String sessionLongBreakAfterCycles(int cycles);

  /// No description provided for @sessionShortBreakAfterCycle.
  ///
  /// In en, this message translates to:
  /// **'Short break after cycle {cycle}'**
  String sessionShortBreakAfterCycle(int cycle);

  /// No description provided for @sessionCycleOf.
  ///
  /// In en, this message translates to:
  /// **'Cycle {current} of {total}'**
  String sessionCycleOf(int current, int total);

  /// No description provided for @sessionStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get sessionStartFocus;

  /// No description provided for @sessionStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get sessionStartBreak;

  /// No description provided for @sessionChangeActivityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change activity'**
  String get sessionChangeActivityTooltip;

  /// No description provided for @sessionQuickSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick timer settings'**
  String get sessionQuickSettingsTooltip;

  /// No description provided for @sessionModePomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get sessionModePomodoro;

  /// No description provided for @sessionModeUnbounded.
  ///
  /// In en, this message translates to:
  /// **'Unbounded'**
  String get sessionModeUnbounded;

  /// No description provided for @sessionActiveFocusPill.
  ///
  /// In en, this message translates to:
  /// **'IN ACTIVE FOCUS'**
  String get sessionActiveFocusPill;

  /// No description provided for @sessionTimerPausedPill.
  ///
  /// In en, this message translates to:
  /// **'TIMER PAUSED'**
  String get sessionTimerPausedPill;

  /// No description provided for @sessionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get sessionReset;

  /// No description provided for @sessionGoToBreak.
  ///
  /// In en, this message translates to:
  /// **'Go to break'**
  String get sessionGoToBreak;

  /// No description provided for @sessionGoToFocus.
  ///
  /// In en, this message translates to:
  /// **'Go to focus'**
  String get sessionGoToFocus;

  /// No description provided for @sessionFinishAndExit.
  ///
  /// In en, this message translates to:
  /// **'Finish and exit'**
  String get sessionFinishAndExit;

  /// No description provided for @sessionCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish study session?'**
  String get sessionCancelDialogTitle;

  /// No description provided for @sessionCancelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'If you have studied for at least 1 minute, the elapsed time will be saved to your statistics before closing.'**
  String get sessionCancelDialogBody;

  /// No description provided for @sessionContinueSession.
  ///
  /// In en, this message translates to:
  /// **'Continue session'**
  String get sessionContinueSession;

  /// No description provided for @sessionCancelSessionBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get sessionCancelSessionBtn;

  /// No description provided for @sessionUnboundedFinishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish unbounded session?'**
  String get sessionUnboundedFinishDialogTitle;

  /// No description provided for @sessionUnboundedFinishBodySaveable.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to save your elapsed study time to your statistics or discard this session.'**
  String get sessionUnboundedFinishBodySaveable;

  /// No description provided for @sessionUnboundedFinishBodyUnderMin.
  ///
  /// In en, this message translates to:
  /// **'Sessions shorter than 1 minute cannot be saved to your statistics. You can discard this session or continue studying.'**
  String get sessionUnboundedFinishBodyUnderMin;

  /// No description provided for @sessionUnboundedElapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Elapsed time'**
  String get sessionUnboundedElapsedLabel;

  /// No description provided for @sessionUnboundedSaveAndExitBtn.
  ///
  /// In en, this message translates to:
  /// **'Save and exit'**
  String get sessionUnboundedSaveAndExitBtn;

  /// No description provided for @sessionUnboundedDiscardBtn.
  ///
  /// In en, this message translates to:
  /// **'Discard session'**
  String get sessionUnboundedDiscardBtn;

  /// No description provided for @sessionPomodoroFinishBodyBreak.
  ///
  /// In en, this message translates to:
  /// **'You are currently on a break. Ending now will stop the break and leave Cycle {nextCycle} of {totalCycles} ready in focus mode.'**
  String sessionPomodoroFinishBodyBreak(int nextCycle, int totalCycles);

  /// No description provided for @sessionBreakFinishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'End break and exit?'**
  String get sessionBreakFinishDialogTitle;

  /// No description provided for @sessionBreakRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String sessionBreakRemainingLabel(String time);

  /// No description provided for @sessionBreakEndAndExitBtn.
  ///
  /// In en, this message translates to:
  /// **'End break and exit'**
  String get sessionBreakEndAndExitBtn;

  /// No description provided for @sessionBreakContinueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue break'**
  String get sessionBreakContinueBtn;

  /// No description provided for @sessionBreakNextCycleChip.
  ///
  /// In en, this message translates to:
  /// **'Next: Cycle {nextCycle} of {totalCycles}'**
  String sessionBreakNextCycleChip(int nextCycle, int totalCycles);

  /// No description provided for @sessionStopwatchRunningPill.
  ///
  /// In en, this message translates to:
  /// **'STOPWATCH RUNNING'**
  String get sessionStopwatchRunningPill;

  /// No description provided for @sessionStopwatchPausedPill.
  ///
  /// In en, this message translates to:
  /// **'STOPWATCH PAUSED'**
  String get sessionStopwatchPausedPill;

  /// No description provided for @sessionUnboundedPill.
  ///
  /// In en, this message translates to:
  /// **'UNBOUNDED SESSION'**
  String get sessionUnboundedPill;

  /// No description provided for @sessionPomosEach.
  ///
  /// In en, this message translates to:
  /// **'{count} pomodoros (~{mins}m each)'**
  String sessionPomosEach(int count, int mins);

  /// No description provided for @sessionSaveSession.
  ///
  /// In en, this message translates to:
  /// **'Save session'**
  String get sessionSaveSession;

  /// No description provided for @sessionMinOneMinute.
  ///
  /// In en, this message translates to:
  /// **'A session must last at least 1 minute to be recorded.'**
  String get sessionMinOneMinute;

  /// No description provided for @sessionSavedSummary.
  ///
  /// In en, this message translates to:
  /// **'Session saved: {minutes} min ({pomodoros} pomodoros)'**
  String sessionSavedSummary(int minutes, int pomodoros);

  /// No description provided for @sessionGeneralFree.
  ///
  /// In en, this message translates to:
  /// **'General free session'**
  String get sessionGeneralFree;

  /// No description provided for @sessionDueDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'Due date: {date}'**
  String sessionDueDatePrefix(String date);

  /// No description provided for @sessionNoSpecificTask.
  ///
  /// In en, this message translates to:
  /// **'General study without a linked deliverable'**
  String get sessionNoSpecificTask;

  /// No description provided for @timerSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer {phase}: {time}{subtitle}'**
  String timerSemanticLabel(String phase, String time, String subtitle);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get historyTitle;

  /// No description provided for @historyBlocksSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} blocks · {duration}'**
  String historyBlocksSummary(int count, String duration);

  /// No description provided for @historyFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today ({count})'**
  String historyFilterToday(int count);

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String historyFilterAll(int count);

  /// No description provided for @historyEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No sessions recorded today yet'**
  String get historyEmptyToday;

  /// No description provided for @historyEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'Your session history is empty'**
  String get historyEmptyAll;

  /// No description provided for @historyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each completed block will appear here to edit or review.'**
  String get historyEmptySubtitle;

  /// No description provided for @historyFreeSubject.
  ///
  /// In en, this message translates to:
  /// **'Free session'**
  String get historyFreeSubject;

  /// No description provided for @historyDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recorded session?'**
  String get historyDeleteDialogTitle;

  /// No description provided for @historyDeleteDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This {duration} block ({subject}) will be deleted and its duration subtracted from your statistics.'**
  String historyDeleteDialogBody(String duration, String subject);

  /// No description provided for @historyDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Session removed from history'**
  String get historyDeletedSnackbar;

  /// No description provided for @historyEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get historyEditTooltip;

  /// No description provided for @historyDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get historyDeleteTooltip;

  /// No description provided for @historyViewAllBtn.
  ///
  /// In en, this message translates to:
  /// **'View all ({count})'**
  String historyViewAllBtn(int count);

  /// No description provided for @historyShowLessBtn.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get historyShowLessBtn;

  /// No description provided for @historyFilterAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get historyFilterAllSubjects;

  /// No description provided for @historyNoSubjectFilterResults.
  ///
  /// In en, this message translates to:
  /// **'No sessions recorded for this subject yet.'**
  String get historyNoSubjectFilterResults;

  /// No description provided for @historyPausedDuration.
  ///
  /// In en, this message translates to:
  /// **'{duration} paused'**
  String historyPausedDuration(String duration);

  /// No description provided for @editSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get editSessionTitle;

  /// No description provided for @editSessionDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Session duration'**
  String get editSessionDurationLabel;

  /// No description provided for @editSessionMinutesSuffix.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get editSessionMinutesSuffix;

  /// No description provided for @editSessionSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get editSessionSubjectLabel;

  /// No description provided for @editSessionGeneralNone.
  ///
  /// In en, this message translates to:
  /// **'General / No subject'**
  String get editSessionGeneralNone;

  /// No description provided for @editSessionActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Linked activity'**
  String get editSessionActivityLabel;

  /// No description provided for @editSessionFreeNoActivity.
  ///
  /// In en, this message translates to:
  /// **'Free session (no specific activity)'**
  String get editSessionFreeNoActivity;

  /// No description provided for @editSessionCompletedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & completion time'**
  String get editSessionCompletedAtLabel;

  /// No description provided for @editSessionStartAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date & time'**
  String get editSessionStartAtLabel;

  /// No description provided for @editSessionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get editSessionDateLabel;

  /// No description provided for @editSessionTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start & end time'**
  String get editSessionTimeLabel;

  /// No description provided for @editSessionSplitDatesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Use separate start and end dates'**
  String get editSessionSplitDatesTooltip;

  /// No description provided for @editSessionMergeDatesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Use same date for start and end'**
  String get editSessionMergeDatesTooltip;

  /// No description provided for @editSessionSplitDatesBtn.
  ///
  /// In en, this message translates to:
  /// **'Different days'**
  String get editSessionSplitDatesBtn;

  /// No description provided for @editSessionMergeDatesBtn.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get editSessionMergeDatesBtn;

  /// No description provided for @editSessionEndTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get editSessionEndTimeLabel;

  /// No description provided for @editSessionTimePreview.
  ///
  /// In en, this message translates to:
  /// **'Time range: {range}'**
  String editSessionTimePreview(String range);

  /// No description provided for @editSessionInvalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid duration in minutes.'**
  String get editSessionInvalidDuration;

  /// No description provided for @editSessionSaved.
  ///
  /// In en, this message translates to:
  /// **'Session updated successfully.'**
  String get editSessionSaved;

  /// No description provided for @quickSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro settings'**
  String get quickSettingsTitle;

  /// No description provided for @quickSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Block duration, breaks, and cycles'**
  String get quickSettingsSubtitle;

  /// No description provided for @quickSettingsFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Study session'**
  String get quickSettingsFocusTitle;

  /// No description provided for @quickSettingsFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Focus block'**
  String get quickSettingsFocusSub;

  /// No description provided for @quickSettingsShortBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get quickSettingsShortBreakTitle;

  /// No description provided for @quickSettingsShortBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Brief pause between blocks'**
  String get quickSettingsShortBreakSub;

  /// No description provided for @quickSettingsLongBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get quickSettingsLongBreakTitle;

  /// No description provided for @quickSettingsLongBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Recovery after a round'**
  String get quickSettingsLongBreakSub;

  /// No description provided for @quickSettingsCyclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycles per round'**
  String get quickSettingsCyclesTitle;

  /// No description provided for @quickSettingsCyclesSub.
  ///
  /// In en, this message translates to:
  /// **'Blocks before long break'**
  String get quickSettingsCyclesSub;

  /// No description provided for @quickSettingsAutoBreaksTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-start breaks'**
  String get quickSettingsAutoBreaksTitle;

  /// No description provided for @quickSettingsAutoBreaksSub.
  ///
  /// In en, this message translates to:
  /// **'Move to break when block ends'**
  String get quickSettingsAutoBreaksSub;

  /// No description provided for @quickSettingsAutoFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-start study'**
  String get quickSettingsAutoFocusTitle;

  /// No description provided for @quickSettingsAutoFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Start next cycle after break'**
  String get quickSettingsAutoFocusSub;

  /// No description provided for @quickSettingsKeepAwakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake'**
  String get quickSettingsKeepAwakeTitle;

  /// No description provided for @quickSettingsKeepAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'Prevent screen lock while timer runs'**
  String get quickSettingsKeepAwakeSub;

  /// No description provided for @selectActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Change activity'**
  String get selectActivityTitle;

  /// No description provided for @selectActivityMidSessionHint.
  ///
  /// In en, this message translates to:
  /// **'Accumulated time will be saved to the current activity and you will continue with the remaining minutes.'**
  String get selectActivityMidSessionHint;

  /// No description provided for @selectActivityIdleHint.
  ///
  /// In en, this message translates to:
  /// **'Link your session to a specific deliverable or study freely by subject.'**
  String get selectActivityIdleHint;

  /// No description provided for @selectActivityNewActivity.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get selectActivityNewActivity;

  /// No description provided for @selectActivityFreeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General free session (no subject)'**
  String get selectActivityFreeGeneral;

  /// No description provided for @selectActivityNoSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get selectActivityNoSubjectsTitle;

  /// No description provided for @selectActivityNoSubjectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a subject to organize your study blocks by course.'**
  String get selectActivityNoSubjectsDesc;

  /// No description provided for @selectActivityCreateSubject.
  ///
  /// In en, this message translates to:
  /// **'Create subject'**
  String get selectActivityCreateSubject;

  /// No description provided for @selectActivityUpcomingStarts.
  ///
  /// In en, this message translates to:
  /// **'Next term · Starts {date}'**
  String selectActivityUpcomingStarts(String date);

  /// No description provided for @selectActivityPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String selectActivityPendingCount(int count);

  /// No description provided for @selectActivityNoPending.
  ///
  /// In en, this message translates to:
  /// **'None remaining'**
  String get selectActivityNoPending;

  /// No description provided for @selectActivityContinuingIn.
  ///
  /// In en, this message translates to:
  /// **'Continuing in: {title}'**
  String selectActivityContinuingIn(String title);

  /// No description provided for @selectActivityCreatedLinked.
  ///
  /// In en, this message translates to:
  /// **'Activity created and linked: {title}'**
  String selectActivityCreatedLinked(String title);

  /// No description provided for @selectActivityFreeSubject.
  ///
  /// In en, this message translates to:
  /// **'Free study in {subject}'**
  String selectActivityFreeSubject(String subject);

  /// No description provided for @selectActivityGeneralOption.
  ///
  /// In en, this message translates to:
  /// **'General without specific deliverable'**
  String get selectActivityGeneralOption;

  /// No description provided for @selectActivitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search activity or subject...'**
  String get selectActivitySearchHint;

  /// No description provided for @selectActivityFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get selectActivityFilterAll;

  /// No description provided for @selectActivityFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get selectActivityFilterPending;

  /// No description provided for @selectActivityFilterGeneral.
  ///
  /// In en, this message translates to:
  /// **'Free study'**
  String get selectActivityFilterGeneral;

  /// No description provided for @selectActivitySectionDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get selectActivitySectionDueSoon;

  /// No description provided for @selectActivitySectionSubjects.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get selectActivitySectionSubjects;

  /// No description provided for @selectActivitySectionActivities.
  ///
  /// In en, this message translates to:
  /// **'Pending activities'**
  String get selectActivitySectionActivities;

  /// No description provided for @selectActivityStudySubjectBtn.
  ///
  /// In en, this message translates to:
  /// **'Press here to free study'**
  String get selectActivityStudySubjectBtn;

  /// No description provided for @selectActivityOverdueShort.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get selectActivityOverdueShort;

  /// No description provided for @selectActivityNoSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching activities'**
  String get selectActivityNoSearchResultsTitle;

  /// No description provided for @selectActivityNoSearchResultsDesc.
  ///
  /// In en, this message translates to:
  /// **'Try another search term or clear the filter.'**
  String get selectActivityNoSearchResultsDesc;

  /// No description provided for @selectActivityProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{studied} / {target}'**
  String selectActivityProgressSummary(String studied, String target);

  /// No description provided for @selectActivityDedicatedSummary.
  ///
  /// In en, this message translates to:
  /// **'{studied} studied'**
  String selectActivityDedicatedSummary(String studied);

  /// No description provided for @studiesNewSubject.
  ///
  /// In en, this message translates to:
  /// **'New subject'**
  String get studiesNewSubject;

  /// No description provided for @studiesNewActivity.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get studiesNewActivity;

  /// No description provided for @studiesActiveSubjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{active subject} other{active subjects}}'**
  String studiesActiveSubjectsSubtitle(int count);

  /// No description provided for @studiesPendingActivitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{pending activity} other{pending activities}}'**
  String studiesPendingActivitiesSubtitle(int count);

  /// No description provided for @studiesTabSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get studiesTabSubjects;

  /// No description provided for @studiesTabActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get studiesTabActivities;

  /// No description provided for @studiesSearchSubjectsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code...'**
  String get studiesSearchSubjectsHint;

  /// No description provided for @studiesSearchEventsHint.
  ///
  /// In en, this message translates to:
  /// **'Search exam, project, or homework...'**
  String get studiesSearchEventsHint;

  /// No description provided for @studiesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get studiesClearSearch;

  /// No description provided for @studiesFilterAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String studiesFilterAllSubjects(int count);

  /// No description provided for @studiesFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String studiesFilterActive(int count);

  /// No description provided for @studiesFilterWithEvents.
  ///
  /// In en, this message translates to:
  /// **'With deliverables ({count})'**
  String studiesFilterWithEvents(int count);

  /// No description provided for @studiesFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming ({count})'**
  String studiesFilterUpcoming(int count);

  /// No description provided for @studiesFilterExpired.
  ///
  /// In en, this message translates to:
  /// **'Ended unresolved ({count})'**
  String studiesFilterExpired(int count);

  /// No description provided for @studiesFilterPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed ({count})'**
  String studiesFilterPassed(int count);

  /// No description provided for @studiesFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Inactive ({count})'**
  String studiesFilterArchived(int count);

  /// No description provided for @studiesFilterAllEvents.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String studiesFilterAllEvents(int count);

  /// No description provided for @studiesFilterExams.
  ///
  /// In en, this message translates to:
  /// **'Exams ({count})'**
  String studiesFilterExams(int count);

  /// No description provided for @studiesFilterAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments ({count})'**
  String studiesFilterAssignments(int count);

  /// No description provided for @studiesFilterHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework ({count})'**
  String studiesFilterHomework(int count);

  /// No description provided for @studiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get studiesEmptyTitle;

  /// No description provided for @studiesEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add your term subjects to organize deliverables and track your weekly consistency.'**
  String get studiesEmptyDesc;

  /// No description provided for @studiesCreateFirstSubject.
  ///
  /// In en, this message translates to:
  /// **'Create first subject'**
  String get studiesCreateFirstSubject;

  /// No description provided for @studiesNoFilterResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for this filter'**
  String get studiesNoFilterResultsTitle;

  /// No description provided for @studiesNoSearchMatchDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find subjects matching \"{query}\".'**
  String studiesNoSearchMatchDesc(String query);

  /// No description provided for @studiesNoCategoryItemsDesc.
  ///
  /// In en, this message translates to:
  /// **'No subjects in this category right now.'**
  String get studiesNoCategoryItemsDesc;

  /// No description provided for @studiesShowAllActive.
  ///
  /// In en, this message translates to:
  /// **'Show all active'**
  String get studiesShowAllActive;

  /// No description provided for @studiesNoSearchActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches in active'**
  String get studiesNoSearchActiveTitle;

  /// No description provided for @studiesNoActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No active subjects'**
  String get studiesNoActiveTitle;

  /// No description provided for @studiesNoSearchActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Try another term or clear the search.'**
  String get studiesNoSearchActiveDesc;

  /// No description provided for @studiesNoActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new subject for this term or reactivate one from the sections below.'**
  String get studiesNoActiveDesc;

  /// No description provided for @studiesSectionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get studiesSectionActive;

  /// No description provided for @studiesSectionExpired.
  ///
  /// In en, this message translates to:
  /// **'Ended unresolved'**
  String get studiesSectionExpired;

  /// No description provided for @studiesSectionPaused.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get studiesSectionPaused;

  /// No description provided for @studiesSectionPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studiesSectionPassed;

  /// No description provided for @studiesSectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get studiesSectionUpcoming;

  /// No description provided for @studiesNoPaused.
  ///
  /// In en, this message translates to:
  /// **'No paused subjects.'**
  String get studiesNoPaused;

  /// No description provided for @studiesNoPassed.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t marked any subjects as passed yet.'**
  String get studiesNoPassed;

  /// No description provided for @studiesEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String studiesEndedOn(String date);

  /// No description provided for @studiesPeriodEnded.
  ///
  /// In en, this message translates to:
  /// **'Period ended'**
  String get studiesPeriodEnded;

  /// No description provided for @studiesResolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get studiesResolve;

  /// No description provided for @studiesResolveCourse.
  ///
  /// In en, this message translates to:
  /// **'Resolve term'**
  String get studiesResolveCourse;

  /// No description provided for @studiesReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get studiesReactivate;

  /// No description provided for @studiesReactivatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} reactivated'**
  String studiesReactivatedSnackbar(String name);

  /// No description provided for @studiesReactivatedActiveSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} reactivated in active term'**
  String studiesReactivatedActiveSnackbar(String name);

  /// No description provided for @studiesWeeklyGoalLine.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal: {done} / {target}'**
  String studiesWeeklyGoalLine(String done, String target);

  /// No description provided for @studiesLastStudied.
  ///
  /// In en, this message translates to:
  /// **'Last studied: {date}'**
  String studiesLastStudied(String date);

  /// No description provided for @studiesStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String studiesStartsOn(String date);

  /// No description provided for @studiesPendingDeliverables.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String studiesPendingDeliverables(int count);

  /// No description provided for @studiesExamChip.
  ///
  /// In en, this message translates to:
  /// **'Exam: {date}'**
  String studiesExamChip(String date);

  /// No description provided for @studiesAllCaughtUpChip.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get studiesAllCaughtUpChip;

  /// No description provided for @studiesModalityAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get studiesModalityAnnual;

  /// No description provided for @studiesModalitySemester.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get studiesModalitySemester;

  /// No description provided for @studiesStatusPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get studiesStatusPassed;

  /// No description provided for @studiesStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get studiesStatusPaused;

  /// No description provided for @subjectStatusActiveShort.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subjectStatusActiveShort;

  /// No description provided for @subjectStatusFamilyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get subjectStatusFamilyUpcoming;

  /// No description provided for @subjectStatusSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject status'**
  String get subjectStatusSheetTitle;

  /// No description provided for @subjectStatusSheetAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Upcoming and Ended states are set automatically from the subject\'s start and end dates.'**
  String get subjectStatusSheetAutoNote;

  /// No description provided for @subjectStatusDescActive.
  ///
  /// In en, this message translates to:
  /// **'Included in Pomodoro sessions, calendar deliverables, and study reminders.'**
  String get subjectStatusDescActive;

  /// No description provided for @subjectStatusDescUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for a future term. Activates automatically on its start date.'**
  String get subjectStatusDescUpcoming;

  /// No description provided for @subjectStatusDescEnded.
  ///
  /// In en, this message translates to:
  /// **'Its term end date has passed. Review whether it continues, was passed, or becomes inactive.'**
  String get subjectStatusDescEnded;

  /// No description provided for @subjectStatusDescInactive.
  ///
  /// In en, this message translates to:
  /// **'On hold and hidden from Pomodoro, active lists, and reminders. History is preserved.'**
  String get subjectStatusDescInactive;

  /// No description provided for @subjectStatusDescPassed.
  ///
  /// In en, this message translates to:
  /// **'Completed subject kept as read-only study history and statistics.'**
  String get subjectStatusDescPassed;

  /// No description provided for @subjectStatusActionSetActive.
  ///
  /// In en, this message translates to:
  /// **'Set as active'**
  String get subjectStatusActionSetActive;

  /// No description provided for @subjectStatusActionEditDates.
  ///
  /// In en, this message translates to:
  /// **'Edit term dates'**
  String get subjectStatusActionEditDates;

  /// No description provided for @subjectStatusActionResolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve ended term'**
  String get subjectStatusActionResolve;

  /// No description provided for @studiesCaptionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Starts {date} · in {days} d'**
  String studiesCaptionUpcoming(String date, int days);

  /// No description provided for @studiesCaptionInactive.
  ///
  /// In en, this message translates to:
  /// **'Hidden from active lists · reactivate anytime'**
  String get studiesCaptionInactive;

  /// No description provided for @studiesCaptionPassed.
  ///
  /// In en, this message translates to:
  /// **'Completed · kept as read-only history'**
  String get studiesCaptionPassed;

  /// No description provided for @studiesStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Next term'**
  String get studiesStatusUpcoming;

  /// No description provided for @studiesStatusNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get studiesStatusNextYear;

  /// No description provided for @studiesStatusInYears.
  ///
  /// In en, this message translates to:
  /// **'In {years} years'**
  String studiesStatusInYears(int years);

  /// No description provided for @studiesStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get studiesStatusEnded;

  /// No description provided for @studiesPomosShort.
  ///
  /// In en, this message translates to:
  /// **'{count} pomos'**
  String studiesPomosShort(int count);

  /// No description provided for @studiesPomosFull.
  ///
  /// In en, this message translates to:
  /// **'{count} pomodoros'**
  String studiesPomosFull(int count);

  /// No description provided for @studiesEventsNeedSubjectDesc.
  ///
  /// In en, this message translates to:
  /// **'First create or activate a subject to add exams, projects, or homework.'**
  String get studiesEventsNeedSubjectDesc;

  /// No description provided for @studiesNoFilteredEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'No activities in this filter'**
  String get studiesNoFilteredEventsTitle;

  /// No description provided for @studiesNoPendingEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'No pending activities'**
  String get studiesNoPendingEventsTitle;

  /// No description provided for @studiesNoFilteredEventsDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear active filters to see all your deliverables and exams.'**
  String get studiesNoFilteredEventsDesc;

  /// No description provided for @studiesNoPendingEventsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add an exam, project, or deliverable to plan your preparation.'**
  String get studiesNoPendingEventsDesc;

  /// No description provided for @studiesClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get studiesClearFilters;

  /// No description provided for @subjectDetailDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete subject?'**
  String get subjectDetailDeleteTitle;

  /// No description provided for @subjectDetailDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its associated activities will be deleted. Completed study sessions will be kept in your general history.'**
  String subjectDetailDeleteBody(String name);

  /// No description provided for @subjectDetailFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectDetailFallbackTitle;

  /// No description provided for @subjectDetailNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Subject not available'**
  String get subjectDetailNotAvailable;

  /// No description provided for @subjectDetailNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This subject no longer exists.'**
  String get subjectDetailNoLongerExists;

  /// No description provided for @subjectDetailBackToStudies.
  ///
  /// In en, this message translates to:
  /// **'Back to Studies'**
  String get subjectDetailBackToStudies;

  /// No description provided for @subjectDetailEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get subjectDetailEditTooltip;

  /// No description provided for @subjectDetailMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get subjectDetailMoreOptions;

  /// No description provided for @subjectDetailMarkedPassed.
  ///
  /// In en, this message translates to:
  /// **'You marked {name} as passed'**
  String subjectDetailMarkedPassed(String name);

  /// No description provided for @subjectDetailArchived.
  ///
  /// In en, this message translates to:
  /// **'Subject deactivated'**
  String get subjectDetailArchived;

  /// No description provided for @subjectDetailUnmarkPassed.
  ///
  /// In en, this message translates to:
  /// **'Unmark passed'**
  String get subjectDetailUnmarkPassed;

  /// No description provided for @subjectDetailMarkPassed.
  ///
  /// In en, this message translates to:
  /// **'Mark as passed'**
  String get subjectDetailMarkPassed;

  /// No description provided for @subjectDetailUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get subjectDetailUnarchive;

  /// No description provided for @subjectDetailArchive.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get subjectDetailArchive;

  /// No description provided for @subjectDetailDeleteSubject.
  ///
  /// In en, this message translates to:
  /// **'Delete subject'**
  String get subjectDetailDeleteSubject;

  /// No description provided for @subjectDetailEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends: {date}'**
  String subjectDetailEndsOn(String date);

  /// No description provided for @subjectDetailStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts: {date}'**
  String subjectDetailStartsOn(String date);

  /// No description provided for @subjectDetailLastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String subjectDetailLastLabel(String date);

  /// No description provided for @subjectDetailNoSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get subjectDetailNoSessionsYet;

  /// No description provided for @subjectDetailStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get subjectDetailStatusUpcoming;

  /// No description provided for @subjectDetailStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Period ended'**
  String get subjectDetailStatusExpired;

  /// No description provided for @subjectDetailStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active course'**
  String get subjectDetailStatusActive;

  /// No description provided for @subjectDetailCardDedicated.
  ///
  /// In en, this message translates to:
  /// **'DEDICATED'**
  String get subjectDetailCardDedicated;

  /// No description provided for @subjectDetailWeekGoalSub.
  ///
  /// In en, this message translates to:
  /// **'{done} / {target} wk.'**
  String subjectDetailWeekGoalSub(String done, String target);

  /// No description provided for @subjectDetailTotalSessionsSub.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{total session} other{total sessions}}'**
  String subjectDetailTotalSessionsSub(int count);

  /// No description provided for @subjectDetailCardPomodoros.
  ///
  /// In en, this message translates to:
  /// **'POMODOROS'**
  String get subjectDetailCardPomodoros;

  /// No description provided for @subjectDetailCardPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get subjectDetailCardPending;

  /// No description provided for @subjectDetailActivityCountSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{activity} other{activities}}'**
  String subjectDetailActivityCountSub(int count);

  /// No description provided for @subjectDetailCardCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get subjectDetailCardCompleted;

  /// No description provided for @subjectDetailNoActivitiesSub.
  ///
  /// In en, this message translates to:
  /// **'no activities'**
  String get subjectDetailNoActivitiesSub;

  /// No description provided for @subjectDetailOfDeliverablesSub.
  ///
  /// In en, this message translates to:
  /// **'of {count} {count, plural, =1{deliverable} other{deliverables}}'**
  String subjectDetailOfDeliverablesSub(int count);

  /// No description provided for @subjectDetailStudyCta.
  ///
  /// In en, this message translates to:
  /// **'Study {name} ({minutes} min)'**
  String subjectDetailStudyCta(String name, int minutes);

  /// No description provided for @subjectDetailNextExamBadge.
  ///
  /// In en, this message translates to:
  /// **'NEXT EXAM'**
  String get subjectDetailNextExamBadge;

  /// No description provided for @subjectDetailAcademicWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight}%'**
  String subjectDetailAcademicWeight(int weight);

  /// No description provided for @subjectDetailAccumulatedPrep.
  ///
  /// In en, this message translates to:
  /// **'Accumulated preparation'**
  String get subjectDetailAccumulatedPrep;

  /// No description provided for @subjectDetailTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get subjectDetailTabHistory;

  /// No description provided for @subjectDetailReadOnlyPassedTitle.
  ///
  /// In en, this message translates to:
  /// **'Passed subject · View-only mode'**
  String get subjectDetailReadOnlyPassedTitle;

  /// No description provided for @subjectDetailReadOnlyPassedSub.
  ///
  /// In en, this message translates to:
  /// **'You can review your statistics, completed deliverables, and session history.'**
  String get subjectDetailReadOnlyPassedSub;

  /// No description provided for @subjectDetailReadOnlyPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Inactive subject · View-only mode'**
  String get subjectDetailReadOnlyPausedTitle;

  /// No description provided for @subjectDetailReadOnlyPausedSub.
  ///
  /// In en, this message translates to:
  /// **'Hidden from new activities, reminders, and Pomodoro sessions while inactive.'**
  String get subjectDetailReadOnlyPausedSub;

  /// No description provided for @subjectDetailReadOnlyUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending start · View-only mode'**
  String get subjectDetailReadOnlyUpcomingTitle;

  /// No description provided for @subjectDetailReadOnlyUpcomingSub.
  ///
  /// In en, this message translates to:
  /// **'It will activate automatically when its term begins.'**
  String get subjectDetailReadOnlyUpcomingSub;

  /// No description provided for @subjectDetailReadOnlyExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Period ended · View-only mode'**
  String get subjectDetailReadOnlyExpiredTitle;

  /// No description provided for @subjectDetailReadOnlyExpiredSub.
  ///
  /// In en, this message translates to:
  /// **'Review your accumulated summary or resolve the course status.'**
  String get subjectDetailReadOnlyExpiredSub;

  /// No description provided for @subjectDetailReactivateActive.
  ///
  /// In en, this message translates to:
  /// **'Reactivate in active course'**
  String get subjectDetailReactivateActive;

  /// No description provided for @subjectDetailNoRecordedActivities.
  ///
  /// In en, this message translates to:
  /// **'No activities recorded'**
  String get subjectDetailNoRecordedActivities;

  /// No description provided for @subjectDetailCreateActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Create an exam, project, or deliverable to track your preparation in {name}.'**
  String subjectDetailCreateActivityHint(String name);

  /// No description provided for @subjectDetailNoActivitiesInSubject.
  ///
  /// In en, this message translates to:
  /// **'No activities were recorded in this subject.'**
  String get subjectDetailNoActivitiesInSubject;

  /// No description provided for @subjectDetailCompletedActivitiesCount.
  ///
  /// In en, this message translates to:
  /// **'Completed activities ({count})'**
  String subjectDetailCompletedActivitiesCount(int count);

  /// No description provided for @subjectDetailUncompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Incomplete ({count})'**
  String subjectDetailUncompletedCount(int count);

  /// No description provided for @subjectDetailAddActivityBtn.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get subjectDetailAddActivityBtn;

  /// No description provided for @subjectDetailCompletedGroupCount.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String subjectDetailCompletedGroupCount(int count);

  /// No description provided for @subjectDetailNoHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get subjectDetailNoHistoryTitle;

  /// No description provided for @subjectDetailNoHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed study blocks for this subject will appear here.'**
  String get subjectDetailNoHistoryDesc;

  /// No description provided for @subjectDetailGeneralStudy.
  ///
  /// In en, this message translates to:
  /// **'General study'**
  String get subjectDetailGeneralStudy;

  /// No description provided for @createSubjectEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get createSubjectEditTitle;

  /// No description provided for @createSubjectNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New subject'**
  String get createSubjectNewTitle;

  /// No description provided for @createSubjectPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject preview'**
  String get createSubjectPreviewTitle;

  /// No description provided for @createSubjectPreviewWithGoal.
  ///
  /// In en, this message translates to:
  /// **'{duration}/wk (~{pomos} pomos) · {modality}'**
  String createSubjectPreviewWithGoal(
    String duration,
    int pomos,
    String modality,
  );

  /// No description provided for @createSubjectAnnualModality.
  ///
  /// In en, this message translates to:
  /// **'Annual mode'**
  String get createSubjectAnnualModality;

  /// No description provided for @createSubjectSemesterModality.
  ///
  /// In en, this message translates to:
  /// **'Semester mode'**
  String get createSubjectSemesterModality;

  /// No description provided for @createSubjectIdentitySection.
  ///
  /// In en, this message translates to:
  /// **'Academic identity'**
  String get createSubjectIdentitySection;

  /// No description provided for @createSubjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get createSubjectNameLabel;

  /// No description provided for @createSubjectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Quantum Physics'**
  String get createSubjectNameHint;

  /// No description provided for @createSubjectCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code or abbreviation (optional)'**
  String get createSubjectCodeLabel;

  /// No description provided for @createSubjectCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. PHY-201'**
  String get createSubjectCodeHint;

  /// No description provided for @createSubjectIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Representative icon'**
  String get createSubjectIconLabel;

  /// No description provided for @createSubjectColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Identification color'**
  String get createSubjectColorLabel;

  /// No description provided for @createSubjectColorSemantic.
  ///
  /// In en, this message translates to:
  /// **'Subject color'**
  String get createSubjectColorSemantic;

  /// No description provided for @createSubjectPlanningGoalsSection.
  ///
  /// In en, this message translates to:
  /// **'Planning and goals'**
  String get createSubjectPlanningGoalsSection;

  /// No description provided for @createSubjectTermSection.
  ///
  /// In en, this message translates to:
  /// **'Academic period'**
  String get createSubjectTermSection;

  /// No description provided for @createSubjectWeeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get createSubjectWeeklyGoal;

  /// No description provided for @createSubjectEstPomos.
  ///
  /// In en, this message translates to:
  /// **'~{count} {count, plural, =1{estimated pomodoro} other{estimated pomodoros}}'**
  String createSubjectEstPomos(int count);

  /// No description provided for @createSubjectTermDuration.
  ///
  /// In en, this message translates to:
  /// **'Period duration'**
  String get createSubjectTermDuration;

  /// No description provided for @createSubjectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get createSubjectStartDate;

  /// No description provided for @createSubjectEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get createSubjectEndDate;

  /// No description provided for @createSubjectWeeklyResetInfo.
  ///
  /// In en, this message translates to:
  /// **'Your weekly progress resets every week to help you maintain a steady pace.'**
  String get createSubjectWeeklyResetInfo;

  /// No description provided for @createSubjectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the subject name'**
  String get createSubjectNameRequired;

  /// No description provided for @createSubjectDateOrderError.
  ///
  /// In en, this message translates to:
  /// **'Start date must be before or equal to end date'**
  String get createSubjectDateOrderError;

  /// No description provided for @createSubjectSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save subject'**
  String get createSubjectSaveBtn;

  /// No description provided for @iconMath.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get iconMath;

  /// No description provided for @iconReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get iconReading;

  /// No description provided for @iconCode.
  ///
  /// In en, this message translates to:
  /// **'Programming'**
  String get iconCode;

  /// No description provided for @iconChemistry.
  ///
  /// In en, this message translates to:
  /// **'Chemistry'**
  String get iconChemistry;

  /// No description provided for @iconWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get iconWriting;

  /// No description provided for @iconPsychology.
  ///
  /// In en, this message translates to:
  /// **'Psychology'**
  String get iconPsychology;

  /// No description provided for @iconAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get iconAcademic;

  /// No description provided for @iconCalculus.
  ///
  /// In en, this message translates to:
  /// **'Calculus'**
  String get iconCalculus;

  /// No description provided for @iconDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get iconDesign;

  /// No description provided for @iconMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get iconMusic;

  /// No description provided for @iconLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get iconLanguages;

  /// No description provided for @iconLaw.
  ///
  /// In en, this message translates to:
  /// **'Law'**
  String get iconLaw;

  /// No description provided for @iconHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get iconHealth;

  /// No description provided for @iconGeography.
  ///
  /// In en, this message translates to:
  /// **'Geography'**
  String get iconGeography;

  /// No description provided for @iconEconomics.
  ///
  /// In en, this message translates to:
  /// **'Economics'**
  String get iconEconomics;

  /// No description provided for @iconBiology.
  ///
  /// In en, this message translates to:
  /// **'Biology'**
  String get iconBiology;

  /// No description provided for @iconComputing.
  ///
  /// In en, this message translates to:
  /// **'Computing'**
  String get iconComputing;

  /// No description provided for @iconPhysics.
  ///
  /// In en, this message translates to:
  /// **'Physics'**
  String get iconPhysics;

  /// No description provided for @iconEngineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get iconEngineering;

  /// No description provided for @iconSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get iconSports;

  /// No description provided for @iconHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get iconHistory;

  /// No description provided for @iconAudiovisual.
  ///
  /// In en, this message translates to:
  /// **'Audiovisual'**
  String get iconAudiovisual;

  /// No description provided for @iconSystems.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get iconSystems;

  /// No description provided for @iconAstronomy.
  ///
  /// In en, this message translates to:
  /// **'Astronomy'**
  String get iconAstronomy;

  /// No description provided for @iconNetworks.
  ///
  /// In en, this message translates to:
  /// **'Networks'**
  String get iconNetworks;

  /// No description provided for @iconElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get iconElectronics;

  /// No description provided for @iconPhilosophy.
  ///
  /// In en, this message translates to:
  /// **'Philosophy'**
  String get iconPhilosophy;

  /// No description provided for @iconEcology.
  ///
  /// In en, this message translates to:
  /// **'Ecology'**
  String get iconEcology;

  /// No description provided for @iconPerformingArts.
  ///
  /// In en, this message translates to:
  /// **'Performing Arts'**
  String get iconPerformingArts;

  /// No description provided for @closureAppliedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Closure applied: {passed} passed, {continues} continuing, {archived} archived.'**
  String closureAppliedSnackbar(int passed, int continues, int archived);

  /// No description provided for @closureExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'End of academic period'**
  String get closureExpiredTitle;

  /// No description provided for @closureManualTitle.
  ///
  /// In en, this message translates to:
  /// **'End-of-term closure'**
  String get closureManualTitle;

  /// No description provided for @closureExpiredBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} subjects have reached their end date'**
  String closureExpiredBannerTitle(int count);

  /// No description provided for @closureManualBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject classification ({count} active)'**
  String closureManualBannerTitle(int count);

  /// No description provided for @closureExpiredBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Choose whether each ended subject continues, is passed, or is set to inactive.'**
  String get closureExpiredBannerSub;

  /// No description provided for @closureManualBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Choose whether each active subject continues, is passed, or is set to inactive.'**
  String get closureManualBannerSub;

  /// No description provided for @closureEndedLabel.
  ///
  /// In en, this message translates to:
  /// **'Ended: {date}'**
  String closureEndedLabel(String date);

  /// No description provided for @closureDecisionPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get closureDecisionPassed;

  /// No description provided for @closureResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result:'**
  String get closureResultLabel;

  /// No description provided for @closureDecisionContinues.
  ///
  /// In en, this message translates to:
  /// **'Continues'**
  String get closureDecisionContinues;

  /// No description provided for @closureDecisionNoContinues.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get closureDecisionNoContinues;

  /// No description provided for @closurePassedInfo.
  ///
  /// In en, this message translates to:
  /// **'Stats and history remain available in Studies.'**
  String get closurePassedInfo;

  /// No description provided for @closureArchiveInfo.
  ///
  /// In en, this message translates to:
  /// **'Can be restored anytime in Studies.'**
  String get closureArchiveInfo;

  /// No description provided for @closureNextTermRange.
  ///
  /// In en, this message translates to:
  /// **'Next term: {start} – {end}'**
  String closureNextTermRange(String start, String end);

  /// No description provided for @closureInactiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Inactive until {date}'**
  String closureInactiveUntil(String date);

  /// No description provided for @closureConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Classification ({count})'**
  String closureConfirmBtn(int count);

  /// No description provided for @closureEmptyExpiredDesc.
  ///
  /// In en, this message translates to:
  /// **'There are no subjects whose end date has expired.'**
  String get closureEmptyExpiredDesc;

  /// No description provided for @closureEmptyManualDesc.
  ///
  /// In en, this message translates to:
  /// **'You have no active subjects pending closure.'**
  String get closureEmptyManualDesc;

  /// No description provided for @closureTabSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get closureTabSubjects;

  /// No description provided for @closureTabStats.
  ///
  /// In en, this message translates to:
  /// **'Term stats'**
  String get closureTabStats;

  /// No description provided for @closureStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Term summary'**
  String get closureStatsTitle;

  /// No description provided for @closureStatsPassedChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 passed} other{{count} passed}}'**
  String closureStatsPassedChip(int count);

  /// No description provided for @closureStatsContinuesChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 continues} other{{count} continue}}'**
  String closureStatsContinuesChip(int count);

  /// No description provided for @closureStatsInactiveChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 inactive} other{{count} inactive}}'**
  String closureStatsInactiveChip(int count);

  /// No description provided for @closureStatsTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get closureStatsTotalTime;

  /// No description provided for @closureStatsSessions.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions'**
  String get closureStatsSessions;

  /// No description provided for @closureStatsActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get closureStatsActiveDays;

  /// No description provided for @closureStatsAvgPerDay.
  ///
  /// In en, this message translates to:
  /// **'{duration} / day'**
  String closureStatsAvgPerDay(String duration);

  /// No description provided for @closureStatsActivities.
  ///
  /// In en, this message translates to:
  /// **'Completed activities'**
  String get closureStatsActivities;

  /// No description provided for @closureStatsBySubject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get closureStatsBySubject;

  /// No description provided for @closureStatsByActivityType.
  ///
  /// In en, this message translates to:
  /// **'By activity type'**
  String get closureStatsByActivityType;

  /// No description provided for @closureStatsMoreSubjects.
  ///
  /// In en, this message translates to:
  /// **'+{count} more subjects'**
  String closureStatsMoreSubjects(int count);

  /// No description provided for @closureShareStatsBtn.
  ///
  /// In en, this message translates to:
  /// **'Share stats image'**
  String get closureShareStatsBtn;

  /// No description provided for @closureShareStatsText.
  ///
  /// In en, this message translates to:
  /// **'My term summary on Have to Study ({duration} studied)'**
  String closureShareStatsText(String duration);

  /// No description provided for @closureShareStatsError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate stats image.'**
  String get closureShareStatsError;

  /// No description provided for @calendarHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Academic calendar'**
  String get calendarHeaderSubtitle;

  /// No description provided for @calendarAddOnDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add activity on selected day'**
  String get calendarAddOnDayTooltip;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarTodayChip.
  ///
  /// In en, this message translates to:
  /// **'Today ({day})'**
  String calendarTodayChip(int day);

  /// No description provided for @calendarPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{pending} other{pending}}'**
  String calendarPendingBadge(int count);

  /// No description provided for @calendarCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} completed'**
  String calendarCompletedBadge(int count);

  /// No description provided for @calendarClearDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear day'**
  String get calendarClearDayTitle;

  /// No description provided for @calendarClearDayDesc.
  ///
  /// In en, this message translates to:
  /// **'There are no deliverables or exams scheduled for this date.'**
  String get calendarClearDayDesc;

  /// No description provided for @calendarNeedSubjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Create or activate a subject in Studies to schedule deliverables and exams on the calendar.'**
  String get calendarNeedSubjectDesc;

  /// No description provided for @calendarAddOnThisDay.
  ///
  /// In en, this message translates to:
  /// **'Add activity this day'**
  String get calendarAddOnThisDay;

  /// No description provided for @createEventInactiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject inactive'**
  String get createEventInactiveTitle;

  /// No description provided for @createEventNeedSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'You need an active subject'**
  String get createEventNeedSubjectTitle;

  /// No description provided for @createEventInactiveDesc.
  ///
  /// In en, this message translates to:
  /// **'You can only edit activities belonging to active subjects.'**
  String get createEventInactiveDesc;

  /// No description provided for @createEventNeedSubjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Create or reactivate at least one subject in Studies before adding exams, deliverables, or homework.'**
  String get createEventNeedSubjectDesc;

  /// No description provided for @createEventEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get createEventEditTitle;

  /// No description provided for @createEventNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get createEventNewTitle;

  /// No description provided for @createEventTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity type'**
  String get createEventTypeLabel;

  /// No description provided for @createEventSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Linked subject'**
  String get createEventSubjectLabel;

  /// No description provided for @createEventCreateSubjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Create an active subject first to link this activity.'**
  String get createEventCreateSubjectFirst;

  /// No description provided for @createEventTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity title'**
  String get createEventTitleLabel;

  /// No description provided for @createEventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Calculus Midterm Exam'**
  String get createEventTitleHint;

  /// No description provided for @createEventNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Syllabus or key notes (optional)'**
  String get createEventNotesLabel;

  /// No description provided for @createEventNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Included topics, room, or allowed materials...'**
  String get createEventNotesHint;

  /// No description provided for @createEventDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get createEventDueDateLabel;

  /// No description provided for @createEventDueTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get createEventDueTimeLabel;

  /// No description provided for @createEventStudyGoal.
  ///
  /// In en, this message translates to:
  /// **'Study goal'**
  String get createEventStudyGoal;

  /// No description provided for @createEventNoStudyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'No study time goal'**
  String get createEventNoStudyGoalSub;

  /// No description provided for @createEventEstPomos.
  ///
  /// In en, this message translates to:
  /// **'~{count} estimated pomodoros'**
  String createEventEstPomos(String count);

  /// No description provided for @createEventWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Final grade weight (optional)'**
  String get createEventWeightLabel;

  /// No description provided for @createEventPriorityActiveSub.
  ///
  /// In en, this message translates to:
  /// **'You will receive a reminder before the deadline'**
  String get createEventPriorityActiveSub;

  /// No description provided for @createEventPriorityInactiveSub.
  ///
  /// In en, this message translates to:
  /// **'Enable to receive an advance reminder'**
  String get createEventPriorityInactiveSub;

  /// No description provided for @createEventTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title for the activity'**
  String get createEventTitleRequired;

  /// No description provided for @createEventSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Create a subject before saving an activity.'**
  String get createEventSubjectRequired;

  /// No description provided for @createEventSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save activity'**
  String get createEventSaveBtn;

  /// No description provided for @eventCardDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get eventCardDueToday;

  /// No description provided for @eventCardNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions'**
  String get eventCardNoSessions;

  /// No description provided for @eventCardPercentPrepared.
  ///
  /// In en, this message translates to:
  /// **'{percent}% prepared'**
  String eventCardPercentPrepared(int percent);

  /// No description provided for @eventCardPercentShort.
  ///
  /// In en, this message translates to:
  /// **'{percent}% prep.'**
  String eventCardPercentShort(int percent);

  /// No description provided for @eventCardTargetAchieved.
  ///
  /// In en, this message translates to:
  /// **'{duration} achieved'**
  String eventCardTargetAchieved(String duration);

  /// No description provided for @eventCardReopenLabel.
  ///
  /// In en, this message translates to:
  /// **'Reopen activity {title}'**
  String eventCardReopenLabel(String title);

  /// No description provided for @eventCardCompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark activity {title} as completed'**
  String eventCardCompleteLabel(String title);

  /// No description provided for @eventCardMarkPendingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as pending'**
  String get eventCardMarkPendingTooltip;

  /// No description provided for @eventCardMarkCompletedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get eventCardMarkCompletedTooltip;

  /// No description provided for @eventCardCollapseDetails.
  ///
  /// In en, this message translates to:
  /// **'Collapse details'**
  String get eventCardCollapseDetails;

  /// No description provided for @eventCardViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get eventCardViewDetails;

  /// No description provided for @eventCardGradeWeight.
  ///
  /// In en, this message translates to:
  /// **'{weight}% of grade'**
  String eventCardGradeWeight(int weight);

  /// No description provided for @eventCardPrepProgress.
  ///
  /// In en, this message translates to:
  /// **'Preparation progress'**
  String get eventCardPrepProgress;

  /// No description provided for @eventCardPercentCompleted.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String eventCardPercentCompleted(int percent);

  /// No description provided for @eventCardCompletedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String eventCardCompletedOnDate(String date);

  /// No description provided for @eventCardLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last studied'**
  String get eventCardLastDay;

  /// No description provided for @eventCardStudied.
  ///
  /// In en, this message translates to:
  /// **'Dedicated'**
  String get eventCardStudied;

  /// No description provided for @eventCardRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get eventCardRemaining;

  /// No description provided for @eventCardGoalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved'**
  String get eventCardGoalAchieved;

  /// No description provided for @eventCardToComplete.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get eventCardToComplete;

  /// No description provided for @eventCardProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get eventCardProgressTitle;

  /// No description provided for @eventCardGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get eventCardGoalTitle;

  /// No description provided for @eventCardSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String eventCardSessionsCount(int count);

  /// No description provided for @eventCardDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete activity'**
  String get eventCardDeleteTooltip;

  /// No description provided for @eventCardDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete activity?'**
  String get eventCardDeleteTitle;

  /// No description provided for @eventCardDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be deleted. Already completed study sessions will remain in your history.'**
  String eventCardDeleteBody(String title);

  /// No description provided for @eventCardStudyBtn.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get eventCardStudyBtn;

  /// No description provided for @eventUndoReopened.
  ///
  /// In en, this message translates to:
  /// **'Activity \"{title}\" reopened'**
  String eventUndoReopened(String title);

  /// No description provided for @eventUndoCompleted.
  ///
  /// In en, this message translates to:
  /// **'Activity \"{title}\" completed'**
  String eventUndoCompleted(String title);

  /// No description provided for @statsHeaderRelative.
  ///
  /// In en, this message translates to:
  /// **'Relative statistics (%)'**
  String get statsHeaderRelative;

  /// No description provided for @statsHeaderDefault.
  ///
  /// In en, this message translates to:
  /// **'Performance and consistency'**
  String get statsHeaderDefault;

  /// No description provided for @statsTabWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get statsTabWeek;

  /// No description provided for @statsTabMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statsTabMonth;

  /// No description provided for @statsTabGlobal.
  ///
  /// In en, this message translates to:
  /// **'All-time'**
  String get statsTabGlobal;

  /// No description provided for @statsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statsThisWeek;

  /// No description provided for @statsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get statsLastWeek;

  /// No description provided for @statsWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {range}'**
  String statsWeekOf(String range);

  /// No description provided for @statsWeekShort.
  ///
  /// In en, this message translates to:
  /// **'Wk. {range} {year}'**
  String statsWeekShort(String range, int year);

  /// No description provided for @statsCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'Current month'**
  String get statsCurrentMonth;

  /// No description provided for @statsPrevWeekAction.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get statsPrevWeekAction;

  /// No description provided for @statsNextWeekAction.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get statsNextWeekAction;

  /// No description provided for @statsBackToThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get statsBackToThisWeek;

  /// No description provided for @statsBackToThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Back to this month'**
  String get statsBackToThisMonth;

  /// No description provided for @statsUpToDayPrev.
  ///
  /// In en, this message translates to:
  /// **'up to prev {day}'**
  String statsUpToDayPrev(String day);

  /// No description provided for @statsPrevWeekAbbr.
  ///
  /// In en, this message translates to:
  /// **'prev wk.'**
  String get statsPrevWeekAbbr;

  /// No description provided for @statsUpToMonthDay.
  ///
  /// In en, this message translates to:
  /// **'up to {day} {month}'**
  String statsUpToMonthDay(int day, String month);

  /// No description provided for @statsPrevMonthAbbr.
  ///
  /// In en, this message translates to:
  /// **'prev {month}'**
  String statsPrevMonthAbbr(String month);

  /// No description provided for @statsNoTimeRecorded.
  ///
  /// In en, this message translates to:
  /// **'No time recorded'**
  String get statsNoTimeRecorded;

  /// No description provided for @statsNoTimeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No time this month'**
  String get statsNoTimeThisMonth;

  /// No description provided for @statsEqualPeriod.
  ///
  /// In en, this message translates to:
  /// **'Same ({suffix})'**
  String statsEqualPeriod(String suffix);

  /// No description provided for @statsAccumulatedSessions.
  ///
  /// In en, this message translates to:
  /// **'{count} accumulated sessions'**
  String statsAccumulatedSessions(int count);

  /// No description provided for @statsWeeklyGoalCycles.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal: {count} cycles'**
  String statsWeeklyGoalCycles(int count);

  /// No description provided for @statsMonthlyGoalCycles.
  ///
  /// In en, this message translates to:
  /// **'Monthly goal: {count} cycles'**
  String statsMonthlyGoalCycles(int count);

  /// No description provided for @statsAvgMinsPerCycle.
  ///
  /// In en, this message translates to:
  /// **'Average: {minutes} min / cycle'**
  String statsAvgMinsPerCycle(int minutes);

  /// No description provided for @statsNoCompletedCycles.
  ///
  /// In en, this message translates to:
  /// **'No completed cycles'**
  String get statsNoCompletedCycles;

  /// No description provided for @statsDaysInGoal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} days on goal'**
  String statsDaysInGoal(int done, int target);

  /// No description provided for @statsNoSessionsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sessions in this period'**
  String get statsNoSessionsInPeriod;

  /// No description provided for @statsDailyGoalMetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily {hours}h goal reached'**
  String statsDailyGoalMetSubtitle(int hours);

  /// No description provided for @statsCardTotalTime.
  ///
  /// In en, this message translates to:
  /// **'TOTAL TIME'**
  String get statsCardTotalTime;

  /// No description provided for @statsCardCompletedCycles.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED CYCLES'**
  String get statsCardCompletedCycles;

  /// No description provided for @statsCardDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'DAILY AVERAGE'**
  String get statsCardDailyAverage;

  /// No description provided for @statsDailyGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goal: {hours}h'**
  String statsDailyGoalSubtitle(int hours);

  /// No description provided for @statsCardDaysOnGoal.
  ///
  /// In en, this message translates to:
  /// **'DAYS ON GOAL'**
  String get statsCardDaysOnGoal;

  /// No description provided for @statsCardEfficiency.
  ///
  /// In en, this message translates to:
  /// **'EFFICIENCY'**
  String get statsCardEfficiency;

  /// No description provided for @statsCardCompliance.
  ///
  /// In en, this message translates to:
  /// **'COMPLIANCE'**
  String get statsCardCompliance;

  /// No description provided for @statsCardVariation.
  ///
  /// In en, this message translates to:
  /// **'VARIATION'**
  String get statsCardVariation;

  /// No description provided for @statsDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{day} other{days}}'**
  String statsDaysCount(int count);

  /// No description provided for @statsZoneMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get statsZoneMorning;

  /// No description provided for @statsZoneAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get statsZoneAfternoon;

  /// No description provided for @statsZoneEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get statsZoneEvening;

  /// No description provided for @statsProductiveSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Most productive time slot'**
  String get statsProductiveSlotTitle;

  /// No description provided for @statsProductiveSlotPct.
  ///
  /// In en, this message translates to:
  /// **'You concentrated {percent}% of your study in the {slot}.'**
  String statsProductiveSlotPct(int percent, String slot);

  /// No description provided for @statsProductiveSlotHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} · You concentrated {percent}% of your study time in this slot.'**
  String statsProductiveSlotHours(String hours, int percent);

  /// No description provided for @statsDailyGoalLineCaption.
  ///
  /// In en, this message translates to:
  /// **'DAILY GOAL LINE: {hours}H'**
  String statsDailyGoalLineCaption(int hours);

  /// No description provided for @statsThisWeekPaceTitle.
  ///
  /// In en, this message translates to:
  /// **'This week\'s pace'**
  String get statsThisWeekPaceTitle;

  /// No description provided for @statsThatWeekPaceTitle.
  ///
  /// In en, this message translates to:
  /// **'That week\'s pace'**
  String get statsThatWeekPaceTitle;

  /// No description provided for @statsWeeklyGoalCaption.
  ///
  /// In en, this message translates to:
  /// **'Daily goal set at {hours}h'**
  String statsWeeklyGoalCaption(int hours);

  /// No description provided for @statsGoalFraction.
  ///
  /// In en, this message translates to:
  /// **'Goal {done}/{target}'**
  String statsGoalFraction(int done, int target);

  /// No description provided for @statsPctDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily breakdown'**
  String get statsPctDailyTitle;

  /// No description provided for @statsPctDailySub.
  ///
  /// In en, this message translates to:
  /// **'How 100% of your week is split across each day'**
  String get statsPctDailySub;

  /// No description provided for @statsPctWeekChip.
  ///
  /// In en, this message translates to:
  /// **'100% wk.'**
  String get statsPctWeekChip;

  /// No description provided for @statsWeeklyTargetCaption.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY GOAL ({days}D): {hours}H'**
  String statsWeeklyTargetCaption(int days, int hours);

  /// No description provided for @statsThisMonthPaceTitle.
  ///
  /// In en, this message translates to:
  /// **'This month\'s pace'**
  String get statsThisMonthPaceTitle;

  /// No description provided for @statsMonthPaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Pace in {month}'**
  String statsMonthPaceTitle(String month);

  /// No description provided for @statsMonthWeeklySub.
  ///
  /// In en, this message translates to:
  /// **'Weekly evolution in {month} {year}'**
  String statsMonthWeeklySub(String month, int year);

  /// No description provided for @statsMonthGoalChip.
  ///
  /// In en, this message translates to:
  /// **'Goal {done}/4 wks.'**
  String statsMonthGoalChip(int done);

  /// No description provided for @statsPctMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly breakdown'**
  String get statsPctMonthTitle;

  /// No description provided for @statsPctThisMonthSub.
  ///
  /// In en, this message translates to:
  /// **'How 100% of this month is split by week'**
  String get statsPctThisMonthSub;

  /// No description provided for @statsPctMonthSub.
  ///
  /// In en, this message translates to:
  /// **'How 100% of {month} is split by week'**
  String statsPctMonthSub(String month);

  /// No description provided for @statsPctMonthChip.
  ///
  /// In en, this message translates to:
  /// **'100% mo.'**
  String get statsPctMonthChip;

  /// No description provided for @statsGlobalChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly evolution (last 10 mo.)'**
  String get statsGlobalChartTitle;

  /// No description provided for @statsGlobalChartSub.
  ///
  /// In en, this message translates to:
  /// **'Time spent in each of the last 10 months'**
  String get statsGlobalChartSub;

  /// No description provided for @statsGlobalActiveChip.
  ///
  /// In en, this message translates to:
  /// **'{count}/10 active'**
  String statsGlobalActiveChip(int count);

  /// No description provided for @statsPctGlobalTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly breakdown (last 10 mo.)'**
  String get statsPctGlobalTitle;

  /// No description provided for @statsPctGlobalSub.
  ///
  /// In en, this message translates to:
  /// **'How 100% is split across the last 10 months'**
  String get statsPctGlobalSub;

  /// No description provided for @statsPctGlobalChip.
  ///
  /// In en, this message translates to:
  /// **'100% (10m)'**
  String get statsPctGlobalChip;

  /// No description provided for @statsDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution by subject'**
  String get statsDistributionTitle;

  /// No description provided for @statsDistributionPctSub.
  ///
  /// In en, this message translates to:
  /// **'Share of 100% divided by subject'**
  String get statsDistributionPctSub;

  /// No description provided for @statsDistributionHoursSub.
  ///
  /// In en, this message translates to:
  /// **'Accumulated time per subject in the period'**
  String get statsDistributionHoursSub;

  /// No description provided for @statsActivityTypeDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution by activity type'**
  String get statsActivityTypeDistributionTitle;

  /// No description provided for @statsActivityTypeDistributionPctSub.
  ///
  /// In en, this message translates to:
  /// **'Share of 100% divided by activity type'**
  String get statsActivityTypeDistributionPctSub;

  /// No description provided for @statsActivityTypeDistributionHoursSub.
  ///
  /// In en, this message translates to:
  /// **'Accumulated time per activity type in the period'**
  String get statsActivityTypeDistributionHoursSub;

  /// No description provided for @statsNoLinkedActivity.
  ///
  /// In en, this message translates to:
  /// **'General study (no activity)'**
  String get statsNoLinkedActivity;

  /// No description provided for @statsDeletedActivity.
  ///
  /// In en, this message translates to:
  /// **'Deleted activity'**
  String get statsDeletedActivity;

  /// No description provided for @statsEmptyPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity in this period'**
  String get statsEmptyPeriodTitle;

  /// No description provided for @statsEmptyPastDesc.
  ///
  /// In en, this message translates to:
  /// **'No study sessions were recorded in this period.'**
  String get statsEmptyPastDesc;

  /// No description provided for @statsEmptyCurrentDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete study sessions to view the breakdown by subject.'**
  String get statsEmptyCurrentDesc;

  /// No description provided for @statsEmptyNoSubjectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Create or activate a subject to start recording study sessions.'**
  String get statsEmptyNoSubjectsDesc;

  /// No description provided for @statsStartStudySession.
  ///
  /// In en, this message translates to:
  /// **'Start study session'**
  String get statsStartStudySession;

  /// No description provided for @statsFreeUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Free sessions (no subject)'**
  String get statsFreeUnassigned;

  /// No description provided for @statsDeletedSubject.
  ///
  /// In en, this message translates to:
  /// **'Deleted subject'**
  String get statsDeletedSubject;

  /// No description provided for @statsRelCompTitle.
  ///
  /// In en, this message translates to:
  /// **'Relative comparison'**
  String get statsRelCompTitle;

  /// No description provided for @statsRelNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No relative history to compare yet.'**
  String get statsRelNoHistory;

  /// No description provided for @statsRelNoGlobal.
  ///
  /// In en, this message translates to:
  /// **'No all-time activity'**
  String get statsRelNoGlobal;

  /// No description provided for @statsRelFirstWeekBadge.
  ///
  /// In en, this message translates to:
  /// **'1st wk.'**
  String get statsRelFirstWeekBadge;

  /// No description provided for @statsRelFirstWeekHeadline.
  ///
  /// In en, this message translates to:
  /// **'This is your first recorded week; keep building your weekly average.'**
  String get statsRelFirstWeekHeadline;

  /// No description provided for @statsRelBuildingAvg.
  ///
  /// In en, this message translates to:
  /// **'Building average'**
  String get statsRelBuildingAvg;

  /// No description provided for @statsRelAheadAvgHeadline.
  ///
  /// In en, this message translates to:
  /// **'This week (up to {day}) you are ahead of your previous weekly average.'**
  String statsRelAheadAvgHeadline(String day);

  /// No description provided for @statsRelAheadAvgSub.
  ///
  /// In en, this message translates to:
  /// **'Ahead of avg ({day})'**
  String statsRelAheadAvgSub(String day);

  /// No description provided for @statsRelNoPriorUpToDay.
  ///
  /// In en, this message translates to:
  /// **'No activity in previous weeks up to {day}.'**
  String statsRelNoPriorUpToDay(String day);

  /// No description provided for @statsRelNoPriorRef.
  ///
  /// In en, this message translates to:
  /// **'No prior reference'**
  String get statsRelNoPriorRef;

  /// No description provided for @statsRelSteadyAvgHeadline.
  ///
  /// In en, this message translates to:
  /// **'This week (up to {day}) you are right around your weekly average.'**
  String statsRelSteadyAvgHeadline(String day);

  /// No description provided for @statsRelSteadyAvgSub.
  ///
  /// In en, this message translates to:
  /// **'Steady pace (up to {day})'**
  String statsRelSteadyAvgSub(String day);

  /// No description provided for @statsRelMoreAvgHeadline.
  ///
  /// In en, this message translates to:
  /// **'This week (up to {day}) you have studied {percent}% more than your weekly average.'**
  String statsRelMoreAvgHeadline(String day, int percent);

  /// No description provided for @statsRelMoreAvgSub.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% vs avg (up to {day})'**
  String statsRelMoreAvgSub(int percent, String day);

  /// No description provided for @statsRelLessAvgHeadline.
  ///
  /// In en, this message translates to:
  /// **'This week (up to {day}) you have studied {percent}% less than your weekly average.'**
  String statsRelLessAvgHeadline(String day, int percent);

  /// No description provided for @statsRelLessAvgSub.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs avg (up to {day})'**
  String statsRelLessAvgSub(int percent, String day);

  /// No description provided for @statsRelPrevWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'the previous week'**
  String get statsRelPrevWeekLabel;

  /// No description provided for @statsRelPrevMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'the previous month'**
  String get statsRelPrevMonthLabel;

  /// No description provided for @statsRelNoDataHeadline.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded yet to compare with {period}.'**
  String statsRelNoDataHeadline(String period);

  /// No description provided for @statsRelNoPriorData.
  ///
  /// In en, this message translates to:
  /// **'No prior data'**
  String get statsRelNoPriorData;

  /// No description provided for @statsRelNewPaceHeadline.
  ///
  /// In en, this message translates to:
  /// **'You have studied more than {period}, setting a new pace.'**
  String statsRelNewPaceHeadline(String period);

  /// No description provided for @statsRelSurpassingSub.
  ///
  /// In en, this message translates to:
  /// **'Ahead of {label}'**
  String statsRelSurpassingSub(String label);

  /// No description provided for @statsRelNoSessionsVsPeriod.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t recorded any sessions yet compared to {period}.'**
  String statsRelNoSessionsVsPeriod(String period);

  /// No description provided for @statsRelPendingStart.
  ///
  /// In en, this message translates to:
  /// **'Pending start'**
  String get statsRelPendingStart;

  /// No description provided for @statsRelSimilarHeadline.
  ///
  /// In en, this message translates to:
  /// **'You have studied almost the same as {period}.'**
  String statsRelSimilarHeadline(String period);

  /// No description provided for @statsRelSimilarSub.
  ///
  /// In en, this message translates to:
  /// **'Similar ({label})'**
  String statsRelSimilarSub(String label);

  /// No description provided for @statsRelMorePeriodHeadline.
  ///
  /// In en, this message translates to:
  /// **'You have studied {percent}% more than {period}.'**
  String statsRelMorePeriodHeadline(int percent, String period);

  /// No description provided for @statsRelLessPeriodHeadline.
  ///
  /// In en, this message translates to:
  /// **'You have studied {percent}% less than {period}.'**
  String statsRelLessPeriodHeadline(int percent, String period);

  /// No description provided for @statsChartBarLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} · {hours}h'**
  String statsChartBarLabel(String label, String hours);

  /// No description provided for @statsChartWeekTooltip.
  ///
  /// In en, this message translates to:
  /// **'Week {week} ({start}–{end})'**
  String statsChartWeekTooltip(int week, String start, String end);

  /// No description provided for @statsChartWeekShort.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String statsChartWeekShort(int week);

  /// No description provided for @profileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get profileDefaultName;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Student profile'**
  String get profileTitle;

  /// No description provided for @profileEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit info'**
  String get profileEditTooltip;

  /// No description provided for @profileSectionPerformance.
  ///
  /// In en, this message translates to:
  /// **'Academic Performance'**
  String get profileSectionPerformance;

  /// No description provided for @profileAllTimeBadge.
  ///
  /// In en, this message translates to:
  /// **'ALL-TIME'**
  String get profileAllTimeBadge;

  /// No description provided for @profileSinceDate.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String profileSinceDate(String date);

  /// No description provided for @profileNoRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get profileNoRecordsYet;

  /// No description provided for @profileFocusCyclesTitle.
  ///
  /// In en, this message translates to:
  /// **'FOCUS CYCLES'**
  String get profileFocusCyclesTitle;

  /// No description provided for @profileCompletedSessionsSub.
  ///
  /// In en, this message translates to:
  /// **'Sessions completed'**
  String get profileCompletedSessionsSub;

  /// No description provided for @profileEvaluationsTitle.
  ///
  /// In en, this message translates to:
  /// **'EVALUATIONS'**
  String get profileEvaluationsTitle;

  /// No description provided for @profileCompletedPctSub.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Completed'**
  String profileCompletedPctSub(int percent);

  /// No description provided for @profileStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'CONSISTENCY'**
  String get profileStreakTitle;

  /// No description provided for @profileRecordSub.
  ///
  /// In en, this message translates to:
  /// **'Record: {count} {count, plural, =1{day} other{days}}'**
  String profileRecordSub(int count);

  /// No description provided for @profileNoActiveStreak.
  ///
  /// In en, this message translates to:
  /// **'No active streak'**
  String get profileNoActiveStreak;

  /// No description provided for @profileActiveSubjectsSection.
  ///
  /// In en, this message translates to:
  /// **'Active Subjects'**
  String get profileActiveSubjectsSection;

  /// No description provided for @profileDistributionSub.
  ///
  /// In en, this message translates to:
  /// **'Time distribution by subject'**
  String get profileDistributionSub;

  /// No description provided for @profileManageBtn.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get profileManageBtn;

  /// No description provided for @profileNoActiveSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'No active subjects'**
  String get profileNoActiveSubjectsTitle;

  /// No description provided for @profileNoActiveSubjectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add or activate subjects to view their progress here.'**
  String get profileNoActiveSubjectsDesc;

  /// No description provided for @profileViewSubjectsBtn.
  ///
  /// In en, this message translates to:
  /// **'View subjects'**
  String get profileViewSubjectsBtn;

  /// No description provided for @profileAccumulatedHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h accumulated'**
  String profileAccumulatedHours(int hours);

  /// No description provided for @profileCyclesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cycles'**
  String profileCyclesCount(int count);

  /// No description provided for @profileUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSnackbar;

  /// No description provided for @profileAvatarPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your student avatar'**
  String get profileAvatarPickerTitle;

  /// No description provided for @profileUseInitialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Use my initials'**
  String get profileUseInitialsTitle;

  /// No description provided for @profileUseInitialsSub.
  ///
  /// In en, this message translates to:
  /// **'Show initials \"{initials}\" on terracotta background'**
  String profileUseInitialsSub(String initials);

  /// No description provided for @profileAcademicAvatarsHeader.
  ///
  /// In en, this message translates to:
  /// **'ACADEMIC AVATARS'**
  String get profileAcademicAvatarsHeader;

  /// No description provided for @profileCustomImageHeader.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM IMAGE (LOCAL)'**
  String get profileCustomImageHeader;

  /// No description provided for @profilePickDeviceImage.
  ///
  /// In en, this message translates to:
  /// **'Select image from device'**
  String get profilePickDeviceImage;

  /// No description provided for @profileEditDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Student Profile'**
  String get profileEditDialogTitle;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profileChangePhoto;

  /// No description provided for @profileFullNameField.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileFullNameField;

  /// No description provided for @profileDegreeField.
  ///
  /// In en, this message translates to:
  /// **'Degree or Program'**
  String get profileDegreeField;

  /// No description provided for @avatarSemanticOpen.
  ///
  /// In en, this message translates to:
  /// **'Open student profile ({name})'**
  String avatarSemanticOpen(String name);

  /// No description provided for @avatarSemanticDefault.
  ///
  /// In en, this message translates to:
  /// **'Avatar of {name}'**
  String avatarSemanticDefault(String name);

  /// No description provided for @avatarSemanticChange.
  ///
  /// In en, this message translates to:
  /// **'Change avatar of {name}'**
  String avatarSemanticChange(String name);

  /// No description provided for @avatarSemanticProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile of {name}'**
  String avatarSemanticProfile(String name);

  /// No description provided for @avatarGrad.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get avatarGrad;

  /// No description provided for @avatarCode.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get avatarCode;

  /// No description provided for @avatarZen.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get avatarZen;

  /// No description provided for @avatarBooks.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get avatarBooks;

  /// No description provided for @avatarRocket.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get avatarRocket;

  /// No description provided for @avatarScience.
  ///
  /// In en, this message translates to:
  /// **'Scientist'**
  String get avatarScience;

  /// No description provided for @avatarCoffee.
  ///
  /// In en, this message translates to:
  /// **'Chef'**
  String get avatarCoffee;

  /// No description provided for @avatarMusic.
  ///
  /// In en, this message translates to:
  /// **'Musician'**
  String get avatarMusic;

  /// No description provided for @avatarArt.
  ///
  /// In en, this message translates to:
  /// **'Designer'**
  String get avatarArt;

  /// No description provided for @avatarFire.
  ///
  /// In en, this message translates to:
  /// **'Architect'**
  String get avatarFire;

  /// No description provided for @avatarLaptop.
  ///
  /// In en, this message translates to:
  /// **'Lawyer'**
  String get avatarLaptop;

  /// No description provided for @avatarStar.
  ///
  /// In en, this message translates to:
  /// **'Psychologist'**
  String get avatarStar;

  /// No description provided for @settingsGoalsSection.
  ///
  /// In en, this message translates to:
  /// **'Goals & Statistics'**
  String get settingsGoalsSection;

  /// No description provided for @settingsDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily study goal'**
  String get settingsDailyGoalTitle;

  /// No description provided for @settingsDailyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'Daily target to measure your progress today'**
  String get settingsDailyGoalSub;

  /// No description provided for @settingsWeeklyDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Study days per week'**
  String get settingsWeeklyDaysTitle;

  /// No description provided for @settingsWeeklyDaysSub.
  ///
  /// In en, this message translates to:
  /// **'Multiplies your daily goal to calculate global Statistics targets'**
  String get settingsWeeklyDaysSub;

  /// No description provided for @settingsWeeklyRefPrefix.
  ///
  /// In en, this message translates to:
  /// **'Weekly reference in Statistics: '**
  String get settingsWeeklyRefPrefix;

  /// No description provided for @settingsWeeklyRefValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} h/wk.'**
  String settingsWeeklyRefValue(int hours);

  /// No description provided for @settingsWeeklyRefFormula.
  ///
  /// In en, this message translates to:
  /// **' ({dailyHours} h × {days} {days, plural, =1{day} other{days}})'**
  String settingsWeeklyRefFormula(int dailyHours, int days);

  /// No description provided for @settingsSubjectWeeklyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal per subject'**
  String get settingsSubjectWeeklyGoalTitle;

  /// No description provided for @settingsSubjectWeeklyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'Show and configure a weekly target on each subject'**
  String get settingsSubjectWeeklyGoalSub;

  /// No description provided for @settingsPercentageStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Percentage statistics'**
  String get settingsPercentageStatsTitle;

  /// No description provided for @settingsPercentageStatsSub.
  ///
  /// In en, this message translates to:
  /// **'Use relative comparisons and percentages in Home and Statistics without showing accumulated hours'**
  String get settingsPercentageStatsSub;

  /// No description provided for @settingsTimerSection.
  ///
  /// In en, this message translates to:
  /// **'Focus Timer'**
  String get settingsTimerSection;

  /// No description provided for @settingsFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Deep concentration block'**
  String get settingsFocusSub;

  /// No description provided for @settingsShortBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Pause for hydration or stretching'**
  String get settingsShortBreakSub;

  /// No description provided for @settingsLongBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Deep recovery from mental fatigue'**
  String get settingsLongBreakSub;

  /// No description provided for @settingsCyclesSub.
  ///
  /// In en, this message translates to:
  /// **'Sessions before long break'**
  String get settingsCyclesSub;

  /// No description provided for @settingsAutoBreaksSub.
  ///
  /// In en, this message translates to:
  /// **'Immediate transition without touching screen'**
  String get settingsAutoBreaksSub;

  /// No description provided for @settingsAutoFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-start next pomodoro'**
  String get settingsAutoFocusTitle;

  /// No description provided for @settingsAutoFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Keep a continuous study momentum'**
  String get settingsAutoFocusSub;

  /// No description provided for @settingsKeepAwakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Prevent screen lock'**
  String get settingsKeepAwakeTitle;

  /// No description provided for @settingsKeepAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps the timer dial visible during the cycle'**
  String get settingsKeepAwakeSub;

  /// No description provided for @settingsSoundsSection.
  ///
  /// In en, this message translates to:
  /// **'Sounds & Notifications'**
  String get settingsSoundsSection;

  /// No description provided for @settingsCompletionAlarm.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro end alarm'**
  String get settingsCompletionAlarm;

  /// No description provided for @settingsBreakCompletionAlarm.
  ///
  /// In en, this message translates to:
  /// **'Break end alarm'**
  String get settingsBreakCompletionAlarm;

  /// No description provided for @settingsTestSound.
  ///
  /// In en, this message translates to:
  /// **'Test sound'**
  String get settingsTestSound;

  /// No description provided for @settingsStopSound.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get settingsStopSound;

  /// No description provided for @settingsSoundZen.
  ///
  /// In en, this message translates to:
  /// **'Zen bell'**
  String get settingsSoundZen;

  /// No description provided for @settingsSoundBowl.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get settingsSoundBowl;

  /// No description provided for @settingsSoundSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft tone'**
  String get settingsSoundSoft;

  /// No description provided for @settingsSoundCustomBtn.
  ///
  /// In en, this message translates to:
  /// **'Choose audio file'**
  String get settingsSoundCustomBtn;

  /// No description provided for @settingsSoundCustomSelected.
  ///
  /// In en, this message translates to:
  /// **'Custom: {name}'**
  String settingsSoundCustomSelected(String name);

  /// No description provided for @settingsSoundTooLong.
  ///
  /// In en, this message translates to:
  /// **'Audio file must be 30 seconds or shorter.'**
  String get settingsSoundTooLong;

  /// No description provided for @settingsSoundInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not load the selected audio file.'**
  String get settingsSoundInvalid;

  /// No description provided for @settingsAudioTrimTitle.
  ///
  /// In en, this message translates to:
  /// **'Select alarm segment'**
  String get settingsAudioTrimTitle;

  /// No description provided for @settingsAudioTrimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose up to 30 seconds from \"{name}\" ({duration}).'**
  String settingsAudioTrimSubtitle(String name, String duration);

  /// No description provided for @settingsAudioTrimStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get settingsAudioTrimStart;

  /// No description provided for @settingsAudioTrimEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get settingsAudioTrimEnd;

  /// No description provided for @settingsAudioTrimDuration.
  ///
  /// In en, this message translates to:
  /// **'Segment: {seconds}s (max 30s)'**
  String settingsAudioTrimDuration(int seconds);

  /// No description provided for @settingsAudioTrimLoop.
  ///
  /// In en, this message translates to:
  /// **'Repeat segment'**
  String get settingsAudioTrimLoop;

  /// No description provided for @settingsAudioTrimPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get settingsAudioTrimPlay;

  /// No description provided for @settingsAudioTrimPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get settingsAudioTrimPause;

  /// No description provided for @settingsAudioTrimSave.
  ///
  /// In en, this message translates to:
  /// **'Use this segment'**
  String get settingsAudioTrimSave;

  /// No description provided for @settingsLiveNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Live notification during session'**
  String get settingsLiveNotifTitle;

  /// No description provided for @settingsLiveNotifSub.
  ///
  /// In en, this message translates to:
  /// **'Shows the active task and timer pinned in the notification bar'**
  String get settingsLiveNotifSub;

  /// No description provided for @settingsUnattendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unattended subject alert'**
  String get settingsUnattendedTitle;

  /// No description provided for @settingsUnattendedSub.
  ///
  /// In en, this message translates to:
  /// **'Alert when days pass without sessions in an active subject'**
  String get settingsUnattendedSub;

  /// No description provided for @settingsPriorityNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Priority activity notice'**
  String get settingsPriorityNoticeTitle;

  /// No description provided for @settingsPriorityNoticeSub.
  ///
  /// In en, this message translates to:
  /// **'Days in advance to notify priority activities'**
  String get settingsPriorityNoticeSub;

  /// No description provided for @settingsAcademicSection.
  ///
  /// In en, this message translates to:
  /// **'Academic & Term Closure'**
  String get settingsAcademicSection;

  /// No description provided for @settingsCourseClosureTitle.
  ///
  /// In en, this message translates to:
  /// **'End-of-Term Closure'**
  String get settingsCourseClosureTitle;

  /// No description provided for @settingsCourseClosureSub.
  ///
  /// In en, this message translates to:
  /// **'Review and classify your subjects to decide which continue next term and which are passed or finished.'**
  String get settingsCourseClosureSub;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backups & Storage'**
  String get settingsBackupSection;

  /// No description provided for @settingsAutoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Periodic automatic backup'**
  String get settingsAutoBackupTitle;

  /// No description provided for @settingsAutoBackupOnSub.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days an internal backup will be created'**
  String settingsAutoBackupOnSub(int days);

  /// No description provided for @settingsAutoBackupOffSub.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup disabled'**
  String get settingsAutoBackupOffSub;

  /// No description provided for @settingsBackupFreqTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup frequency'**
  String get settingsBackupFreqTitle;

  /// No description provided for @settingsLastBackupDate.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String settingsLastBackupDate(String date);

  /// No description provided for @settingsFirstBackupPending.
  ///
  /// In en, this message translates to:
  /// **'First backup pending'**
  String get settingsFirstBackupPending;

  /// No description provided for @settingsCreateLocalBackup.
  ///
  /// In en, this message translates to:
  /// **'Create local backup'**
  String get settingsCreateLocalBackup;

  /// No description provided for @settingsSnapshotSaved.
  ///
  /// In en, this message translates to:
  /// **'Snapshot saved on device'**
  String get settingsSnapshotSaved;

  /// No description provided for @settingsSnapshotSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 snapshot saved on device (max 5)} other{{count} snapshots saved on device (max 5)}}'**
  String settingsSnapshotSavedCount(int count);

  /// No description provided for @settingsCreateLocalBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Create an internal restore point on your phone'**
  String get settingsCreateLocalBackupSub;

  /// No description provided for @settingsLocalBackupCreated.
  ///
  /// In en, this message translates to:
  /// **'Local backup created ({date}).'**
  String settingsLocalBackupCreated(String date);

  /// No description provided for @autoBackupToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup saved'**
  String get autoBackupToastTitle;

  /// No description provided for @autoBackupToastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your study data is safely backed up on this device.'**
  String get autoBackupToastSubtitle;

  /// No description provided for @settingsRestoreLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Local Backup'**
  String get settingsRestoreLocalTitle;

  /// No description provided for @settingsRestoreLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Data will be restored from the selected local backup:\n\n• Date: {date}\n• File: {file}\n\nDo you want to overwrite current data?'**
  String settingsRestoreLocalBody(String date, String file);

  /// No description provided for @settingsRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsRestoreAction;

  /// No description provided for @settingsLocalRestoredSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Local backup restored successfully!'**
  String get settingsLocalRestoredSnackbar;

  /// No description provided for @settingsRestoreLocalTile.
  ///
  /// In en, this message translates to:
  /// **'Restore latest backup'**
  String get settingsRestoreLocalTile;

  /// No description provided for @settingsRestoreLocalSub.
  ///
  /// In en, this message translates to:
  /// **'Restore the most recent snapshot saved in the app'**
  String get settingsRestoreLocalSub;

  /// No description provided for @settingsChooseBackupTile.
  ///
  /// In en, this message translates to:
  /// **'Choose backup to restore'**
  String get settingsChooseBackupTile;

  /// No description provided for @settingsChooseBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Select from your saved local backups ({count}/5)'**
  String settingsChooseBackupSub(int count);

  /// No description provided for @settingsChooseBackupEmptySub.
  ///
  /// In en, this message translates to:
  /// **'No local backups saved yet'**
  String get settingsChooseBackupEmptySub;

  /// No description provided for @settingsChooseBackupSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose backup to restore'**
  String get settingsChooseBackupSheetTitle;

  /// No description provided for @settingsChooseBackupSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The 5 most recent local backups are kept'**
  String get settingsChooseBackupSheetSubtitle;

  /// No description provided for @settingsLatestBackupBadge.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get settingsLatestBackupBadge;

  /// No description provided for @settingsExportJsonTile.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON file (.json)'**
  String get settingsExportJsonTile;

  /// No description provided for @settingsExportJsonSub.
  ///
  /// In en, this message translates to:
  /// **'Export subjects, tasks, and sessions in portable JSON format'**
  String get settingsExportJsonSub;

  /// No description provided for @settingsImportJsonTile.
  ///
  /// In en, this message translates to:
  /// **'Import from JSON file (.json)'**
  String get settingsImportJsonTile;

  /// No description provided for @settingsImportJsonSub.
  ///
  /// In en, this message translates to:
  /// **'Select a .json file from your explorer to load data'**
  String get settingsImportJsonSub;

  /// No description provided for @settingsImportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Import JSON File'**
  String get settingsImportDialogTitle;

  /// No description provided for @settingsFileLabel.
  ///
  /// In en, this message translates to:
  /// **'File: {name}'**
  String settingsFileLabel(String name);

  /// No description provided for @settingsDetectedContent.
  ///
  /// In en, this message translates to:
  /// **'Detected content:'**
  String get settingsDetectedContent;

  /// No description provided for @settingsImportSubjectsCount.
  ///
  /// In en, this message translates to:
  /// **'• {count} subjects'**
  String settingsImportSubjectsCount(int count);

  /// No description provided for @settingsImportEventsCount.
  ///
  /// In en, this message translates to:
  /// **'• {count} activities'**
  String settingsImportEventsCount(int count);

  /// No description provided for @settingsImportSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'• {count} study sessions'**
  String settingsImportSessionsCount(int count);

  /// No description provided for @settingsImportConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you want to restore and import this data into the app?'**
  String get settingsImportConfirmPrompt;

  /// No description provided for @settingsImportBtn.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImportBtn;

  /// No description provided for @settingsImportedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully from {file}!'**
  String settingsImportedSnackbar(String file);

  /// No description provided for @settingsDeleteAllTile.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data'**
  String get settingsDeleteAllTile;

  /// No description provided for @settingsDeleteAllSub.
  ///
  /// In en, this message translates to:
  /// **'Irreversible action on internal storage'**
  String get settingsDeleteAllSub;

  /// No description provided for @settingsDeleteAllDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data?'**
  String get settingsDeleteAllDialogTitle;

  /// No description provided for @settingsDeleteAllDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete all subjects, tasks, study sessions, and settings from this device, returning the app to its initial welcome state.'**
  String get settingsDeleteAllDialogBody;

  /// No description provided for @settingsDeleteAllBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get settingsDeleteAllBtn;

  /// No description provided for @settingsSystemPrefsSection.
  ///
  /// In en, this message translates to:
  /// **'System Preferences'**
  String get settingsSystemPrefsSection;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual appearance'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeSub.
  ///
  /// In en, this message translates to:
  /// **'Designed with calm and high contrast'**
  String get settingsThemeSub;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSub.
  ///
  /// In en, this message translates to:
  /// **'System language or manual selection'**
  String get settingsLanguageSub;

  /// No description provided for @settingsTimeFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settingsTimeFormatTitle;

  /// No description provided for @settingsTimeFormatSub.
  ///
  /// In en, this message translates to:
  /// **'Clock display style'**
  String get settingsTimeFormatSub;

  /// No description provided for @settingsTime24h.
  ///
  /// In en, this message translates to:
  /// **'24 h'**
  String get settingsTime24h;

  /// No description provided for @settingsTime12h.
  ///
  /// In en, this message translates to:
  /// **'12 h'**
  String get settingsTime12h;

  /// No description provided for @settingsWeekStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start of week'**
  String get settingsWeekStartTitle;

  /// No description provided for @settingsWeekStartSub.
  ///
  /// In en, this message translates to:
  /// **'Calendar and weekly metrics'**
  String get settingsWeekStartSub;

  /// No description provided for @settingsMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get settingsMonday;

  /// No description provided for @settingsSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get settingsSunday;

  /// No description provided for @settingsResetDefaultsBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset default settings'**
  String get settingsResetDefaultsBtn;

  /// No description provided for @settingsResetDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset default settings?'**
  String get settingsResetDefaultsTitle;

  /// No description provided for @settingsResetDefaultsBody.
  ///
  /// In en, this message translates to:
  /// **'This will restore default Pomodoro values (25 min focus, 5 min short break, 15 min long break, 4 cycles per round), daily goal (3 h), sound, and system preferences.\n\nYour subjects, activities, and session history will remain intact.'**
  String get settingsResetDefaultsBody;

  /// No description provided for @settingsResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsResetAction;

  /// No description provided for @settingsResetSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Settings restored to defaults.'**
  String get settingsResetSnackbar;

  /// No description provided for @settingsDiagnosticsSection.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & Support'**
  String get settingsDiagnosticsSection;

  /// No description provided for @settingsNoErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recorded errors'**
  String get settingsNoErrorsTitle;

  /// No description provided for @settingsNoErrorsSub.
  ///
  /// In en, this message translates to:
  /// **'If an issue occurs, its code will appear here so you can send it to support.'**
  String get settingsNoErrorsSub;

  /// No description provided for @settingsTapReportHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an entry to view or copy its support code'**
  String get settingsTapReportHint;

  /// No description provided for @settingsClearBtn.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearBtn;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays here'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyBadge.
  ///
  /// In en, this message translates to:
  /// **'100% local'**
  String get settingsPrivacyBadge;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your subjects, tasks, and sessions are stored only on this device, with no accounts or cloud. Before switching phones or uninstalling, export a backup first.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsDebugSection.
  ///
  /// In en, this message translates to:
  /// **'Developer Tools (Debug)'**
  String get settingsDebugSection;

  /// No description provided for @settingsLoadDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Load demo data'**
  String get settingsLoadDemoTitle;

  /// No description provided for @settingsLoadDemoSub.
  ///
  /// In en, this message translates to:
  /// **'Populates sample subjects, deliverables, and sessions (saves a local backup first).'**
  String get settingsLoadDemoSub;

  /// No description provided for @settingsLoadDemoLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the sample data.'**
  String get settingsLoadDemoLanguageBody;

  /// No description provided for @settingsDemoLoadedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Demo data loaded.'**
  String get settingsDemoLoadedSnackbar;

  /// No description provided for @settingsDebugAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Test alerts and notifications'**
  String get settingsDebugAlertsTitle;

  /// No description provided for @settingsDebugAlertsDelayedSub.
  ///
  /// In en, this message translates to:
  /// **'Schedules the real alarm 5 seconds ahead to test lock screen or background.'**
  String get settingsDebugAlertsDelayedSub;

  /// No description provided for @settingsDebugAlertsInstantSub.
  ///
  /// In en, this message translates to:
  /// **'Fires the system notification immediately (and sound for timer alerts).'**
  String get settingsDebugAlertsInstantSub;

  /// No description provided for @settingsDebugInstant.
  ///
  /// In en, this message translates to:
  /// **'Instant'**
  String get settingsDebugInstant;

  /// No description provided for @settingsDebugIn5s.
  ///
  /// In en, this message translates to:
  /// **'In 5s (bg)'**
  String get settingsDebugIn5s;

  /// No description provided for @settingsDebugScheduledToast.
  ///
  /// In en, this message translates to:
  /// **'{label} scheduled in 5s (you can lock the screen).'**
  String settingsDebugScheduledToast(String label);

  /// No description provided for @settingsDebugTriggeredToast.
  ///
  /// In en, this message translates to:
  /// **'Alert triggered: {label}'**
  String settingsDebugTriggeredToast(String label);

  /// No description provided for @settingsDebugPomoFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro end (focus)'**
  String get settingsDebugPomoFocusTitle;

  /// No description provided for @settingsDebugPomoFocusSub.
  ///
  /// In en, this message translates to:
  /// **'Notification and \"{sound}\" alarm on {subject}'**
  String settingsDebugPomoFocusSub(String sound, String subject);

  /// No description provided for @settingsDebugShortBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Short break end'**
  String get settingsDebugShortBreakTitle;

  /// No description provided for @settingsDebugShortBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Short pause end alert and return to study'**
  String get settingsDebugShortBreakSub;

  /// No description provided for @settingsDebugLongBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Long break end'**
  String get settingsDebugLongBreakTitle;

  /// No description provided for @settingsDebugLongBreakSub.
  ///
  /// In en, this message translates to:
  /// **'Alert after completing a full round of cycles'**
  String get settingsDebugLongBreakSub;

  /// No description provided for @settingsDebugCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Real countdown at 5s from end'**
  String get settingsDebugCountdownTitle;

  /// No description provided for @settingsDebugShortBreakCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Short break at 5s from end'**
  String get settingsDebugShortBreakCountdownTitle;

  /// No description provided for @homeBlocksAverageSub.
  ///
  /// In en, this message translates to:
  /// **'Avg. {duration} per block'**
  String homeBlocksAverageSub(String duration);

  /// No description provided for @homeBlocksGlobalAverageSub.
  ///
  /// In en, this message translates to:
  /// **'Global avg. {duration}'**
  String homeBlocksGlobalAverageSub(String duration);

  /// No description provided for @settingsDebugLongBreakCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Long break at 5s from end'**
  String get settingsDebugLongBreakCountdownTitle;

  /// No description provided for @settingsDebugBreakCountdownSub.
  ///
  /// In en, this message translates to:
  /// **'Opens active session at 00:05 to test the break end transition'**
  String get settingsDebugBreakCountdownSub;

  /// No description provided for @settingsDebugCountdownSub.
  ///
  /// In en, this message translates to:
  /// **'Opens active session at 00:05 to test real transition without fake hours'**
  String get settingsDebugCountdownSub;

  /// No description provided for @settingsDebugUnattendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unattended subject (with days without study)'**
  String get settingsDebugUnattendedTitle;

  /// No description provided for @settingsDebugUnattendedSub.
  ///
  /// In en, this message translates to:
  /// **'Simulates more than {days} days without studying {subject}'**
  String settingsDebugUnattendedSub(int days, String subject);

  /// No description provided for @settingsDebugNoSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Unattended subject (no first session)'**
  String get settingsDebugNoSessionTitle;

  /// No description provided for @settingsDebugNoSessionSub.
  ///
  /// In en, this message translates to:
  /// **'Variant when {subject} has no recorded pomodoros yet'**
  String settingsDebugNoSessionSub(String subject);

  /// No description provided for @settingsDebugPriorityTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming priority activity'**
  String get settingsDebugPriorityTitle;

  /// No description provided for @settingsDebugPrioritySub.
  ///
  /// In en, this message translates to:
  /// **'Reminder {days} {days, plural, =1{day} other{days}} in advance'**
  String settingsDebugPrioritySub(int days);

  /// No description provided for @settingsDebugClosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Term Closure (expired subject)'**
  String get settingsDebugClosureTitle;

  /// No description provided for @settingsDebugClosureSub.
  ///
  /// In en, this message translates to:
  /// **'Opens the expired period resolution screen'**
  String get settingsDebugClosureSub;

  /// No description provided for @settingsDebugErrorModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic alert modal (HTS-*)'**
  String get settingsDebugErrorModalTitle;

  /// No description provided for @settingsDebugErrorModalSub.
  ///
  /// In en, this message translates to:
  /// **'Previews support dialog without saving errors to history'**
  String get settingsDebugErrorModalSub;

  /// No description provided for @settingsDebugGoalModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Completed activity modal'**
  String get settingsDebugGoalModalTitle;

  /// No description provided for @settingsDebugGoalModalSub.
  ///
  /// In en, this message translates to:
  /// **'Previews the goal-achieved dialog without modifying activities'**
  String get settingsDebugGoalModalSub;

  /// No description provided for @settingsDebugGoalModalSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem Set 3'**
  String get settingsDebugGoalModalSampleTitle;

  /// No description provided for @settingsDebugGoalModalSampleSubject.
  ///
  /// In en, this message translates to:
  /// **'Calculus II'**
  String get settingsDebugGoalModalSampleSubject;

  /// No description provided for @settingsDebugTimerJumpTitle.
  ///
  /// In en, this message translates to:
  /// **'Set timer minute'**
  String get settingsDebugTimerJumpTitle;

  /// No description provided for @settingsDebugTimerJumpSub.
  ///
  /// In en, this message translates to:
  /// **'Jump Pomodoro (remaining) or Unbounded (elapsed) to any minute'**
  String get settingsDebugTimerJumpSub;

  /// No description provided for @settingsDebugTimerJumpMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get settingsDebugTimerJumpMinutesLabel;

  /// No description provided for @settingsDebugTimerJumpPomodoroHint.
  ///
  /// In en, this message translates to:
  /// **'Sets remaining time on the current Pomodoro phase.'**
  String get settingsDebugTimerJumpPomodoroHint;

  /// No description provided for @settingsDebugTimerJumpUnboundedHint.
  ///
  /// In en, this message translates to:
  /// **'Sets elapsed time on the Unbounded stopwatch.'**
  String get settingsDebugTimerJumpUnboundedHint;

  /// No description provided for @settingsDebugTimerJumpApplyBtn.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get settingsDebugTimerJumpApplyBtn;

  /// No description provided for @settingsDebugAutoBackupToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup top toast'**
  String get settingsDebugAutoBackupToastTitle;

  /// No description provided for @settingsDebugAutoBackupToastSub.
  ///
  /// In en, this message translates to:
  /// **'Previews the top backup toast without writing a backup file'**
  String get settingsDebugAutoBackupToastSub;

  /// No description provided for @notifChannelPomoName.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro Timer'**
  String get notifChannelPomoName;

  /// No description provided for @notifChannelPomoDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications and alerts when focus sessions and breaks finish'**
  String get notifChannelPomoDesc;

  /// No description provided for @notifChannelOngoingName.
  ///
  /// In en, this message translates to:
  /// **'Ongoing session'**
  String get notifChannelOngoingName;

  /// No description provided for @notifChannelOngoingDesc.
  ///
  /// In en, this message translates to:
  /// **'Persistent notification with real-time progress of the active timer'**
  String get notifChannelOngoingDesc;

  /// No description provided for @notifChannelPriorityName.
  ///
  /// In en, this message translates to:
  /// **'Priority Activities'**
  String get notifChannelPriorityName;

  /// No description provided for @notifChannelPriorityDesc.
  ///
  /// In en, this message translates to:
  /// **'Advance alerts for priority activities'**
  String get notifChannelPriorityDesc;

  /// No description provided for @notifChannelUnattendedName.
  ///
  /// In en, this message translates to:
  /// **'Unattended Subjects'**
  String get notifChannelUnattendedName;

  /// No description provided for @notifChannelUnattendedDesc.
  ///
  /// In en, this message translates to:
  /// **'Alerts for active subjects with days without study sessions'**
  String get notifChannelUnattendedDesc;

  /// No description provided for @notifPomoFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro completed!'**
  String get notifPomoFocusTitle;

  /// No description provided for @notifPomoFocusBodyNamed.
  ///
  /// In en, this message translates to:
  /// **'You completed your {subject} session. Time for a break!'**
  String notifPomoFocusBodyNamed(String subject);

  /// No description provided for @notifPomoFocusBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Great job! You completed your study block. Take a break!'**
  String get notifPomoFocusBodyGeneric;

  /// No description provided for @notifPomoShortBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Break finished!'**
  String get notifPomoShortBreakTitle;

  /// No description provided for @notifPomoShortBreakBody.
  ///
  /// In en, this message translates to:
  /// **'Your short break is over. Ready to focus again?'**
  String get notifPomoShortBreakBody;

  /// No description provided for @notifPomoLongBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Long break finished!'**
  String get notifPomoLongBreakTitle;

  /// No description provided for @notifPomoLongBreakBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve recharged your energy. Time to start a new focus round!'**
  String get notifPomoLongBreakBody;

  /// No description provided for @notifPriorityBody.
  ///
  /// In en, this message translates to:
  /// **'{subject} activity due on {date} ({days} notice). Don\'t leave it for the last minute!'**
  String notifPriorityBody(String subject, String date, String days);

  /// No description provided for @notifUnattendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t neglect {subject}!'**
  String notifUnattendedTitle(String subject);

  /// No description provided for @notifUnattendedNoSessionsBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t recorded any sessions in {subject} yet. Dedicate a pomodoro today!'**
  String notifUnattendedNoSessionsBody(String subject);

  /// No description provided for @notifUnattendedDaysBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve gone over {days} without studying {subject}. Keep the pace with a session!'**
  String notifUnattendedDaysBody(String days, String subject);

  /// No description provided for @notifOngoingStartPrefix.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String notifOngoingStartPrefix(String time);

  /// No description provided for @notifOngoingPausedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Paused · Started {time}'**
  String notifOngoingPausedPrefix(String time);

  /// No description provided for @notifOngoingShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get notifOngoingShortBreak;

  /// No description provided for @notifOngoingLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get notifOngoingLongBreak;

  /// No description provided for @notifOngoingBtnPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get notifOngoingBtnPause;

  /// No description provided for @notifOngoingBtnResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get notifOngoingBtnResume;

  /// No description provided for @notifOngoingBtnBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get notifOngoingBtnBreak;

  /// No description provided for @notifOngoingBtnFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get notifOngoingBtnFocus;

  /// No description provided for @notifOngoingBtnSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notifOngoingBtnSave;

  /// No description provided for @notifOngoingBtnReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get notifOngoingBtnReset;

  /// No description provided for @backupShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Have to Study Backup ({date})'**
  String backupShareSubject(String date);

  /// No description provided for @backupShareText.
  ///
  /// In en, this message translates to:
  /// **'Full data export from Have to Study in JSON format.'**
  String get backupShareText;

  /// No description provided for @errorModalCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close alert'**
  String get errorModalCloseTooltip;

  /// No description provided for @errorModalSupportCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Support code (send it along with what you were doing)'**
  String get errorModalSupportCodeLabel;

  /// No description provided for @errorModalCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get errorModalCopied;

  /// No description provided for @errorModalCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get errorModalCopy;

  /// No description provided for @errorModalHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide technical details'**
  String get errorModalHideDetails;

  /// No description provided for @errorModalShowDetails.
  ///
  /// In en, this message translates to:
  /// **'View technical details'**
  String get errorModalShowDetails;

  /// No description provided for @errorModalModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get errorModalModule;

  /// No description provided for @errorModalException.
  ///
  /// In en, this message translates to:
  /// **'Exception'**
  String get errorModalException;

  /// No description provided for @errorModalOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get errorModalOrigin;

  /// No description provided for @errorModalTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get errorModalTime;

  /// No description provided for @errorModalReportCopied.
  ///
  /// In en, this message translates to:
  /// **'Report copied'**
  String get errorModalReportCopied;

  /// No description provided for @errorModalCopyReport.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get errorModalCopyReport;

  /// No description provided for @errorModalSendSupport.
  ///
  /// In en, this message translates to:
  /// **'Send to support'**
  String get errorModalSendSupport;

  /// No description provided for @errorModalSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send error'**
  String get errorModalSendCode;

  /// No description provided for @errorSummaryCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get errorSummaryCode;

  /// No description provided for @errorSummaryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get errorSummaryCategory;

  /// No description provided for @errorSummaryModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get errorSummaryModule;

  /// No description provided for @errorSummaryException.
  ///
  /// In en, this message translates to:
  /// **'Exception'**
  String get errorSummaryException;

  /// No description provided for @errorSummaryLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get errorSummaryLocation;

  /// No description provided for @errorSummaryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get errorSummaryDate;

  /// No description provided for @errorModalShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Have to Study Error Report · {code}'**
  String errorModalShareSubject(String code);

  /// No description provided for @errorModalShareBody.
  ///
  /// In en, this message translates to:
  /// **'{summary}\n\nWhat I was doing when it happened:\n[Briefly describe the steps here]'**
  String errorModalShareBody(String summary);

  /// No description provided for @errOriginApp.
  ///
  /// In en, this message translates to:
  /// **'Startup & Core'**
  String get errOriginApp;

  /// No description provided for @errOriginPomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro Timer'**
  String get errOriginPomodoro;

  /// No description provided for @errOriginActiveSession.
  ///
  /// In en, this message translates to:
  /// **'Active Session'**
  String get errOriginActiveSession;

  /// No description provided for @errOriginSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects & Term'**
  String get errOriginSubjects;

  /// No description provided for @errOriginEvents.
  ///
  /// In en, this message translates to:
  /// **'Activities & Deliverables'**
  String get errOriginEvents;

  /// No description provided for @errOriginCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get errOriginCalendar;

  /// No description provided for @errOriginStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get errOriginStatistics;

  /// No description provided for @errOriginProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile & Avatar'**
  String get errOriginProfile;

  /// No description provided for @errOriginSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings & Backups'**
  String get errOriginSettings;

  /// No description provided for @errOriginOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get errOriginOnboarding;

  /// No description provided for @errOriginDatabase.
  ///
  /// In en, this message translates to:
  /// **'Local Database'**
  String get errOriginDatabase;

  /// No description provided for @errDb101Title.
  ///
  /// In en, this message translates to:
  /// **'Could not open your local database'**
  String get errDb101Title;

  /// No description provided for @errDb101Msg.
  ///
  /// In en, this message translates to:
  /// **'The app\'s internal storage did not respond while starting or updating data.'**
  String get errDb101Msg;

  /// No description provided for @errDb101Rec.
  ///
  /// In en, this message translates to:
  /// **'Close the app completely and reopen it. If it persists, check that your phone has free space.'**
  String get errDb101Rec;

  /// No description provided for @errDb102Title.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes'**
  String get errDb102Title;

  /// No description provided for @errDb102Msg.
  ///
  /// In en, this message translates to:
  /// **'A reference to a subject or activity that no longer exists was detected.'**
  String get errDb102Msg;

  /// No description provided for @errDb102Rec.
  ///
  /// In en, this message translates to:
  /// **'Go back to the previous screen to refresh the list and try again.'**
  String get errDb102Rec;

  /// No description provided for @errDb103Title.
  ///
  /// In en, this message translates to:
  /// **'Could not write to device storage'**
  String get errDb103Title;

  /// No description provided for @errDb103Msg.
  ///
  /// In en, this message translates to:
  /// **'The system blocked local saving or there is no storage space left.'**
  String get errDb103Msg;

  /// No description provided for @errDb103Rec.
  ///
  /// In en, this message translates to:
  /// **'Free up storage space on your device and repeat the action.'**
  String get errDb103Rec;

  /// No description provided for @errDb104Title.
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved data'**
  String get errDb104Title;

  /// No description provided for @errDb104Msg.
  ///
  /// In en, this message translates to:
  /// **'A problem occurred while reading your subjects, deliverables, or study history.'**
  String get errDb104Msg;

  /// No description provided for @errDb104Rec.
  ///
  /// In en, this message translates to:
  /// **'Restart the app. If you have a local backup, you can restore it from Settings.'**
  String get errDb104Rec;

  /// No description provided for @errDb105Title.
  ///
  /// In en, this message translates to:
  /// **'Data reset did not complete'**
  String get errDb105Title;

  /// No description provided for @errDb105Msg.
  ///
  /// In en, this message translates to:
  /// **'An active operation prevented clearing internal storage completely.'**
  String get errDb105Msg;

  /// No description provided for @errDb105Rec.
  ///
  /// In en, this message translates to:
  /// **'Stop any active study session and try again from Settings.'**
  String get errDb105Rec;

  /// No description provided for @errBkp201Title.
  ///
  /// In en, this message translates to:
  /// **'The selected file is not valid JSON'**
  String get errBkp201Title;

  /// No description provided for @errBkp201Msg.
  ///
  /// In en, this message translates to:
  /// **'The file is incomplete or its text format has been altered.'**
  String get errBkp201Msg;

  /// No description provided for @errBkp201Rec.
  ///
  /// In en, this message translates to:
  /// **'Select a .json file generated from \"Export\" in Have to Study without editing it manually.'**
  String get errBkp201Rec;

  /// No description provided for @errBkp202Title.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Have to Study backup'**
  String get errBkp202Title;

  /// No description provided for @errBkp202Msg.
  ///
  /// In en, this message translates to:
  /// **'The document lacks the expected subject or session sections, or contains corrupted items.'**
  String get errBkp202Msg;

  /// No description provided for @errBkp202Rec.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file exported from the application.'**
  String get errBkp202Rec;

  /// No description provided for @errBkp203Title.
  ///
  /// In en, this message translates to:
  /// **'This backup requires updating the app'**
  String get errBkp203Title;

  /// No description provided for @errBkp203Msg.
  ///
  /// In en, this message translates to:
  /// **'The backup was created with a newer version of Have to Study.'**
  String get errBkp203Msg;

  /// No description provided for @errBkp203Rec.
  ///
  /// In en, this message translates to:
  /// **'Update the app from Google Play and import the file again.'**
  String get errBkp203Rec;

  /// No description provided for @errBkp204Title.
  ///
  /// In en, this message translates to:
  /// **'No saved local backup was found'**
  String get errBkp204Title;

  /// No description provided for @errBkp204Msg.
  ///
  /// In en, this message translates to:
  /// **'An internal backup has not been generated on this device yet or was deleted.'**
  String get errBkp204Msg;

  /// No description provided for @errBkp204Rec.
  ///
  /// In en, this message translates to:
  /// **'Create a local backup in Settings first or use \"Import from JSON file\".'**
  String get errBkp204Rec;

  /// No description provided for @errBkp205Title.
  ///
  /// In en, this message translates to:
  /// **'Could not save the local backup'**
  String get errBkp205Title;

  /// No description provided for @errBkp205Msg.
  ///
  /// In en, this message translates to:
  /// **'The system prevented writing the backup file in the internal directory.'**
  String get errBkp205Msg;

  /// No description provided for @errBkp205Rec.
  ///
  /// In en, this message translates to:
  /// **'Check your phone\'s free space and try again.'**
  String get errBkp205Rec;

  /// No description provided for @errBkp206Title.
  ///
  /// In en, this message translates to:
  /// **'Could not export the JSON file'**
  String get errBkp206Title;

  /// No description provided for @errBkp206Msg.
  ///
  /// In en, this message translates to:
  /// **'Preparing the temporary document or opening the share sheet failed.'**
  String get errBkp206Msg;

  /// No description provided for @errBkp206Rec.
  ///
  /// In en, this message translates to:
  /// **'Tap export again and pick a destination app or folder on your device.'**
  String get errBkp206Rec;

  /// No description provided for @errBkp207Title.
  ///
  /// In en, this message translates to:
  /// **'Restore stopped to protect your data'**
  String get errBkp207Title;

  /// No description provided for @errBkp207Msg.
  ///
  /// In en, this message translates to:
  /// **'A problem occurred while importing records. Your current data has not been modified.'**
  String get errBkp207Msg;

  /// No description provided for @errBkp207Rec.
  ///
  /// In en, this message translates to:
  /// **'Verify the backup file is intact and try again.'**
  String get errBkp207Rec;

  /// No description provided for @errFil301Title.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file picker'**
  String get errFil301Title;

  /// No description provided for @errFil301Msg.
  ///
  /// In en, this message translates to:
  /// **'Android\'s file explorer or gallery did not respond in time.'**
  String get errFil301Msg;

  /// No description provided for @errFil301Rec.
  ///
  /// In en, this message translates to:
  /// **'Close other background apps and try again.'**
  String get errFil301Rec;

  /// No description provided for @errFil302Title.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file'**
  String get errFil302Title;

  /// No description provided for @errFil302Msg.
  ///
  /// In en, this message translates to:
  /// **'The file may only be in the cloud or Android did not grant access.'**
  String get errFil302Msg;

  /// No description provided for @errFil302Rec.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of the file in your phone\'s internal storage and select it again.'**
  String get errFil302Rec;

  /// No description provided for @errFil303Title.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile picture'**
  String get errFil303Title;

  /// No description provided for @errFil303Msg.
  ///
  /// In en, this message translates to:
  /// **'Saving the selected image in the app\'s private storage failed.'**
  String get errFil303Msg;

  /// No description provided for @errFil303Rec.
  ///
  /// In en, this message translates to:
  /// **'Try another JPG or PNG image from your local gallery.'**
  String get errFil303Rec;

  /// No description provided for @errNtf401Title.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare local alerts'**
  String get errNtf401Title;

  /// No description provided for @errNtf401Msg.
  ///
  /// In en, this message translates to:
  /// **'The device notification service did not respond during setup.'**
  String get errNtf401Msg;

  /// No description provided for @errNtf401Rec.
  ///
  /// In en, this message translates to:
  /// **'You can keep studying normally; restart the app if you need to enable alerts.'**
  String get errNtf401Rec;

  /// No description provided for @errNtf402Title.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled on your phone'**
  String get errNtf402Title;

  /// No description provided for @errNtf402Msg.
  ///
  /// In en, this message translates to:
  /// **'Android has blocked notifications for Have to Study.'**
  String get errNtf402Msg;

  /// No description provided for @errNtf402Rec.
  ///
  /// In en, this message translates to:
  /// **'Enable them in System Settings → Apps → Have to Study → Notifications.'**
  String get errNtf402Rec;

  /// No description provided for @errNtf403Title.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule the reminder'**
  String get errNtf403Title;

  /// No description provided for @errNtf403Msg.
  ///
  /// In en, this message translates to:
  /// **'The operating system rejected scheduling the background alert.'**
  String get errNtf403Msg;

  /// No description provided for @errNtf403Rec.
  ///
  /// In en, this message translates to:
  /// **'Your data was saved anyway; edit the activity later if you want to reschedule the alert.'**
  String get errNtf403Rec;

  /// No description provided for @errTmr501Title.
  ///
  /// In en, this message translates to:
  /// **'Could not update timer state'**
  String get errTmr501Title;

  /// No description provided for @errTmr501Msg.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving the active study block\'s progress.'**
  String get errTmr501Msg;

  /// No description provided for @errTmr501Rec.
  ///
  /// In en, this message translates to:
  /// **'Pause and resume the timer to resynchronize it.'**
  String get errTmr501Rec;

  /// No description provided for @errTmr502Title.
  ///
  /// In en, this message translates to:
  /// **'Could not record the completed session'**
  String get errTmr502Title;

  /// No description provided for @errTmr502Msg.
  ///
  /// In en, this message translates to:
  /// **'The study block finished, but saving it to your local history failed.'**
  String get errTmr502Msg;

  /// No description provided for @errTmr502Rec.
  ///
  /// In en, this message translates to:
  /// **'Tap Retry to save the session without losing your progress.'**
  String get errTmr502Rec;

  /// No description provided for @errVal601Title.
  ///
  /// In en, this message translates to:
  /// **'Check the entered details'**
  String get errVal601Title;

  /// No description provided for @errVal601Msg.
  ///
  /// In en, this message translates to:
  /// **'One of the values or dates is outside the allowed range.'**
  String get errVal601Msg;

  /// No description provided for @errVal601Rec.
  ///
  /// In en, this message translates to:
  /// **'Check start dates, end dates, and goals before saving again.'**
  String get errVal601Rec;

  /// No description provided for @errVal602Title.
  ///
  /// In en, this message translates to:
  /// **'This action is no longer available'**
  String get errVal602Title;

  /// No description provided for @errVal602Msg.
  ///
  /// In en, this message translates to:
  /// **'The subject or activity status changed before completing the operation.'**
  String get errVal602Msg;

  /// No description provided for @errVal602Rec.
  ///
  /// In en, this message translates to:
  /// **'Refresh the screen and make sure the subject is still active.'**
  String get errVal602Rec;

  /// No description provided for @errUi901Title.
  ///
  /// In en, this message translates to:
  /// **'A problem occurred showing this section'**
  String get errUi901Title;

  /// No description provided for @errUi901Msg.
  ///
  /// In en, this message translates to:
  /// **'A visual component hit an unexpected state, but your data is intact.'**
  String get errUi901Msg;

  /// No description provided for @errUi901Rec.
  ///
  /// In en, this message translates to:
  /// **'Close this alert or reopen the screen.'**
  String get errUi901Rec;

  /// No description provided for @errSys902Title.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errSys902Title;

  /// No description provided for @errSys902Msg.
  ///
  /// In en, this message translates to:
  /// **'An internal operation did not complete properly.'**
  String get errSys902Msg;

  /// No description provided for @errSys902Rec.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe; if it repeats, copy the code and send it to support.'**
  String get errSys902Rec;

  /// No description provided for @errorFallbackWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Error code: {code}'**
  String errorFallbackWidgetTitle(String code);

  /// No description provided for @statsPctEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Complete sessions in this period to see how 100% is split.'**
  String get statsPctEmptyHint;

  /// No description provided for @createSubjectPeriodSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Academic period'**
  String get createSubjectPeriodSectionLabel;

  /// No description provided for @createSubjectPeriodPrevTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get createSubjectPeriodPrevTooltip;

  /// No description provided for @createSubjectPeriodNextTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get createSubjectPeriodNextTooltip;

  /// No description provided for @createSubjectPeriodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get createSubjectPeriodCustom;

  /// No description provided for @createSubjectSemCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current semester'**
  String get createSubjectSemCurrent;

  /// No description provided for @createSubjectSemFirstThisYear.
  ///
  /// In en, this message translates to:
  /// **'First semester of this academic year'**
  String get createSubjectSemFirstThisYear;

  /// No description provided for @createSubjectSemSecondThisYear.
  ///
  /// In en, this message translates to:
  /// **'Second semester of this academic year'**
  String get createSubjectSemSecondThisYear;

  /// No description provided for @createSubjectSemFirstNextYear.
  ///
  /// In en, this message translates to:
  /// **'First semester of next academic year'**
  String get createSubjectSemFirstNextYear;

  /// No description provided for @createSubjectSemSecondNextYear.
  ///
  /// In en, this message translates to:
  /// **'Second semester of next academic year'**
  String get createSubjectSemSecondNextYear;

  /// No description provided for @createSubjectSemFirstPrevYear.
  ///
  /// In en, this message translates to:
  /// **'First semester of previous academic year'**
  String get createSubjectSemFirstPrevYear;

  /// No description provided for @createSubjectSemSecondPrevYear.
  ///
  /// In en, this message translates to:
  /// **'Second semester of previous academic year'**
  String get createSubjectSemSecondPrevYear;

  /// No description provided for @createSubjectSemFirstOfYear.
  ///
  /// In en, this message translates to:
  /// **'First semester {year}'**
  String createSubjectSemFirstOfYear(String year);

  /// No description provided for @createSubjectSemSecondOfYear.
  ///
  /// In en, this message translates to:
  /// **'Second semester {year}'**
  String createSubjectSemSecondOfYear(String year);

  /// No description provided for @createSubjectYearThis.
  ///
  /// In en, this message translates to:
  /// **'This academic year'**
  String get createSubjectYearThis;

  /// No description provided for @createSubjectYearNext.
  ///
  /// In en, this message translates to:
  /// **'Next academic year'**
  String get createSubjectYearNext;

  /// No description provided for @createSubjectYearPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous academic year'**
  String get createSubjectYearPrev;

  /// No description provided for @createSubjectYearOfYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year {year}'**
  String createSubjectYearOfYear(String year);

  /// No description provided for @calendarLegendReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get calendarLegendReminder;

  /// No description provided for @calendarAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get calendarAddReminder;

  /// No description provided for @calendarRemindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get calendarRemindersSection;

  /// No description provided for @calendarActivitiesSection.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get calendarActivitiesSection;

  /// No description provided for @reminderCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get reminderCreateTitle;

  /// No description provided for @reminderEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get reminderEditTitle;

  /// No description provided for @reminderFieldTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reminderFieldTitleLabel;

  /// No description provided for @reminderFieldTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Bring lab coat or review chapter 3'**
  String get reminderFieldTitleHint;

  /// No description provided for @reminderFieldTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get reminderFieldTitleRequired;

  /// No description provided for @reminderFieldSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject (optional)'**
  String get reminderFieldSubjectLabel;

  /// No description provided for @reminderNoSubject.
  ///
  /// In en, this message translates to:
  /// **'No subject'**
  String get reminderNoSubject;

  /// No description provided for @reminderFieldDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reminderFieldDateLabel;

  /// No description provided for @reminderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder?'**
  String get reminderDeleteTitle;

  /// No description provided for @reminderDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This reminder and its scheduled notification will be removed.'**
  String get reminderDeleteBody;

  /// No description provided for @reminderBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderBadgeLabel;

  /// No description provided for @reminderNotifOneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Notifies 1 day before'**
  String get reminderNotifOneDayBefore;

  /// No description provided for @reminderAlertDayBeforeAt.
  ///
  /// In en, this message translates to:
  /// **'Alert day before, {time}'**
  String reminderAlertDayBeforeAt(String time);

  /// No description provided for @reminderAlertSameDayAt.
  ///
  /// In en, this message translates to:
  /// **'Alert today, {time}'**
  String reminderAlertSameDayAt(String time);

  /// No description provided for @settingsDebugReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder (1 day before)'**
  String get settingsDebugReminderTitle;

  /// No description provided for @settingsDebugReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Simulates the 1-day-before reminder alert'**
  String get settingsDebugReminderSub;

  /// No description provided for @settingsDebugReminderSameDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder (same day)'**
  String get settingsDebugReminderSameDayTitle;

  /// No description provided for @settingsDebugReminderSameDaySub.
  ///
  /// In en, this message translates to:
  /// **'Simulates the same-day reminder alert (replaces day-before)'**
  String get settingsDebugReminderSameDaySub;

  /// No description provided for @reminderUndoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reminder \"{title}\" deleted'**
  String reminderUndoDeleted(String title);

  /// No description provided for @settingsReminderHourTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder notification time'**
  String get settingsReminderHourTitle;

  /// No description provided for @settingsReminderHourSub.
  ///
  /// In en, this message translates to:
  /// **'Hour for calendar reminder alerts (1 day before & same day)'**
  String get settingsReminderHourSub;

  /// No description provided for @settingsReminderHourDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select reminder hour'**
  String get settingsReminderHourDialogTitle;

  /// No description provided for @localCastTooltip.
  ///
  /// In en, this message translates to:
  /// **'Local Cast'**
  String get localCastTooltip;

  /// No description provided for @localCastTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Cast'**
  String get localCastTitle;

  /// No description provided for @localCastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Control your session from a browser on the same Wi-Fi'**
  String get localCastSubtitle;

  /// No description provided for @localCastStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start Local Cast'**
  String get localCastStartBtn;

  /// No description provided for @localCastStopBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop Local Cast'**
  String get localCastStopBtn;

  /// No description provided for @localCastInactiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Host an offline web controller on your local Wi-Fi network. Only devices paired with your 3-digit PIN can connect.'**
  String get localCastInactiveDesc;

  /// No description provided for @localCastUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'WEB ADDRESS (SAME WI-FI)'**
  String get localCastUrlLabel;

  /// No description provided for @localCastCopyUrlTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get localCastCopyUrlTooltip;

  /// No description provided for @localCastUrlCopied.
  ///
  /// In en, this message translates to:
  /// **'Local Cast URL copied to clipboard'**
  String get localCastUrlCopied;

  /// No description provided for @localCastPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PAIRING PIN'**
  String get localCastPinLabel;

  /// No description provided for @localCastRotatePinTooltip.
  ///
  /// In en, this message translates to:
  /// **'New PIN & revoke devices'**
  String get localCastRotatePinTooltip;

  /// No description provided for @localCastPairedDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'PAIRED DEVICES ({count})'**
  String localCastPairedDevicesLabel(int count);

  /// No description provided for @localCastNoDevicesYet.
  ///
  /// In en, this message translates to:
  /// **'Open the address above in a browser and enter the PIN to pair.'**
  String get localCastNoDevicesYet;

  /// No description provided for @localCastConnectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get localCastConnectedBadge;

  /// No description provided for @localCastOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get localCastOfflineBadge;

  /// No description provided for @localCastReconnectingBadge.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get localCastReconnectingBadge;

  /// No description provided for @localCastRevokeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Disconnect device'**
  String get localCastRevokeTooltip;

  /// No description provided for @localCastNoWifiError.
  ///
  /// In en, this message translates to:
  /// **'Connect to a local Wi-Fi network to start Local Cast.'**
  String get localCastNoWifiError;

  /// No description provided for @localCastStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the Local Cast server on this device.'**
  String get localCastStartError;

  /// No description provided for @settingsMuteLocalCastTitle.
  ///
  /// In en, this message translates to:
  /// **'Mute mobile sounds during Local Cast'**
  String get settingsMuteLocalCastTitle;

  /// No description provided for @settingsMuteLocalCastSub.
  ///
  /// In en, this message translates to:
  /// **'Disable all audio alerts on this phone while Local Cast is active so sounds play only on your computer'**
  String get settingsMuteLocalCastSub;

  /// No description provided for @goalAchievedDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Study goal achieved!'**
  String get goalAchievedDialogTitle;

  /// No description provided for @goalAchievedDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You have reached the {goal} study goal for \"{title}\". Would you like to mark this activity as completed?'**
  String goalAchievedDialogBody(String goal, String title);

  /// No description provided for @goalAchievedKeepPendingBtn.
  ///
  /// In en, this message translates to:
  /// **'Keep pending'**
  String get goalAchievedKeepPendingBtn;

  /// No description provided for @goalAchievedMarkCompletedBtn.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get goalAchievedMarkCompletedBtn;

  /// No description provided for @settingsDevSection.
  ///
  /// In en, this message translates to:
  /// **'Developer & Support'**
  String get settingsDevSection;

  /// No description provided for @settingsDevBio.
  ///
  /// In en, this message translates to:
  /// **'I\'m passionate about programming and love turning ideas into real projects, experimenting, and learning.'**
  String get settingsDevBio;

  /// No description provided for @settingsDevBadgeIndie.
  ///
  /// In en, this message translates to:
  /// **'Indie developer'**
  String get settingsDevBadgeIndie;

  /// No description provided for @settingsDevPillarFree.
  ///
  /// In en, this message translates to:
  /// **'100% free'**
  String get settingsDevPillarFree;

  /// No description provided for @settingsDevPillarNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get settingsDevPillarNoAds;

  /// No description provided for @settingsDevPillarOffline.
  ///
  /// In en, this message translates to:
  /// **'100% offline'**
  String get settingsDevPillarOffline;

  /// No description provided for @settingsDevSupportPitch.
  ///
  /// In en, this message translates to:
  /// **'If Have to Study helps you focus and stay on top of your coursework, buying me a coffee directly helps me build new ideas and updates.'**
  String get settingsDevSupportPitch;

  /// No description provided for @settingsDevBuyMeACoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get settingsDevBuyMeACoffee;

  /// No description provided for @settingsDevCopyLinkBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get settingsDevCopyLinkBtn;

  /// No description provided for @settingsDevCopiedBtn.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get settingsDevCopiedBtn;

  /// No description provided for @settingsDevLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Support link copied: buymeacoffee.com/david2357'**
  String get settingsDevLinkCopied;

  /// No description provided for @settingsSpecialThanksSection.
  ///
  /// In en, this message translates to:
  /// **'Special thanks'**
  String get settingsSpecialThanksSection;

  /// No description provided for @settingsSpecialThanksPescaleragSub.
  ///
  /// In en, this message translates to:
  /// **'For the design and visual presentation of the Google Play Store screenshots.'**
  String get settingsSpecialThanksPescaleragSub;

  /// No description provided for @settingsSpecialThanksPortfolioBtn.
  ///
  /// In en, this message translates to:
  /// **'Visit portfolio'**
  String get settingsSpecialThanksPortfolioBtn;

  /// No description provided for @settingsSpecialThanksLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Portfolio link copied: design.pescalerag.com'**
  String get settingsSpecialThanksLinkCopied;

  /// No description provided for @settingsDevExternalHint.
  ///
  /// In en, this message translates to:
  /// **'Opens buymeacoffee.com/david2357 in your browser'**
  String get settingsDevExternalHint;

  /// No description provided for @profileSupportBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Have to Study?'**
  String get profileSupportBannerTitle;

  /// No description provided for @profileSupportBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Built independently by me · Free, offline & ad-free'**
  String get profileSupportBannerSub;

  /// No description provided for @profileSupportSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Have to Study'**
  String get profileSupportSheetTitle;

  /// No description provided for @settingsFeedbackTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback or report a bug'**
  String get settingsFeedbackTileTitle;

  /// No description provided for @settingsFeedbackTileSub.
  ///
  /// In en, this message translates to:
  /// **'Report issues, suggest improvements, or share feedback via email'**
  String get settingsFeedbackTileSub;

  /// No description provided for @feedbackScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackScreenTitle;

  /// No description provided for @feedbackScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve Have to Study by reporting a bug or sharing an idea.'**
  String get feedbackScreenSubtitle;

  /// No description provided for @feedbackCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Feedback type'**
  String get feedbackCategoryLabel;

  /// No description provided for @feedbackTypeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackTypeBug;

  /// No description provided for @feedbackTypeSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackTypeSuggestion;

  /// No description provided for @feedbackTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackTypeOther;

  /// No description provided for @feedbackEmailTagBug.
  ///
  /// In en, this message translates to:
  /// **'Bug Report'**
  String get feedbackEmailTagBug;

  /// No description provided for @feedbackEmailTagSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackEmailTagSuggestion;

  /// No description provided for @feedbackEmailTagOther.
  ///
  /// In en, this message translates to:
  /// **'Other Feedback'**
  String get feedbackEmailTagOther;

  /// No description provided for @feedbackAttachedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error report attached'**
  String get feedbackAttachedErrorTitle;

  /// No description provided for @feedbackAttachedErrorSub.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic details for {code} are pre-filled below. Feel free to add what you were doing.'**
  String feedbackAttachedErrorSub(String code);

  /// No description provided for @feedbackSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get feedbackSubjectLabel;

  /// No description provided for @feedbackSubjectHintBug.
  ///
  /// In en, this message translates to:
  /// **'Briefly summarize what went wrong...'**
  String get feedbackSubjectHintBug;

  /// No description provided for @feedbackSubjectHintSuggestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to see improved?'**
  String get feedbackSubjectHintSuggestion;

  /// No description provided for @feedbackSubjectHintOther.
  ///
  /// In en, this message translates to:
  /// **'What is your message about?'**
  String get feedbackSubjectHintOther;

  /// No description provided for @feedbackSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a subject.'**
  String get feedbackSubjectRequired;

  /// No description provided for @feedbackDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Detailed description'**
  String get feedbackDescriptionLabel;

  /// No description provided for @feedbackDescriptionHintBug.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened and the steps to reproduce it...'**
  String get feedbackDescriptionHintBug;

  /// No description provided for @feedbackDescriptionHintSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Explain your idea and how it would help your study workflow...'**
  String get feedbackDescriptionHintSuggestion;

  /// No description provided for @feedbackDescriptionHintOther.
  ///
  /// In en, this message translates to:
  /// **'Write your feedback in detail...'**
  String get feedbackDescriptionHintOther;

  /// No description provided for @feedbackDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description.'**
  String get feedbackDescriptionRequired;

  /// No description provided for @feedbackErrorPrefillPrompt.
  ///
  /// In en, this message translates to:
  /// **'What I was doing when it happened:\n\n\n--- Error Diagnostics ---\n{summary}'**
  String feedbackErrorPrefillPrompt(String summary);

  /// No description provided for @feedbackEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email for follow-up (optional)'**
  String get feedbackEmailLabel;

  /// No description provided for @feedbackEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get feedbackEmailHint;

  /// No description provided for @feedbackEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional — only include if you\'d like a reply. No account is required.'**
  String get feedbackEmailHelper;

  /// No description provided for @feedbackEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address or leave this field blank.'**
  String get feedbackEmailInvalid;

  /// No description provided for @feedbackTechInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical info included in the email'**
  String get feedbackTechInfoTitle;

  /// No description provided for @feedbackTechInfoRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get feedbackTechInfoRecipient;

  /// No description provided for @feedbackTechInfoAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get feedbackTechInfoAppVersion;

  /// No description provided for @feedbackTechInfoPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get feedbackTechInfoPlatform;

  /// No description provided for @feedbackTechInfoOsVersion.
  ///
  /// In en, this message translates to:
  /// **'OS version'**
  String get feedbackTechInfoOsVersion;

  /// No description provided for @feedbackPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent automatically. Tapping below opens your email app with a pre-filled draft so you can review and send it yourself. No study data or personal records are collected.'**
  String get feedbackPrivacyNotice;

  /// No description provided for @feedbackSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Open in email app'**
  String get feedbackSubmitBtn;

  /// No description provided for @feedbackEmailBodyCategory.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get feedbackEmailBodyCategory;

  /// No description provided for @feedbackEmailBodySubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get feedbackEmailBodySubject;

  /// No description provided for @feedbackEmailBodyReplyEmail.
  ///
  /// In en, this message translates to:
  /// **'Follow-up email'**
  String get feedbackEmailBodyReplyEmail;

  /// No description provided for @feedbackEmailBodyDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get feedbackEmailBodyDescription;

  /// No description provided for @feedbackEmailBodyTechHeader.
  ///
  /// In en, this message translates to:
  /// **'Technical Information'**
  String get feedbackEmailBodyTechHeader;

  /// No description provided for @feedbackEmailOpenedSnack.
  ///
  /// In en, this message translates to:
  /// **'Draft opened in your email app. Send it when ready.'**
  String get feedbackEmailOpenedSnack;

  /// No description provided for @feedbackFallbackShareSnack.
  ///
  /// In en, this message translates to:
  /// **'No email app could be opened directly. Choose an app to send your message to {email}.'**
  String feedbackFallbackShareSnack(String email);

  /// No description provided for @feedbackFallbackCopiedSnack.
  ///
  /// In en, this message translates to:
  /// **'No email or share app available. Feedback copied to clipboard (send to {email}).'**
  String feedbackFallbackCopiedSnack(String email);

  /// No description provided for @sessionEstFinishRunning.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String sessionEstFinishRunning(String time);

  /// No description provided for @sessionEstFinishPaused.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time} if you resume now'**
  String sessionEstFinishPaused(String time);

  /// No description provided for @sessionEstFinishIdle.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time} if you start now'**
  String sessionEstFinishIdle(String time);

  /// No description provided for @sessionUnboundedStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}'**
  String sessionUnboundedStartedAt(String time);

  /// No description provided for @sessionUnboundedNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get sessionUnboundedNotStarted;

  /// No description provided for @statsRecordSingleDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Single-day record'**
  String get statsRecordSingleDayTitle;

  /// No description provided for @statsRecordSingleDaySub.
  ///
  /// In en, this message translates to:
  /// **'Set on {date}'**
  String statsRecordSingleDaySub(String date);

  /// No description provided for @statsBestWeekdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Most productive day'**
  String get statsBestWeekdayTitle;

  /// No description provided for @statsWorstWeekdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Least productive day'**
  String get statsWorstWeekdayTitle;

  /// No description provided for @statsBestWeekdaySub.
  ///
  /// In en, this message translates to:
  /// **'{duration} avg'**
  String statsBestWeekdaySub(String duration);

  /// No description provided for @statsMostStudiedHourTitle.
  ///
  /// In en, this message translates to:
  /// **'Most studied hour'**
  String get statsMostStudiedHourTitle;

  /// No description provided for @statsMostStudiedHourSub.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of study days'**
  String statsMostStudiedHourSub(int percent);

  /// No description provided for @statsSubjectRankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject ranking'**
  String get statsSubjectRankingTitle;

  /// No description provided for @statsSubjectRankingSub.
  ///
  /// In en, this message translates to:
  /// **'All-time study time across all subjects'**
  String get statsSubjectRankingSub;

  /// No description provided for @statsSubjectRankingCountChip.
  ///
  /// In en, this message translates to:
  /// **'{count} subjects'**
  String statsSubjectRankingCountChip(int count);

  /// No description provided for @statsSubjectRankingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No ranked subjects yet'**
  String get statsSubjectRankingEmptyTitle;

  /// No description provided for @statsSubjectRankingEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete study sessions on your subjects to build your all-time podium.'**
  String get statsSubjectRankingEmptyDesc;

  /// No description provided for @statsSubjectRankingShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String statsSubjectRankingShowMore(int count);

  /// No description provided for @statsSubjectRankingShowLess.
  ///
  /// In en, this message translates to:
  /// **'Collapse ranking'**
  String get statsSubjectRankingShowLess;

  /// No description provided for @statsSubjectRankingCollapseShort.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get statsSubjectRankingCollapseShort;

  /// No description provided for @statsDailyAvgSinceSub.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String statsDailyAvgSinceSub(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
