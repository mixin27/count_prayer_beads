import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Calm CounterCard: colour dot, name and detail line, current count, and an
/// optional trailing action. The whole card is one tap target.
class CounterCard extends StatelessWidget {
  const CounterCard({
    super.key,
    required this.name,
    required this.detail,
    required this.count,
    required this.color,
    this.highlight,
    this.onTap,
    this.trailing,
    this.background,
  });

  final String name;

  /// e.g. "Target 33 · ".
  final String detail;

  /// Accent part appended to [detail], e.g. "Active".
  final String? highlight;
  final int count;
  final Color color;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Card colour; defaults to `surface`. Use `surfaceRaised` on sheets.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Material(
      color: background ?? c.surface,
      borderRadius: BorderRadius.circular(CalmRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(CalmRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.only(
              left: CalmSpace.s4,
              right: CalmSpace.s2,
            ),
            child: Row(
              children: [
                // One spoken label for the tappable part; the trailing
                // action keeps its own.
                Expanded(
                  child: Semantics(
                    button: onTap != null,
                    label: '$name, $detail${highlight ?? ''}, $count',
                    excludeSemantics: true,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: CalmSpace.s3),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CalmText.body.copyWith(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  text: detail,
                                  children: [
                                    if (highlight != null)
                                      TextSpan(
                                        text: highlight,
                                        style: TextStyle(color: c.accent),
                                      ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CalmText.caption.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: CalmSpace.s3),
                        Text(
                          '$count',
                          style: CalmText.statValue.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (trailing != null)
                  trailing!
                else
                  const SizedBox(width: CalmSpace.s2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
