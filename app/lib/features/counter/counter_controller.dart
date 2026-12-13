import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemSound, SystemSoundType;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/routine_repository.dart';
import '../routines/domain/routine_run.dart';
import '../settings/settings_providers.dart';
import '../sessions/domain/session_clock.dart';
import 'domain/tally.dart';

/// A session paused for longer than this is finished at its last tap.
const kSessionAutoFinishAfter = Duration(hours: 12);

/// The running or paused session shown on the counter screen.
@immutable
class SessionView {
  const SessionView({
    required this.startedAt,
    required this.lastTapAt,
    required this.clock,
    required this.count,
    required this.rounds,
  });

  final DateTime startedAt;
  final DateTime lastTapAt;
  final SessionClock clock;

  /// Net taps in this session.
  final int count;

  /// Rounds completed in this session.
  final int rounds;

  bool get paused => !clock.running;

  SessionView copyWith({
    DateTime? lastTapAt,
    SessionClock? clock,
    int? count,
    int? rounds,
  }) => SessionView(
    startedAt: startedAt,
    lastTapAt: lastTapAt ?? this.lastTapAt,
    clock: clock ?? this.clock,
    count: count ?? this.count,
    rounds: rounds ?? this.rounds,
  );
}

/// One step's result in a routine summary.
typedef StepResult = ({String label, int target, int count});

/// Shown by the summary sheet after Finish.
@immutable
class SessionSummary {
  const SessionSummary({
    required this.title,
    required this.count,
    required this.active,
    required this.rounds,
    this.today,
    this.steps,
    this.complete = false,
  });

  /// The counter's or the routine's name.
  final String title;
  final int count;
  final Duration active;

  /// Rounds completed, or steps done for a routine.
  final int rounds;

  /// The counter's total today; null for a routine.
  final int? today;

  /// Every step of a routine, with its count; null for a counter session.
  final List<StepResult>? steps;

  /// A routine that reached its last target (not ended early).
  final bool complete;

  bool get isRoutine => steps != null;
}

/// What the counter screen shows.
@immutable
class CounterView {
  const CounterView({
    required this.counterId,
    required this.name,
    required this.colorIndex,
    required this.tally,
    required this.today,
    this.session,
    this.routine,
    this.askResume = false,
  });

  final int counterId;
  final String name;
  final int colorIndex;
  final Tally tally;

  /// Taps on this counter today.
  final int today;

  /// Null until the first tap of a sitting.
  final SessionView? session;

  /// The routine being run, if any. Its session is [session]; the counter
  /// above stays active underneath and is not counted while it runs.
  final RoutineRun? routine;

  /// True when the app came back to a paused session and should ask
  /// "Continue session?".
  final bool askResume;

  CounterView copyWith({
    Tally? tally,
    int? today,
    SessionView? Function()? session,
    RoutineRun? Function()? routine,
    bool? askResume,
  }) => CounterView(
    counterId: counterId,
    name: name,
    colorIndex: colorIndex,
    tally: tally ?? this.tally,
    today: today ?? this.today,
    session: session == null ? this.session : session(),
    routine: routine == null ? this.routine : routine(),
    askResume: askResume ?? this.askResume,
  );
}

/// The active counter and its session. The screen updates at once; each
/// change is then written to the database in order, one transaction per
/// change, so a kill never loses more than the write in flight.
class CounterController extends AsyncNotifier<CounterView> {
  Future<void> _writes = Future.value();

  /// Row id of the current session. Set by the queued start write, read by
  /// later queued writes (the queue runs in order).
  int? _sessionId;

  /// A session carried across a reload of the active counter (edit, remove,
  /// switch), so it keeps running instead of being restored as paused.
  ({SessionView? session, RoutineRun? routine, int? id})? _carry;

  DateTime _now() => ref.read(clockProvider)();

  @override
  Future<CounterView> build() async {
    final carry = _carry;
    _carry = null;
    _sessionId = null;
    final listener = AppLifecycleListener(
      onHide: pauseSession,
      onShow: _checkPausedSession,
    );
    ref.onDispose(listener.dispose);

    final snap = await ref
        .read(counterRepositoryProvider)
        .openActive(defaultName: ref.read(defaultCounterNameProvider));
    final view = CounterView(
      counterId: snap.counter.id,
      name: snap.counter.name,
      colorIndex: snap.counter.colorIndex,
      tally: snap.tally,
      today: snap.today,
    );
    if (carry != null && carry.session != null) {
      _sessionId = carry.id;
      return view.copyWith(
        session: () => carry.session,
        routine: () => carry.routine,
      );
    }
    return _restoreSession(view);
  }

