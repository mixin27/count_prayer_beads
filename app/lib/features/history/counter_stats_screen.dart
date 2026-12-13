import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/database.dart';
import '../../data/history_repository.dart';
import '../../data/providers.dart';
import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/history_widgets.dart';
import '../../design_system/widgets/stat_tile.dart';
import '../../l10n/gen/app_localizations.dart';
import '../counters/counters_providers.dart';
import 'domain/day_math.dart';
import 'domain/history_stats.dart';
import 'history_format.dart';
import 'history_providers.dart';

/// One counter's all-time total, best day, streak, last 14 days and sessions.
class CounterStatsScreen extends ConsumerWidget {
  const CounterStatsScreen({super.key, required this.counterId});

  final int counterId;

  static const _barDays = 14;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final counter = ref
        .watch(countersProvider)
        .value
        ?.where((i) => i.counter.id == counterId)
        .firstOrNull
        ?.counter;
    final data = ref.watch(counterHistoryProvider(counterId)).value;
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.counters),
        ),
        title: Text(
          l.backToCounters,
          style: CalmText.body.copyWith(
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: counter == null || data == null
          ? const SizedBox.shrink()
          : _body(context, counter, data, now),
    );
  }

  Widget _body(
    BuildContext context,
    Counter counter,
    HistoryData data,
    DateTime now,
  ) {
    final c = context.calm;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final stats = HistoryStats(data.days, now);
    final since = stats.firstDay ?? dayOf(counter.createdAt);
    final bars = stats.lastDays(_barDays);
    final barsStart = addDays(stats.today, 1 - _barDays);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CalmSpace.s4,
        CalmSpace.s2,
        CalmSpace.s4,
        CalmSpace.s6,
      ),
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      CalmColors.counterSwatches[counter.colorIndex %
                          CalmColors.counterSwatches.length],
                ),
              ),
              const SizedBox(width: CalmSpace.s2),
              Expanded(
                child: Text(
                  counter.name,
                  style: CalmText.title.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CalmSpace.s1),
        Text(
          formatCount(context, stats.allTime),
          style: CalmText.countMd.copyWith(color: c.textPrimary),
        ),
        Text(
          [
            l.statAllTime,
            l.statsSince(DateFormat.MMMMd(locale).format(since)),
            if (counter.target > 0) l.statsTarget(counter.target),
          ].join(' · '),
          style: CalmText.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            for (final (i, (v, label)) in [
              (stats.todayTotal, l.statToday),
              (stats.bestDay, l.statBestDay),
              (stats.streak.current, l.statDayStreak),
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
        Container(
          padding: const EdgeInsets.all(CalmSpace.s4),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(CalmRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(l.lastFourteenDays),
              const SizedBox(height: CalmSpace.s3),
              DayBars(
                values: bars,
                startLabel: DateFormat.MMMd(locale).format(barsStart),
                endLabel: l.dayToday,
                semanticLabel: l.chartLabel(
                  bars.fold(0, (a, b) => a + b),
                  stats.todayTotal,
                ),
              ),
            ],
          ),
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
                  title: formatWhen(context, s.startedAt, now),
                  subtitle: sessionDetail(context, s),
                  value: formatCount(context, s.count),
                ),
            ],
          ),
      ],
    );
  }
}
