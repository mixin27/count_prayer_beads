import 'dart:async';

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
import '../routines/domain/routine_run.dart';
import '../sessions/session_chip.dart';
import '../sessions/session_sheets.dart';
import '../settings/domain/app_settings.dart';
import 'counter_controller.dart';
import 'domain/tally.dart';
import 'volume_keys.dart';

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

  /// The routine that just completed, held on screen (and taps ignored)
  /// while its bloom plays, until the summary opens.
  RoutineRun? _finale;

  late final VolumeKeys _volumeKeys = ref.read(volumeKeysProvider);
  StreamSubscription<void>? _volumePresses;
  bool _volumeArmed = false;

  @override
  void initState() {
    super.initState();
    _volumePresses = _volumeKeys.presses.listen((_) {
      if (_volumeArmed) _tap();
    });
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
    final run = v.routine;
    final choice = await showResumeSession(
      context,
      name: run == null
          ? v.name
          : AppLocalizations.of(context)
                .routineResumeName(run.name, run.step + 1, run.steps.length),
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

  void _tap() {
    if (_finale != null) return;
    final before = ref.read(counterControllerProvider).value?.routine;
    final summary = ref.read(counterControllerProvider.notifier).tap();
    if (summary != null && before != null) _complete(before.tap().$1, summary);
  }

  /// Hold the completed routine for the bloom, then show its summary.
  Future<void> _complete(RoutineRun done, SessionSummary summary) async {
    setState(() => _finale = done);
    final reduce = MediaQuery.disableAnimationsOf(context);
    await Future<void>.delayed(reduce ? Duration.zero : CalmDuration.bloom);
    if (!mounted) return;
    setState(() => _finale = null);
    await showSessionSummary(context, summary);
  }

  Future<void> _skip() async {
    final summary = ref.read(counterControllerProvider.notifier).skipStep();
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

  /// Volume buttons count only while the setting is on and this screen is
  /// in front: not under a sheet or dialog, and not on another tab.
  void _armVolumeKeys(bool armed) {
    if (armed == _volumeArmed) return;
    _volumeArmed = armed;
    _volumeKeys.setArmed(armed);
  }

  @override
  void dispose() {
    _volumePresses?.cancel();
    if (_volumeArmed) _volumeKeys.setArmed(false);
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
    final volumeKeys = ref.watch(settingsProvider.select((s) => s.volumeKeys));
    _armVolumeKeys(volumeKeys && (ModalRoute.of(context)?.isCurrent ?? true));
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
    final run = _finale ?? v.routine;
    final reached = run?.stepReached ?? t.atTarget;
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
            // During a routine the screen shows the step's count.
            value: '${run?.count ?? t.count}',
            child: GestureDetector(
              key: const Key('tap-surface'),
              behavior: HitTestBehavior.opaque,
              onTap: _tap,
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
                    if (run != null)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepHeader(run: run),
                          const SizedBox(height: CalmSpace.s6),
                          _routineView(context, run, mode),
                        ],
                      )
                    else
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
                    label: l.counterSwitchLabel(run?.name ?? v.name),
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
                                  run?.name ?? v.name,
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
                SessionChip(
                  session: session,
                  routineStep: run == null
                      ? null
                      : (step: run.step + 1, total: run.steps.length),
                ),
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
                    : v.session == null && _finale == null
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
                    onTap: _locked || _finale != null ? null : controller.undo,
                  ),
                  if (run != null)
                    _EdgeButton(
                      icon: Icons.skip_next,
                      label: l.routineSkip,
                      opacity: edge,
                      onTap: _locked || _finale != null ? null : _skip,
                    )
                  else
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
    final t = v.tally;
    return _display(
      context,
      mode: mode,
      count: t.count,
      target: t.target,
      progress: t.progress,
      caption: _caption(AppLocalizations.of(context), t, v.today),
      reached: t.atTarget,
    );
  }

  Widget _routineView(
    BuildContext context,
    RoutineRun run,
    CounterViewMode mode,
  ) {
    final l = AppLocalizations.of(context);
    final next = run.next;
    final caption = run.stepReached
        ? (next == null ? l.routineComplete : l.routineStepComplete(next.label))
        : next == null
        ? l.routineCaptionLast(run.current.target)
        : l.routineCaptionNext(run.current.target, next.label, next.target);
    return _display(
      context,
      mode: mode,
      count: run.count,
      target: run.current.target,
      progress: run.progress,
      caption: caption,
      reached: run.stepReached,
    );
  }

  /// The count with its ring or bead string and caption line.
  Widget _display(
    BuildContext context, {
    required CounterViewMode mode,
    required int count,
    required int target,
    required double progress,
    required String caption,
    required bool reached,
  }) {
    final c = context.calm;
    final captionText = Text(
      caption,
      key: const Key('counter-caption'),
      textAlign: TextAlign.center,
      style: CalmText.body.copyWith(color: reached ? c.success : c.textMuted),
    );
    final countText = SizedBox(
      width: 220,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$count',
          key: const Key('counter-count'),
          style: CalmText.countDisplay.copyWith(color: c.textPrimary),
        ),
      ),
    );
    return switch (mode) {
      CounterViewMode.ring => ProgressRing(
        progress: progress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            countText,
            const SizedBox(height: CalmSpace.s1),
            captionText,
          ],
        ),
      ),
      CounterViewMode.beads => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          countText,
          const SizedBox(height: CalmSpace.s2),
          captionText,
          const SizedBox(height: CalmSpace.s8),
          BeadString(count: count, target: target),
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

/// Step dots and the current step's label, above a routine's count.
class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.run});

  final RoutineRun run;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l.routineStepOf(run.step + 1, run.steps.length),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < run.steps.length; i++)
                Container(
                  width: 26,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(CalmRadius.full),
                    color: i < run.step
                        ? c.accent
                        : i == run.step
                        ? c.accent.withValues(alpha: 0.55)
                        : c.divider,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: CalmSpace.s2),
        Text(
          run.current.label,
          key: const Key('routine-step-label'),
          style: CalmText.title.copyWith(color: c.textPrimary),
        ),
      ],
    );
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
