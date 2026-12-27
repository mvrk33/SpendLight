import 'dart:convert';

import '../../domain/calendar.dart';
import '../../domain/reminder_plan.dart';
import '../db/app_database.dart';

enum ThemeChoice { system, light, dark, black }

/// Preferences, kept in the encrypted database with everything else.
class SettingsStore {
  const SettingsStore(this._db);

  static const _theme = 'theme';
  static const _currency = 'currency';
  static const _monthStarts = 'monthStarts';
  static const _hideAmounts = 'hideAmounts';
  static const _setUp = 'setUp';
  static const _checkDeclined = 'checkDeclined';
  static const _entryDraft = 'entryDraft';
  static const _reminders = 'reminders';
  static const _insightTables = 'insightTables';

  final AppDatabase _db;

  Stream<ThemeChoice> watchTheme() => _watch(
    _theme,
  ).map((value) => ThemeChoice.values.asNameMap()[value] ?? ThemeChoice.system);

  Future<ThemeChoice> theme() async =>
      ThemeChoice.values.asNameMap()[await _read(_theme)] ?? ThemeChoice.system;

  Future<void> setTheme(ThemeChoice choice) => _write(_theme, choice.name);

  /// Null until the user has chosen one.
  Stream<String?> watchCurrency() =>
      _watch(_currency).map((value) => value as String?);

  Future<String?> currency() async => await _read(_currency) as String?;

  Future<void> setCurrency(String code) => _write(_currency, code);

  Stream<MonthCalendar> watchCalendar() =>
      _watch(_monthStarts).map(MonthCalendar.fromStored);

  /// Asked for directly. A provider only loads while a visible page uses it.
  Future<MonthCalendar> calendar() async =>
      MonthCalendar.fromStored(await _read(_monthStarts));

  Future<void> setCalendar(MonthCalendar calendar) =>
      _write(_monthStarts, calendar.toStored());

  Stream<bool> watchHideAmounts() =>
      _watch(_hideAmounts).map((value) => value == true);

  Future<void> setHideAmounts(bool hide) => _write(_hideAmounts, hide);

  /// Null until the user has decided about reminders.
  Stream<ReminderSettings?> watchReminders() => _watch(
    _reminders,
  ).map((value) => value == null ? null : ReminderSettings.fromStored(value));

  Future<void> setReminders(ReminderSettings settings) =>
      _write(_reminders, settings.toStored());

  /// Whether Insights shows tables instead of charts.
  Stream<bool> watchInsightTables() =>
      _watch(_insightTables).map((value) => value == true);

  Future<void> setInsightTables(bool tables) => _write(_insightTables, tables);

  Future<bool> isSetUp() async => await _read(_setUp) == true;

  Future<void> markSetUp() => _write(_setUp, true);

  /// An expense that was being typed when the app went away. Null clears it.
  Future<void> setEntryDraft(Map<String, Object?>? draft) =>
      _write(_entryDraft, draft);

  /// Reads the draft and forgets it, so it is offered only once.
  Future<Map<String, Object?>?> takeEntryDraft() async {
    final draft = await _read(_entryDraft);
    if (draft == null) return null;
    await setEntryDraft(null);
    return draft as Map<String, Object?>;
  }

  /// The day the offer to check the balance was last turned down.
  Stream<Day?> watchCheckDeclined() =>
      _watch(_checkDeclined)
          .map((value) => value is String ? Day.tryParse(value) : null);

  Future<void> declineCheck(Day day) => _write(_checkDeclined, '$day');

  Future<Object?> _read(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value);
  }

  Stream<Object?> _watch(String key) =>
      (_db.select(_db.settings)..where((row) => row.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value)
          .distinct()
          .map((value) => value == null ? null : jsonDecode(value));

  Future<void> _write(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: jsonEncode(value)),
      );
}
