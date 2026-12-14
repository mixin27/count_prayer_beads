import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/counter_repository.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/target_chip.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counter/counter_controller.dart';
import '../counters/counter_editor_sheet.dart'
    show kMaxNameLength, kMaxTarget, kTargetPresets;
import '../settings/settings_providers.dart';

/// Three cards on first launch (and from Settings → Replay onboarding):
/// welcome, tap anywhere, then the first counter's name and target.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 3;

  int _step = 0;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _customTarget = TextEditingController();
  int _target = kTargetPresets.first;
  bool _custom = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _customTarget.dispose();
    super.dispose();
  }

  /// Onboarding is over: don't show it on launch again, and open the counter.
  void _done() {
    ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(onboarded: true));
    context.go(Routes.counter);
  }

  /// Create the first counter and make it active.
  Future<void> _finish() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final name = _name.text.trim();
    final repo = ref.read(counterRepositoryProvider);
    final id = await repo.create(
      CounterDraft(
        name: name.isEmpty ? ref.read(defaultCounterNameProvider) : name,
        target: _custom ? int.parse(_customTarget.text) : _target,
        autoReset: true,
        colorIndex: 0,
      ),
    );
    // On a replay the counter screen is already open: switch it (saving any
    // session). On first launch it opens on the new active counter.
    if (ref.read(counterControllerProvider.exists)) {
      await ref.read(counterControllerProvider.notifier).switchTo(id);
    } else {
      await repo.setActive(id);
    }
    if (mounted) _done();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final last = _step == _steps - 1;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              CalmSpace.s6,
              CalmSpace.s4,
              CalmSpace.s6,
              CalmSpace.s6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Dots(step: _step, count: _steps),
                    const Spacer(),
                    TextButton(
                      key: const Key('onboarding-skip'),
                      onPressed: _done,
                      style: TextButton.styleFrom(
                        foregroundColor: c.textSecondary,
                        textStyle: CalmText.label,
                        minimumSize: const Size(kCalmMinTouch, kCalmMinTouch),
                      ),
                      child: Text(l.actionSkip),
                    ),
                  ],
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : CalmDuration.move,
                    // Fill the space so each card lays out from the top
                    // (the default centres the child).
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: [...previous, ?current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: switch (_step) {
                        0 => _Card(
                          art: const _BeadsArt(),
                          title: l.onbWelcomeTitle,
                          body: l.onbWelcomeBody,
                        ),
                        1 => _Card(
                          art: const _TapArt(),
                          title: l.onbTapTitle,
                          body: l.onbTapBody,
                        ),
                        _ => _counterForm(context),
                      },
                    ),
                  ),
                ),
                const SizedBox(height: CalmSpace.s4),
                FilledButton(
                  key: const Key('onboarding-next'),
                  onPressed: last ? _finish : () => setState(() => _step++),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(kCalmMinTouch, 52),
                  ),
                  child: Text(last ? l.actionStartCounting : l.actionContinue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _counterForm(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final label = CalmText.label.copyWith(color: c.textSecondary);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: CalmSpace.s12),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.onbCounterTitle,
              style: CalmText.titleLg.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: CalmSpace.s3),
            Text(
              l.onbCounterBody,
              style: CalmText.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: CalmSpace.s6),
            Text(l.fieldName, style: label),
            const SizedBox(height: CalmSpace.s2),
            TextFormField(
              key: const Key('onboarding-name'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              maxLength: kMaxNameLength,
              style: CalmText.body.copyWith(color: c.textPrimary),
              decoration: InputDecoration(
                hintText: l.fieldNameHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: CalmSpace.s6),
            Text(l.fieldTarget, style: label),
            const SizedBox(height: CalmSpace.s2),
            Wrap(
              spacing: CalmSpace.s2,
              runSpacing: CalmSpace.s2,
              children: [
                for (final t in kTargetPresets)
                  TargetChip(
                    label: '$t',
                    selected: !_custom && _target == t,
                    onTap: () => setState(() {
                      _custom = false;
                      _target = t;
                    }),
                  ),
                TargetChip(
                  label: l.targetCustom,
                  selected: _custom,
                  onTap: () => setState(() => _custom = true),
                ),
              ],
            ),
            if (_custom) ...[
              const SizedBox(height: CalmSpace.s3),
              TextFormField(
                key: const Key('onboarding-custom-target'),
                controller: _customTarget,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: CalmText.body.copyWith(color: c.textPrimary),
                decoration: InputDecoration(hintText: l.targetCustomHint),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 1 || n > kMaxTarget
                      ? l.targetInvalid
                      : null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Art above a title and a line, as on the first two cards.
class _Card extends StatelessWidget {
  const _Card({required this.art, required this.title, required this.body});

  final Widget art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(child: ExcludeSemantics(child: art)),
        ),
        Text(title, style: CalmText.titleLg.copyWith(color: c.textPrimary)),
        const SizedBox(height: CalmSpace.s3),
        Text(body, style: CalmText.body.copyWith(color: c.textSecondary)),
        const SizedBox(height: CalmSpace.s6),
      ],
    );
  }
}

/// "Step 2 of 3": the current dot is a wider accent pill.
class _Dots extends StatelessWidget {
  const _Dots({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: AppLocalizations.of(context).routineStepOf(step + 1, count),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: reduce ? Duration.zero : CalmDuration.move,
              width: i == step ? 24 : 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 6),
              decoration: BoxDecoration(
                color: i == step ? c.accent : c.divider,
                borderRadius: BorderRadius.circular(CalmRadius.full),
              ),
            ),
        ],
      ),
    );
  }
}

/// A short string of beads with the middle one lit.
class _BeadsArt extends StatelessWidget {
  const _BeadsArt();

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    Widget bead(double size, {Color? fill, bool ring = false}) => Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: CalmSpace.s2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill ?? c.surfaceRaised,
        border: ring ? Border.all(color: c.divider, width: 2) : null,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        bead(20, fill: c.divider),
        bead(28, ring: true),
        bead(56, fill: c.accent),
        bead(28, ring: true),
        bead(20, fill: c.divider),
      ],
    );
  }
}

/// A finger on a soft target.
class _TapArt extends StatelessWidget {
  const _TapArt();

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Container(
      width: 200,
      height: 200,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.accentSoft),
      child: Container(
        width: 140,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.accent, width: 2),
        ),
        child: Icon(Icons.touch_app_outlined, size: 56, color: c.accent),
      ),
    );
  }
}
