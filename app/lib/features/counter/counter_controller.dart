import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/counter_repository.dart';
import '../../data/providers.dart';
import '../../design_system/haptics_provider.dart';
import 'domain/tally.dart';

/// What the counter screen shows.
class CounterView {
  const CounterView({
    required this.counterId,
    required this.name,
    required this.colorIndex,
    required this.tally,
    required this.today,
  });

  final int counterId;
  final String name;
  final int colorIndex;
  final Tally tally;

  /// Taps on this counter today.
  final int today;

  CounterView copyWith({Tally? tally, int? today}) => CounterView(
    counterId: counterId,
    name: name,
    colorIndex: colorIndex,
    tally: tally ?? this.tally,
    today: today ?? this.today,
  );
}

/// The active counter. The screen updates at once; each change is then
/// written to the database in tap order, so a kill never loses more than
/// the write in flight.
class CounterController extends AsyncNotifier<CounterView> {
  Future<void> _writes = Future.value();

  @override
  Future<CounterView> build() async {
    final snap = await ref
        .read(counterRepositoryProvider)
        .openActive(defaultName: ref.read(defaultCounterNameProvider));
    return CounterView(
      counterId: snap.counter.id,
      name: snap.counter.name,
      colorIndex: snap.counter.colorIndex,
      tally: snap.tally,
      today: snap.today,
    );
  }

  void tap() {
    final v = state.value;
    if (v == null) return;
    final next = v.tally.tap();
    state = AsyncData(v.copyWith(tally: next, today: v.today + 1));
    final h = ref.read(hapticsProvider);
    next.atTarget ? h.targetReached() : h.tick();
    _enqueue((repo) => repo.saveCount(v.counterId, next, delta: 1));
  }

  void undo() {
    final v = state.value;
    if (v == null) return;
    final next = v.tally.undo();
    if (next == v.tally) return;
    state = AsyncData(
      v.copyWith(tally: next, today: v.today > 0 ? v.today - 1 : 0),
    );
    ref.read(hapticsProvider).undo();
    _enqueue((repo) => repo.saveCount(v.counterId, next, delta: -1));
  }

  void reset() {
    final v = state.value;
    if (v == null) return;
    final next = v.tally.reset();
    state = AsyncData(v.copyWith(tally: next));
    ref.read(hapticsProvider).reset();
    _enqueue((repo) => repo.saveReset(v.counterId, next));
  }

  /// Completes when every queued write has finished.
  Future<void> flush() => _writes;

  void _enqueue(Future<void> Function(CounterRepository repo) write) {
    final repo = ref.read(counterRepositoryProvider);
    _writes = _writes.then((_) => write(repo)).catchError((
      Object e,
      StackTrace st,
    ) {
      // Keep the queue alive; the next write carries the full tally anyway.
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: st, library: 'counter'),
      );
    });
  }
}

/// Name of the counter created when there is none yet. Onboarding asks the
/// user for a name; this is the fallback.
final defaultCounterNameProvider = Provider<String>((ref) => 'My counter');

final counterControllerProvider =
    AsyncNotifierProvider<CounterController, CounterView>(
      CounterController.new,
    );
