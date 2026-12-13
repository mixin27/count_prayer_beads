/// Calendar-day helpers. Days are local `yyyy-mm-dd` keys (see `dayKey`);
/// arithmetic goes through UTC dates so daylight-saving shifts never add or
/// lose a day.
library;

/// The UTC midnight of a `yyyy-mm-dd` key.
DateTime parseDay(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// `yyyy-mm-dd` for a UTC date from [parseDay] or [dayOf].
String keyOf(DateTime utcDay) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${utcDay.year}-${two(utcDay.month)}-${two(utcDay.day)}';
}

/// The local calendar day of [t], as a UTC date.
DateTime dayOf(DateTime t) {
  final l = t.toLocal();
  return DateTime.utc(l.year, l.month, l.day);
}

DateTime addDays(DateTime utcDay, int n) =>
    DateTime.utc(utcDay.year, utcDay.month, utcDay.day + n);

/// Monday of the week containing [utcDay].
DateTime weekStart(DateTime utcDay) => addDays(utcDay, 1 - utcDay.weekday);

/// Current and best runs of consecutive counted days.
class Streak {
  const Streak({required this.current, required this.best});

  /// Days in a row up to today. Today not counted yet does not break it:
  /// a run that ended yesterday is still current.
  final int current;
  final int best;

  static const none = Streak(current: 0, best: 0);

  /// [days]: keys of days with a total above zero.
  factory Streak.of(Iterable<String> days, DateTime today) {
    final sorted = days.map(parseDay).toSet().toList()..sort();
    if (sorted.isEmpty) return none;
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in sorted) {
      run = (prev != null && addDays(prev, 1) == d) ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    final t = dayOf(today);
    final last = sorted.last;
    final current = (last == t || last == addDays(t, -1)) ? run : 0;
    return Streak(current: current, best: best);
  }
}
