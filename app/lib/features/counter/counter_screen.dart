import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/router.dart';
import '../settings/settings_providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/bead_string.dart';
import '../../design_system/widgets/progress_ring.dart';
import '../../data/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counters/switcher_sheet.dart';
import '../sessions/session_chip.dart';
import '../sessions/session_sheets.dart';
import '../settings/domain/app_settings.dart';
import 'counter_controller.dart';
import 'domain/tally.dart';

/// Size of the round edge controls (undo, reset, lock).
const double kEdgeButtonSize = 56;

/// A toast shown over the counter screen, lifted clear of the hint and the
/// bottom controls so it never covers them.
SnackBar counterSnackBar(String text) => SnackBar(
  content: Text(text),
  margin: const EdgeInsets.fromLTRB(
    CalmSpace.s4,
    0,
    CalmSpace.s4,
    kEdgeButtonSize + CalmSpace.s8 * 2 + CalmSpace.s6,
  ),
);

/// Full-screen counter. The whole screen is the tap surface; the edge
/// controls sit on top of it. See the "Counter, ring view" screen design.
class CounterScreen extends ConsumerStatefulWidget {
  const CounterScreen({super.key});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen> {
  bool _locked = false;
  bool _resumeOpen = false;

  @override
  void initState() {
    super.initState();
    _keepAwake(ref.read(settingsProvider).keepAwake);
    ref.listenManual(
      settingsProvider.select((s) => s.keepAwake),
      (_, on) => _keepAwake(on),
    );
    // Ask "Continue session?" whenever the controller flags a paused
    // session, including one restored on launch.
    ref.listenManual(counterControllerProvider, (_, next) {
      final v = next.value;
      if (v != null && v.askResume && v.session != null) _askResume(v);
    }, fireImmediately: true);
  }

  Future<void> _askResume(CounterView v) async {
    if (_resumeOpen) return;
    _resumeOpen = true;
    // Wait for the frame: this can fire during build or app resume.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final choice = await showResumeSession(
      context,
      name: v.name,
      session: v.session!,
      now: ref.read(clockProvider)(),
    );
    _resumeOpen = false;
    if (!mounted) return;
    final controller = ref.read(counterControllerProvider.notifier);
    if (choice == ResumeChoice.finish) {
      await _finish();
    } else {
      controller.continueSession();
    }
  }

  Future<void> _finish() async {
    final summary = ref
        .read(counterControllerProvider.notifier)
        .finishSession();
    if (summary != null && mounted) await showSessionSummary(context, summary);
  }

  void _keepAwake(bool on) =>
      (on ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {});

  void _toggleView(CounterViewMode mode) => ref
      .read(settingsProvider.notifier)
      .update(
        (s) => s.copyWith(
          counterView: mode == CounterViewMode.ring
              ? CounterViewMode.beads
              : CounterViewMode.ring,
        ),
      );

