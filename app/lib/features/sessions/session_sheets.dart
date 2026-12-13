import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/stat_tile.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import 'domain/session_clock.dart';

/// "Session complete" summary, shown after Finish.
Future<void> showSessionSummary(BuildContext context, SessionSummary s) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheet) {
      final c = sheet.calm;
      final l = AppLocalizations.of(sheet);
      return _SheetBody(
        children: [
          Text(
            l.summaryTitle,
            textAlign: TextAlign.center,
            style: CalmText.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: CalmSpace.s1),
          Text(
            s.counterName,
            textAlign: TextAlign.center,
            style: CalmText.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: CalmSpace.s4),
          Text(
            '${s.count}',
            key: const Key('summary-count'),
            textAlign: TextAlign.center,
            style: CalmText.countLg.copyWith(color: c.textPrimary),
          ),
          Text(
            l.summaryCounted,
            textAlign: TextAlign.center,
            style: CalmText.caption.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: CalmSpace.s6),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: formatElapsed(s.active),
                  label: l.statActiveTime,
                ),
              ),
              const SizedBox(width: CalmSpace.s2),
              Expanded(
                child: StatTile(value: '${s.rounds}', label: l.statRounds),
              ),
              const SizedBox(width: CalmSpace.s2),
              Expanded(
                child: StatTile(value: '${s.today}', label: l.statTodayTotal),
              ),
            ],
          ),
          const SizedBox(height: CalmSpace.s6),
          Row(
            children: [
              Expanded(
                child: _GhostButton(
                  label: l.actionViewHistory,
                  onPressed: () {
                    Navigator.pop(sheet);
                    context.go(Routes.history);
                  },
                ),
              ),
              const SizedBox(width: CalmSpace.s3),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: Text(l.actionDone),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

enum ResumeChoice { continueSession, finish }

/// "Continue session?" when the app comes back to a paused session.
/// Dismissing the sheet counts as Continue: the count is safe either way.
Future<ResumeChoice> showResumeSession(
  BuildContext context, {
  required String name,
  required SessionView session,
  required DateTime now,
}) async {
  final choice = await showModalBottomSheet<ResumeChoice>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheet) {
      final c = sheet.calm;
      final l = AppLocalizations.of(sheet);
      return _SheetBody(
        children: [
          Text(
            l.resumeTitle,
            style: CalmText.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: CalmSpace.s2),
          Text(
            l.resumeBody(name),
            style: CalmText.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: CalmSpace.s4),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: '${session.count}',
                  label: l.statCounted,
                ),
              ),
              const SizedBox(width: CalmSpace.s3),
              Expanded(
                child: StatTile(
                  value: formatElapsed(session.clock.elapsed(now)),
                  label: l.statActiveTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: CalmSpace.s6),
          Row(
            children: [
              Expanded(
                child: _GhostButton(
                  label: l.actionFinishSession,
                  onPressed: () => Navigator.pop(sheet, ResumeChoice.finish),
                ),
              ),
              const SizedBox(width: CalmSpace.s3),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.pop(sheet, ResumeChoice.continueSession),
                  child: Text(l.actionContinue),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return choice ?? ResumeChoice.continueSession;
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        CalmSpace.s6,
        0,
        CalmSpace.s6,
        CalmSpace.s6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.divider),
        minimumSize: const Size(kCalmMinTouch, 48),
        textStyle: CalmText.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CalmRadius.md),
        ),
      ),
      child: Text(label),
    );
  }
}
