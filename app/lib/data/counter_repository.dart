import 'package:drift/drift.dart';

import '../features/counter/domain/tally.dart';
import 'database.dart';

/// Local calendar day key, `yyyy-MM-dd`.
String dayKey(DateTime t) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)}';
}

/// A counter with its live tally and today's total.
class CounterSnapshot {
  const CounterSnapshot({
    required this.counter,
    required this.tally,
    required this.today,
  });

  final Counter counter;
  final Tally tally;
  final int today;
}

/// Counters and their live counts. Every change is written before it returns.
class CounterRepository {
  CounterRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static const _activeKey = 'active_counter_id';

  /// The counter to open on launch: the last active one, else the first,
  /// else a new default counter named [defaultName].
  Future<CounterSnapshot> openActive({required String defaultName}) =>
      _db.transaction(() async {
        final saved = await (_db.select(
          _db.settings,
        )..where((s) => s.key.equals(_activeKey))).getSingleOrNull();
        Counter? counter;
        final savedId = int.tryParse(saved?.value ?? '');
        if (savedId != null) {
          counter =
              await (_db.select(_db.counters)..where(
                    (c) => c.id.equals(savedId) & c.archived.equals(false),
                  ))
                  .getSingleOrNull();
        }
        counter ??=
            await (_db.select(_db.counters)
                  ..where((c) => c.archived.equals(false))
                  ..orderBy([
                    (c) => OrderingTerm(expression: c.sortOrder),
                    (c) => OrderingTerm(expression: c.id),
                  ])
                  ..limit(1))
                .getSingleOrNull();
        counter ??= await _create(defaultName);
        await _setActive(counter.id);
        return _snapshot(counter);
      });

  /// Persist a tap (+1) or undo (−1): the new tally and today's total, atomically.
  Future<void> saveCount(
    int counterId,
    Tally tally, {
    required int delta,
  }) => _db.transaction(() async {
    final now = _now();
    await _writeTally(counterId, tally, now);
    if (delta == 0) return;
    final day = dayKey(now);
    await _db.customStatement(
      'INSERT INTO daily_totals (counter_id, day, total) VALUES (?, ?, MAX(?, 0)) '
      'ON CONFLICT (counter_id, day) DO UPDATE SET total = MAX(total + ?, 0)',
      [counterId, day, delta, delta],
    );
  });

  /// Persist a reset. Daily totals are history and stay.
  Future<void> saveReset(int counterId, Tally tally) =>
      _writeTally(counterId, tally, _now());

  Future<int> todayTotal(int counterId) async {
    final row =
        await (_db.select(_db.dailyTotals)..where(
              (d) =>
                  d.counterId.equals(counterId) & d.day.equals(dayKey(_now())),
            ))
            .getSingleOrNull();
    return row?.total ?? 0;
  }

  Future<void> _writeTally(int counterId, Tally t, DateTime now) => _db
      .into(_db.counterStates)
      .insertOnConflictUpdate(
        CounterStatesCompanion.insert(
          counterId: Value(counterId),
          currentCount: Value(t.count),
          roundsCompleted: Value(t.rounds),
          updatedAt: now,
        ),
      );

  Future<Counter> _create(String name) async {
    final id = await _db
        .into(_db.counters)
        .insert(CountersCompanion.insert(name: name, createdAt: _now()));
    return (_db.select(
      _db.counters,
    )..where((c) => c.id.equals(id))).getSingle();
  }

  Future<void> _setActive(int id) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _activeKey, value: '$id'),
      );

  Future<CounterSnapshot> _snapshot(Counter c) async {
    final s = await (_db.select(
      _db.counterStates,
    )..where((s) => s.counterId.equals(c.id))).getSingleOrNull();
    return CounterSnapshot(
      counter: c,
      tally: Tally(
        count: s?.currentCount ?? 0,
        rounds: s?.roundsCompleted ?? 0,
        target: c.target,
        autoReset: c.autoReset,
      ),
      today: await todayTotal(c.id),
    );
  }
}
