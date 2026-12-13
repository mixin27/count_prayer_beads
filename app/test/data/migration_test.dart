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

void main() {
  test('v1 → v2 adds sessions and keeps counts', () async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(
          setup: (raw) {
            for (final sql in _v1) {
              raw.execute(sql);
            }
          },
        ),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    final state = await db.select(db.counterStates).getSingle();
    expect(state.currentCount, 21);
    expect(state.roundsCompleted, 2);
    expect(await db.select(db.sessions).get(), isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });
}
