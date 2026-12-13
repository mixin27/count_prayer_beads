import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counters/counter_actions.dart';

/// Archived counters, live.
final archivedCountersProvider = StreamProvider<List<Counter>>(
  (ref) => ref.watch(counterRepositoryProvider).watchArchived(),
);

/// Archived counters, each with Restore and Delete.
class ArchivedCountersScreen extends ConsumerWidget {
  const ArchivedCountersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final counters = ref.watch(archivedCountersProvider).value;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.settings),
        ),
        title: Text(
          l.backToSettings,
          style: CalmText.body.copyWith(
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: switch (counters) {
        null => const SizedBox.shrink(),
        [] => Center(
          child: EmptyState(
            title: l.archivedEmptyTitle,
            body: l.archivedEmptyBody,
          ),
        ),
        final list => ListView(
          padding: const EdgeInsets.fromLTRB(
            CalmSpace.s4,
            0,
            CalmSpace.s4,
            CalmSpace.s6,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: CalmSpace.s4),
              child: Text(
                l.settingsArchived,
                style: CalmText.titleLg.copyWith(color: c.textPrimary),
              ),
            ),
            RowGroup(
              children: [
                for (final counter in list) _ArchivedRow(counter: counter),
              ],
            ),
          ],
        ),
      },
    );
  }
}

class _ArchivedRow extends ConsumerWidget {
  const _ArchivedRow({required this.counter});

  final Counter counter;

  void _toast(ScaffoldMessengerState? m, String text) => m
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final repo = ref.read(counterRepositoryProvider);
    final swatch =
        CalmColors.counterSwatches[counter.colorIndex %
            CalmColors.counterSwatches.length];

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.only(left: CalmSpace.s4, right: CalmSpace.s1),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
            ),
            const SizedBox(width: CalmSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    counter.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CalmText.body.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.counterTargetLine(counter.target),
                    style: CalmText.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                await repo.unarchive(counter.id);
                _toast(messenger, l.restoredToast(counter.name));
              },
              child: Text(
                l.actionRestore,
                style: CalmText.label.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: l.actionDelete,
              icon: Icon(Icons.delete_outline, color: c.textMuted),
              onPressed: () async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                if (!await confirmDeleteCounter(context, counter.name)) return;
                await repo.delete(counter.id);
                _toast(messenger, l.deletedToast(counter.name));
              },
            ),
          ],
        ),
      ),
    );
  }
}
