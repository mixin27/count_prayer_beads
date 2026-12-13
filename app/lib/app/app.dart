import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

class CountPrayerBeadsApp extends StatefulWidget {
  const CountPrayerBeadsApp({super.key});

  @override
  State<CountPrayerBeadsApp> createState() => _CountPrayerBeadsAppState();
}

class _CountPrayerBeadsAppState extends State<CountPrayerBeadsApp> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildCalmTheme(Brightness.light),
      darkTheme: buildCalmTheme(Brightness.dark),
      // Dark first. A theme setting (system / dark / light) comes with Settings.
      themeMode: ThemeMode.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
