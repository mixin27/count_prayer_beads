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

/// A row in the Counters list and switcher.
class CounterListItem {
  const CounterListItem({
    required this.counter,
    required this.count,
    required this.today,
  });

  final Counter counter;

  /// Current count in the round.
  final int count;

  /// Taps today.
  final int today;
}

/// What the create / edit sheet saves.
class CounterDraft {
  const CounterDraft({
    required this.name,
    required this.target,
    required this.autoReset,
    required this.colorIndex,
  });

  final String name;
  final int target;
  final bool autoReset;
  final int colorIndex;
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
    // customUpdate (not customStatement) so watchers of daily_totals hear it.
    await _db.customUpdate(
      'INSERT INTO daily_totals (counter_id, day, total) VALUES (?, ?, MAX(?, 0)) '
      'ON CONFLICT (counter_id, day) DO UPDATE SET total = MAX(total + ?, 0)',
      variables: [
        Variable.withInt(counterId),
        Variable.withString(day),
        Variable.withInt(delta),
        Variable.withInt(delta),
      ],
      updates: {_db.dailyTotals},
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

  /// The active counter's id, if one was saved.
  Future<int?> activeId() async {
    final saved = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(_activeKey))).getSingleOrNull();
    return int.tryParse(saved?.value ?? '');
  }

  Future<void> setActive(int id) => _setActive(id);

  /// Unarchived counters in list order, with count and today's total.
  /// Emits again whenever a counter, its count or a daily total changes.
  Stream<List<CounterListItem>> watchCounters() {
    final query = _db.customSelect(
      'SELECT c.*, COALESCE(s.current_count, 0) AS cur, COALESCE(d.total, 0) AS today '
      'FROM counters c '
      'LEFT JOIN counter_states s ON s.counter_id = c.id '
      'LEFT JOIN daily_totals d ON d.counter_id = c.id AND d.day = ? '
      'WHERE c.archived = 0 ORDER BY c.sort_order, c.id',
      variables: [Variable.withString(dayKey(_now()))],
      readsFrom: {_db.counters, _db.counterStates, _db.dailyTotals},
    );
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          CounterListItem(
            counter: _db.counters.map(r.data),
            count: r.read<int>('cur'),
            today: r.read<int>('today'),
          ),
      ],
    );
  }

  /// Add a counter at the end of the list. Returns its id.
  Future<int> create(CounterDraft d) => _db.transaction(() async {
    final max = await _db
        .customSelect('SELECT COALESCE(MAX(sort_order), -1) AS m FROM counters')
        .getSingle();
    return _db
        .into(_db.counters)
        .insert(
          CountersCompanion.insert(
            name: d.name,
            target: Value(d.target),
            autoReset: Value(d.autoReset),
            colorIndex: Value(d.colorIndex),
            sortOrder: Value(max.read<int>('m') + 1),
            createdAt: _now(),
          ),
        );
  });

  /// Change a counter's settings. The current count and rounds are kept.
  Future<void> update(int id, CounterDraft d) =>
      (_db.update(_db.counters)..where((c) => c.id.equals(id))).write(
        CountersCompanion(
          name: Value(d.name),
          target: Value(d.target),
          autoReset: Value(d.autoReset),
          colorIndex: Value(d.colorIndex),
        ),
      );

  /// Save a new list order.
  Future<void> reorder(List<int> ids) => _db.transaction(() async {
    for (var i = 0; i < ids.length; i++) {
      await (_db.update(_db.counters)..where((c) => c.id.equals(ids[i]))).write(
        CountersCompanion(sortOrder: Value(i)),
      );
    }
  });

  /// Hide a counter from the lists. Its history stays.
  Future<void> archive(int id) =>
      (_db.update(_db.counters)..where((c) => c.id.equals(id))).write(
        const CountersCompanion(archived: Value(true)),
      );

  /// Archived counters, newest first.
  Stream<List<Counter>> watchArchived() =>
      (_db.select(_db.counters)
            ..where((c) => c.archived.equals(true))
            ..orderBy([
              (c) => OrderingTerm(expression: c.id, mode: OrderingMode.desc),
            ]))
          .watch();

  /// Bring an archived counter back, at the end of the list.
  Future<void> unarchive(int id) => _db.transaction(() async {
    final max = await _db
        .customSelect(
          'SELECT COALESCE(MAX(sort_order), -1) AS m FROM counters '
          'WHERE archived = 0',
        )
        .getSingle();
    await (_db.update(_db.counters)..where((c) => c.id.equals(id))).write(
      CountersCompanion(
        archived: const Value(false),
        sortOrder: Value(max.read<int>('m') + 1),
      ),
    );
  });

  /// Delete a counter with its count and daily totals. Its finished
  /// sessions stay in history without a counter.
  Future<void> delete(int id) =>
      (_db.delete(_db.counters)..where((c) => c.id.equals(id))).go();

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
