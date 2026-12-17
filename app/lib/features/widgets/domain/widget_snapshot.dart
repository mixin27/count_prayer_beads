import 'dart:convert';

import '../../../data/counter_repository.dart' show dayKey;
import '../../history/domain/day_math.dart';

/// What the home-screen and lock-screen widgets show: the active counter (or
/// the running routine step), its total today and the overall streak.
///
/// The app writes it as one JSON string; the native widgets only read it.
/// Day-based numbers carry the day they were computed for, so a widget that
/// is shown after midnight without the app running can tell they are stale
/// (see docs/architecture.md#widgets).
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.counterId,
    required this.name,
    required this.colorIndex,
    required this.count,
    required this.target,
    required this.rounds,
    required this.today,
    required this.day,
    required this.streak,
    required this.lastDay,
    required this.updatedAt,
    this.routine,
  });

  final int counterId;

  /// The counter's name, or the routine's name while one runs.
  final String name;
  final int colorIndex;

  /// The count on screen: the counter's, or the current step's.
  final int count;

  /// 0 when the counter has no target.
  final int target;
  final int rounds;

  /// Taps across all counters on [day], as History's "Today".
  final int today;

  /// `yyyy-mm-dd` the day-based numbers were computed for.
  final String day;

  /// Days in a row up to [lastDay] (see `Streak.current`).
  final int streak;

  /// Last day with a count, `yyyy-mm-dd`, or null before the first count.
  final String? lastDay;
  final DateTime updatedAt;
  final WidgetRoutine? routine;

  /// The shared-storage key the native widgets read.
  static const storageKey = 'beads_snapshot';

  /// Version of the JSON shape, for the native readers.
  static const version = 1;

  Map<String, Object?> toJson() => {
    'v': version,
    'counterId': counterId,
    'name': name,
    'colorIndex': colorIndex,
    'count': count,
    'target': target,
    'rounds': rounds,
    'today': today,
    'day': day,
    'streak': streak,
    'lastDay': lastDay,
    'updatedAt': updatedAt.toUtc().millisecondsSinceEpoch,
    if (routine != null) 'routine': routine!.toJson(),
  };

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// The running routine's position, for "step 2 of 3".
class WidgetRoutine {
  const WidgetRoutine({
    required this.step,
    required this.of,
    required this.stepLabel,
  });

  /// 1-based.
  final int step;
  final int of;
  final String stepLabel;

  Map<String, Object?> toJson() => {
    'step': step,
    'of': of,
    'stepLabel': stepLabel,
  };
}

/// Builds the snapshot from what the counter screen and History already
/// hold. [days] are History's daily totals across all counters.
WidgetSnapshot buildWidgetSnapshot({
  required int counterId,
  required String counterName,
  required int colorIndex,
  required int count,
  required int target,
  required int rounds,
  required Map<String, int> days,
  required DateTime now,
  ({String name, int step, int of, String stepLabel, int count, int target})?
  routine,
}) {
  final counted = days.keys.where((d) => (days[d] ?? 0) > 0).toList()..sort();
  final day = dayKey(now);
  return WidgetSnapshot(
    counterId: counterId,
    name: routine?.name ?? counterName,
    colorIndex: colorIndex,
    count: routine?.count ?? count,
    target: routine?.target ?? target,
    rounds: routine == null ? rounds : 0,
    today: days[day] ?? 0,
    day: day,
    streak: Streak.of(counted, now).current,
    lastDay: counted.isEmpty ? null : counted.last,
    updatedAt: now,
    routine: routine == null
        ? null
        : WidgetRoutine(
            step: routine.step,
            of: routine.of,
            stepLabel: routine.stepLabel,
          ),
  );
}
