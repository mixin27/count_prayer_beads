import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/counter_repository.dart';
import '../../data/database.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Preset targets offered as chips.
const kTargetPresets = [33, 99, 100, 108];
const kMaxTarget = 100000;
const kMaxNameLength = 40;

/// "New counter" / "Edit counter" sheet. Returns the draft, or null when
/// cancelled.
Future<CounterDraft?> showCounterEditor(
  BuildContext context, {
  Counter? existing,
}) {
  return showModalBottomSheet<CounterDraft>(
    context: context,
    // Above the bottom navigation bar when opened from a tab.
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _CounterEditor(existing: existing),
  );
}

class _CounterEditor extends StatefulWidget {
  const _CounterEditor({this.existing});

  final Counter? existing;

  @override
  State<_CounterEditor> createState() => _CounterEditorState();
}

class _CounterEditorState extends State<_CounterEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late int _target = widget.existing?.target ?? kTargetPresets.first;
  late bool _custom = !kTargetPresets.contains(_target);
  late final TextEditingController _customTarget = TextEditingController(
    text: _custom ? '$_target' : '',
  );
  late bool _autoReset = widget.existing?.autoReset ?? true;
  late int _color = widget.existing?.colorIndex ?? 1;

  @override
  void dispose() {
    _name.dispose();
    _customTarget.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final target = _custom ? int.parse(_customTarget.text) : _target;
    Navigator.pop(
      context,
      CounterDraft(
        name: _name.text.trim(),
        target: target,
        autoReset: _autoReset,
        colorIndex: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final label = CalmText.label.copyWith(color: c.textSecondary);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            CalmSpace.s6,
            0,
            CalmSpace.s6,
            CalmSpace.s6,
          ),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.existing == null ? l.newCounter : l.editCounter,
                  style: CalmText.title.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: CalmSpace.s6),
                Text(l.fieldName, style: label),
                const SizedBox(height: CalmSpace.s2),
                TextFormField(
                  key: const Key('counter-name'),
                  controller: _name,
                  autofocus: widget.existing == null,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: kMaxNameLength,
                  style: CalmText.body.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    hintText: l.fieldNameHint,
                    counterText: '',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.fieldNameRequired
                      : null,
                ),
                const SizedBox(height: CalmSpace.s6),
                Text(l.fieldTarget, style: label),
                const SizedBox(height: CalmSpace.s2),
                Wrap(
                  spacing: CalmSpace.s2,
                  runSpacing: CalmSpace.s2,
                  children: [
                    for (final t in kTargetPresets)
                      _Chip(
                        label: '$t',
                        selected: !_custom && _target == t,
                        onTap: () => setState(() {
                          _custom = false;
                          _target = t;
                        }),
                      ),
                    _Chip(
                      label: l.targetCustom,
                      selected: _custom,
                      onTap: () => setState(() => _custom = true),
                    ),
                  ],
                ),
                if (_custom) ...[
                  const SizedBox(height: CalmSpace.s3),
                  TextFormField(
                    key: const Key('counter-custom-target'),
                    controller: _customTarget,
                    autofocus:
                        widget.existing == null ||
                        kTargetPresets.contains(widget.existing!.target),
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
                const SizedBox(height: CalmSpace.s6),
                MergeSemantics(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.autoResetTitle,
                              style: CalmText.body.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              l.autoResetBody,
                              style: CalmText.caption.copyWith(
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _autoReset,
                        onChanged: (v) => setState(() => _autoReset = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: CalmSpace.s6),
                Text(l.fieldColour, style: label),
                const SizedBox(height: CalmSpace.s3),
                Row(
                  children: [
                    for (var i = 0; i < CalmColors.counterSwatches.length; i++)
                      Semantics(
                        button: true,
                        selected: _color == i,
                        label: l.colourLabel(i + 1),
                        child: GestureDetector(
                          onTap: () => setState(() => _color = i),
                          child: SizedBox.square(
                            dimension: kCalmMinTouch,
                            // Selected: a ring with a 3 px gap, as in the design.
                            child: Center(
                              child: Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _color == i
                                        ? c.textPrimary
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: CalmColors.counterSwatches[i],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: CalmSpace.s8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: c.textSecondary,
                          minimumSize: const Size(kCalmMinTouch, 48),
                          textStyle: CalmText.label,
                        ),
                        child: Text(l.actionCancel),
                      ),
                    ),
                    const SizedBox(width: CalmSpace.s3),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        child: Text(l.actionSaveCounter),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.accentSoft : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CalmRadius.sm),
          side: BorderSide(color: selected ? c.accent : c.divider),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(CalmRadius.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kCalmMinTouch,
              minWidth: 56,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s4),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: CalmText.label.copyWith(
                    color: selected ? c.accent : c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
