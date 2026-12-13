import 'package:drift/drift.dart';

import '../features/sessions/domain/session_clock.dart';
import 'database.dart';

/// Session rows. Callers run these inside the same transaction as the
/// counter write for a tap, so count and session never disagree.
class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  /// The unfinished session of [counterId], if any.
  Future<Session?> openFor(int counterId) =>
      (_db.select(_db.sessions)
            ..where(
              (s) =>
                  s.counterId.equals(counterId) &
                  s.status.isNotValue(SessionStatus.finished.name),
            )
            ..orderBy([(s) => OrderingTerm.desc(s.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<Session> byId(int id) =>
      (_db.select(_db.sessions)..where((s) => s.id.equals(id))).getSingle();

  Future<int> start(int counterId, DateTime now) => _db
      .into(_db.sessions)
      .insert(
        SessionsCompanion.insert(
          counterId: Value(counterId),
          startedAt: now,
          lastTapAt: now,
          resumedAt: Value(now),
          status: SessionStatus.active,
        ),
      );

  /// Apply a tap (+1) or undo (−1) and the rounds it completed or removed.
  Future<void> recordTap(
    int id, {
    required int countDelta,
    required int roundsDelta,
    required DateTime now,
  }) => _db.customUpdate(
    'UPDATE sessions SET total_count = MAX(total_count + ?, 0), rounds = MAX(rounds + ?, 0), '
    'last_tap_at = ? WHERE id = ?',
    variables: [
      Variable.withInt(countDelta),
      Variable.withInt(roundsDelta),
      Variable.withDateTime(now),
      Variable.withInt(id),
    ],
    updates: {_db.sessions},
  );

  /// Bank the running span up to [at] and mark the session paused.
  Future<void> pause(int id, DateTime at) async {
    final s = await byId(id);
    if (s.status != SessionStatus.active) return;
    final clock = SessionClock(
      activeMs: s.activeMs,
      resumedAt: s.resumedAt,
    ).pause(at);
    await (_db.update(_db.sessions)..where((r) => r.id.equals(id))).write(
      SessionsCompanion(
        activeMs: Value(clock.activeMs),
        resumedAt: const Value(null),
        status: const Value(SessionStatus.paused),
      ),
    );
  }

  Future<void> resume(int id, DateTime at) =>
      (_db.update(_db.sessions)..where(
            (r) => r.id.equals(id) & r.status.equalsValue(SessionStatus.paused),
          ))
          .write(
            SessionsCompanion(
              resumedAt: Value(at),
              status: const Value(SessionStatus.active),
            ),
          );

  /// Finish at [at]; a running span is banked up to then.
  Future<void> finish(int id, DateTime at) async {
    await pause(id, at);
    await (_db.update(_db.sessions)..where((r) => r.id.equals(id))).write(
      SessionsCompanion(
        endedAt: Value(at),
        status: const Value(SessionStatus.finished),
      ),
    );
  }
}
