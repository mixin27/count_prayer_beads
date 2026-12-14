import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/settings_repository.dart';
import '../../design_system/haptics.dart';
import 'domain/app_settings.dart';

/// Settings read before the first frame (see `main`), so the saved theme
/// shows from the start. Defaults when not overridden, as in tests.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Load saved settings from [db]. A database that already has counters
/// (from a build before onboarding existed) counts as onboarded.
Future<AppSettings> loadSettings(AppDatabase db) async {
  final s = AppSettings.fromMap(
    await SettingsRepository(db).load(AppSettings.keys),
  );
  if (s.onboarded) return s;
  final any = await (db.select(db.counters)..limit(1)).getSingleOrNull();
  return any == null ? s : s.copyWith(onboarded: true);
}

/// The current settings. Each change is shown at once and saved in order.
class SettingsController extends Notifier<AppSettings> {
  Future<void> _pending = Future.value();

  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  void update(AppSettings Function(AppSettings s) change) {
    final next = change(state);
    if (next == state) return;
    state = next;
    final repo = ref.read(settingsRepositoryProvider);
    _pending = _pending.then((_) => repo.save(next.toMap()));
  }

  /// Completes when every change so far is saved.
  Future<void> flush() => _pending;
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Haptics at the user's chosen strength.
final hapticsProvider = Provider<CalmHaptics>(
  (ref) => CalmHaptics(ref.watch(settingsProvider.select((s) => s.haptics))),
);
