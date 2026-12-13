import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Full-width pill tabs ("Counters | Routines"): the chosen tab is a raised
/// surface pill inside a sunken track.
class SegmentTabs extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(CalmRadius.full),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                inMutuallyExclusiveGroup: true,
                button: true,
                excludeSemantics: true,
                label: labels[i],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  // 38 visible + the track's padding clears the 44-pt target.
                  child: AnimatedContainer(
                    duration: reduce ? Duration.zero : CalmDuration.move,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selected ? c.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(CalmRadius.full),
                    ),
                    child: Text(
                      labels[i],
                      style: CalmText.label.copyWith(
                        color: i == selected ? c.textPrimary : c.textSecondary,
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
