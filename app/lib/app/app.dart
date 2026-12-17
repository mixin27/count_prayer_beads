import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/theme.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/settings_providers.dart';
import '../features/widgets/widget_launch.dart';
import '../features/widgets/widget_sync.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

class CountPrayerBeadsApp extends ConsumerStatefulWidget {
  const CountPrayerBeadsApp({super.key});

  @override
  ConsumerState<CountPrayerBeadsApp> createState() =>
      _CountPrayerBeadsAppState();
}

class _CountPrayerBeadsAppState extends ConsumerState<CountPrayerBeadsApp> {
  late final GoRouter _router = buildRouter(
    onboarded: ref.read(settingsProvider).onboarded,
  );

  StreamSubscription<Uri?>? _widgetClicks;

  @override
  void initState() {
    super.initState();
    final source = ref.read(widgetLaunchSourceProvider);
    unawaited(source.initial().then(_openFromWidget));
    _widgetClicks = source.clicks.listen(_openFromWidget);
  }

  Future<void> _openFromWidget(Uri? uri) =>
      openFromWidget(ref, uri, showCounter: () => _router.go(Routes.counter));

  @override
  void dispose() {
    unawaited(_widgetClicks?.cancel());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    // Keeps the home-screen widgets in step while the app runs.
    ref.watch(widgetSyncProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildCalmTheme(Brightness.light),
      darkTheme: buildCalmTheme(Brightness.dark),
      themeMode: switch (theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.dark => ThemeMode.dark,
        ThemeChoice.light => ThemeMode.light,
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
