import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../data/history_repository.dart';
import '../../data/providers.dart';
import '../counter/counter_controller.dart';
import '../history/history_providers.dart';
import '../settings/settings_providers.dart';
import 'domain/widget_snapshot.dart';

/// App Group shared with the iOS widget extension. Android ignores it.
const kWidgetAppGroup = 'group.dev.mixin27.beads';

/// Names the native widgets are registered under.
const kIosWidgetKind = 'BeadsWidget';
const kAndroidWidgetReceiver = 'dev.mixin27.beads.widget.BeadsWidgetReceiver';

/// At most one push per this interval while counting; the last change is
/// always pushed when it ends.
const kWidgetPushInterval = Duration(seconds: 2);

/// Writes a snapshot to the platform's shared storage and asks the widgets
/// to redraw. Overridden in tests.
abstract interface class WidgetPublisher {
  Future<void> publish(String json);
}

class HomeWidgetPublisher implements WidgetPublisher {
  const HomeWidgetPublisher();

  @override
  Future<void> publish(String json) async {
    try {
      await HomeWidget.saveWidgetData<String>(WidgetSnapshot.storageKey, json);
      await HomeWidget.updateWidget(
        iOSName: kIosWidgetKind,
        qualifiedAndroidName: kAndroidWidgetReceiver,
      );
    } on MissingPluginException {
      // No widget support on this platform (desktop, tests).
    } on PlatformException catch (e, st) {
      // A widget that can't update must never affect counting.
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: st, library: 'widgets'),
      );
    }
  }
}

final widgetPublisherProvider = Provider<WidgetPublisher>(
  (ref) => const HomeWidgetPublisher(),
);

/// Keeps the widgets in step with the active counter and History. The
/// database stays the source of truth; widgets only mirror it.
///
/// Starts once onboarding is done, so it never creates the first counter
/// itself. Kept alive by the app root.
final widgetSyncProvider = Provider<WidgetSync?>((ref) {
  final onboarded = ref.watch(settingsProvider.select((s) => s.onboarded));
  if (!onboarded) return null;
  final sync = WidgetSync(
    publisher: ref.watch(widgetPublisherProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(sync.dispose);

  ref.listen(counterControllerProvider, (_, next) {
    final v = next.value;
    if (v != null) sync.counter = v;
  }, fireImmediately: true);
  ref.listen(historyProvider, (_, next) {
    final h = next.value;
    if (h != null) sync.history = h;
  }, fireImmediately: true);

  final lifecycle = AppLifecycleListener(
    onHide: sync.pushNow,
    onDetach: sync.pushNow,
  );
  ref.onDispose(lifecycle.dispose);
  return sync;
});

class WidgetSync {
  WidgetSync({required this.publisher, required this.clock});

  final WidgetPublisher publisher;
  final DateTime Function() clock;

  CounterView? _counter;
  HistoryData? _history;
  String? _published;
  DateTime? _lastPush;
  Timer? _timer;
  bool _disposed = false;

  set counter(CounterView v) {
    _counter = v;
    _schedule();
  }

  set history(HistoryData v) {
    _history = v;
    _schedule();
  }

  /// The snapshot for the current state, or null until both are known.
  WidgetSnapshot? get snapshot {
    final c = _counter, h = _history;
    if (c == null || h == null) return null;
    final r = c.routine;
    return buildWidgetSnapshot(
      counterId: c.counterId,
      counterName: c.name,
      colorIndex: c.colorIndex,
      count: c.tally.count,
      target: c.tally.target,
      rounds: c.tally.rounds,
      days: h.days,
      now: clock(),
      routine: r == null
          ? null
          : (
              name: r.name,
              step: r.step + 1,
              of: r.steps.length,
              stepLabel: r.current.label,
              count: r.count,
              target: r.current.target,
            ),
    );
  }

  void _schedule() {
    if (_disposed || _timer != null) return;
    final last = _lastPush;
    final wait = last == null
        ? Duration.zero
        : kWidgetPushInterval - clock().difference(last);
    if (wait <= Duration.zero) {
      pushNow();
    } else {
      _timer = Timer(wait, pushNow);
    }
  }

  /// Push the latest state now, if it changed.
  void pushNow() {
    _timer?.cancel();
    _timer = null;
    if (_disposed) return;
    final s = snapshot;
    if (s == null) return;
    // updatedAt changes on every build; compare the rest.
    final key = (s.toJson()..remove('updatedAt')).toString();
    if (key == _published) return;
    _published = key;
    _lastPush = clock();
    unawaited(publisher.publish(s.encode()));
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }
}
