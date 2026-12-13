import 'package:count_prayer_beads/features/sessions/domain/session_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 13, 9);

  test('a running clock counts from its resume time', () {
    final c = SessionClock(activeMs: 1000, resumedAt: t0);
    expect(
      c.elapsed(t0.add(const Duration(seconds: 5))),
      const Duration(seconds: 6),
    );
  });

  test('pause banks the span and stops time; resume restarts it', () {
    final paused = SessionClock(resumedAt: t0)
        .pause(t0.add(const Duration(minutes: 2)));
    expect(paused.running, isFalse);
    expect(
      paused.elapsed(t0.add(const Duration(hours: 5))),
      const Duration(minutes: 2),
    );
    final resumed = paused.resume(t0.add(const Duration(hours: 5)));
    expect(
      resumed.elapsed(t0.add(const Duration(hours: 5, seconds: 30))),
      const Duration(minutes: 2, seconds: 30),
    );
  });

  test('pause and resume are idempotent', () {
    final c = SessionClock(resumedAt: t0);
    expect(c.resume(t0.add(const Duration(minutes: 1))).resumedAt, t0);
    final p = c.pause(t0.add(const Duration(seconds: 10)));
    expect(p.pause(t0.add(const Duration(hours: 1))).activeMs, 10000);
  });

  test('a clock skew never makes time negative', () {
    final c = SessionClock(resumedAt: t0);
    expect(c.elapsed(t0.subtract(const Duration(minutes: 1))), Duration.zero);
  });

  test('formatElapsed', () {
    expect(formatElapsed(const Duration(seconds: 7)), '00:07');
    expect(formatElapsed(const Duration(minutes: 6, seconds: 42)), '06:42');
    expect(
      formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });
}
