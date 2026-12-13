import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/history_repository.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../design_system/widgets/stat_tile.dart';
import '../../l10n/gen/app_localizations.dart';
import 'domain/history_stats.dart';
import 'history_format.dart';
import 'history_providers.dart';

/// History tab: streak, totals, a month heatmap and recent sessions.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Months back from the current one.
  int _monthsBack = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(historyProvider).value;
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle), centerTitle: false),
      body: switch (data) {
        null => const SizedBox.shrink(),
        final d when d.isEmpty => Center(
          child: EmptyState(
            title: l.historyEmptyTitle,
            body: l.historyEmptyBody,
            action: FilledButton(
              onPressed: () => context.go(Routes.counter),
              child: Text(l.actionStartCounting),
            ),
          ),
        ),
        final d => _body(context, d, now),
      },
    );
  }

  Widget _body(BuildContext context, HistoryData data, DateTime now) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final stats = HistoryStats(data.days, now);
    final streak = stats.streak;
    final today = stats.today;
    final month = DateTime.utc(today.year, today.month - _monthsBack);
    final first = stats.firstDay ?? today;
    final canGoBack =
        month.year > first.year ||
        (month.year == first.year && month.month > first.month);
    final locale = Localizations.localeOf(context).toString();
    final monthName =
        (month.year == today.year
                ? DateFormat.MMMM(locale)
                : DateFormat.yMMMM(locale))
            .format(month);
    final dayFormat = DateFormat.MMMMd(locale);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CalmSpace.s4,
        CalmSpace.s2,
        CalmSpace.s4,
        CalmSpace.s6,
      ),
      children: [
        StreakBadge(
          label: streak.current > 0
              ? l.historyStreak(streak.current)
              : l.historyStartAgain,
          note: streak.best > 0 ? l.historyBest(streak.best) : null,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            for (final (i, (v, label)) in [
              (stats.todayTotal, l.statToday),
              (stats.thisWeek, l.statThisWeek),
              (stats.allTime, l.statAllTime),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: CalmSpace.s3),
              Expanded(
                child: StatTile(
                  value: formatStat(context, v),
                  label: label,
                  background: c.surface,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        SectionLabel(
          monthName,
          // Arrows only once there is another month to see.
          trailing: !canGoBack && _monthsBack == 0
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: const Key('month-back'),
                      tooltip: l.previousMonth,
                      onPressed: canGoBack
                          ? () => setState(() => _monthsBack++)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      key: const Key('month-forward'),
                      tooltip: l.nextMonth,
                      onPressed: _monthsBack > 0
                          ? () => setState(() => _monthsBack--)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: CalmSpace.s2),
        HistoryCalendar(
          month: month,
          today: today,
          totalOn: stats.totalOn,
          dayLabel: (d, total) =>
              l.calendarDayLabel(dayFormat.format(d), total),
        ),
        const SizedBox(height: 20),
        SectionLabel(l.historySessions),
        const SizedBox(height: CalmSpace.s2),
        if (data.sessions.isEmpty)
          Text(
            l.noSessionsYet,
            style: CalmText.body.copyWith(color: c.textSecondary),
          )
        else
          RowGroup(
            children: [
              for (final s in data.sessions)
                ValueRow(
                  title: s.counterName ?? l.removedCounter,
                  subtitle:
                      '${formatWhen(context, s.startedAt, now)} · '
                      '${sessionDetail(context, s)}',
                  value: formatCount(context, s.count),
                ),
            ],
          ),
      ],
    );
  }
}
