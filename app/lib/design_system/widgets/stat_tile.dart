import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Calm StatTile: a light figure over a small muted label on a raised card.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.background,
  });

  final String value;
  final String label;

  /// Defaults to `surfaceRaised` (for sheets); use `surface` on a page.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Semantics(
      container: true,
      label: '$label $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: CalmSpace.s4,
          vertical: CalmSpace.s3,
        ),
        decoration: BoxDecoration(
          color: background ?? c.surfaceRaised,
          borderRadius: BorderRadius.circular(CalmRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: CalmText.statValue.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: CalmText.caption.copyWith(color: c.textMuted)),
          ],
        ),
      ),
    );
  }
}
