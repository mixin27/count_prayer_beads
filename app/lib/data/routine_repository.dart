import 'package:drift/drift.dart';

import '../features/routines/domain/routine_run.dart';
import 'database.dart';

/// Longest name or step label.
const kMaxRoutineText = 40;

/// Most steps a routine can hold.
const kMaxRoutineSteps = 20;

/// A routine with its steps in order.
class RoutineWithSteps {
  const RoutineWithSteps({required this.routine, required this.steps});

  final Routine routine;
  final List<RoutineStepDef> steps;

  int get id => routine.id;
  String get name => routine.name;
}

/// What the routine editor saves.
class RoutineDraft {
  const RoutineDraft({required this.name, required this.steps});

  final String name;
  final List<RoutineStepDef> steps;
}

/// Saved routines. Running them is session work: see [SessionRepository].
class RoutineRepository {
  RoutineRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Every routine in list order, with its steps. Emits again after any
  /// change to a routine or its steps.
  Stream<List<RoutineWithSteps>> watchRoutines() => _db
      .customSelect(
        'SELECT r.*, s.idx AS step_idx, s.label AS step_label, '
        's.target AS step_target FROM routines r '
        'LEFT JOIN routine_steps s ON s.routine_id = r.id '
        'ORDER BY r.sort_order, r.id, s.idx',
        readsFrom: {_db.routines, _db.routineSteps},
      )
      .watch()
      .map((rows) {
        final out = <int, RoutineWithSteps>{};
        for (final r in rows) {
          final routine = _db.routines.map(r.data);
          final entry = out.putIfAbsent(
            routine.id,
            () => RoutineWithSteps(routine: routine, steps: []),
          );
          final label = r.readNullable<String>('step_label');
          if (label != null) {
            entry.steps.add(
              RoutineStepDef(label: label, target: r.read<int>('step_target')),
            );
          }
        }
        return out.values.where((r) => r.steps.isNotEmpty).toList();
      });

  /// One routine, or null when it was deleted or has no steps.
  Future<RoutineWithSteps?> byId(int id) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (routine == null) return null;
    final steps =
        await (_db.select(_db.routineSteps)
              ..where((s) => s.routineId.equals(id))
              ..orderBy([(s) => OrderingTerm(expression: s.idx)]))
            .get();
    if (steps.isEmpty) return null;
    return RoutineWithSteps(
      routine: routine,
      steps: [
        for (final s in steps) RoutineStepDef(label: s.label, target: s.target),
      ],
    );
  }

  /// Add a routine at the end of the list. Returns its id.
  Future<int> create(RoutineDraft d) => _db.transaction(() async {
    final max = await _db
        .customSelect('SELECT COALESCE(MAX(sort_order), -1) AS m FROM routines')
        .getSingle();
    final id = await _db
        .into(_db.routines)
        .insert(
          RoutinesCompanion.insert(
            name: d.name,
            sortOrder: Value(max.read<int>('m') + 1),
            createdAt: _now(),
          ),
        );
    await _writeSteps(id, d.steps);
    return id;
  });

  /// Rename a routine and replace its steps. Sessions already run keep the
  /// steps they had.
  Future<void> update(int id, RoutineDraft d) => _db.transaction(() async {
    await (_db.update(_db.routines)..where((r) => r.id.equals(id))).write(
      RoutinesCompanion(name: Value(d.name)),
    );
    await (_db.delete(
      _db.routineSteps,
    )..where((s) => s.routineId.equals(id))).go();
    await _writeSteps(id, d.steps);
  });

  /// Delete a routine. Its finished sessions stay in history.
  Future<void> delete(int id) =>
      (_db.delete(_db.routines)..where((r) => r.id.equals(id))).go();

  Future<void> _writeSteps(int id, List<RoutineStepDef> steps) =>
      _db.batch((b) {
        b.insertAll(_db.routineSteps, [
          for (var i = 0; i < steps.length; i++)
            RoutineStepsCompanion.insert(
              routineId: id,
              idx: i,
              label: steps[i].label,
              target: steps[i].target,
            ),
        ]);
      });
}
