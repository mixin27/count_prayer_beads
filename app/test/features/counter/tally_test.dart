import 'package:count_prayer_beads/features/counter/domain/tally.dart';
import 'package:flutter_test/flutter_test.dart';

Tally t(int count, {int rounds = 0, int target = 3, bool autoReset = true}) =>
    Tally(count: count, rounds: rounds, target: target, autoReset: autoReset);

Tally taps(Tally start, int n) {
  var x = start;
  for (var i = 0; i < n; i++) {
    x = x.tap();
  }
  return x;
}

void main() {
  group('auto-reset', () {
    test('reaching the target holds the count and completes a round', () {
      final x = taps(t(0), 3);
      expect(x, t(3, rounds: 1));
      expect(x.atTarget, isTrue);
      expect(x.progress, 1);
      expect(x.currentRound, 1);
    });

    test('the next tap starts the new round at 1', () {
      final x = taps(t(0), 4);
      expect(x, t(1, rounds: 1));
      expect(x.atTarget, isFalse);
      expect(x.currentRound, 2);
    });

    test('undo on the target steps back and removes the round', () {
      expect(t(3, rounds: 1).undo(), t(2));
    });

    test('tap then undo returns to the same tally', () {
      for (var n = 0; n < 8; n++) {
        final start = taps(t(0), n);
        if (start.count == 0) continue;
        final x = start.tap().undo();
        expect(
          x.count,
          start.atTarget ? 0 : start.count,
          reason: 'after $n taps',
        );
      }
    });
  });

  group('no auto-reset', () {
    test('keeps counting and completes a round on each multiple', () {
      final x = taps(t(0, autoReset: false), 7);
      expect(x, t(7, rounds: 2, autoReset: false));
      expect(x.currentRound, 3);
      expect(x.progress, closeTo(1 / 3, 1e-9));
    });

    test('undo from a multiple removes that round', () {
      expect(
        t(6, rounds: 2, autoReset: false).undo(),
        t(5, rounds: 1, autoReset: false),
      );
    });
  });

  test('no target never completes a round', () {
    final x = taps(t(0, target: 0), 50);
    expect(x.rounds, 0);
    expect(x.atTarget, isFalse);
    expect(x.progress, 0);
  });

  test('undo at 0 does nothing', () {
    expect(t(0).undo(), t(0));
  });

  test('reset keeps completed rounds', () {
    expect(t(2, rounds: 4).reset(), t(0, rounds: 4));
  });
}
