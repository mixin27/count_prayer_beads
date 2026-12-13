import 'dart:async';

import 'package:drift/drift.dart';

import 'database.dart';

/// A finished session as History lists it.
class SessionEntry {
  const SessionEntry({
    required this.id,
    required this.counterName,
    this.routineName,
    this.isRoutine = false,
    required this.startedAt,
    required this.count,
    required this.rounds,
    required this.active,
  });

  final int id;

  /// Null when the counter was deleted.
  final String? counterName;

  /// For a routine session; null when the routine was deleted.
  final String? routineName;
  final bool isRoutine;
  final DateTime startedAt;
  final int count;

  /// Rounds completed, or steps done for a routine.
  final int rounds;
  final Duration active;
}

/// Daily totals by day key, and the latest finished sessions.
class HistoryData {
  const HistoryData({required this.days, required this.sessions});

  /// `yyyy-mm-dd` → taps that day (only days above zero).
  final Map<String, int> days;
  final List<SessionEntry> sessions;

  bool get isEmpty => days.isEmpty && sessions.isEmpty;
}

/// Read-only views over daily totals and sessions. Streams emit once on
/// listen and again after every write to the tables they read.
class HistoryRepository {
  HistoryRepository(this._db);

  final AppDatabase _db;

  static const sessionLimit = 50;

  /// Every counter together.
  Stream<HistoryData> watchAll() => _watch(() => _load(null));

  /// One counter.
  Stream<HistoryData> watchCounter(int counterId) =>
      _watch(() => _load(counterId));

  /// Listens for writes first, then loads, so a write during the first load
  /// is never missed. Loads run one at a time, in order.
  Stream<T> _watch<T>(Future<T> Function() load) {
    final out = StreamController<T>();
    StreamSubscription<void>? updates;
    var queue = Future<void>.value();
    void refresh() {
      queue = queue.then((_) async {
        try {
          final v = await load();
          if (!out.isClosed) out.add(v);
        } catch (e, st) {
          if (!out.isClosed) out.addError(e, st);
        }
      });
    }

    out
      ..onListen = () {
        updates = _db
            .tableUpdates(
              TableUpdateQuery.onAllTables([
                _db.dailyTotals,
                _db.sessions,
                _db.counters,
                _db.routines,
              ]),
            )
            .listen((_) => refresh());
        refresh();
      }
      ..onCancel = () => updates?.cancel();
    return out.stream;
  }

  Future<HistoryData> _load(int? counterId) => _db.transaction(() async {
    final one = counterId != null;
    // Routine taps have no counter, so they count from their sessions, on
    // the local day each session started.
    final dayRows = await _db
        .customSelect(
          one
              ? 'SELECT day, SUM(total) AS t FROM daily_totals '
                    'WHERE counter_id = ? GROUP BY day HAVING t > 0'
              : 'SELECT day, SUM(n) AS t FROM ('
                    'SELECT day, total AS n FROM daily_totals UNION ALL '
                    "SELECT date(started_at, 'unixepoch', 'localtime') AS day, "
                    'total_count AS n FROM sessions WHERE routine_id IS NOT NULL'
                    ') GROUP BY day HAVING t > 0',
          variables: [if (one) Variable.withInt(counterId)],
        )
        .get();
    final sessionRows = await _db
        .customSelect(
          'SELECT s.*, c.name AS counter_name, r.name AS routine_name '
          'FROM sessions s '
          'LEFT JOIN counters c ON c.id = s.counter_id '
          'LEFT JOIN routines r ON r.id = s.routine_id '
          "WHERE s.status = 'finished' AND s.total_count > 0 "
          '${one ? 'AND s.counter_id = ? ' : ''}'
          'ORDER BY s.started_at DESC, s.id DESC LIMIT $sessionLimit',
          variables: [if (one) Variable.withInt(counterId)],
        )
        .get();
    return HistoryData(
      days: {for (final r in dayRows) r.read<String>('day'): r.read<int>('t')},
      sessions: [
        for (final r in sessionRows)
          () {
            final s = _db.sessions.map(r.data);
            return SessionEntry(
              id: s.id,
              counterName: r.readNullable<String>('counter_name'),
              routineName: r.readNullable<String>('routine_name'),
              isRoutine: s.routineId != null,
              startedAt: s.startedAt,
              count: s.totalCount,
              rounds: s.rounds,
              active: Duration(milliseconds: s.activeMs),
            );
          }(),
      ],
    );
  });
}
