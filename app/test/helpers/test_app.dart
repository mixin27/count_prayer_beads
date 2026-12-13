import 'package:count_prayer_beads/app/app.dart';
import 'package:count_prayer_beads/data/database.dart';
import 'package:count_prayer_beads/data/providers.dart';
import 'package:count_prayer_beads/design_system/haptics.dart';
import 'package:count_prayer_beads/design_system/haptics_provider.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

AppDatabase memoryDb() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// The app on an in-memory database, haptics off, optional fixed [clock].
ProviderScope testApp(AppDatabase db, {DateTime Function()? clock}) =>
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        if (clock != null) clockProvider.overrideWithValue(clock),
        hapticsProvider.overrideWithValue(
          const CalmHaptics(HapticStrength.off),
        ),
      ],
      child: const CountPrayerBeadsApp(),
    );
