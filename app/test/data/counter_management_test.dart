import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/session_repository.dart';
import 'package:count_prayer_beads/features/counter/domain/tally.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

const _draft = CounterDraft(
  name: 'Evening',
  target: 108,
  autoReset: false,
  colorIndex: 2,
);

void main() {
  late AppDatabase db;
  late CounterRepository repo;
  final now = DateTime(2026, 12, 13, 9);

  setUp(() {
    db = memoryDb();
    repo = CounterRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<CounterListItem>> list() => repo.watchCounters().first;

  test('create appends in order with the chosen settings', () async {
    final first = (await repo.openActive(defaultName: 'Morning')).counter.id;
    final second = await repo.create(_draft);
    final items = await list();
    expect([for (final i in items) i.counter.id], [first, second]);
    final c = items.last.counter;
    expect(
      (c.name, c.target, c.autoReset, c.colorIndex),
      ('Evening', 108, false, 2),
    );
  });

  test('list shows the current count and today total', () async {
    final a = await repo.openActive(defaultName: 'Morning');
    var t = a.tally;
    for (var i = 0; i < 5; i++) {
      t = t.tap();
      await repo.saveCount(a.counter.id, t, delta: 1);
    }
    await repo.saveReset(a.counter.id, t.reset());
    final item = (await list()).single;
    expect(item.count, 0);
    expect(item.today, 5);
  });

  test('update keeps the count', () async {
    final a = await repo.openActive(defaultName: 'Morning');
    await repo.saveCount(a.counter.id, a.tally.tap(), delta: 1);
    await repo.update(a.counter.id, _draft);
    final b = await repo.openActive(defaultName: 'x');
    expect(b.counter.name, 'Evening');
    expect(b.tally.count, 1);
    expect(b.tally.target, 108);
  });

  test('reorder saves the new order', () async {
    final a = (await repo.openActive(defaultName: 'A')).counter.id;
    final b = await repo.create(_draft);
    final c = await repo.create(_draft);
    await repo.reorder([c, a, b]);
    expect([for (final i in await list()) i.counter.id], [c, a, b]);
  });

  test(
    'archive hides a counter; the active one falls back to the first',
    () async {
      final a = (await repo.openActive(defaultName: 'A')).counter.id;
      final b = await repo.create(_draft);
      await repo.setActive(b);
      await repo.archive(b);
      expect([for (final i in await list()) i.counter.id], [a]);
      expect((await repo.openActive(defaultName: 'x')).counter.id, a);
    },
  );

  test(
    'delete removes counts and totals but keeps finished sessions',
    () async {
      await repo.openActive(defaultName: 'A');
      final b = await repo.create(_draft);
      const one = Tally(count: 1, rounds: 0, target: 108, autoReset: false);
      await repo.saveCount(b, one, delta: 1);
      final sessions = SessionRepository(db);
      final sid = await sessions.start(b, now);
      await sessions.finish(sid, now.add(const Duration(minutes: 1)));

      await repo.delete(b);
      expect(
        await (db.select(
          db.counterStates,
        )..where((s) => s.counterId.equals(b))).get(),
        isEmpty,
      );
      expect(
        await (db.select(
          db.dailyTotals,
        )..where((d) => d.counterId.equals(b))).get(),
        isEmpty,
      );
      final s = await sessions.byId(sid);
      expect(s.counterId, isNull);
      expect(s.status, SessionStatus.finished);
    },
  );

  test('archived counters list, and restore puts one at the end', () async {
    final a = (await repo.openActive(defaultName: 'Morning')).counter.id;
    final b = await repo.create(_draft);
    final c = await repo.create(_draft);
    await repo.archive(a);
    await repo.archive(b);

    final archived = await repo.watchArchived().first;
    expect([for (final x in archived) x.id], [b, a]);

    await repo.unarchive(a);
    expect([for (final i in await list()) i.counter.id], [c, a]);
    expect([for (final x in await repo.watchArchived().first) x.id], [b]);
  });
}
