// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Count Prayer Beads';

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
  String get comingSoon => 'Coming in the next build step.';
}
