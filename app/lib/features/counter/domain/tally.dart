/// Pure counting rules, shared by the counter screen and (later) sessions.
///
/// With auto-reset, reaching the target holds the full count on screen
/// (the "target reached" state) and the next tap starts the new round at 1.
/// Without auto-reset the count keeps going and a round completes on every
/// multiple of the target.
class Tally {
  const Tally({
    required this.count,
    required this.rounds,
    required this.target,
    required this.autoReset,
  }) : assert(count >= 0),
       assert(rounds >= 0),
       assert(target >= 0);

  final int count;
  final int rounds;

  /// 0 means no target.
  final int target;
  final bool autoReset;

  bool get hasTarget => target > 0;

  /// True when the count sits exactly on a completed round.
  bool get atTarget =>
      hasTarget &&
      count > 0 &&
      (autoReset ? count == target : count % target == 0);

  /// Progress through the current round, 0..1.
  double get progress {
    if (!hasTarget) return 0;
    if (atTarget) return 1;
    return (count % target) / target;
  }

  /// The round in progress, 1-based.
  int get currentRound => atTarget ? rounds : rounds + 1;

  Tally _copy({int? count, int? rounds}) => Tally(
    count: count ?? this.count,
    rounds: rounds ?? this.rounds,
    target: target,
    autoReset: autoReset,
  );

  /// One tap. Returns the new tally; check [atTarget] on it for the haptic.
  Tally tap() {
    final next = autoReset && atTarget ? 1 : count + 1;
    final t = _copy(count: next);
    return t.atTarget ? t._copy(rounds: rounds + 1) : t;
  }

  /// Undo the last tap. Returns `this` when there is nothing to undo.
  Tally undo() {
    if (count == 0) return this;
    return _copy(count: count - 1, rounds: atTarget ? rounds - 1 : rounds);
  }

  /// Count back to 0. Completed rounds and history are kept.
  Tally reset() => _copy(count: 0);

  @override
  bool operator ==(Object other) =>
      other is Tally &&
      other.count == count &&
      other.rounds == rounds &&
      other.target == target &&
      other.autoReset == autoReset;

  @override
  int get hashCode => Object.hash(count, rounds, target, autoReset);

  @override
  String toString() =>
      'Tally($count, rounds: $rounds, target: $target, autoReset: $autoReset)';
}
