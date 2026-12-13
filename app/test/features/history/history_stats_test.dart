import 'package:count_prayer_beads/features/history/domain/day_math.dart';
import 'package:count_prayer_beads/features/history/domain/history_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Sunday 13 December 2026, evening.
  final now = DateTime(2026, 12, 13, 21);

  group('Streak', () {
    test('no days is no streak', () {
      final s = Streak.of(const [], now);
      expect((s.current, s.best), (0, 0));
    });

    test('counts a run that includes today', () {
      final s = Streak.of(['2026-12-11', '2026-12-12', '2026-12-13'], now);
      expect((s.current, s.best), (3, 3));
    });

    test('a run that ended yesterday is still current', () {
      final s = Streak.of(['2026-12-11', '2026-12-12'], now);
      expect(s.current, 2);
    });

    test('a missed day breaks it; best remembers the longest run', () {
      final s = Streak.of([
        '2026-11-01',
        '2026-11-02',
        '2026-11-03',
        '2026-11-04',
        '2026-12-10',
        '2026-12-11',
      ], now);
      expect((s.current, s.best), (0, 4));
    });

    test('runs across a month end and a clock change', () {
      // Clocks change on 25 Oct and 29 Mar in Europe; days still chain.
      final s = Streak.of([
        '2026-10-24',
        '2026-10-25',
        '2026-10-26',
        '2026-10-31',
        '2026-11-01',
      ], now);
      expect(s.best, 3);
      expect(addDays(parseDay('2026-03-28'), 1), parseDay('2026-03-29'));
    });
  });

  test('totals for today, this week, all time, best day and the last days', () {
    final stats = HistoryStats({
      '2026-12-06': 50, // last Sunday: not this week
      '2026-12-07': 10, // Monday
      '2026-12-12': 33,
      '2026-12-13': 99,
    }, now);
    expect(stats.todayTotal, 99);
    expect(stats.thisWeek, 142);
    expect(stats.allTime, 192);
    expect(stats.bestDay, 99);
    expect(stats.lastDays(3), [0, 33, 99]);
    expect(stats.firstDay, parseDay('2026-12-06'));
  });

  test('week starts on Monday', () {
    expect(weekStart(parseDay('2026-12-13')), parseDay('2026-12-07'));
    expect(weekStart(parseDay('2026-12-07')), parseDay('2026-12-07'));
  });
}
