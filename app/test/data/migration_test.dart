import 'package:count_prayer_beads/data/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Schema v1 exactly as shipped in the first build (captured from drift).
const _v1 = [
  'CREATE TABLE "counters" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "target" INTEGER NOT NULL DEFAULT 33, "auto_reset" INTEGER NOT NULL DEFAULT 1 CHECK ("auto_reset" IN (0, 1)), "color_index" INTEGER NOT NULL DEFAULT 0, "sort_order" INTEGER NOT NULL DEFAULT 0, "created_at" INTEGER NOT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)))',
  'CREATE TABLE "counter_states" ("counter_id" INTEGER NOT NULL REFERENCES counters (id) ON DELETE CASCADE, "current_count" INTEGER NOT NULL DEFAULT 0, "rounds_completed" INTEGER NOT NULL DEFAULT 0, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("counter_id"))',
  'CREATE TABLE "daily_totals" ("counter_id" INTEGER NOT NULL REFERENCES counters (id) ON DELETE CASCADE, "day" TEXT NOT NULL, "total" INTEGER NOT NULL DEFAULT 0, PRIMARY KEY ("counter_id", "day"))',
  'CREATE TABLE "settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"))',
  "INSERT INTO counters (id, name, target, created_at) VALUES (1, 'Morning', 33, 1797000000)",
  'INSERT INTO counter_states (counter_id, current_count, rounds_completed, updated_at) VALUES (1, 21, 2, 1797000000)',
  'PRAGMA user_version = 1',
];

/// Schema v2: v1 plus sessions, as shipped (captured from drift).
final _v2 = [
  ..._v1.where((s) => !s.startsWith('PRAGMA')),
  'CREATE TABLE "sessions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "counter_id" INTEGER NULL REFERENCES counters (id) ON DELETE SET NULL, "routine_id" INTEGER NULL, "started_at" INTEGER NOT NULL, "last_tap_at" INTEGER NOT NULL, "ended_at" INTEGER NULL, "active_ms" INTEGER NOT NULL DEFAULT 0, "resumed_at" INTEGER NULL, "total_count" INTEGER NOT NULL DEFAULT 0, "rounds" INTEGER NOT NULL DEFAULT 0, "status" TEXT NOT NULL)',
  "INSERT INTO sessions (id, counter_id, started_at, last_tap_at, ended_at, active_ms, total_count, rounds, status) VALUES (1, 1, 1797000000, 1797000300, 1797000300, 300000, 21, 0, 'finished')",
  'PRAGMA user_version = 2',
];

AppDatabase _openAt(List<String> schema) {
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in schema) {
            raw.execute(sql);
          }
        },
      ),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return db;
}

void main() {
  test('v1 → current adds sessions and keeps counts', () async {
    final db = _openAt(_v1);

    final state = await db.select(db.counterStates).getSingle();
    expect(state.currentCount, 21);
    expect(state.roundsCompleted, 2);
    expect(await db.select(db.sessions).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });

  test('v2 → v3 adds routines and keeps sessions', () async {
    final db = _openAt(_v2);

    final session = await db.select(db.sessions).getSingle();
    expect(session.totalCount, 21);
    expect(session.status, SessionStatus.finished);
    expect(await db.select(db.routines).get(), isEmpty);
    expect(await db.select(db.routineSteps).get(), isEmpty);
    expect(await db.select(db.sessionSteps).get(), isEmpty);

    // The new tables take writes.
    final id = await db
        .into(db.routines)
        .insert(
          RoutinesCompanion.insert(name: 'Evening', createdAt: DateTime(2026)),
        );
    await db
        .into(db.routineSteps)
        .insert(
          RoutineStepsCompanion.insert(
            routineId: id,
            idx: 0,
            label: 'Breathe',
            target: 33,
          ),
        );
    expect(await db.select(db.routineSteps).get(), hasLength(1));

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, 3);
  });
}
