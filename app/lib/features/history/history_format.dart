import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/history_repository.dart';
import '../../l10n/gen/app_localizations.dart';
import '../sessions/domain/session_clock.dart';
import 'domain/day_math.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// 1,047
String formatCount(BuildContext context, int n) =>
    NumberFormat.decimalPattern(_locale(context)).format(n);

/// 1,047 — or 18.2K from ten thousand, so a tile never overflows.
String formatStat(BuildContext context, int n) => n < 10000
    ? formatCount(context, n)
    : (NumberFormat.compact(
        locale: _locale(context),
      )..significantDigits = 3).format(n);

/// "Today", "Yesterday" or a short date such as "2 Oct".
String formatDay(BuildContext context, DateTime t, DateTime now) {
  final l = AppLocalizations.of(context);
  final d = dayOf(t), today = dayOf(now);
  if (d == today) return l.dayToday;
  if (d == addDays(today, -1)) return l.dayYesterday;
  return DateFormat.MMMd(_locale(context)).format(t.toLocal());
}

/// Clock time in the device's 12 / 24-hour style.
String formatTime(BuildContext context, DateTime t) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(t.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// "Today, 7:42"
String formatWhen(BuildContext context, DateTime t, DateTime now) =>
    AppLocalizations.of(context)
        .sessionWhen(formatDay(context, t, now), formatTime(context, t));

/// "1 round · 06:42", or just "06:42" when no round was completed.
/// The counter's or routine's name, or a "removed" stand-in.
String sessionTitle(AppLocalizations l, SessionEntry s) => s.isRoutine
    ? s.routineName ?? l.removedRoutine
    : s.counterName ?? l.removedCounter;

String sessionDetail(BuildContext context, SessionEntry s) => [
  if (s.rounds > 0)
    s.isRoutine
        ? AppLocalizations.of(context).sessionSteps(s.rounds)
        : AppLocalizations.of(context).sessionRounds(s.rounds),
  formatElapsed(s.active),
].join(' · ');