  @override
  void dispose() {
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  void _setLocked(bool v) {
    setState(() => _locked = v);
    ref.read(hapticsProvider).lock();
  }

  Future<void> _confirmReset(CounterView v) async {
    final l = AppLocalizations.of(context);
    final c = context.calm;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l.resetTitle,
          style: CalmText.title.copyWith(color: c.textPrimary),
        ),
        content: Text(
          l.resetBody(v.name),
          style: CalmText.body.copyWith(color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              l.actionCancel,
              style: CalmText.label.copyWith(color: c.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l.actionReset,
              style: CalmText.label.copyWith(color: c.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(counterControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(counterControllerProvider);
    return Scaffold(
      body: SafeArea(
        // Keep showing the last value while switching counters.
        child: switch (async) {
          AsyncValue(:final value?) => _body(context, value),
          AsyncError(:final error) => Center(child: Text('$error')),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _body(BuildContext context, CounterView v) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final controller = ref.read(counterControllerProvider.notifier);
    final t = v.tally;
    final reached = t.atTarget;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final edge = _locked ? 0.35 : 1.0;
    final mode = ref.watch(settingsProvider.select((s) => s.counterView));
    // Left-handed: mirror the edge controls.
    final ambient = Directionality.of(context);
    final rows = ref.watch(settingsProvider.select((s) => s.leftHanded))
        ? (ambient == TextDirection.ltr ? TextDirection.rtl : TextDirection.ltr)
        : ambient;

    return Stack(
      children: [
        // Tap surface: the whole screen.
        Positioned.fill(
          child: Semantics(
            button: true,
            label: l.counterTapLabel,
            value: '${t.count}',
            child: GestureDetector(
              key: const Key('tap-surface'),
              behavior: HitTestBehavior.opaque,
              onTap: controller.tap,
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Bloom behind the ring when a round completes.
                    AnimatedOpacity(
                      opacity: reached ? 0.9 : 0,
                      duration: reduce ? Duration.zero : CalmDuration.bloom,
                      curve: Curves.easeOut,
                      child: AnimatedScale(
                        scale: reached ? 1 : 0.8,
                        duration: reduce ? Duration.zero : CalmDuration.bloom,
                        curve: Curves.easeOutCubic,
                        child: Container(
                          width: 420,
                          height: 420,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.accentSoft,
                          ),
                        ),
                      ),
                    ),
                    _countView(context, v, mode),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Top row: menu, name, view toggle.
        Positioned(
          left: CalmSpace.s4,
          right: CalmSpace.s4,
          top: CalmSpace.s4,
          child: Row(
            textDirection: rows,
            children: [
              Opacity(
                opacity: edge,
                child: IconButton(
                  tooltip: l.menuLabel,
                  icon: Icon(Icons.menu, color: c.textSecondary),
                  onPressed: _locked ? null : () => context.go(Routes.counters),
                ),
              ),
              Expanded(
                child: Center(
                  child: Semantics(
                    button: true,
                    label: l.counterSwitchLabel(v.name),
                    excludeSemantics: true,
                    child: InkWell(
                      key: const Key('counter-title'),
                      borderRadius: BorderRadius.circular(CalmRadius.full),
                      onTap: _locked ? null : () => showSwitcher(context),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kCalmMinTouch,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: CalmSpace.s3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  v.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: CalmText.label.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                              if (!_locked)
                                Icon(
                                  Icons.expand_more,
                                  size: 18,
                                  color: c.textMuted,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: edge,
                child: IconButton(
                  tooltip: mode == CounterViewMode.ring
                      ? l.counterToBeads
                      : l.counterToRing,
                  icon: Icon(
                    mode == CounterViewMode.ring
                        ? Icons.more_horiz
                        : Icons.radio_button_unchecked,
                    color: c.textSecondary,
                  ),
                  onPressed: _locked ? null : () => _toggleView(mode),
                ),
              ),
            ],
          ),
        ),
        // Session row: timer chip and Finish. Hidden while locked.
        if (v.session case final session? when !_locked)
          Positioned(
            left: CalmSpace.s4,
            right: CalmSpace.s4,
            top: CalmSpace.s4 + kCalmMinTouch + CalmSpace.s3,
            child: Row(
              textDirection: rows,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SessionChip(session: session),
                SessionFinishButton(onPressed: _finish),
              ],
            ),
          ),
        // Bottom row: undo, reset, lock.
        Positioned(
          left: CalmSpace.s8,
          right: CalmSpace.s8,
          bottom: CalmSpace.s8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _locked
                    ? l.counterLockedHint
                    : v.session == null
                    ? l.counterStartHint
                    : l.counterTapHint,
                style: CalmText.caption.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: CalmSpace.s4),
              Row(
                textDirection: rows,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _EdgeButton(
                    icon: Icons.undo,
                    label: l.counterUndo,
                    opacity: edge,
                    onTap: _locked ? null : controller.undo,
                  ),
                  _EdgeButton(
                    icon: Icons.refresh,
                    label: l.counterReset,
                    opacity: edge,
                    onTap: _locked || t.count == 0
                        ? null
                        : () => _confirmReset(v),
                  ),
                  _EdgeButton(
                    icon: _locked ? Icons.lock : Icons.lock_open,
                    label: _locked ? l.counterUnlock : l.counterLock,
                    active: _locked,
                    onTap: _locked ? null : () => _setLocked(true),
                    onLongPress: _locked ? () => _setLocked(false) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _countView(BuildContext context, CounterView v, CounterViewMode mode) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final t = v.tally;
    final caption = Text(
      _caption(l, t, v.today),
      key: const Key('counter-caption'),
      style: CalmText.body.copyWith(
        color: t.atTarget ? c.success : c.textMuted,
      ),
    );
    final count = SizedBox(
      width: 220,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${t.count}',
          key: const Key('counter-count'),
          style: CalmText.countDisplay.copyWith(color: c.textPrimary),
        ),
      ),
    );
    return switch (mode) {
      CounterViewMode.ring => ProgressRing(
        progress: t.progress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            count,
            const SizedBox(height: CalmSpace.s1),
            caption,
          ],
        ),
      ),
      CounterViewMode.beads => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          count,
          const SizedBox(height: CalmSpace.s2),
          caption,
          const SizedBox(height: CalmSpace.s8),
          BeadString(count: t.count, target: t.target),
        ],
      ),
    };
  }

  String _caption(AppLocalizations l, Tally t, int today) {
    if (!t.hasTarget) return l.counterNoTarget(today);
    if (t.atTarget) return l.counterRoundComplete(t.rounds);
    return l.counterOfTarget(t.target, t.currentRound);
  }
}

/// A 56-pt round edge control from the screen design.
class _EdgeButton extends StatelessWidget {
  const _EdgeButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.onLongPress,
    this.opacity = 1,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double opacity;
  final bool active;

  static const double _size = kEdgeButtonSize;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Opacity(
      opacity: opacity,
      child: Tooltip(
        message: label,
        child: Semantics(
          button: true,
          label: label,
          enabled: onTap != null || onLongPress != null,
          child: Material(
            color: active ? c.accentSoft : c.surfaceRaised,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              onLongPress: onLongPress,
              child: SizedBox.square(
                dimension: _size,
                child: Icon(icon, color: active ? c.accent : c.textSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
