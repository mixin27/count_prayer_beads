import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_repository.dart';
import '../../data/providers.dart';

/// Daily totals and finished sessions across all counters, live.
final historyProvider = StreamProvider<HistoryData>(
  (ref) => ref.watch(historyRepositoryProvider).watchAll(),
);

/// The same for one counter.
final counterHistoryProvider = StreamProvider.family<HistoryData, int>(
  (ref, id) => ref.watch(historyRepositoryProvider).watchCounter(id),
);
