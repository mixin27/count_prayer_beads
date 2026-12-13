import 'package:flutter/foundation.dart';

/// One step of a routine: what to count and how many.
@immutable
class RoutineStepDef {
  const RoutineStepDef({required this.label, required this.target})
    : assert(target > 0);

  final String label;
  final int target;

  @override
  bool operator ==(Object other) =>
      other is RoutineStepDef && other.label == label && other.target == target;

  @override
  int get hashCode => Object.hash(label, target);

  @override
  String toString() => 'RoutineStepDef($label, $target)';
}

/// What a tap did to a routine run, for the haptic and the screen.
enum RoutineTapEvent {
  /// An ordinary count.
  tick,

  /// The step's target was reached and another step follows.
  stepComplete,

  /// The last step's target was reached: the routine is done.
  complete,
}

/// A routine in progress. Pure so the stepping rules are tested without
/// Flutter.
///
/// Reaching a step's target holds the full count on screen ("Step complete
/// · next: …"); the next tap moves to the next step and counts 1 there, so
/// no tap is ever lost to a transition. Skip moves on without counting.
@immutable
class RoutineRun {
  RoutineRun({
    required this.routineId,
    required this.name,
    required List<RoutineStepDef> steps,
    this.step = 0,
    List<int>? counts,
  }) : steps = List.unmodifiable(steps),
       counts = List.unmodifiable(counts ?? List.filled(steps.length, 0)),
       assert(steps.isNotEmpty),
       assert(step >= 0 && step < steps.length),
       assert(counts == null || counts.length == steps.length);

  final int routineId;
  final String name;
  final List<RoutineStepDef> steps;

  /// Index of the current step.
  final int step;

  /// Taps per step, one entry per step.
  final List<int> counts;

  RoutineStepDef get current => steps[step];
  RoutineStepDef? get next => isLast ? null : steps[step + 1];
  bool get isLast => step == steps.length - 1;

  /// Taps on the current step.
  int get count => counts[step];

  /// True when the current step sits on its target.
  bool get stepReached => count >= current.target;

  /// The run is over: the last step reached its target.
  bool get complete => isLast && stepReached;

  double get progress => (count / current.target).clamp(0.0, 1.0);

  /// Steps whose target was reached.
  int get stepsDone => [
    for (var i = 0; i < steps.length; i++)
      if (counts[i] >= steps[i].target) i,
  ].length;

  /// Taps across every step.
  int get total => counts.fold(0, (a, b) => a + b);

  RoutineRun _copy({int? step, List<int>? counts}) => RoutineRun(
    routineId: routineId,
    name: name,
    steps: steps,
    step: step ?? this.step,
    counts: counts ?? this.counts,
  );

  List<int> _with(int index, int value) => [...counts]..[index] = value;

  /// One tap. Returns the new run and what happened. Do not call on a
  /// [complete] run.
  (RoutineRun, RoutineTapEvent) tap() {
    assert(!complete);
    final s = stepReached && !isLast ? step + 1 : step;
    final r = _copy(step: s, counts: _with(s, counts[s] + 1));
    final event = !r.stepReached
        ? RoutineTapEvent.tick
        : r.isLast
        ? RoutineTapEvent.complete
        : RoutineTapEvent.stepComplete;
    return (r, event);
  }

  /// Undo the last tap on the current step. Returns `this` when the step has
  /// no taps; undo never goes back to an earlier step.
  RoutineRun undo() =>
      count == 0 ? this : _copy(counts: _with(step, count - 1));

  /// Move to the next step without counting. Returns null on the last step:
  /// skipping it ends the routine.
  RoutineRun? skip() => isLast ? null : _copy(step: step + 1);

  @override
  bool operator ==(Object other) =>
      other is RoutineRun &&
      other.routineId == routineId &&
      other.name == name &&
      other.step == step &&
      listEquals(other.steps, steps) &&
      listEquals(other.counts, counts);

  @override
  int get hashCode => Object.hash(
    routineId,
    name,
    step,
    Object.hashAll(steps),
    Object.hashAll(counts),
  );
}
