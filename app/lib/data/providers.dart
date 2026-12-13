import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'counter_repository.dart';
import 'database.dart';
import 'history_repository.dart';
import 'routine_repository.dart';
import 'session_repository.dart';

/// Current time. Override in tests to control the clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The app database. Override in tests with an in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final counterRepositoryProvider = Provider<CounterRepository>(
  (ref) => CounterRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(databaseProvider)),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepository(ref.watch(databaseProvider)),
);

final routineRepositoryProvider = Provider<RoutineRepository>(
  (ref) => RoutineRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);
