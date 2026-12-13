import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemSound, SystemSoundType;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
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

/// Shown by the summary sheet after Finish.
@immutable
class SessionSummary {
  const SessionSummary({
    required this.counterName,
    required this.count,
    required this.active,
    required this.rounds,
    required this.today,
  });

  final String counterName;
  final int count;
  final Duration active;
  final int rounds;
  final int today;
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

  /// True when the app came back to a paused session and should ask
  /// "Continue session?".
  final bool askResume;

  CounterView copyWith({
    Tally? tally,
    int? today,
    SessionView? Function()? session,
    bool? askResume,
  }) => CounterView(
    counterId: counterId,
    name: name,
    colorIndex: colorIndex,
    tally: tally ?? this.tally,
    today: today ?? this.today,
    session: session == null ? this.session : session(),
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

  DateTime _now() => ref.read(clockProvider)();

  @override
  Future<CounterView> build() async {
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
    return _restoreSession(view);
  }

  /// A session left open by a previous run. If the app was killed while it
  /// ran, it is paused at its last known moment; if that was long ago, it is
  /// finished at its last tap.
  Future<CounterView> _restoreSession(CounterView view) async {
    final sessions = ref.read(sessionRepositoryProvider);
    final row = await sessions.openFor(view.counterId);
    if (row == null) return view;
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
    return view.copyWith(session: () => _toView(fresh), askResume: true);
  }

  SessionView _toView(Session s) => SessionView(
    startedAt: s.startedAt,
    lastTapAt: s.lastTapAt,
    clock: SessionClock(activeMs: s.activeMs, resumedAt: s.resumedAt),
    count: s.totalCount,
    rounds: s.rounds,
  );

  void tap() {
    final v = state.value;
    if (v == null) return;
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
    if (ref.read(settingsProvider).sound) {
      SystemSound.play(SystemSoundType.click);
    }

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
  }

  void undo() {
    final v = state.value;
    if (v == null) return;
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
    final summary = SessionSummary(
      counterName: v.name,
      count: s.count,
      active: s.clock.elapsed(end),
      rounds: s.rounds,
      today: v.today,
    );
    state = AsyncData(v.copyWith(session: () => null, askResume: false));
    _enqueue(() async {
      final id = _sessionId;
      _sessionId = null;
      if (id != null) await ref.read(sessionRepositoryProvider).finish(id, end);
    });
    return summary;
  }

  /// Make [id] the active counter. A session on the current counter is
  /// finished and saved first. Returns true when a session was saved.
  Future<bool> switchTo(int id) async {
    final v = state.value;
    if (v != null && v.counterId == id) return false;
    final saved = finishSession() != null;
    _enqueue(() => ref.read(counterRepositoryProvider).setActive(id));
    await _reload();
    return saved;
  }

  /// Archive or delete a counter. If it is the active one, its session is
  /// finished and the next counter in the list becomes active.
  Future<void> remove(int id, {required bool delete}) async {
    final active = state.value?.counterId == id;
    if (active) finishSession();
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
