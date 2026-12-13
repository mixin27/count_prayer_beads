import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Calm BeadString: nine beads centred on the current count. Counted beads
/// are filled, the current bead is larger, beads past the target are hidden.
class BeadString extends StatelessWidget {
  const BeadString({super.key, required this.count, required this.target});

  final int count;

  /// 0 means no target (no beads are hidden).
  final int target;

  static const double _bead = 24;
  static const double _current = 34;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = -4; i <= 4; i++)
          Builder(
            builder: (context) {
              final k = count + i;
              final done = i < 0, current = i == 0 && count > 0;
              final hidden = k < 1 || (target > 0 && k > target);
              final size = i == 0 ? _current : _bead;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s1),
                child: AnimatedOpacity(
                  opacity: hidden ? 0 : 1,
                  duration: reduce ? Duration.zero : CalmDuration.move,
                  child: AnimatedContainer(
                    duration: reduce ? Duration.zero : CalmDuration.move,
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done || current ? c.accent : c.surfaceRaised,
                      border: Border.all(
                        color: done || current ? c.accent : c.divider,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
