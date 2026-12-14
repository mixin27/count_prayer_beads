import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Calm TargetChip: a selectable target preset (33, 99, 100, 108, Custom).
class TargetChip extends StatelessWidget {
  const TargetChip({
    super.key,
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
