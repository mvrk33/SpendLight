import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/calendar.dart';
import '../domain/look.dart';
import '../ui/money_format.dart';
import '../data/db/app_database.dart';
import '../data/db/database_home.dart';
import '../data/db/reloading.dart';
import '../data/reminders/reminder_scheduler.dart';
import '../data/security/key_vault.dart';
import '../data/stores/category_store.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/settings_store.dart';
import '../data/backup/cloud/cloud_backup.dart';
import 'cloud.dart';
import 'event_counter.dart';
import 'files.dart';
import 'home_widget.dart';
import 'live_spending.dart';
import 'quick_add.dart';
import 'language.dart';
import 'lock.dart';

final keyVaultProvider = Provider<KeyVault>((ref) => const PlatformKeyVault());

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => PlatformReminderScheduler(),
);

final databaseHomeProvider = FutureProvider<DatabaseHome>((ref) async {
  final support = await getApplicationSupportDirectory();
  return DatabaseHome(
    Directory(p.join(support.path, 'data')),
    ref.watch(keyVaultProvider),
    keepOffBackups: Platform.isIOS
        ? (directory) =>
              const MethodChannel('spendlight/device')
                  .invokeMethod<void>('keepOffBackups', directory.path)
        : null,
  );
});

/// The open database, or the reason it could not be opened.
final openResultProvider =
    AsyncNotifierProvider<OpenResultNotifier, OpenResult>(
      OpenResultNotifier.new,
    );

class OpenResultNotifier extends AsyncNotifier<OpenResult> {
  @override
  Future<OpenResult> build() async {
    // Locking rebuilds this, which closes the database.
    final isLocked = await ref.watch(
      lockProvider.selectAsync((lock) => lock.isLocked),
    );
    if (isLocked) return const DatabaseLocked();
    final home = await ref.watch(databaseHomeProvider.future);
    return _keep(await home.open());
  }

  /// Sets unreadable data aside. Only after the user has confirmed it.
  Future<void> startFresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final home = await ref.read(databaseHomeProvider.future);
      return _keep(await home.startFresh());
    });
  }

  /// Erases everything on this phone, including the lock. Only after the user
  /// has confirmed it and shown who they are.
  Future<void> eraseEverything() async {
    final erased = ref.read(erasedProvider.notifier);
    erased.set(state.value);
    try {
      await _erase();
    } on Object {
      erased.set(null);
      rethrow;
    }
  }

  Future<void> _erase() async {
    final home = await ref.read(databaseHomeProvider.future);
    await _close?.call();
    // What reminders say is kept outside the database. Failing here must not
    // keep the rest from being erased.
    try {
      await ref.read(reminderSchedulerProvider).clear();
    } on Object catch (_) {}
    // The same for the widget on the home screen.
    try {
      await ref.read(homeWidgetProvider)?.clear();
    } on Object catch (_) {}
    try {
      await ref.read(homeWidgetProvider)?.clearCards();
    } on Object catch (_) {}
    // And for what waits in the inbox of the home screen.
    try {
      await ref.read(quickAddProvider)?.erase();
    } on Object catch (_) {}
    // And for what is kept in view.
    try {
      await ref.read(liveSpendingProvider)?.end();
    } on Object catch (_) {}
    // And for what Event Counter may see.
    try {
      await ref.read(eventCounterProvider)?.clear();
    } on Object catch (_) {}
    // Google's library keeps a sign-in of its own. It is only asked when there
    // was one, so that nothing of Google starts without a reason.
    try {
      if ((await ref.read(keyVaultProvider).names()).contains(
        CloudBackup.stateName,
      )) {
        await ref.read(googleAccountProvider)?.forget();
      }
    } on Object catch (_) {}
    await home.eraseEverything();
    try {
      await ref.read(languageStoreProvider).write(null);
    } on Object catch (_) {}
    // A file that was picked can have left a readable copy. Last, because the
    // phone may take its time.
    await ref.read(fileExchangeProvider).clean();
    ref
      ..invalidate(lockProvider)
      ..invalidate(chosenLanguageProvider)
      ..invalidate(monthOffsetProvider)
      ..invalidate(insightsOffsetProvider)
      ..invalidateSelf();
  }

  Future<void> Function()? _close;

  OpenResult _keep(OpenResult result) {
    if (result is DatabaseOpened) {
      Future<void>? closing;
      Future<void> close() => closing ??= result.database.close();
      _close = close;
      ref.onDispose(close);
    }
    return result;
  }
}

/// The database that is being erased, or was. What was read from it stays in
/// memory until the new one is open, and must not be told to the phone again: not
/// for reminders, not for the widget, not for what is kept in view, and not for
/// Event Counter.
final erasedProvider = NotifierProvider<Erased, OpenResult?>(Erased.new);

class Erased extends Notifier<OpenResult?> {
  @override
  OpenResult? build() => null;

  void set(OpenResult? result) => state = result;
}

