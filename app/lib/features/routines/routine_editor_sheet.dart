import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/routine_repository.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counters/counter_editor_sheet.dart' show kMaxTarget;
import 'domain/routine_run.dart';

/// What the routine editor closed with.
sealed class RoutineEditorResult {
  const RoutineEditorResult();
}

/// Save the routine (and start it when [start] is true).
class RoutineSaved extends RoutineEditorResult {
  const RoutineSaved(this.draft, {this.start = false});

  final RoutineDraft draft;
  final bool start;
}

/// Delete the routine being edited.
class RoutineDeleted extends RoutineEditorResult {
  const RoutineDeleted();
}

/// Target of a new step.
const kDefaultStepTarget = 33;

/// "New routine" / "Edit routine" sheet. Returns null when cancelled.
Future<RoutineEditorResult?> showRoutineEditor(
  BuildContext context, {
  RoutineWithSteps? existing,
}) {
  return showModalBottomSheet<RoutineEditorResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _RoutineEditor(existing: existing),
  );
}

class _StepFields {
  _StepFields(String label, int target)
    : label = TextEditingController(text: label),
      target = TextEditingController(text: '$target');

  final TextEditingController label;
  final TextEditingController target;
  final Key key = UniqueKey();

  void dispose() {
    label.dispose();
    target.dispose();
  }
}

class _RoutineEditor extends StatefulWidget {
  const _RoutineEditor({this.existing});

  final RoutineWithSteps? existing;

  @override
  State<_RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends State<_RoutineEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  List<_StepFields>? _steps;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Default labels need the localizations, so start here, once.
    final l = AppLocalizations.of(context);
    _steps ??= [
      for (final s
          in widget.existing?.steps ??
              [
                RoutineStepDef(
                  label: l.stepDefault(1),
                  target: kDefaultStepTarget,
                ),
                RoutineStepDef(
                  label: l.stepDefault(2),
                  target: kDefaultStepTarget,
                ),
              ])
        _StepFields(s.label, s.target),
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    for (final s in _steps ?? const <_StepFields>[]) {
      s.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    final steps = _steps!;
    if (steps.length >= kMaxRoutineSteps) return;
    final l = AppLocalizations.of(context);
    setState(
      () => steps.add(
        _StepFields(l.stepDefault(steps.length + 1), kDefaultStepTarget),
      ),
    );
  }

  void _removeStep(int i) {
    final steps = _steps!;
    if (steps.length <= 1) return;
    setState(() => steps.removeAt(i).dispose());
  }

  void _save({bool start = false}) {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      RoutineSaved(
        RoutineDraft(
          name: _name.text.trim(),
          steps: [
            for (final s in _steps!)
              RoutineStepDef(
                label: s.label.text.trim(),
                // Digits only; empty or out of range snaps to 1..max.
                target: (int.tryParse(s.target.text) ?? 1).clamp(1, kMaxTarget),
              ),
          ],
        ),
        start: start,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final label = CalmText.label.copyWith(color: c.textSecondary);
    final steps = _steps!;
    final editing = widget.existing != null;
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
                  editing ? l.editRoutine : l.newRoutine,
                  style: CalmText.title.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: CalmSpace.s6),
                Text(l.fieldRoutineName, style: label),
                const SizedBox(height: CalmSpace.s2),
                TextFormField(
                  key: const Key('routine-name'),
                  controller: _name,
                  autofocus: !editing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: kMaxRoutineText,
                  style: CalmText.body.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    hintText: l.fieldRoutineNameHint,
                    counterText: '',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l.fieldNameRequired
                      : null,
                ),
                const SizedBox(height: CalmSpace.s6),
                Text(l.fieldSteps, style: label),
                const SizedBox(height: CalmSpace.s2),
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    key: steps[i].key,
                    padding: const EdgeInsets.only(bottom: CalmSpace.s2),
                    child: _StepRow(
                      index: i,
                      fields: steps[i],
                      onRemove: steps.length > 1 ? () => _removeStep(i) : null,
                    ),
                  ),
                if (steps.length < kMaxRoutineSteps)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const Key('routine-add-step'),
                      onPressed: _addStep,
                      style: TextButton.styleFrom(
                        foregroundColor: c.accent,
                        minimumSize: const Size(kCalmMinTouch, kCalmMinTouch),
                        textStyle: CalmText.label,
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l.actionAddStep),
                    ),
                  ),
                const SizedBox(height: CalmSpace.s6),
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
                        key: const Key('routine-save'),
                        onPressed: _save,
                        child: Text(l.actionSaveRoutine),
                      ),
                    ),
                  ],
                ),
                if (editing) ...[
                  const SizedBox(height: CalmSpace.s3),
                  FilledButton.tonal(
                    key: const Key('routine-start'),
                    onPressed: () => _save(start: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accentSoft,
                      foregroundColor: c.accent,
                      minimumSize: const Size(kCalmMinTouch, 48),
                      textStyle: CalmText.label,
                    ),
                    child: Text(l.actionStartRoutine),
                  ),
                  const SizedBox(height: CalmSpace.s2),
                  TextButton(
                    key: const Key('routine-delete'),
                    onPressed: () =>
                        Navigator.pop(context, const RoutineDeleted()),
                    style: TextButton.styleFrom(
                      foregroundColor: c.danger,
                      minimumSize: const Size(kCalmMinTouch, 48),
                      textStyle: CalmText.label,
                    ),
                    child: Text(l.actionDeleteRoutine),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "1  [Breathe      ] [33] 🗑"
class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.fields, this.onRemove});

  final int index;
  final _StepFields fields;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final n = index + 1;
    final text = CalmText.body.copyWith(color: c.textPrimary);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: CalmSpace.s4,
          height: 48,
          child: Center(
            child: Text(
              '$n',
              style: CalmText.caption.copyWith(color: c.textMuted),
            ),
          ),
        ),
        const SizedBox(width: CalmSpace.s2),
        Expanded(
          child: TextFormField(
            key: Key('step-label-$index'),
            controller: fields.label,
            maxLength: kMaxRoutineText,
            textCapitalization: TextCapitalization.sentences,
            style: text,
            decoration: InputDecoration(
              counterText: '',
              hintText: l.stepNameLabel(n),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l.fieldNameRequired : null,
          ),
        ),
        const SizedBox(width: CalmSpace.s2),
        SizedBox(
          width: 80,
          child: Semantics(
            label: l.stepTargetLabel(n),
            child: TextFormField(
              key: Key('step-target-$index'),
              controller: fields.target,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter('$kMaxTarget'.length),
              ],
              style: text,
            ),
          ),
        ),
        IconButton(
          tooltip: l.stepRemoveLabel(n),
          onPressed: onRemove,
          icon: Icon(
            Icons.delete_outline,
            color: onRemove == null ? c.divider : c.textMuted,
          ),
        ),
      ],
    );
  }
}
