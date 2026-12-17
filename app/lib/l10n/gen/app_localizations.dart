import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Beads'**
  String get appTitle;

  /// No description provided for @navCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get navCount;

  /// No description provided for @navCounters.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get navCounters;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @counterOfTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target} · round {round}'**
  String counterOfTarget(int target, int round);

  /// No description provided for @counterTapLabel.
  ///
  /// In en, this message translates to:
  /// **'Count. Tap anywhere on the screen'**
  String get counterTapLabel;

  /// No description provided for @menuLabel.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuLabel;

  /// No description provided for @countersTitle.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get countersTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @counterTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to count'**
  String get counterTapHint;

  /// No description provided for @counterLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Locked · taps still count'**
  String get counterLockedHint;

  /// No description provided for @counterLockedBanner.
  ///
  /// In en, this message translates to:
  /// **'Locked · hold to unlock'**
  String get counterLockedBanner;

  /// No description provided for @counterRoundComplete.
  ///
  /// In en, this message translates to:
  /// **'Round complete · {rounds, plural, =1{1 round} other{{rounds} rounds}}'**
  String counterRoundComplete(int rounds);

  /// No description provided for @counterNoTarget.
  ///
  /// In en, this message translates to:
  /// **'No target · {today} today'**
  String counterNoTarget(int today);

  /// No description provided for @counterUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last count'**
  String get counterUndo;

  /// No description provided for @counterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset count'**
  String get counterReset;

  /// No description provided for @counterLock.
  ///
  /// In en, this message translates to:
  /// **'Lock controls'**
  String get counterLock;

  /// No description provided for @counterUnlock.
  ///
  /// In en, this message translates to:
  /// **'Hold to unlock controls'**
  String get counterUnlock;

  /// No description provided for @counterToBeads.
  ///
  /// In en, this message translates to:
  /// **'Switch to bead view'**
  String get counterToBeads;

  /// No description provided for @counterToRing.
  ///
  /// In en, this message translates to:
  /// **'Switch to ring view'**
  String get counterToRing;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset this count?'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'{name} goes back to 0. Today’s history is kept.'**
  String resetBody(String name);

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @counterStartHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to start a session'**
  String get counterStartHint;

  /// No description provided for @sessionChip.
  ///
  /// In en, this message translates to:
  /// **'{time} · session'**
  String sessionChip(String time);

  /// No description provided for @sessionTimerLabel.
  ///
  /// In en, this message translates to:
  /// **'Session time {time}'**
  String sessionTimerLabel(String time);

  /// No description provided for @sessionFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get sessionFinish;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get summaryTitle;

  /// No description provided for @summaryCounted.
  ///
  /// In en, this message translates to:
  /// **'counted'**
  String get summaryCounted;

  /// No description provided for @statActiveTime.
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get statActiveTime;

  /// No description provided for @statRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get statRounds;

  /// No description provided for @statTodayTotal.
  ///
  /// In en, this message translates to:
  /// **'Today total'**
  String get statTodayTotal;

  /// No description provided for @statCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get statCounted;

  /// No description provided for @actionViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get actionViewHistory;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @resumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue session?'**
  String get resumeTitle;

  /// No description provided for @resumeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} was paused when you left the app. Your count is saved.'**
  String resumeBody(String name);

  /// No description provided for @actionFinishSession.
  ///
  /// In en, this message translates to:
  /// **'Finish session'**
  String get actionFinishSession;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get actionNew;

  /// No description provided for @countersHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a counter to count · hold and drag to reorder · swipe left to archive or delete'**
  String get countersHint;

  /// No description provided for @counterTargetLine.
  ///
  /// In en, this message translates to:
  /// **'Target {target}'**
  String counterTargetLine(int target);

  /// No description provided for @counterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get counterActive;

  /// No description provided for @counterTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String counterTodayCount(int count);

  /// No description provided for @counterNotStarted.
  ///
  /// In en, this message translates to:
  /// **'not started today'**
  String get counterNotStarted;

  /// No description provided for @counterMoreLabel.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String counterMoreLabel(String name);

  /// No description provided for @counterSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}. Switch counter'**
  String counterSwitchLabel(String name);

  /// No description provided for @switcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch counter'**
  String get switcherTitle;

  /// No description provided for @newCounter.
  ///
  /// In en, this message translates to:
  /// **'New counter'**
  String get newCounter;

  /// No description provided for @editCounter.
  ///
  /// In en, this message translates to:
  /// **'Edit counter'**
  String get editCounter;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning'**
  String get fieldNameHint;

  /// No description provided for @fieldNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get fieldNameRequired;

  /// No description provided for @fieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get fieldTarget;

  /// No description provided for @targetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get targetCustom;

  /// No description provided for @targetCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Any number'**
  String get targetCustomHint;

  /// No description provided for @targetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a number from 1 to 100,000'**
  String get targetInvalid;

  /// No description provided for @autoResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-reset each round'**
  String get autoResetTitle;

  /// No description provided for @autoResetBody.
  ///
  /// In en, this message translates to:
  /// **'Start again from 0 when the target is reached'**
  String get autoResetBody;

  /// No description provided for @fieldColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get fieldColour;

  /// No description provided for @colourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour {index}'**
  String colourLabel(int index);

  /// No description provided for @actionSaveCounter.
  ///
  /// In en, this message translates to:
  /// **'Save counter'**
  String get actionSaveCounter;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its count and daily totals are removed. Finished sessions stay in history. This can’t be undone.'**
  String get deleteBody;

  /// No description provided for @archivedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String archivedToast(String name);

  /// No description provided for @deletedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String deletedToast(String name);

  /// No description provided for @keepOneCounter.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one counter'**
  String get keepOneCounter;

  /// No description provided for @previousSessionSaved.
  ///
  /// In en, this message translates to:
  /// **'Previous session saved'**
  String get previousSessionSaved;

  /// No description provided for @historyStreak.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1-day streak} other{{days}-day streak}}'**
  String historyStreak(int days);

  /// No description provided for @historyBest.
  ///
  /// In en, this message translates to:
  /// **'Best {days, plural, =1{1 day} other{{days} days}}'**
  String historyBest(int days);

  /// No description provided for @historyStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again today'**
  String get historyStartAgain;

  /// No description provided for @statToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statToday;

  /// No description provided for @statThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statThisWeek;

  /// No description provided for @statAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statAllTime;

  /// No description provided for @statBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get statBestDay;

  /// No description provided for @statDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get statDayStreak;

  /// No description provided for @historySessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get historySessions;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your counts will gather here, day by day.'**
  String get historyEmptyBody;

  /// No description provided for @actionStartCounting.
  ///
  /// In en, this message translates to:
  /// **'Start counting'**
  String get actionStartCounting;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @sessionWhen.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String sessionWhen(String day, String time);

  /// No description provided for @sessionRounds.
  ///
  /// In en, this message translates to:
  /// **'{rounds, plural, =1{1 round} other{{rounds} rounds}}'**
  String sessionRounds(int rounds);

  /// No description provided for @removedCounter.
  ///
  /// In en, this message translates to:
  /// **'Removed counter'**
  String get removedCounter;

  /// No description provided for @lastFourteenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get lastFourteenDays;

  /// No description provided for @statsSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String statsSince(String date);

  /// No description provided for @statsTarget.
  ///
  /// In en, this message translates to:
  /// **'target {target}'**
  String statsTarget(int target);

  /// No description provided for @noSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get noSessionsYet;

  /// No description provided for @calendarDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}: {count}'**
  String calendarDayLabel(String date, int count);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @actionStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get actionStats;

  /// No description provided for @backToCounters.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get backToCounters;

  /// No description provided for @chartLabel.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days: {total} in all, today {today}'**
  String chartLabel(int total, int today);

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @settingsCounterView.
  ///
  /// In en, this message translates to:
  /// **'Counter view'**
  String get settingsCounterView;

  /// No description provided for @viewRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get viewRing;

  /// No description provided for @viewBeads.
  ///
  /// In en, this message translates to:
  /// **'Beads'**
  String get viewBeads;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// No description provided for @hapticsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get hapticsOff;

  /// No description provided for @hapticsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get hapticsLight;

  /// No description provided for @hapticsStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get hapticsStrong;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound on tap'**
  String get settingsSound;

  /// No description provided for @settingsCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting'**
  String get settingsCounting;

  /// No description provided for @settingsKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake'**
  String get settingsKeepAwake;

  /// No description provided for @settingsKeepAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'While the counter is open'**
  String get settingsKeepAwakeHint;

  /// No description provided for @settingsLeftHanded.
  ///
  /// In en, this message translates to:
  /// **'Left-handed layout'**
  String get settingsLeftHanded;

  /// No description provided for @settingsLeftHandedHint.
  ///
  /// In en, this message translates to:
  /// **'Moves the counter controls to the other side'**
  String get settingsLeftHandedHint;

  /// No description provided for @settingsVolumeKeys.
  ///
  /// In en, this message translates to:
  /// **'Count with volume buttons'**
  String get settingsVolumeKeys;

  /// No description provided for @settingsVolumeKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Either button adds one while the counter is open'**
  String get settingsVolumeKeysHint;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived counters'**
  String get settingsArchived;

  /// No description provided for @settingsArchivedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None} =1{1 counter} other{{count} counters}}'**
  String settingsArchivedCount(int count);

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'All data stays on this device'**
  String get settingsPrivacyBody;

  /// No description provided for @archivedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing archived'**
  String get archivedEmptyTitle;

  /// No description provided for @archivedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Counters you archive rest here with their history. Restore one any time.'**
  String get archivedEmptyBody;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @restoredToast.
  ///
  /// In en, this message translates to:
  /// **'{name} restored'**
  String restoredToast(String name);

  /// No description provided for @backToSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get backToSettings;

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routinesTitle;

  /// No description provided for @routinesNote.
  ///
  /// In en, this message translates to:
  /// **'A routine runs its steps in order and moves on when each target is reached'**
  String get routinesNote;

  /// No description provided for @routinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get routinesEmptyTitle;

  /// No description provided for @routinesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Put a few steps in order, like 33, 33 and 34, and count them as one session.'**
  String get routinesEmptyBody;

  /// No description provided for @newRoutine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get newRoutine;

  /// No description provided for @editRoutine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get editRoutine;

  /// No description provided for @routineStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start {name}'**
  String routineStartLabel(String name);

  /// No description provided for @routineEditLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String routineEditLabel(String name);

  /// No description provided for @fieldRoutineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get fieldRoutineName;

  /// No description provided for @fieldRoutineNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Evening routine'**
  String get fieldRoutineNameHint;

  /// No description provided for @fieldSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps, in order'**
  String get fieldSteps;

  /// Default label of a new routine step.
  ///
  /// In en, this message translates to:
  /// **'Step {index}'**
  String stepDefault(int index);

  /// No description provided for @stepNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {index} name'**
  String stepNameLabel(int index);

  /// No description provided for @stepTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {index} target'**
  String stepTargetLabel(int index);

  /// No description provided for @stepRemoveLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove step {index}'**
  String stepRemoveLabel(int index);

  /// No description provided for @actionAddStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get actionAddStep;

  /// No description provided for @actionSaveRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save routine'**
  String get actionSaveRoutine;

  /// No description provided for @actionStartRoutine.
  ///
  /// In en, this message translates to:
  /// **'Start this routine'**
  String get actionStartRoutine;

  /// No description provided for @actionDeleteRoutine.
  ///
  /// In en, this message translates to:
  /// **'Delete routine'**
  String get actionDeleteRoutine;

  /// No description provided for @deleteRoutineBody.
  ///
  /// In en, this message translates to:
  /// **'Its past sessions stay in history. This can’t be undone.'**
  String get deleteRoutineBody;

  /// No description provided for @routineSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Routine saved'**
  String get routineSavedToast;

  /// No description provided for @routineStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String routineStepOf(int step, int total);

  /// No description provided for @routineChip.
  ///
  /// In en, this message translates to:
  /// **'{time} · step {step} of {total}'**
  String routineChip(String time, int step, int total);

  /// No description provided for @routineCaptionNext.
  ///
  /// In en, this message translates to:
  /// **'of {target} · next: {next} {nextTarget}'**
  String routineCaptionNext(int target, String next, int nextTarget);

  /// No description provided for @routineCaptionLast.
  ///
  /// In en, this message translates to:
  /// **'of {target} · last step'**
  String routineCaptionLast(int target);

  /// No description provided for @routineStepComplete.
  ///
  /// In en, this message translates to:
  /// **'Step complete · next: {next}'**
  String routineStepComplete(String next);

  /// No description provided for @routineComplete.
  ///
  /// In en, this message translates to:
  /// **'Routine complete'**
  String get routineComplete;

  /// No description provided for @routineEndedEarly.
  ///
  /// In en, this message translates to:
  /// **'Routine ended early'**
  String get routineEndedEarly;

  /// No description provided for @routineSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip to next step'**
  String get routineSkip;

  /// No description provided for @routineResumeName.
  ///
  /// In en, this message translates to:
  /// **'{name} · step {step} of {total}'**
  String routineResumeName(String name, int step, int total);

  /// No description provided for @statStepsDone.
  ///
  /// In en, this message translates to:
  /// **'Steps done'**
  String get statStepsDone;

  /// No description provided for @stepsDoneValue.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String stepsDoneValue(int done, int total);

  /// No description provided for @sessionSteps.
  ///
  /// In en, this message translates to:
  /// **'{steps, plural, =1{1 step} other{{steps} steps}}'**
  String sessionSteps(int steps);

  /// No description provided for @removedRoutine.
  ///
  /// In en, this message translates to:
  /// **'Removed routine'**
  String get removedRoutine;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A quiet place to count'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Count on your phone, the way you would on beads or a clicker.'**
  String get onbWelcomeBody;

  /// No description provided for @onbTapTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere, eyes closed'**
  String get onbTapTitle;

  /// No description provided for @onbTapBody.
  ///
  /// In en, this message translates to:
  /// **'The whole screen counts. A session starts on your first tap; you feel a light tick each time and a stronger pulse at your target.'**
  String get onbTapBody;

  /// No description provided for @onbCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your first counter'**
  String get onbCounterTitle;

  /// No description provided for @onbCounterBody.
  ///
  /// In en, this message translates to:
  /// **'Give it a name and a target. You can add more counters and routines later.'**
  String get onbCounterBody;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Replay onboarding'**
  String get settingsReplayOnboarding;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
