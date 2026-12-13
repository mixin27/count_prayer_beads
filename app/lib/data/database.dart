import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// A named counter the user counts on.
class Counters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// 0 means no target.
  IntColumn get target => integer().withDefault(const Constant(33))();
  BoolColumn get autoReset => boolean().withDefault(const Constant(true))();

  /// Index into `CalmColors.counterSwatches`.
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// The live count of a counter. Written on every tap.
class CounterStates extends Table {
  IntColumn get counterId =>
      integer().references(Counters, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentCount => integer().withDefault(const Constant(0))();
  IntColumn get roundsCompleted => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {counterId};
}

/// Taps per counter per local day (`yyyy-MM-dd`), for history and streaks.
class DailyTotals extends Table {
  IntColumn get counterId =>
      integer().references(Counters, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text().withLength(min: 10, max: 10)();
  IntColumn get total => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {counterId, day};
}

/// Small key/value settings (active counter, theme, view, haptics…).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Counters, CounterStates, DailyTotals, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _open() => driftDatabase(
    name: 'count_prayer_beads',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  );
}
