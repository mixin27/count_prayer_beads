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

enum SessionStatus { active, paused, finished }

/// One sitting of counting. Starts on the first tap; see
/// docs/architecture.md#sessions-and-routines.
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get counterId => integer().nullable().references(
    Counters,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Set for routine sessions. No foreign key (it predates the routines
  /// table): a deleted routine leaves its sessions in history.
  IntColumn get routineId => integer().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get lastTapAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// Active time banked so far, excluding the running span.
  IntColumn get activeMs => integer().withDefault(const Constant(0))();

  /// Start of the running span; null while paused or finished.
  DateTimeColumn get resumedAt => dateTime().nullable()();
  IntColumn get totalCount => integer().withDefault(const Constant(0))();
  IntColumn get rounds => integer().withDefault(const Constant(0))();
  TextColumn get status => textEnum<SessionStatus>()();
}

/// A saved sequence of steps, run as one session.
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// One step of a routine: a label and a target, in order of [idx].
class RoutineSteps extends Table {
  IntColumn get routineId =>
      integer().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get idx => integer()();
  TextColumn get label => text().withLength(min: 1, max: 40)();
  IntColumn get target => integer()();

  @override
  Set<Column> get primaryKey => {routineId, idx};
}

/// The steps a routine session has reached, copied from the routine when
/// each step starts, so editing the routine later never changes history.
class SessionSteps extends Table {
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get stepIndex => integer()();
  TextColumn get label => text()();
  IntColumn get target => integer()();
  IntColumn get count => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {sessionId, stepIndex};
}

/// Small key/value settings (active counter, theme, view, haptics…).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Counters,
    CounterStates,
    DailyTotals,
    Settings,
    Sessions,
    Routines,
    RoutineSteps,
    SessionSteps,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  // v1: counters, counter_states, daily_totals, settings
  // v2: sessions
  // v3: routines, routine_steps, session_steps
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(sessions);
      if (from < 3) {
        await m.createTable(routines);
        await m.createTable(routineSteps);
        await m.createTable(sessionSteps);
      }
    },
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