/// Whether the phone may be told what the open database says. Null while that is
/// not known, and then nothing may change. False during the first questions, when
/// there is nothing to say.
final mayTellPhoneProvider = Provider.autoDispose<bool?>((ref) {
  final opened = ref.watch(openResultProvider).value;
  if (opened is! DatabaseOpened || opened == ref.watch(erasedProvider)) {
    return null;
  }
  final needsSetup = ref.watch(needsSetupProvider);
  // Until then it is the answer of the database before.
  if (needsSetup.isLoading || !needsSetup.hasValue) return null;
  return !needsSetup.requireValue;
});

/// Only used by screens that are shown once the database is open.
final databaseProvider = Provider<AppDatabase>((ref) {
  final result = ref.watch(openResultProvider).value;
  if (result is DatabaseOpened) return result.database;
  throw StateError('The database is not open');
});

final settingsStoreProvider = Provider(
  (ref) => SettingsStore(ref.watch(databaseProvider)),
);

final lookProvider = StreamProvider<Look>(
  (ref) => ref.watch(settingsStoreProvider).watchLook(),
);

final ledgerStoreProvider = Provider(
  (ref) => LedgerStore(ref.watch(databaseProvider)),
);

/// The time now, for what depends on the time of day. Tests can set it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current day. Changes at midnight, and is checked again whenever the app
/// comes back, because timers stand still while the phone sleeps and the clock
/// can jump when travelling.
final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

class TodayNotifier extends Notifier<Day> {
  @override
  Day build() {
    final now = clock();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final timer = Timer(midnight.difference(now), ref.invalidateSelf);
    final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(() {
      timer.cancel();
      listener.dispose();
    });
    return Day.of(now);
  }

  @visibleForTesting
  DateTime clock() => ref.read(clockProvider)();
}

/// The languages of the phone, the one it prefers first. Android puts the
/// language that was chosen for this app in front of them.
final phoneLocalesProvider = Provider<List<Locale>>((ref) {
  final observer = _LocaleObserver(ref.invalidateSelf);
  WidgetsBinding.instance.addObserver(observer);
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(observer));
  return PlatformDispatcher.instance.locales;
});

/// Decides how money and dates are written. A language that was chosen for this
/// app says nothing about where the phone is, and has no region.
final deviceLocaleProvider = Provider<Locale>((ref) {
  final locales = ref.watch(phoneLocalesProvider);
  return locales.where((l) => l.countryCode?.isNotEmpty ?? false).firstOrNull ??
      locales.firstOrNull ??
      const Locale('en', 'IN');
});

class _LocaleObserver with WidgetsBindingObserver {
  _LocaleObserver(this.onChanged);

  final void Function() onChanged;

  @override
  void didChangeLocales(List<Locale>? locales) => onChanged();
}

/// Where the phone is, from its clock and network. Needs no permission.
final placeProvider = FutureProvider<Place>((ref) async {
  try {
    final reply = await const MethodChannel('spendlight/device')
        .invokeMapMethod<String, String?>('place');
    return (timeZone: reply?['timeZone'], country: reply?['country']);
  } on Object {
    return (timeZone: null, country: null);
  }
});

/// The currency to suggest until one is chosen.
final defaultCurrencyProvider = Provider<String>(
  (ref) => currencyFor(
    ref.watch(deviceLocaleProvider),
    place: ref.watch(placeProvider).value,
  ),
);

final chosenCurrencyProvider = StreamProvider<String?>(
  (ref) => ref.watch(settingsStoreProvider).watchCurrency(),
);

final moneyFormatProvider = Provider<MoneyFormat>((ref) {
  final locale = ref.watch(deviceLocaleProvider);
  return MoneyFormat(
    ref.watch(chosenCurrencyProvider).value ??
        ref.watch(defaultCurrencyProvider),
    locale,
    isHidden: ref.watch(hideAmountsProvider).value ?? false,
  );
});

final hideAmountsProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchHideAmounts(),
);

final checkDeclinedProvider = StreamProvider<Day?>(
  (ref) => ref.watch(settingsStoreProvider).watchCheckDeclined(),
);

final categoryStoreProvider = Provider(
  (ref) => CategoryStore(ref.watch(databaseProvider)),
);

/// Every category, including archived ones.
final allCategoriesProvider = StreamProvider<List<CategoryRow>>(
  (ref) => ref.watch(categoryStoreProvider).watchAll(),
);

/// Whether the first-run questions still have to be asked.
final needsSetupProvider = AsyncNotifierProvider<NeedsSetupNotifier, bool>(
  NeedsSetupNotifier.new,
);

class NeedsSetupNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final settings = ref.watch(settingsStoreProvider);
    if (await settings.isSetUp()) return false;
    // Data from before there was a first run.
    return !await ref.watch(ledgerStoreProvider).hasAmounts();
  }

  void done() {
    // Also called after a restore later on, which is no first start.
    if (state.value ?? false) ref.read(isFirstStartProvider.notifier).begin();
    state = const AsyncData(false);
  }
}

