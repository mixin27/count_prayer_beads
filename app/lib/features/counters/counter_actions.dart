import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/counter_repository.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import '../counter/counter_screen.dart';
import 'counter_editor_sheet.dart';

/// Detail line for a counter card: "Target 33 · " plus "Active", "12 today"
/// or "not started today".
({String detail, String? highlight}) counterDetail(
  AppLocalizations l,
  CounterListItem item, {
  required bool active,
}) {
  final base = '${l.counterTargetLine(item.counter.target)} · ';
  if (active) return (detail: base, highlight: l.counterActive);
  return (
    detail:
        base +
        (item.today > 0
            ? l.counterTodayCount(item.today)
            : l.counterNotStarted),
    highlight: null,
  );
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Count on [id]: make it active and open the counter screen.
Future<void> pickCounter(BuildContext context, WidgetRef ref, int id) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final saved = await ref.read(counterControllerProvider.notifier).switchTo(id);
  if (!context.mounted) return;
  context.go(Routes.counter);
  if (saved) messenger?.showSnackBar(counterSnackBar(l.previousSessionSaved));
}

/// Create a counter. Returns its id, or null if cancelled.
Future<int?> createCounter(BuildContext context, WidgetRef ref) async {
  final draft = await showCounterEditor(context);
  if (draft == null) return null;
  return ref.read(counterRepositoryProvider).create(draft);
}

Future<void> editCounter(
  BuildContext context,
  WidgetRef ref,
  Counter counter,
) async {
  final draft = await showCounterEditor(context, existing: counter);
  if (draft == null) return;
  await ref.read(counterRepositoryProvider).update(counter.id, draft);
  if (ref.read(counterControllerProvider).value?.counterId == counter.id) {
    await ref.read(counterControllerProvider.notifier).refreshActive();
  }
}

/// Archive or delete, with "Keep at least one counter" and a delete
/// confirmation.
Future<void> removeCounter(
  BuildContext context,
  WidgetRef ref,
  Counter counter, {
  required bool delete,
  required int counterCount,
}) async {
  final l = AppLocalizations.of(context);
  // The card's context is gone once the counter leaves the list.
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (counterCount <= 1) {
    _toast(context, l.keepOneCounter);
    return;
  }
  if (delete && !await confirmDeleteCounter(context, counter.name)) return;
  if (!context.mounted) return;
  await ref
      .read(counterControllerProvider.notifier)
      .remove(counter.id, delete: delete);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          delete ? l.deletedToast(counter.name) : l.archivedToast(counter.name),
        ),
      ),
    );
}

/// "Delete {name}?" confirmation, for a counter unless [body] says
/// otherwise. True when confirmed.
Future<bool> confirmDeleteCounter(
  BuildContext context,
  String name, {
  String? body,
}) async {
  final l = AppLocalizations.of(context);
  final c = context.calm;
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(
        l.deleteTitle(name),
        style: CalmText.title.copyWith(color: c.textPrimary),
      ),
      content: Text(
        body ?? l.deleteBody,
        style: CalmText.body.copyWith(color: c.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d, false),
          child: Text(
            l.actionCancel,
            style: CalmText.label.copyWith(color: c.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(d, true),
          child: Text(
            l.actionDelete,
            style: CalmText.label.copyWith(color: c.danger),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

enum CounterAction { stats, edit, archive, delete }

/// Stats / Edit / Archive / Delete sheet for one counter.
Future<CounterAction?> showCounterActions(
  BuildContext context,
  String name, {
  bool includeEdit = true,
  bool includeStats = true,
}) {
  return showModalBottomSheet<CounterAction>(
    context: context,
    useRootNavigator: true,
    builder: (sheet) {
      final c = sheet.calm;
      final l = AppLocalizations.of(sheet);
      Widget item(
        CounterAction a,
        IconData icon,
        String label, {
        Color? color,
      }) => ListTile(
        minTileHeight: kCalmMinTouch + CalmSpace.s2,
        leading: Icon(icon, color: color ?? c.textSecondary),
        title: Text(
          label,
          style: CalmText.body.copyWith(color: color ?? c.textPrimary),
        ),
        onTap: () => Navigator.pop(sheet, a),
      );
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: CalmSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CalmSpace.s6,
                  0,
                  CalmSpace.s6,
                  CalmSpace.s2,
                ),
                child: Text(
                  name,
                  style: CalmText.title.copyWith(color: c.textPrimary),
                ),
              ),
              if (includeStats)
                item(
                  CounterAction.stats,
                  Icons.bar_chart_rounded,
                  l.actionStats,
                ),
              if (includeEdit)
                item(CounterAction.edit, Icons.edit_outlined, l.actionEdit),
              item(
                CounterAction.archive,
                Icons.archive_outlined,
                l.actionArchive,
              ),
              item(
                CounterAction.delete,
                Icons.delete_outline,
                l.actionDelete,
                color: c.danger,
              ),
            ],
          ),
        ),
      );
    },
  );
}
