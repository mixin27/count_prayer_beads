import 'dart:async';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../counter/counter_controller.dart';
import '../settings/settings_providers.dart';

/// Widgets open `beads://counter?id=<counterId>&homeWidget`.
const kWidgetScheme = 'beads';

/// The counter a widget tap asks for, or null for any other URI.
int? counterIdFromWidgetUri(Uri? uri) {
  if (uri == null || uri.scheme != kWidgetScheme || uri.host != 'counter') {
    return null;
  }
  return int.tryParse(uri.queryParameters['id'] ?? '');
}

/// Where widget taps come from. Overridden in tests.
abstract interface class WidgetLaunchSource {
  /// The URI the app was cold-started with, if it was a widget tap.
  Future<Uri?> initial();

  /// Widget taps while the app is running.
  Stream<Uri?> get clicks;
}

class HomeWidgetLaunchSource implements WidgetLaunchSource {
  const HomeWidgetLaunchSource();

  @override
  Future<Uri?> initial() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<Uri?> get clicks => HomeWidget.widgetClicked.handleError(
    (Object _) {},
    test: (e) => e is MissingPluginException,
  );
}

final widgetLaunchSourceProvider = Provider<WidgetLaunchSource>(
  (ref) => const HomeWidgetLaunchSource(),
);

/// Opens the counter a widget was showing. The widget shows the active
/// counter, so usually this only brings the counter screen up; if another
/// counter is active by now (and no routine runs), it switches to it, saving
/// any open session as the switcher does.
Future<void> openFromWidget(
  WidgetRef ref,
  Uri? uri, {
  required void Function() showCounter,
}) async {
  final id = counterIdFromWidgetUri(uri);
  if (id == null || !ref.read(settingsProvider).onboarded) return;
  final v = await ref.read(counterControllerProvider.future);
  if (v.routine == null && v.counterId != id) {
    await ref.read(counterControllerProvider.notifier).switchTo(id);
  }
  showCounter();
}
