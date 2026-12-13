import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/counter_repository.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/counter_card.dart';
import '../../design_system/widgets/segment_tabs.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import '../routines/routine_actions.dart';
import '../routines/routines_list.dart';
import 'counter_actions.dart';
import 'counters_providers.dart';

/// Counters tab, with Routines beside it behind a segmented switch.
class CountersScreen extends ConsumerStatefulWidget {
  const CountersScreen({super.key});

  @override
  ConsumerState<CountersScreen> createState() => _CountersScreenState();
}

class _CountersScreenState extends ConsumerState<CountersScreen> {
  bool _routines = false;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_routines ? l.routinesTitle : l.countersTitle),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: CalmSpace.s4),
            child: FilledButton.tonalIcon(
              key: const Key('new-counter'),
              onPressed: () => _routines
                  ? createRoutine(context, ref)
                  : createCounter(context, ref),
              style: FilledButton.styleFrom(
                backgroundColor: c.accentSoft,
                foregroundColor: c.accent,
                shape: const StadiumBorder(),
                minimumSize: const Size(kCalmMinTouch, 40),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.actionNew),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CalmSpace.s4,
              CalmSpace.s2,
              CalmSpace.s4,
              CalmSpace.s2,
            ),
            child: SegmentTabs(
              key: const Key('counters-tabs'),
              labels: [l.countersTitle, l.routinesTitle],
              selected: _routines ? 1 : 0,
              onChanged: (i) => setState(() => _routines = i == 1),
            ),
          ),
          Expanded(
            child: _routines ? const RoutinesList() : const _CountersList(),
          ),
        ],
      ),
    );
  }
}

/// Reorderable counters, swipe left to archive or delete.
class _CountersList extends ConsumerWidget {
  const _CountersList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final items =
        ref.watch(countersProvider).value ?? const <CounterListItem>[];
    final activeId = ref.watch(
      counterControllerProvider.select((v) => v.value?.counterId),
    );
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(
        CalmSpace.s4,
        CalmSpace.s2,
        CalmSpace.s4,
        CalmSpace.s6,
      ),
      itemCount: items.length,
      buildDefaultDragHandles: true,
      proxyDecorator: (child, _, _) =>
          Material(color: Colors.transparent, child: child),
      onReorderItem: (from, to) {
        final ids = [for (final i in items) i.counter.id];
        ids.insert(to, ids.removeAt(from));
        ref.read(counterRepositoryProvider).reorder(ids);
      },
      footer: Padding(
        padding: const EdgeInsets.only(top: CalmSpace.s4),
        child: Text(
          l.countersHint,
          textAlign: TextAlign.center,
          style: CalmText.caption.copyWith(color: c.textMuted),
        ),
      ),
      itemBuilder: (context, i) {
        final item = items[i];
        final counter = item.counter;
        final active = counter.id == activeId;
        final d = counterDetail(l, item, active: active);
        Future<void> act(CounterAction? a) async {
          switch (a) {
            case CounterAction.stats:
              context.go(Routes.counterStats(counter.id));
            case CounterAction.edit:
              await editCounter(context, ref, counter);
            case CounterAction.archive || CounterAction.delete:
              await removeCounter(
                context,
                ref,
                counter,
                delete: a == CounterAction.delete,
                counterCount: items.length,
              );
            case null:
          }
        }

        return Padding(
          key: ValueKey(counter.id),
          padding: const EdgeInsets.only(bottom: CalmSpace.s2),
          child: Dismissible(
            key: ValueKey('swipe-${counter.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: CalmSpace.s6),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                borderRadius: BorderRadius.circular(CalmRadius.md),
              ),
              child: Icon(Icons.archive_outlined, color: c.textSecondary),
            ),
            // The action runs from the sheet; the list updates from the
            // database, so the card itself never dismisses.
            confirmDismiss: (_) async {
              await act(
                await showCounterActions(
                  context,
                  counter.name,
                  includeEdit: false,
                  includeStats: false,
                ),
              );
              return false;
            },
            child: CounterCard(
              name: counter.name,
              detail: d.detail,
              highlight: d.highlight,
              count: item.count,
              color:
                  CalmColors.counterSwatches[counter.colorIndex %
                      CalmColors.counterSwatches.length],
              onTap: () => pickCounter(context, ref, counter.id),
              trailing: IconButton(
                tooltip: l.counterMoreLabel(counter.name),
                icon: Icon(Icons.more_vert, color: c.textMuted),
                onPressed: () async =>
                    act(await showCounterActions(context, counter.name)),
              ),
            ),
          ),
        );
      },
    );
  }
}
