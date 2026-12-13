import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// Calm StreakBadge: a soft accent pill with a dot, and a muted note beside.
class StreakBadge extends StatelessWidget {
  const StreakBadge({super.key, required this.label, this.note});

  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Row(
      children: [
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s3),
          decoration: BoxDecoration(
            color: c.accentSoft,
            borderRadius: BorderRadius.circular(CalmRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: CalmSpace.s2),
              Text(
                label,
                style: CalmText.label.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (note != null) ...[
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              note!,
              style: CalmText.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}

/// A small bold section heading.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: CalmText.label.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Calm HistoryCalendar: one month, Monday first, each day a dot shaded by
/// its total. Today has a ring; days after today are faded.
class HistoryCalendar extends StatelessWidget {
  const HistoryCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.totalOn,
    required this.dayLabel,
  });

  /// Any day in the month to show (UTC date).
  final DateTime month;
  final DateTime today;
  final int Function(DateTime utcDay) totalOn;

  /// Spoken label for a day.
  final String Function(DateTime utcDay, int total) dayLabel;

  static const double _dot = 32;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final locale = Localizations.localeOf(context).toString();
    final first = DateTime.utc(month.year, month.month);
    final daysInMonth = DateTime.utc(month.year, month.month + 1, 0).day;
    final lead = first.weekday - 1;
    var max = 0;
    for (var i = 0; i < daysInMonth; i++) {
      final t = totalOn(DateTime.utc(first.year, first.month, 1 + i));
      if (t > max) max = t;
    }

    Color shade(int level) => switch (level) {
      0 => c.surfaceRaised,
      1 => c.accentSoft,
      2 => Color.lerp(c.bg, c.accent, 0.55)!,
      _ => c.accent,
    };

    final weekdays = DateFormat('EEEEE', locale);
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        ExcludeSemantics(
          child: SizedBox(
            height: _dot,
            child: Center(
              child: Text(
                // 2024-01-01 was a Monday.
                weekdays.format(DateTime.utc(2024, 1, 1 + i)),
                style: CalmText.caption.copyWith(
                  color: c.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox(height: _dot),
      for (var i = 0; i < daysInMonth; i++)
        () {
          final day = DateTime.utc(first.year, first.month, 1 + i);
          final total = totalOn(day);
          final future = day.isAfter(today);
          final isToday = day == today;
          final dot = Container(
            width: _dot,
            height: _dot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: shade(heatLevel(total, max)),
            ),
          );
          return Semantics(
            label: future ? null : dayLabel(day, total),
            excludeSemantics: true,
            child: SizedBox(
              height: _dot + CalmSpace.s2,
              child: Center(
                child: future
                    ? Opacity(opacity: 0.4, child: dot)
                    : isToday
                    ? Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: c.textPrimary, width: 2),
                        ),
                        child: SizedBox(
                          width: _dot - 4,
                          height: _dot - 4,
                          child: dot,
                        ),
                      )
                    : dot,
              ),
            ),
          );
        }(),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final row = cells.sublist(i, i + 7 > cells.length ? cells.length : i + 7);
      rows.add(
        Row(
          children: [
            for (var j = 0; j < 7; j++)
              Expanded(child: j < row.length ? row[j] : const SizedBox()),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

/// Heatmap shade of a day: 0 none, 1 light, 2 medium, 3 full, relative to
/// the busiest day shown.
int heatLevel(int total, int max) {
  if (total <= 0 || max <= 0) return 0;
  final r = total / max;
  if (r > 2 / 3) return 3;
  if (r > 1 / 3) return 2;
  return 1;
}

/// Calm DayBars: a bar per day, today in the accent. [values] oldest first.
class DayBars extends StatelessWidget {
  const DayBars({
    super.key,
    required this.values,
    required this.startLabel,
    required this.endLabel,
    required this.semanticLabel,
  });

  final List<int> values;
  final String startLabel;
  final String endLabel;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    final max = values.fold(0, (a, b) => a > b ? a : b);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: FractionallySizedBox(
                      // A sliver for empty days, so the row keeps its rhythm.
                      heightFactor: max == 0
                          ? 0.03
                          : (values[i] / max).clamp(0.03, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: i == values.length - 1
                              ? c.accent
                              : c.surfaceRaised,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: CalmSpace.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                startLabel,
                style: CalmText.caption.copyWith(
                  color: c.textMuted,
                  fontSize: 11,
                ),
              ),
              Text(
                endLabel,
                style: CalmText.caption.copyWith(
                  color: c.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rows on one rounded surface, separated by hairlines.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children, this.color});

  final List<Widget> children;

  /// Row colour; defaults to `surface`. Use `surfaceRaised` on sheets.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CalmRadius.md),
      child: ColoredBox(
        color: c.divider,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 1),
              ColoredBox(color: color ?? c.surface, child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// A two-line row with a figure at the end, as in History's session list.
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    this.valueColor,
  });

  final String title;
  final String subtitle;
  final String value;

  /// Defaults to `textPrimary`.
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Semantics(
      container: true,
      label: '$title, $subtitle, $value',
      excludeSemantics: true,
      child: ConstrainedBox(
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CalmText.body.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CalmText.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: CalmSpace.s3),
              Text(
                value,
                style: CalmText.title.copyWith(
                  color: valueColor ?? c.textPrimary,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Calm EmptyState: a row of beads with one lit, a title, a line and an
/// optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.action,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    Widget bead(double size, Color color) => Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: CalmSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                bead(16, c.divider),
                bead(16, c.divider),
                bead(24, c.accent),
                bead(16, c.divider),
                bead(16, c.divider),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: CalmText.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: CalmSpace.s3),
          Text(
            body,
            textAlign: TextAlign.center,
            style: CalmText.body.copyWith(color: c.textSecondary),
          ),
          if (action != null) ...[const SizedBox(height: 22), action!],
        ],
      ),
    );
  }
}
