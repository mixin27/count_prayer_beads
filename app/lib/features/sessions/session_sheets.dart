import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../design_system/widgets/stat_tile.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import 'domain/session_clock.dart';

/// "Session complete" summary, shown after Finish. For a routine it is
/// "Routine complete" (or "ended early") with a row per step.
Future<void> showSessionSummary(BuildContext context, SessionSummary s) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheet) {
      final c = sheet.calm;
      final l = AppLocalizations.of(sheet);
      final steps = s.steps;
      return _SheetBody(
        scrolls: true,
        children: [
          Text(
            steps == null
                ? l.summaryTitle
                : s.complete
                ? l.routineComplete
                : l.routineEndedEarly,
            textAlign: TextAlign.center,
            style: CalmText.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: CalmSpace.s1),
          Text(
            s.title,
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
                child: steps == null
                    ? StatTile(value: '${s.rounds}', label: l.statRounds)
                    : StatTile(
                        value: l.stepsDoneValue(s.rounds, steps.length),
                        label: l.statStepsDone,
                      ),
              ),
              if (s.today case final today?) ...[
                const SizedBox(width: CalmSpace.s2),
                Expanded(
                  child: StatTile(value: '$today', label: l.statTodayTotal),
                ),
              ],
            ],
          ),
          if (steps != null) ...[
            const SizedBox(height: CalmSpace.s4),
            RowGroup(
              color: c.surfaceRaised,
              children: [
                for (final step in steps)
                  ValueRow(
                    title: step.label,
                    subtitle: l.counterTargetLine(step.target),
                    value: '${step.count}',
                    valueColor: step.count >= step.target
                        ? c.success
                        : c.textPrimary,
                  ),
              ],
            ),
          ],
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
  const _SheetBody({required this.children, this.scrolls = false});

  final List<Widget> children;

  /// Scroll when taller than the screen allows (a long routine).
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(
      CalmSpace.s6,
      0,
      CalmSpace.s6,
      CalmSpace.s6,
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return SafeArea(
      top: false,
      child: scrolls
          ? ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85,
              ),
              child: SingleChildScrollView(padding: padding, child: column),
            )
          : Padding(padding: padding, child: column),
    );
  }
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
