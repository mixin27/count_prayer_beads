import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Full-screen counter. Skeleton only: the real counter (ring / beads,
/// persistence on every tap, sessions, lock) is built in Phase 1.
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  // TODO(phase-1): replace with a persisted counter (written on every tap).
  int _count = 0;
  static const _target = 33;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                button: true,
                label: l.counterTapLabel,
                value: '$_count',
                child: GestureDetector(
                  key: const Key('tap-surface'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _count++),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_count',
                          style: CalmText.countDisplay.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: CalmSpace.s2),
                        Text(
                          l.counterOfTarget(_target, _count ~/ _target + 1),
                          style: CalmText.body.copyWith(color: c.textSecondary),
                        ),
                        const SizedBox(height: CalmSpace.s8),
                        Text(
                          l.counterTapHint,
                          style: CalmText.caption.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: CalmSpace.s2,
              left: CalmSpace.s2,
              child: IconButton(
                tooltip: l.menuLabel,
                icon: Icon(Icons.menu, color: c.textSecondary),
                onPressed: () => context.go(Routes.counters),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
