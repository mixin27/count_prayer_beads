import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'router.dart';

/// Bottom navigation: Count · Counters · History · Settings.
/// "Count" leaves the shell and returns to the full-screen counter, and so
/// does the system back gesture (the shell replaces the counter, so without
/// this, back on Android would close the app). Pages inside a tab, such as
/// counter stats, pop first: their navigator handles back before the shell.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.counter);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          // Index 0 is "Count", which is not a shell branch.
          selectedIndex: shell.currentIndex + 1,
          onDestinationSelected: (i) {
            if (i == 0) {
              context.go(Routes.counter);
            } else {
              shell.goBranch(
                i - 1,
                initialLocation: i - 1 == shell.currentIndex,
              );
            }
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.radio_button_checked),
              label: l.navCount,
            ),
            NavigationDestination(
              icon: const Icon(Icons.format_list_bulleted),
              label: l.navCounters,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined),
              label: l.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              label: l.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