  /// A session left open by a previous run. If the app was killed while it
  /// ran, it is paused at its last known moment; if that was long ago, it is
  /// finished at its last tap.
  Future<CounterView> _restoreSession(CounterView view) async {
    final sessions = ref.read(sessionRepositoryProvider);
    final db = ref.read(databaseProvider);
    RoutineRun? run;
    var row = await sessions.openRoutine();
    if (row != null) {
      run = await _restoreRun(row);
      if (run == null || run.complete) {
        final at = row.lastTapAt;
        final id = row.id;
        await db.transaction(() => sessions.finish(id, at));
        row = null;
        run = null;
      }
    }
    final open = row ?? await sessions.openFor(view.counterId);
    if (open == null) return view;
    return _resumeRow(view, open, run);
  }

  Future<CounterView> _resumeRow(
    CounterView view,
    Session row,
    RoutineRun? run,
  ) async {
    final sessions = ref.read(sessionRepositoryProvider);
    final db = ref.read(databaseProvider);
    if (row.status == SessionStatus.active) {
      final r = row.resumedAt;
      final at = r != null && r.isAfter(row.lastTapAt) ? r : row.lastTapAt;
      await db.transaction(() => sessions.pause(row.id, at));
    }
    if (_now().difference(row.lastTapAt) > kSessionAutoFinishAfter) {
      await db.transaction(() => sessions.finish(row.id, row.lastTapAt));
      return view;
    }
    final fresh = await sessions.byId(row.id);
    _sessionId = fresh.id;
    return view.copyWith(
      session: () => _toView(fresh),
      routine: () => run,
      askResume: true,
    );
  }

  /// Rebuild a routine run from its session: steps already reached keep the
  /// label and target they ran with; later steps come from the routine as
  /// saved now. Null when the routine was deleted.
  Future<RoutineRun?> _restoreRun(Session row) async {
    final def = await ref.read(routineRepositoryProvider).byId(row.routineId!);
    if (def == null) return null;
    final reached = await ref.read(sessionRepositoryProvider).steps(row.id);
    final steps = [
      for (final s in reached) RoutineStepDef(label: s.label, target: s.target),
      for (var i = reached.length; i < def.steps.length; i++) def.steps[i],
    ];
    final counts = [
      for (final s in reached) s.count,
      for (var i = reached.length; i < steps.length; i++) 0,
    ];
    return RoutineRun(
      routineId: def.id,
      name: def.name,
      steps: steps,
      step: reached.isEmpty ? 0 : reached.length - 1,
      counts: counts,
    );
  }

  SessionView _toView(Session s) => SessionView(
    startedAt: s.startedAt,
    lastTapAt: s.lastTapAt,
    clock: SessionClock(activeMs: s.activeMs, resumedAt: s.resumedAt),
    count: s.totalCount,
    rounds: s.rounds,
  );

  /// Count one. Returns the summary when the tap completed a routine.
  SessionSummary? tap() {
    final v = state.value;
    if (v == null) return null;
    if (v.routine != null) return _routineTap(v);
    final now = _now();
    final next = v.tally.tap();
    final roundDelta = next.rounds - v.tally.rounds;
    final current = v.session;
    final starting = current == null;
    final session = starting
        ? SessionView(
            startedAt: now,
            lastTapAt: now,
            clock: SessionClock(resumedAt: now),
            count: 1,
            rounds: roundDelta,
          )
        : current.copyWith(
            lastTapAt: now,
            clock: current.clock.resume(now),
            count: current.count + 1,
            rounds: current.rounds + roundDelta,
          );
    final wasPaused = current?.paused ?? false;
    state = AsyncData(
      v.copyWith(
        tally: next,
        today: v.today + 1,
        session: () => session,
        askResume: false,
      ),
    );

    final h = ref.read(hapticsProvider);
    next.atTarget ? h.targetReached() : h.tick();
    _sound();

    _enqueue(() async {
      final sessions = ref.read(sessionRepositoryProvider);
      await ref
          .read(counterRepositoryProvider)
          .saveCount(v.counterId, next, delta: 1);
      if (starting) _sessionId = await sessions.start(v.counterId, now);
      final id = _sessionId!;
      if (wasPaused) await sessions.resume(id, now);
      await sessions.recordTap(
        id,
        countDelta: 1,
        roundsDelta: roundDelta,
        now: now,
      );
    });
    return null;
  }

