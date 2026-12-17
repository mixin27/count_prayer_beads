import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/providers.dart';
import 'features/settings/settings_providers.dart';
import 'features/widgets/widget_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Shared storage the iOS widget extension reads (ignored on Android).
  await HomeWidget.setAppGroupId(kWidgetAppGroup);
  final db = AppDatabase();
  // Read settings first so the saved theme shows from the first frame.
  final settings = await loadSettings(db);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const CountPrayerBeadsApp(),
    ),
  );
}
