import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/routine_repository.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'routine_actions.dart';
import 'routines_providers.dart';

/// The Routines side of the Counters tab.
class RoutinesList extends ConsumerWidget {
  const RoutinesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final routines = ref.watch(routinesProvider).value;
    if (routines == null) return const SizedBox.shrink();
    if (routines.isEmpty) {
      return Center(
        child: EmptyState(
          title: l.routinesEmptyTitle,
          body: l.routinesEmptyBody,
          action: FilledButton(
            onPressed: () => createRoutine(context, ref),
            child: Text(l.newRoutine),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CalmSpace.s4,
        CalmSpace.s2,
        CalmSpace.s4,
        CalmSpace.s6,
      ),
      children: [
        for (final r in routines)
          Padding(
            padding: const EdgeInsets.only(bottom: CalmSpace.s2),
            child: RoutineCard(
              routine: r,
              onTap: () => editRoutine(context, ref, r),
              onStart: () => startRoutine(context, ref, r),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: CalmSpace.s4),
          child: Text(
            l.routinesNote,
            textAlign: TextAlign.center,
            style: CalmText.caption.copyWith(color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Accent dot, name, steps line and a round play button.
class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.routine,
    required this.onStart,
    this.onTap,
    this.compact = false,
    this.background,
  });

  final RoutineWithSteps routine;
  final VoidCallback onStart;

  /// Tapping the card itself; null makes the whole card start the routine.
  final VoidCallback? onTap;

  /// Show only the targets ("33 → 33 → 34"), as in the switcher.
  final bool compact;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final line = compact
        ? routine.steps.map((s) => s.target).join(' → ')
        : routineStepsLine(routine);
    return Material(
      color: background ?? c.surface,
      borderRadius: BorderRadius.circular(CalmRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(CalmRadius.md),
        onTap: onTap ?? onStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.only(
              left: CalmSpace.s4,
              right: CalmSpace.s2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label:
                        '${onTap == null ? l.routineStartLabel(routine.name) : l.routineEditLabel(routine.name)}, $line',
                    excludeSemantics: true,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.accent,
                          ),
                        ),
                        const SizedBox(width: CalmSpace.s3),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: CalmSpace.s3,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  routine.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CalmText.body.copyWith(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  line,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: CalmText.caption.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: CalmSpace.s2),
                IconButton(
                  key: Key('routine-play-${routine.id}'),
                  tooltip: l.routineStartLabel(routine.name),
                  onPressed: onStart,
                  style: IconButton.styleFrom(
                    backgroundColor: c.accentSoft,
                    foregroundColor: c.accent,
                    fixedSize: const Size(kCalmMinTouch, kCalmMinTouch),
                  ),
                  icon: const Icon(Icons.play_arrow, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
