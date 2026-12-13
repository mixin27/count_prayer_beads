import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'counter_repository.dart';
import 'database.dart';

/// The app database. Override in tests with an in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final counterRepositoryProvider = Provider<CounterRepository>(
  (ref) => CounterRepository(ref.watch(databaseProvider)),
);
