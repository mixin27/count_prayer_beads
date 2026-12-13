import 'day_math.dart';

/// Figures History and counter stats show, from daily totals.
class HistoryStats {
  HistoryStats(this.days, DateTime now)
    : today = dayOf(now),
      streak = Streak.of(days.keys, now);

  /// `yyyy-mm-dd` → total.
  final Map<String, int> days;

  /// Today's local date, as UTC midnight.
  final DateTime today;
  final Streak streak;

  int totalOn(DateTime utcDay) => days[keyOf(utcDay)] ?? 0;

  int get todayTotal => totalOn(today);

  /// Monday to today.
  int get thisWeek {
    var sum = 0;
    for (var d = weekStart(today); !d.isAfter(today); d = addDays(d, 1)) {
      sum += totalOn(d);
    }
    return sum;
  }

  int get allTime => days.values.fold(0, (a, b) => a + b);

  int get bestDay => days.values.fold(0, (a, b) => a > b ? a : b);

  /// Totals for the [n] days ending today, oldest first.
  List<int> lastDays(int n) => [
    for (var i = n - 1; i >= 0; i--) totalOn(addDays(today, -i)),
  ];

  /// The first counted day, if any.
  DateTime? get firstDay {
    if (days.isEmpty) return null;
    return parseDay(days.keys.reduce((a, b) => a.compareTo(b) <= 0 ? a : b));
  }
}
