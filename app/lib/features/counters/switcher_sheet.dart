import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/counter_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import '../counter/counter_screen.dart';
import 'counter_actions.dart';
import 'counters_providers.dart';

/// "Switch counter" sheet, opened from the counter name.
Future<void> showSwitcher(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _Switcher(),
  );
}

class _Switcher extends ConsumerWidget {
  const _Switcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final items = ref.watch(countersProvider).value ?? const [];
    final activeId = ref.watch(
      counterControllerProvider.select((v) => v.value?.counterId),
    );

    Future<void> pick(int id) async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.pop(context);
      final saved = await ref
          .read(counterControllerProvider.notifier)
          .switchTo(id);
      if (saved) {
        messenger?.showSnackBar(counterSnackBar(l.previousSessionSaved));
      }
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CalmSpace.s6,
                0,
                CalmSpace.s6,
                CalmSpace.s3,
              ),
              child: Text(
                l.switcherTitle,
                style: CalmText.title.copyWith(color: c.textPrimary),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s4),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: CalmSpace.s2),
                itemBuilder: (context, i) {
                  final item = items[i];
                  final d = counterDetail(
                    l,
                    item,
                    active: item.counter.id == activeId,
                  );
                  return CounterCard(
                    name: item.counter.name,
                    detail: d.detail,
                    highlight: d.highlight,
                    count: item.count,
                    color:
                        CalmColors.counterSwatches[item.counter.colorIndex %
                            CalmColors.counterSwatches.length],
                    onTap: () => pick(item.counter.id),
                    background: c.surfaceRaised,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CalmSpace.s4,
                CalmSpace.s3,
                CalmSpace.s4,
                CalmSpace.s4,
              ),
              child: OutlinedButton.icon(
                key: const Key('switcher-new'),
                onPressed: () async {
                  final id = await createCounter(context, ref);
                  if (id != null) await pick(id);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.accent,
                  side: BorderSide(color: c.divider),
                  minimumSize: const Size(kCalmMinTouch, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(CalmRadius.md),
                  ),
                  textStyle: CalmText.label,
                ),
                icon: const Icon(Icons.add),
                label: Text(l.newCounter),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
