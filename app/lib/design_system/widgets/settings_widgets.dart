import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Small uppercase heading above a group of settings rows.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: CalmSpace.s4, bottom: CalmSpace.s2),
        child: Text(
          text.toUpperCase(),
          style: CalmText.caption.copyWith(
            color: context.calm.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

/// A settings row: title, optional subtitle and a control at the end.
/// With [onTap] the whole row is one button.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CalmSpace.s4,
          vertical: CalmSpace.s2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: CalmText.body.copyWith(color: c.textPrimary),
                  ),
                  if (subtitle case final s?) ...[
                    const SizedBox(height: 2),
                    Text(
                      s,
                      style: CalmText.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing case final t?) ...[
              const SizedBox(width: CalmSpace.s3),
              t,
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return MergeSemantics(
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// Calm segmented control: pill options, the chosen one filled with accent.
class CalmSegmented<T> extends StatelessWidget {
  const CalmSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(CalmRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (v, label) in options)
            Semantics(
              button: true,
              inMutuallyExclusiveGroup: true,
              selected: v == value,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(v),
                // 28-pt pills inside a 44-pt hit area.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: kCalmMinTouch),
                  child: Center(
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : CalmDuration.move,
                      height: 28,
                      padding: const EdgeInsets.symmetric(
                        horizontal: CalmSpace.s3,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: v == value ? c.accent : null,
                        borderRadius: BorderRadius.circular(CalmRadius.full),
                      ),
                      child: Text(
                        label,
                        style: CalmText.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: v == value ? c.onAccent : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Calm switch: a 48 × 28 track with a sliding knob.
class CalmSwitch extends StatelessWidget {
  const CalmSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : CalmDuration.move;
    return Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: SizedBox(
          width: kCalmMinTouch + CalmSpace.s1,
          height: kCalmMinTouch,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? c.accent : c.surfaceRaised,
                borderRadius: BorderRadius.circular(CalmRadius.full),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: Curves.easeOut,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? c.onAccent : c.textMuted,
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
