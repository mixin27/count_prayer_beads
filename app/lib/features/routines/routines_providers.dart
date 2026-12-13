import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/routine_repository.dart';

/// Saved routines in list order, live.
final routinesProvider = StreamProvider<List<RoutineWithSteps>>(
  (ref) => ref.watch(routineRepositoryProvider).watchRoutines(),
);
