import 'dart:convert';

import 'package:count_prayer_beads/features/widgets/domain/widget_snapshot.dart';
import 'package:count_prayer_beads/features/widgets/widget_launch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 17, 9, 30);

  WidgetSnapshot build({
    Map<String, int> days = const {},
    ({String name, int step, int of, String stepLabel, int count, int target})?
    routine,
  }) => buildWidgetSnapshot(
    counterId: 3,
    counterName: 'Morning',
    colorIndex: 2,
    count: 21,
    target: 33,
    rounds: 2,
    days: days,
    now: now,
    routine: routine,
  );

  test('before any count: no streak, no last day, nothing today', () {
    final s = build();
    expect(s.today, 0);
    expect(s.streak, 0);
    expect(s.lastDay, isNull);
    expect(s.day, '2026-12-17');
    expect(s.name, 'Morning');
    expect((s.count, s.target, s.rounds), (21, 33, 2));
  });

  test('today is the total across counters for the current day', () {
    final s = build(days: {'2026-12-16': 40, '2026-12-17': 132});
    expect(s.today, 132);
    expect(s.streak, 2);
    expect(s.lastDay, '2026-12-17');
  });

  test('a run that ended yesterday still counts; an older one does not', () {
    expect(build(days: {'2026-12-15': 5, '2026-12-16': 9}).streak, 2);
    final broken = build(days: {'2026-12-14': 5, '2026-12-15': 9});
    expect(broken.streak, 0);
    expect(broken.lastDay, '2026-12-15');
    expect(broken.today, 0);
  });

  test('a running routine shows its name and the current step', () {
    final s = build(
      routine: (
        name: 'Evening routine',
        step: 2,
        of: 3,
        stepLabel: 'Second',
        count: 12,
        target: 33,
      ),
    );
    expect(s.name, 'Evening routine');
    expect((s.count, s.target, s.rounds), (12, 33, 0));
    expect(s.routine!.step, 2);
    expect(s.counterId, 3);
  });

  test('encodes one versioned JSON object for the native widgets', () {
    final json = jsonDecode(build(days: {'2026-12-17': 4}).encode()) as Map;
    expect(json['v'], WidgetSnapshot.version);
    expect(json['counterId'], 3);
    expect(json['today'], 4);
    expect(json['routine'], isNull);
    expect(json['updatedAt'], now.toUtc().millisecondsSinceEpoch);
  });

  group('widget URIs', () {
    test('read the counter id', () {
      expect(
        counterIdFromWidgetUri(Uri.parse('beads://counter?id=7&homeWidget')),
        7,
      );
    });

    test('ignore anything else', () {
      for (final u in [
        null,
        Uri.parse('beads://counter'),
        Uri.parse('beads://counter?id=x'),
        Uri.parse('beads://history?id=7'),
        Uri.parse('https://counter?id=7'),
      ]) {
        expect(counterIdFromWidgetUri(u), isNull, reason: '$u');
      }
    });
  });
}
