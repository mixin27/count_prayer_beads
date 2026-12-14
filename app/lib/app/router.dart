import 'package:go_router/go_router.dart';

import '../features/counter/counter_screen.dart';
import '../features/counters/counters_screen.dart';
import '../features/history/counter_stats_screen.dart';
import '../features/history/history_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/archived_counters_screen.dart';
import '../features/settings/settings_screen.dart';
import 'shell.dart';

/// Routes. The counter is a full-screen focus view (no bottom nav);
/// Counters, History and Settings live in a shell with the bottom nav.
/// See docs/architecture.md#navigation.
abstract final class Routes {
  static const counter = '/';
  static const counters = '/counters';
  static const history = '/history';
  static const settings = '/settings';
  static const archivedCounters = '/settings/archived';
  static const onboarding = '/onboarding';
  static String counterStats(int id) => '/counters/$id';
}

/// Opens on onboarding until it has been finished or skipped.
GoRouter buildRouter({required bool onboarded}) => GoRouter(
  initialLocation: onboarded ? Routes.counter : Routes.onboarding,
  routes: [
    GoRoute(path: Routes.counter, builder: (_, _) => const CounterScreen()),
    GoRoute(
      path: Routes.onboarding,
      builder: (_, _) => const OnboardingScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.counters,
              builder: (_, _) => const CountersScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => CounterStatsScreen(
                    counterId: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.history,
              builder: (_, _) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (_, _) => const SettingsScreen(),
              routes: [
                GoRoute(
                  path: 'archived',
                  builder: (_, _) => const ArchivedCountersScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
