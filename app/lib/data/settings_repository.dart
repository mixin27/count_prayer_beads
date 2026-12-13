import 'database.dart';

/// Reads and writes the key/value `settings` table.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// Values for [keys]; keys with no row are left out.
  Future<Map<String, String>> load(Set<String> keys) async {
    final rows = await (_db.select(
      _db.settings,
    )..where((s) => s.key.isIn(keys))).get();
    return {for (final r in rows) r.key: r.value};
  }

  /// Upsert every entry in one transaction.
  Future<void> save(Map<String, String> values) => _db.batch(
    (b) => b.insertAllOnConflictUpdate(_db.settings, [
      for (final e in values.entries)
        SettingsCompanion.insert(key: e.key, value: e.value),
    ]),
  );
}
