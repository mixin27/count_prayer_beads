import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/history_repository.dart';
import 'package:count_prayer_beads/data/session_repository.dart';
import 'package:count_prayer_beads/features/counter/domain/tally.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late HistoryRepository history;
  late SessionRepository sessions;
  var now = DateTime(2026, 12, 13, 9);
  late CounterRepository counters;

  setUp(() {
    db = memoryDb();
    now = DateTime(2026, 12, 13, 9);
    counters = CounterRepository(db, clock: () => now);
    history = HistoryRepository(db);
    sessions = SessionRepository(db);
  });
  tearDown(() => db.close());

  const draft = CounterDraft(
    name: 'Evening',
    target: 108,
    autoReset: true,
    colorIndex: 2,
  );

  Future<void> count(int id, int n) async {
    var t = const Tally(count: 0, target: 33, rounds: 0, autoReset: true);
    for (var i = 0; i < n; i++) {
      t = t.tap();
      await counters.saveCount(id, t, delta: 1);
    }
  }

  Future<int> session(int counterId, int n, {bool finish = true}) async {
    final id = await sessions.start(counterId, now);
    await sessions.recordTap(id, countDelta: n, roundsDelta: 0, now: now);
    if (finish) await sessions.finish(id, now.add(const Duration(minutes: 2)));
    return id;
  }

  test('sums each day across counters', () async {
    final a = (await counters.openActive(defaultName: 'Morning')).counter.id;
    final b = await counters.create(draft);
    now = DateTime(2026, 12, 12, 20);
    await count(a, 3);
    now = DateTime(2026, 12, 13, 9);
    await count(a, 2);
    await count(b, 5);

    final all = await history.watchAll().first;
    expect(all.days, {'2026-12-12': 3, '2026-12-13': 7});
    final one = await history.watchCounter(b).first;
    expect(one.days, {'2026-12-13': 5});
  });

  test('lists finished sessions newest first, with the counter name', () async {
    final a = (await counters.openActive(defaultName: 'Morning')).counter.id;
    final b = await counters.create(draft);
    await session(a, 10);
    now = now.add(const Duration(hours: 1));
    await session(b, 20);
    await session(b, 4, finish: false); // still running: not history

    final all = await history.watchAll().first;
    expect(
      [for (final s in all.sessions) (s.counterName, s.count)],
      [('Evening', 20), ('Morning', 10)],
    );
    expect(all.sessions.first.active, const Duration(minutes: 2));

    await counters.delete(b);
    final after = await history.watchAll().first;
    expect([for (final s in after.sessions) s.counterName], [null, 'Morning']);
  });

  test('emits again after a write', () async {
    final a = (await counters.openActive(defaultName: 'Morning')).counter.id;
    final stream = history.watchAll();
    final seen = <int>[];
    final sub = stream.listen((d) => seen.add(d.days['2026-12-13'] ?? 0));
    await pumpEventQueue();
    await count(a, 1);
    for (var i = 0; i < 50 && seen.last == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await sub.cancel();
    expect(seen.first, 0);
    expect(seen.last, 1);
  });
}