  void _sound() {
    if (ref.read(settingsProvider).sound) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  SessionSummary? _routineTap(CounterView v) {
    final run = v.routine!;
    final s = v.session!;
    final now = _now();
    final (next, event) = run.tap();
    final advanced = next.step != run.step;
    final doneDelta = next.stepsDone - run.stepsDone;
    final wasPaused = s.paused;
    state = AsyncData(
      v.copyWith(
        routine: () => next,
        session: () => s.copyWith(
          lastTapAt: now,
          clock: s.clock.resume(now),
          count: s.count + 1,
          rounds: s.rounds + doneDelta,
        ),
        askResume: false,
      ),
    );

    final h = ref.read(hapticsProvider);
    switch (event) {
      case RoutineTapEvent.tick:
        h.tick();
      case RoutineTapEvent.stepComplete:
        h.stepComplete();
      case RoutineTapEvent.complete:
        h.targetReached();
    }
    _sound();

    _enqueue(() async {
      final sessions = ref.read(sessionRepositoryProvider);
      final id = _sessionId!;
      if (advanced) await sessions.beginStep(id, next.step, next.current);
      if (wasPaused) await sessions.resume(id, now);
      await sessions.recordStepTap(id, next.step, 1);
      await sessions.recordTap(
        id,
        countDelta: 1,
        roundsDelta: doneDelta,
        now: now,
      );
    });
    return event == RoutineTapEvent.complete ? finishSession(at: now) : null;
  }

  /// Move a routine to its next step without counting. On the last step this
  /// ends the routine and returns its summary.
  SessionSummary? skipStep() {
    final v = state.value;
    final run = v?.routine;
    if (v == null || run == null) return null;
    final next = run.skip();
    if (next == null) return finishSession();
    state = AsyncData(v.copyWith(routine: () => next));
    ref.read(hapticsProvider).stepComplete();
    _enqueue(
      () => ref
          .read(sessionRepositoryProvider)
          .beginStep(_sessionId!, next.step, next.current),
    );
    return null;
  }

  /// Start running [routine]. A session already open is finished and saved
  /// first. Returns true when a session was saved.
  bool startRoutine(RoutineWithSteps routine) {
    final saved = finishSession() != null;
    final v = state.value;
    if (v == null) return saved;
    final now = _now();
    final run = RoutineRun(
      routineId: routine.id,
      name: routine.name,
      steps: routine.steps,
    );
    state = AsyncData(
      v.copyWith(
        routine: () => run,
        session: () => SessionView(
          startedAt: now,
          lastTapAt: now,
          clock: SessionClock(resumedAt: now),
          count: 0,
          rounds: 0,
        ),
        askResume: false,
      ),
    );
    _enqueue(() async {
      _sessionId = await ref
          .read(sessionRepositoryProvider)
          .startRoutine(routine.id, run.current, now);
    });
    return saved;
  }

  void undo() {
    final v = state.value;
    if (v == null) return;
    if (v.routine != null) return _routineUndo(v);
    final next = v.tally.undo();
    if (next == v.tally) return;
    final roundDelta = next.rounds - v.tally.rounds;
    final s = v.session;
    final countsInSession = s != null && s.count > 0;
    state = AsyncData(
      v.copyWith(
        tally: next,
        today: v.today > 0 ? v.today - 1 : 0,
        session: countsInSession
            ? () => s.copyWith(
                count: s.count - 1,
                rounds: (s.rounds + roundDelta).clamp(0, s.rounds),
              )
            : null,
      ),
    );
    ref.read(hapticsProvider).undo();
    final now = _now();
    _enqueue(() async {
      await ref
          .read(counterRepositoryProvider)
          .saveCount(v.counterId, next, delta: -1);
      final id = _sessionId;
      if (countsInSession && id != null) {
        await ref
            .read(sessionRepositoryProvider)
            .recordTap(id, countDelta: -1, roundsDelta: roundDelta, now: now);
      }
    });
  }

  void _routineUndo(CounterView v) {
    final run = v.routine!;
    final s = v.session!;
    final next = run.undo();
    if (next == run) return;
    final doneDelta = next.stepsDone - run.stepsDone;
    state = AsyncData(
      v.copyWith(
        routine: () => next,
        session: () => s.copyWith(
          count: s.count > 0 ? s.count - 1 : 0,
          rounds: (s.rounds + doneDelta).clamp(0, s.rounds),
        ),
      ),
    );
    ref.read(hapticsProvider).undo();
    final now = _now();
    _enqueue(() async {
      final sessions = ref.read(sessionRepositoryProvider);
      final id = _sessionId!;
      await sessions.recordStepTap(id, next.step, -1);
      await sessions.recordTap(
        id,
        countDelta: -1,
        roundsDelta: doneDelta,
        now: now,
      );
    });
  }

  /// Count back to 0. The session keeps running.
  void reset() {
    final v = state.value;
    if (v == null) return;
    final next = v.tally.reset();
    state = AsyncData(v.copyWith(tally: next));
    ref.read(hapticsProvider).reset();
    _enqueue(
      () => ref.read(counterRepositoryProvider).saveReset(v.counterId, next),
    );
  }

  /// Leaving the app: stop the session timer. The count is already saved.
  void pauseSession() {
    final v = state.value;
    final s = v?.session;
    if (v == null || s == null || s.paused) return;
    final now = _now();
    state = AsyncData(
      v.copyWith(session: () => s.copyWith(clock: s.clock.pause(now))),
    );
    _enqueue(() => ref.read(sessionRepositoryProvider).pause(_sessionId!, now));
  }

  /// Coming back: ask to continue a paused session, or finish it at its last
  /// tap if it has been paused too long.
  void _checkPausedSession() {
    final v = state.value;
    final s = v?.session;
    if (v == null || s == null || !s.paused) return;
    if (_now().difference(s.lastTapAt) > kSessionAutoFinishAfter) {
      finishSession(at: s.lastTapAt);
      return;
    }
    state = AsyncData(v.copyWith(askResume: true));
  }

  void continueSession() {
    final v = state.value;
    final s = v?.session;
    if (v == null || s == null) return;
    final now = _now();
    state = AsyncData(
      v.copyWith(
        session: () => s.copyWith(clock: s.clock.resume(now)),
        askResume: false,
      ),
    );
    if (s.paused) {
      _enqueue(
        () => ref.read(sessionRepositoryProvider).resume(_sessionId!, now),
      );
    }
  }

  /// Finish the session (now, or at [at]) and return its summary.
  SessionSummary? finishSession({DateTime? at}) {
    final v = state.value;
    final s = v?.session;
    if (v == null || s == null) return null;
    final end = at ?? _now();
    final run = v.routine;
    final summary = run == null
        ? SessionSummary(
            title: v.name,
            count: s.count,
            active: s.clock.elapsed(end),
            rounds: s.rounds,
            today: v.today,
          )
        : SessionSummary(
            title: run.name,
            count: run.total,
            active: s.clock.elapsed(end),
            rounds: run.stepsDone,
            steps: [
              for (var i = 0; i < run.steps.length; i++)
                (
                  label: run.steps[i].label,
                  target: run.steps[i].target,
                  count: run.counts[i],
                ),
            ],
            complete: run.complete,
          );
    state = AsyncData(
      v.copyWith(session: () => null, routine: () => null, askResume: false),
    );
    _enqueue(() async {
      final id = _sessionId;
      _sessionId = null;
      if (id != null) await ref.read(sessionRepositoryProvider).finish(id, end);
    });
    return summary;
  }

  /// Make [id] the active counter. An open session (on the current counter,
  /// or a routine) is finished and saved first. Returns true when a session
  /// was saved.
  Future<bool> switchTo(int id) async {
    final v = state.value;
    if (v != null && v.counterId == id && v.routine == null) return false;
    final saved = finishSession() != null;
    if (v != null && v.counterId == id) return saved;
    _enqueue(() => ref.read(counterRepositoryProvider).setActive(id));
    await _reload();
    return saved;
  }

  /// Archive or delete a counter. If it is the active one, its session is
  /// finished and the next counter in the list becomes active. A running
  /// routine keeps running.
  Future<void> remove(int id, {required bool delete}) async {
    final v = state.value;
    final active = v?.counterId == id;
    if (active && v?.routine == null) finishSession();
    final repo = ref.read(counterRepositoryProvider);
    _enqueue(() => delete ? repo.delete(id) : repo.archive(id));
    if (active) {
      await _reload();
    } else {
      await flush();
    }
  }

  /// Re-read the active counter, e.g. after its target or name changed.
  Future<void> refreshActive() => _reload();

  Future<void> _reload() async {
    await flush();
    final v = state.value;
    _carry = (session: v?.session, routine: v?.routine, id: _sessionId);
    ref.invalidateSelf();
    await future;
  }

  /// Completes when every queued write has finished.
  Future<void> flush() => _writes;

  /// Queue [write] after the previous one, in its own transaction.
  void _enqueue(Future<void> Function() write) {
    final db = ref.read(databaseProvider);
    _writes = _writes.then((_) => db.transaction(write)).catchError((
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
