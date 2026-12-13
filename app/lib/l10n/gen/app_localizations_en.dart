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
  String get counterTapHint => 'Tap anywhere to start a session';

  @override
  String counterOfTarget(int target, int round) {
    return 'of $target · round $round';
  }

  @override
  String get counterTapLabel => 'Count. Tap anywhere';

  @override
  String get menuLabel => 'Menu';

  @override
  String get countersTitle => 'Counters';

  @override
  String get historyTitle => 'History';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get comingSoon => 'Coming in the next build step.';
}
