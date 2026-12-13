import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/history_repository.dart';
import 'package:count_prayer_beads/data/routine_repository.dart';
import 'package:count_prayer_beads/data/session_repository.dart';
import 'package:count_prayer_beads/features/routines/domain/routine_run.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

const _evening = RoutineDraft(
  name: 'Evening',
  steps: [
    RoutineStepDef(label: 'Breathe', target: 33),
    RoutineStepDef(label: 'Gratitude', target: 33),
    RoutineStepDef(label: 'Peace', target: 34),
  ],
);

void main() {
  late AppDatabase db;
  late RoutineRepository repo;
  final t0 = DateTime(2026, 12, 13, 21);

  setUp(() {
    db = memoryDb();
    repo = RoutineRepository(db, clock: () => t0);
  });
  tearDown(() => db.close());

  test('create, list in order, and read one back', () async {
    final a = await repo.create(_evening);
    final b = await repo.create(
      const RoutineDraft(
        name: 'Short pause',
        steps: [RoutineStepDef(label: 'Stillness', target: 11)],
      ),
    );
    final list = await repo.watchRoutines().first;
    expect([for (final r in list) r.id], [a, b]);
    expect(list.first.steps, _evening.steps);

    final one = await repo.byId(a);
    expect(one!.name, 'Evening');
    expect(one.steps.map((s) => s.label), ['Breathe', 'Gratitude', 'Peace']);
  });

  test('update renames and replaces the steps', () async {
    final id = await repo.create(_evening);
    await repo.update(
      id,
      const RoutineDraft(
        name: 'Night',
        steps: [
          RoutineStepDef(label: 'Peace', target: 34),
          RoutineStepDef(label: 'Breathe', target: 10),
        ],
      ),
    );
    final r = (await repo.byId(id))!;
    expect(r.name, 'Night');
    expect(r.steps, const [
      RoutineStepDef(label: 'Peace', target: 34),
      RoutineStepDef(label: 'Breathe', target: 10),
    ]);
  });

  test('a routine session keeps its steps and stays in history after the '
      'routine is deleted', () async {
    final id = await repo.create(_evening);
    final sessions = SessionRepository(db);
    final history = HistoryRepository(db);
    late int sid;
    await db.transaction(() async {
      sid = await sessions.startRoutine(id, _evening.steps.first, t0);
      await sessions.recordStepTap(sid, 0, 1);
      await sessions.recordTap(sid, countDelta: 1, roundsDelta: 0, now: t0);
      await sessions.beginStep(sid, 1, _evening.steps[1]);
      await sessions.recordStepTap(sid, 1, 1);
      await sessions.recordTap(sid, countDelta: 1, roundsDelta: 0, now: t0);
    });
    expect((await sessions.openRoutine())!.id, sid);
    await db.transaction(() => sessions.finish(sid, t0));
    expect(await sessions.openRoutine(), isNull);

    var data = await history.watchAll().first;
    expect(data.sessions.single.routineName, 'Evening');
    expect(data.sessions.single.isRoutine, isTrue);
    // Routine taps count toward the day, so streaks include them.
    expect(data.days, {'2026-12-13': 2});

    await repo.update(
      id,
      const RoutineDraft(
        name: 'Evening',
        steps: [RoutineStepDef(label: 'Other', target: 5)],
      ),
    );
    final steps = await sessions.steps(sid);
    expect(
      [for (final s in steps) (s.label, s.target, s.count)],
      [('Breathe', 33, 1), ('Gratitude', 33, 1)],
    );

    await repo.delete(id);
    expect(await repo.byId(id), isNull);
    expect(await db.select(db.routineSteps).get(), isEmpty);
    data = await history.watchAll().first;
    expect(data.sessions.single.routineName, isNull);
    expect(data.sessions.single.count, 2);
  });
}
