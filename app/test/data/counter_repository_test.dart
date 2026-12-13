import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late CounterRepository repo;

  setUp(() {
    db = memoryDb();
    now = DateTime(2026, 12, 13, 23, 59);
    repo = CounterRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('creates a default counter on first open and reopens it', () async {
    final a = await repo.openActive(defaultName: 'My counter');
    expect(a.counter.name, 'My counter');
    expect(a.tally.count, 0);
    final b = await repo.openActive(defaultName: 'Other');
    expect(b.counter.id, a.counter.id);
  });

  test('every saved count survives a reopen', () async {
    final a = await repo.openActive(defaultName: 'My counter');
    var tally = a.tally;
    for (var i = 0; i < 35; i++) {
      tally = tally.tap();
      await repo.saveCount(a.counter.id, tally, delta: 1);
    }
    final b = await CounterRepository(
      db,
      clock: () => now,
    ).openActive(defaultName: 'x');
    expect(b.tally, tally);
    expect(b.tally.count, 2);
    expect(b.tally.rounds, 1);
    expect(b.today, 35);
  });

  test(
    'daily totals split at local midnight and undo never goes below 0',
    () async {
      final a = await repo.openActive(defaultName: 'My counter');
      final id = a.counter.id;
      await repo.saveCount(id, a.tally.tap(), delta: 1);
      now = now.add(const Duration(minutes: 2)); // next day
      expect(await repo.todayTotal(id), 0);
      await repo.saveCount(id, a.tally, delta: -1);
      expect(await repo.todayTotal(id), 0);
      await repo.saveCount(id, a.tally.tap(), delta: 1);
      expect(await repo.todayTotal(id), 1);
      final days = await db.select(db.dailyTotals).get();
      expect(
        {for (final d in days) d.day: d.total},
        {'2026-12-13': 1, '2026-12-14': 1},
      );
    },
  );

  test('reset keeps today\'s total', () async {
    final a = await repo.openActive(defaultName: 'My counter');
    final one = a.tally.tap();
    await repo.saveCount(a.counter.id, one, delta: 1);
    await repo.saveReset(a.counter.id, one.reset());
    final b = await repo.openActive(defaultName: 'x');
    expect(b.tally.count, 0);
    expect(b.today, 1);
  });

  test('dayKey pads month and day', () {
    expect(dayKey(DateTime(2027, 1, 5, 8)), '2027-01-05');
  });
}