/// Whether somebody asked for a backup at Google during the first questions. The
/// Month screen opens the page for it, once.
final backupWishProvider = NotifierProvider<BackupWish, bool>(BackupWish.new);

class BackupWish extends Notifier<bool> {
  @override
  bool build() => false;

  void ask() => state = true;

  /// Whether there was such a wish, which is over then.
  bool take() {
    final wish = state;
    if (wish) state = false;
    return wish;
  }
}

/// True from the end of the first-run questions until the app is started again.
/// What can wait does not ask anything so soon.
final isFirstStartProvider = NotifierProvider<FirstStart, bool>(FirstStart.new);

class FirstStart extends Notifier<bool> {
  @override
  bool build() => false;

  void begin() => state = true;
}

/// True once an amount exists, after which the currency cannot change.
final hasAmountsProvider = StreamProvider<bool>(
  (ref) => ref.watch(ledgerStoreProvider).watchHasAmounts(),
);

final calendarProvider = StreamProvider<MonthCalendar>(
  (ref) => ref.watch(settingsStoreProvider).watchCalendar(),
);

final categoriesProvider = StreamProvider<List<CategoryRow>>(
  (ref) => ref.watch(ledgerStoreProvider).watchCategories(),
);

/// Months away from the current one that the Month screen shows.
final monthOffsetProvider = NotifierProvider<MonthOffsetNotifier, int>(
  MonthOffsetNotifier.new,
);

/// Counts from the month in progress. When a new one begins meanwhile, a page
/// stays on the month that is being looked at, unless that is the current one.
mixin _StaysOnMonth on Notifier<int> {
  void stayOnMonth() => ref.listen(todayProvider, (before, today) {
    final calendar = ref.read(calendarProvider).value;
    if (before == null || calendar == null || state == 0) return;
    state -= calendar.stepsBetween(
      calendar.containing(before),
      calendar.containing(today),
    );
  });
}

class MonthOffsetNotifier extends Notifier<int> with _StaysOnMonth {
  static const furthestAhead = 12;

  @override
  int build() {
    stayOnMonth();
    return 0;
  }

  void move(int by) {
    if (state + by <= furthestAhead) state += by;
  }

  void toCurrent() => state = 0;

  void show(int offset) =>
      state = offset > furthestAhead ? furthestAhead : offset;
}

/// Months away from the current one that Insights shows. It has its own, so
/// that looking back there does not move the Month screen.
final insightsOffsetProvider = NotifierProvider<InsightsOffsetNotifier, int>(
  InsightsOffsetNotifier.new,
);

class InsightsOffsetNotifier extends Notifier<int> with _StaysOnMonth {
  @override
  int build() {
    stayOnMonth();
    return 0;
  }

  void show(int offset) => state = offset > 0 ? 0 : offset;
}

/// The month being looked at.
final shownPeriodProvider = Provider<Period>((ref) {
  final calendar =
      ref.watch(calendarProvider).value ?? MonthCalendar(const StartDay(1));
  return calendar.step(
    calendar.containing(ref.watch(todayProvider)),
    ref.watch(monthOffsetProvider),
  );
});

/// The month with an ID from the address of a page, or without one the month
/// being looked at.
final periodOfPageProvider = Provider.autoDispose.family<Period, String?>((
  ref,
  id,
) {
  if (id == null) return ref.watch(shownPeriodProvider);
  final calendar =
      ref.watch(calendarProvider).value ?? MonthCalendar(const StartDay(1));
  return calendar.withId(id);
});

final monthDataProvider = StreamProvider.autoDispose.family<MonthData, Period>((
  ref,
  period,
) {
  final calendar = ref.watch(calendarProvider).value;
  // Still loading. This runs again as soon as the calendar is known.
  if (calendar == null) return const Stream.empty();
  return ref.watch(ledgerStoreProvider).watchMonth(period, calendar);
});

/// [count] months that end with [last], oldest first, read together. One by one,
/// a year takes several times as long. Changed limits do not renew it.
final monthsDataProvider = StreamProvider.autoDispose
    .family<List<MonthData>, ({Period last, int count})>((ref, asked) {
      final calendar = ref.watch(calendarProvider).value;
      if (calendar == null) return const Stream.empty();
      final db = ref.watch(databaseProvider);
      final store = ref.watch(ledgerStoreProvider);
      return reloading(db, [
        db.budgetMonths,
        db.salaryRates,
        db.fixedItems,
        db.fixedSeries,
        db.entries,
        db.categories,
        db.balanceChecks,
        db.goalMoves,
        db.debtMoves,
      ], () => store.months(asked.last, asked.count, calendar));
    });

final shownMonthProvider = Provider.autoDispose<AsyncValue<MonthData>>(
  (ref) => ref.watch(monthDataProvider(ref.watch(shownPeriodProvider))),
);
