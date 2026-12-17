// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Beads';

  @override
  String get navCount => 'Count';

  @override
  String get navCounters => 'Counters';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String counterOfTarget(int target, int round) {
    return 'of $target · round $round';
  }

  @override
  String get counterTapLabel => 'Count. Tap anywhere on the screen';

  @override
  String get menuLabel => 'Menu';

  @override
  String get countersTitle => 'Counters';

  @override
  String get historyTitle => 'History';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get counterTapHint => 'Tap anywhere to count';

  @override
  String get counterLockedHint => 'Locked · taps still count';

  @override
  String get counterLockedBanner => 'Locked · hold to unlock';

  @override
  String counterRoundComplete(int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    return 'Round complete · $_temp0';
  }

  @override
  String counterNoTarget(int today) {
    return 'No target · $today today';
  }

  @override
  String get counterUndo => 'Undo last count';

  @override
  String get counterReset => 'Reset count';

  @override
  String get counterLock => 'Lock controls';

  @override
  String get counterUnlock => 'Hold to unlock controls';

  @override
  String get counterToBeads => 'Switch to bead view';

  @override
  String get counterToRing => 'Switch to ring view';

  @override
  String get resetTitle => 'Reset this count?';

  @override
  String resetBody(String name) {
    return '$name goes back to 0. Today’s history is kept.';
  }

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionReset => 'Reset';

  @override
  String get counterStartHint => 'Tap anywhere to start a session';

  @override
  String sessionChip(String time) {
    return '$time · session';
  }

  @override
  String sessionTimerLabel(String time) {
    return 'Session time $time';
  }

  @override
  String get sessionFinish => 'Finish';

  @override
  String get summaryTitle => 'Session complete';

  @override
  String get summaryCounted => 'counted';

  @override
  String get statActiveTime => 'Active time';

  @override
  String get statRounds => 'Rounds';

  @override
  String get statTodayTotal => 'Today total';

  @override
  String get statCounted => 'Counted';

  @override
  String get actionViewHistory => 'View history';

  @override
  String get actionDone => 'Done';

  @override
  String get resumeTitle => 'Continue session?';

  @override
  String resumeBody(String name) {
    return '$name was paused when you left the app. Your count is saved.';
  }

  @override
  String get actionFinishSession => 'Finish session';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionNew => 'New';

  @override
  String get countersHint =>
      'Tap a counter to count · hold and drag to reorder · swipe left to archive or delete';

  @override
  String counterTargetLine(int target) {
    return 'Target $target';
  }

  @override
  String get counterActive => 'Active';

  @override
  String counterTodayCount(int count) {
    return '$count today';
  }

  @override
  String get counterNotStarted => 'not started today';

  @override
  String counterMoreLabel(String name) {
    return 'More for $name';
  }

  @override
  String counterSwitchLabel(String name) {
    return '$name. Switch counter';
  }

  @override
  String get switcherTitle => 'Switch counter';

  @override
  String get newCounter => 'New counter';

  @override
  String get editCounter => 'Edit counter';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNameHint => 'e.g. Morning';

  @override
  String get fieldNameRequired => 'Give it a name';

  @override
  String get fieldTarget => 'Target';

  @override
  String get targetCustom => 'Custom';

  @override
  String get targetCustomHint => 'Any number';

  @override
  String get targetInvalid => 'Use a number from 1 to 100,000';

  @override
  String get autoResetTitle => 'Auto-reset each round';

  @override
  String get autoResetBody => 'Start again from 0 when the target is reached';

  @override
  String get fieldColour => 'Colour';

  @override
  String colourLabel(int index) {
    return 'Colour $index';
  }

  @override
  String get actionSaveCounter => 'Save counter';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionDelete => 'Delete';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteBody =>
      'Its count and daily totals are removed. Finished sessions stay in history. This can’t be undone.';

  @override
  String archivedToast(String name) {
    return '$name archived';
  }

  @override
  String deletedToast(String name) {
    return '$name deleted';
  }

  @override
  String get keepOneCounter => 'Keep at least one counter';

  @override
  String get previousSessionSaved => 'Previous session saved';

  @override
  String historyStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String historyBest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Best $_temp0';
  }

  @override
  String get historyStartAgain => 'Start again today';

  @override
  String get statToday => 'Today';

  @override
  String get statThisWeek => 'This week';

  @override
  String get statAllTime => 'All time';

  @override
  String get statBestDay => 'Best day';

  @override
  String get statDayStreak => 'Day streak';

  @override
  String get historySessions => 'Sessions';

  @override
  String get historyEmptyTitle => 'No history yet';

  @override
  String get historyEmptyBody => 'Your counts will gather here, day by day.';

  @override
  String get actionStartCounting => 'Start counting';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String sessionWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String sessionRounds(int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get removedCounter => 'Removed counter';

  @override
  String get lastFourteenDays => 'Last 14 days';

  @override
  String statsSince(String date) {
    return 'since $date';
  }

  @override
  String statsTarget(int target) {
    return 'target $target';
  }

  @override
  String get noSessionsYet => 'No sessions yet';

  @override
  String calendarDayLabel(String date, int count) {
    return '$date: $count';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get actionStats => 'Stats';

  @override
  String get backToCounters => 'Counters';

  @override
  String chartLabel(int total, int today) {
    return 'Last 14 days: $total in all, today $today';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get settingsCounterView => 'Counter view';

  @override
  String get viewRing => 'Ring';

  @override
  String get viewBeads => 'Beads';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get hapticsOff => 'Off';

  @override
  String get hapticsLight => 'Light';

  @override
  String get hapticsStrong => 'Strong';

  @override
  String get settingsSound => 'Sound on tap';

  @override
  String get settingsCounting => 'Counting';

  @override
  String get settingsKeepAwake => 'Keep screen awake';

  @override
  String get settingsKeepAwakeHint => 'While the counter is open';

  @override
  String get settingsLeftHanded => 'Left-handed layout';

  @override
  String get settingsLeftHandedHint =>
      'Moves the counter controls to the other side';

  @override
  String get settingsVolumeKeys => 'Count with volume buttons';

  @override
  String get settingsVolumeKeysHint =>
      'Either button adds one while the counter is open';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsArchived => 'Archived counters';

  @override
  String settingsArchivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count counters',
      one: '1 counter',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyBody => 'All data stays on this device';

  @override
  String get archivedEmptyTitle => 'Nothing archived';

  @override
  String get archivedEmptyBody =>
      'Counters you archive rest here with their history. Restore one any time.';

  @override
  String get actionRestore => 'Restore';

  @override
  String restoredToast(String name) {
    return '$name restored';
  }

  @override
  String get backToSettings => 'Settings';

  @override
  String get routinesTitle => 'Routines';

  @override
  String get routinesNote =>
      'A routine runs its steps in order and moves on when each target is reached';

  @override
  String get routinesEmptyTitle => 'No routines yet';

  @override
  String get routinesEmptyBody =>
      'Put a few steps in order, like 33, 33 and 34, and count them as one session.';

  @override
  String get newRoutine => 'New routine';

  @override
  String get editRoutine => 'Edit routine';

  @override
  String routineStartLabel(String name) {
    return 'Start $name';
  }

  @override
  String routineEditLabel(String name) {
    return 'Edit $name';
  }

  @override
  String get fieldRoutineName => 'Routine name';

  @override
  String get fieldRoutineNameHint => 'e.g. Evening routine';

  @override
  String get fieldSteps => 'Steps, in order';

  @override
  String stepDefault(int index) {
    return 'Step $index';
  }

  @override
  String stepNameLabel(int index) {
    return 'Step $index name';
  }

  @override
  String stepTargetLabel(int index) {
    return 'Step $index target';
  }

  @override
  String stepRemoveLabel(int index) {
    return 'Remove step $index';
  }

  @override
  String get actionAddStep => 'Add step';

  @override
  String get actionSaveRoutine => 'Save routine';

  @override
  String get actionStartRoutine => 'Start this routine';

  @override
  String get actionDeleteRoutine => 'Delete routine';

  @override
  String get deleteRoutineBody =>
      'Its past sessions stay in history. This can’t be undone.';

  @override
  String get routineSavedToast => 'Routine saved';

  @override
  String routineStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String routineChip(String time, int step, int total) {
    return '$time · step $step of $total';
  }

  @override
  String routineCaptionNext(int target, String next, int nextTarget) {
    return 'of $target · next: $next $nextTarget';
  }

  @override
  String routineCaptionLast(int target) {
    return 'of $target · last step';
  }

  @override
  String routineStepComplete(String next) {
    return 'Step complete · next: $next';
  }

  @override
  String get routineComplete => 'Routine complete';

  @override
  String get routineEndedEarly => 'Routine ended early';

  @override
  String get routineSkip => 'Skip to next step';

  @override
  String routineResumeName(String name, int step, int total) {
    return '$name · step $step of $total';
  }

  @override
  String get statStepsDone => 'Steps done';

  @override
  String stepsDoneValue(int done, int total) {
    return '$done of $total';
  }

  @override
  String sessionSteps(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get removedRoutine => 'Removed routine';

  @override
  String get onbWelcomeTitle => 'A quiet place to count';

  @override
  String get onbWelcomeBody =>
      'Count on your phone, the way you would on beads or a clicker.';

  @override
  String get onbTapTitle => 'Tap anywhere, eyes closed';

  @override
  String get onbTapBody =>
      'The whole screen counts. A session starts on your first tap; you feel a light tick each time and a stronger pulse at your target.';

  @override
  String get onbCounterTitle => 'Set up your first counter';

  @override
  String get onbCounterBody =>
      'Give it a name and a target. You can add more counters and routines later.';

  @override
  String get actionSkip => 'Skip';

  @override
  String get settingsReplayOnboarding => 'Replay onboarding';
}
