import 'dart:convert';

import '../../domain/calendar.dart';
import '../db/app_database.dart';

enum ThemeChoice { system, light, dark, black }

/// Preferences, kept in the encrypted database with everything else.
class SettingsStore {
  const SettingsStore(this._db);

  static const _theme = 'theme';
  static const _currency = 'currency';
  static const _startDay = 'monthStartDay';

  final AppDatabase _db;

  Stream<ThemeChoice> watchTheme() => _watch(
    _theme,
  ).map((value) => ThemeChoice.values.asNameMap()[value] ?? ThemeChoice.system);

  Future<void> setTheme(ThemeChoice choice) => _write(_theme, choice.name);

  /// Null until the user has chosen one.
  Stream<String?> watchCurrency() =>
      _watch(_currency).map((value) => value as String?);

  Future<void> setCurrency(String code) => _write(_currency, code);

  Stream<StartDay> watchStartDay() => _watch(_startDay).map(
    (value) => value is int ? StartDay.fromStored(value) : const StartDay(1),
  );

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
