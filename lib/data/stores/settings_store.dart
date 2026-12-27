import 'dart:convert';

import '../db/app_database.dart';

enum ThemeChoice { system, light, dark, black }

/// Preferences, kept in the encrypted database with everything else.
class SettingsStore {
  const SettingsStore(this._db);

  static const _theme = 'theme';

  final AppDatabase _db;

  Stream<ThemeChoice> watchTheme() => _watch(
    _theme,
  ).map((value) => ThemeChoice.values.asNameMap()[value] ?? ThemeChoice.system);

  Future<void> setTheme(ThemeChoice choice) => _write(_theme, choice.name);

  Stream<Object?> _watch(String key) =>
      (_db.select(_db.settings)..where((row) => row.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : jsonDecode(row.value))
          .distinct();

  Future<void> _write(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: jsonEncode(value)),
      );
}
