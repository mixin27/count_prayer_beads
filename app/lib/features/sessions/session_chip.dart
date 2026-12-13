import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import 'domain/session_clock.dart';

/// "● 03:12 · session" pill. Ticks once a second while the session runs.
class SessionChip extends ConsumerStatefulWidget {
  const SessionChip({super.key, required this.session, this.routineStep});

  final SessionView session;

  /// For a routine: "step 2 of 3" replaces "session".
  final ({int step, int total})? routineStep;

  @override
  ConsumerState<SessionChip> createState() => _SessionChipState();
}

class _SessionChipState extends ConsumerState<SessionChip> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SessionChip old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.session.clock.running) {
      _ticker ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final time = formatElapsed(
      widget.session.clock.elapsed(ref.read(clockProvider)()),
    );
    return Semantics(
      label: l.sessionTimerLabel(time),
      excludeSemantics: true,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s3),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(CalmRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.session.paused ? c.textMuted : c.accent,
              ),
            ),
            const SizedBox(width: CalmSpace.s2),
            Text(
              switch (widget.routineStep) {
                (:final step, :final total) => l.routineChip(time, step, total),
                null => l.sessionChip(time),
              },
              key: const Key('session-chip'),
              style: CalmText.caption.copyWith(
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The accent "Finish" pill next to the chip.
class SessionFinishButton extends StatelessWidget {
  const SessionFinishButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Material(
      color: c.accentSoft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kCalmMinTouch,
            minWidth: kCalmMinTouch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s4),
            child: Center(
              widthFactor: 1,
              child: Text(
                AppLocalizations.of(context).sessionFinish,
                style: CalmText.label.copyWith(color: c.accent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
