import 'package:count_prayer_beads/features/routines/domain/routine_run.dart';
import 'package:flutter_test/flutter_test.dart';

RoutineRun evening() => RoutineRun(
  routineId: 1,
  name: 'Evening',
  steps: const [
    RoutineStepDef(label: 'Breathe', target: 2),
    RoutineStepDef(label: 'Gratitude', target: 2),
    RoutineStepDef(label: 'Peace', target: 1),
  ],
);

void main() {
  test('counts the current step and holds at its target', () {
    var r = evening();
    RoutineTapEvent e;
    (r, e) = r.tap();
    expect((r.step, r.count, e), (0, 1, RoutineTapEvent.tick));
    (r, e) = r.tap();
    expect((r.step, r.count, e), (0, 2, RoutineTapEvent.stepComplete));
    expect(r.stepReached, isTrue);
    expect(r.progress, 1);
    expect(r.stepsDone, 1);
  });

  test('the tap after a reached step counts 1 on the next step', () {
    var r = evening();
    (r, _) = r.tap();
    (r, _) = r.tap();
    final (next, e) = r.tap();
    expect(next.step, 1);
    expect(next.counts, [2, 1, 0]);
    expect(e, RoutineTapEvent.tick);
    expect(next.total, 3);
  });

  test('reaching the last target completes the run', () {
    var r = evening();
    RoutineTapEvent e = RoutineTapEvent.tick;
    for (var i = 0; i < 4; i++) {
      (r, e) = r.tap();
    }
    expect(r.step, 1);
    expect(r.stepReached, isTrue);
    (r, e) = r.tap();
    expect((r.step, e), (2, RoutineTapEvent.complete));
    expect(r.counts, [2, 2, 1]);
    expect(r.complete, isTrue);
    expect(r.stepsDone, 3);
  });

  test('undo takes back taps on the current step only', () {
    var r = evening();
    expect(r.undo(), same(r));
    (r, _) = r.tap();
    (r, _) = r.tap();
    (r, _) = r.tap(); // step 2, count 1
    r = r.undo();
    expect(r.step, 1);
    expect(r.counts, [2, 0, 0]);
    expect(r.undo(), same(r));
  });

  test('undo at a reached target takes the step back from done', () {
    var r = evening();
    (r, _) = r.tap();
    (r, _) = r.tap();
    expect(r.stepsDone, 1);
    r = r.undo();
    expect((r.count, r.stepsDone, r.stepReached), (1, 0, false));
  });

  test('skip moves on without counting; skipping the last step ends', () {
    var r = evening();
    (r, _) = r.tap();
    r = r.skip()!;
    expect((r.step, r.stepsDone), (1, 0));
    expect(r.counts, [1, 0, 0]);
    r = r.skip()!;
    expect(r.isLast, isTrue);
    expect(r.skip(), isNull);
  });

  test('a one-step routine with target 1 completes on the first tap', () {
    final r = RoutineRun(
      routineId: 2,
      name: 'Pause',
      steps: const [RoutineStepDef(label: 'Still', target: 1)],
    );
    final (done, e) = r.tap();
    expect(e, RoutineTapEvent.complete);
    expect(done.complete, isTrue);
  });
}
