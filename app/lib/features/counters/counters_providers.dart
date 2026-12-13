import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/counter_repository.dart';
import '../../data/providers.dart';

/// Unarchived counters in list order, live.
final countersProvider = StreamProvider<List<CounterListItem>>(
  (ref) => ref.watch(counterRepositoryProvider).watchCounters(),
);
