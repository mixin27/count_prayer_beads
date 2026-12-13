import 'package:count_prayer_beads/data/counter_repository.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late SessionRepository sessions;
  late int counterId;
  final t0 = DateTime(2026, 12, 13, 9);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

  setUp(() async {
    db = memoryDb();
    sessions = SessionRepository(db);
    counterId = (await CounterRepository(
      db,
      clock: () => t0,
    ).openActive(defaultName: 'c')).counter.id;
  });
  tearDown(() => db.close());

  test('start, taps, pause, resume, finish', () async {
    final id = await sessions.start(counterId, t0);
    expect((await sessions.openFor(counterId))!.id, id);

    await sessions.recordTap(id, countDelta: 1, roundsDelta: 0, now: at(1));
    await sessions.recordTap(id, countDelta: 1, roundsDelta: 1, now: at(2));
    await sessions.recordTap(id, countDelta: -1, roundsDelta: -1, now: at(3));
    await sessions.pause(id, at(60));
    await sessions.resume(id, at(600));
    await sessions.finish(id, at(630));

    final s = await sessions.byId(id);
    expect(s.totalCount, 1);
    expect(s.rounds, 0);
    expect(s.lastTapAt, at(3));
    expect(s.activeMs, 90 * 1000); // 60 s, then 30 s after resuming
    expect(s.status, SessionStatus.finished);
    expect(s.endedAt, at(630));
    expect(await sessions.openFor(counterId), isNull);
  });

  test('counts never go below zero', () async {
    final id = await sessions.start(counterId, t0);
    await sessions.recordTap(id, countDelta: -1, roundsDelta: -1, now: at(1));
    final s = await sessions.byId(id);
    expect(s.totalCount, 0);
    expect(s.rounds, 0);
  });

  test('pausing a paused session changes nothing', () async {
    final id = await sessions.start(counterId, t0);
    await sessions.pause(id, at(10));
    await sessions.pause(id, at(500));
    expect((await sessions.byId(id)).activeMs, 10 * 1000);
  });
}
