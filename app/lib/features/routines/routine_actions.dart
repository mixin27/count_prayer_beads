import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/providers.dart';
import '../../data/routine_repository.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import '../counter/counter_screen.dart';
import '../counters/counter_actions.dart';
import 'routine_editor_sheet.dart';

/// "Evening routine" → "Breathe 33 → Gratitude 33 → Peace 34".
String routineStepsLine(RoutineWithSteps r) =>
    r.steps.map((s) => '${s.label} ${s.target}').join(' → ');

/// Start [routine] and open the counter screen on it.
Future<void> startRoutine(
  BuildContext context,
  WidgetRef ref,
  RoutineWithSteps routine,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final controller = ref.read(counterControllerProvider.notifier);
  await ref.read(counterControllerProvider.future);
  final saved = controller.startRoutine(routine);
  if (!context.mounted) return;
  context.go(Routes.counter);
  if (saved) messenger?.showSnackBar(counterSnackBar(l.previousSessionSaved));
}

/// New routine. Saves it, and starts it if asked.
Future<void> createRoutine(BuildContext context, WidgetRef ref) async {
  final result = await showRoutineEditor(context);
  if (result is! RoutineSaved || !context.mounted) return;
  await _save(context, ref, null, result);
}

/// Edit, start or delete [routine].
Future<void> editRoutine(
  BuildContext context,
  WidgetRef ref,
  RoutineWithSteps routine,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final result = await showRoutineEditor(context, existing: routine);
  if (!context.mounted) return;
  switch (result) {
    case RoutineSaved():
      await _save(context, ref, routine.id, result);
    case RoutineDeleted():
      final ok = await confirmDeleteCounter(
        context,
        routine.name,
        body: l.deleteRoutineBody,
      );
      if (!ok) return;
      final controller = ref.read(counterControllerProvider.notifier);
      // A run of this routine ends first, so its session is kept.
      if (ref.read(counterControllerProvider).value?.routine?.routineId ==
          routine.id) {
        controller.finishSession();
      }
      await controller.flush();
      await ref.read(routineRepositoryProvider).delete(routine.id);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.deletedToast(routine.name))));
    case null:
  }
}

Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  int? id,
  RoutineSaved result,
) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(routineRepositoryProvider);
  final savedId = id ?? await repo.create(result.draft);
  if (id != null) await repo.update(id, result.draft);
  if (!context.mounted) return;
  if (result.start) {
    final routine = await repo.byId(savedId);
    if (routine != null && context.mounted) {
      await startRoutine(context, ref, routine);
    }
    return;
  }
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l.routineSavedToast)));
}
