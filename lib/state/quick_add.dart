import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quick/quick_add.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/tick_store.dart';
import '../domain/quick_entry.dart';
import '../domain/spending_history.dart';
import '../domain/widget_cards.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import 'home_widget.dart';
import 'language.dart';
import 'lock.dart';
import 'providers.dart';
import 'suggestions.dart';

/// Null where there is no widget, such as on an iPhone.
final quickAddProvider = Provider<QuickAdd?>(
  (ref) => Platform.isAndroid ? const PlatformQuickAdd() : null,
);

/// Whether the widget may add without the PIN although there is a lock.
final addWithoutPinProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchAddWithoutPin(),
);

final tickStoreProvider = Provider(
  (ref) => TickStore(ref.watch(databaseProvider)),
);

/// What the widget may do. [settings] is null when that is nothing.
typedef QuickPlan = ({QuickSettings? settings});

/// Null means that this is not known right now, such as while the app is locked,
/// and that nothing may change.
final quickPlanProvider = Provider.autoDispose<QuickPlan?>((ref) {
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return (settings: null);
  final status = ref.watch(homeWidgetStatusProvider).value;
  final withoutPin = ref.watch(addWithoutPinProvider).value;
  final categories = ref.watch(categoriesProvider).value;
  final look = ref.watch(lookProvider).value;
  final language = ref.watch(chosenLanguageProvider);
  final lock = ref.watch(lockProvider).value;
  if (status == null ||
      withoutPin == null ||
      categories == null ||
      look == null ||
      lock == null ||
      !language.hasValue ||
      !ref.watch(chosenCurrencyProvider).hasValue) {
    return null;
  }
  final builtIns = [
    for (final category in suggestedCategories(categories).values)
      if (category.builtIn case final key? when category.name == null) key,
  ];
  final isUsed = status.isUsed || status.kinds.any((kind) => kind.adds);
  // With only own categories there would be none to choose.
  if (!isUsed || builtIns.isEmpty) return (settings: null);
  final tiles = status.kinds.contains(WidgetKind.quickAdd)
      ? ref.watch(_quickTilesProvider)
      : const <QuickTile>[];
  if (tiles == null) return null;
  return (
    settings: QuickSettings(
      currency: ref.watch(moneyFormatProvider).currency,
      region: ref.watch(deviceLocaleProvider).toLanguageTag(),
      language: ref.watch(appLocaleProvider).languageCode,
      look: look,
      builtIns: builtIns,
      withoutPin: withoutPin && lock.hasLock,
      tiles: tiles,
    ),
  );
});

/// The categories on the widget "Quick add". Which ones are used most says
/// something about the user, so without amounts on the home screen they are
/// simply [firstTiles]. Null while that is not known.
final _quickTilesProvider = Provider.autoDispose<List<QuickTile>?>((ref) {
  final isWanted = ref.watch(homeAmountsProvider).value;
  final isHidden = ref.watch(hideAmountsProvider).value;
  final categories = ref.watch(categoriesProvider).value;
  if (isWanted == null || isHidden == null || categories == null) return null;
  final history = isWanted && !isHidden
      ? ref.watch(historyProvider)
      : AsyncData(SpendingHistory.empty);
  if (!history.hasValue) return null;
  final texts = lookupTexts(ref.watch(appLocaleProvider));
  return [
    for (final key in usualBuiltIns(
      [
        for (final category in suggestedCategories(categories).values)
          if (category.builtIn case final key?
              when category.name == null && !_notUsual.contains(key))
            key,
      ],
      used: [
        for (final one in history.requireValue.newestFirst) one.categoryId,
      ],
    ))
      (
        key: key,
        label: categoryName(texts, builtIn: key),
        icon: categoryIcon(builtIn: key).name,
      ),
  ];
});

/// The plus beside them is for everything else, and an EMI is a bill.
const _notUsual = {'other', 'loans'};

/// What came in from the home screen.
typedef Taken = ({List<QuickEntry> added, List<SavedTick> ticked, int lost});

final quickTakerProvider = Provider((ref) => QuickTaker(ref));

/// Saves what was added on the home screen, each of them once.
class QuickTaker {
  QuickTaker(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  /// Everything that waits. One after the other: whoever asks second only gets
  /// what came in since.
  Future<Taken> takeAll() {
    final taken = _last.then((_) => _takeAll());
    _last = taken.then((_) {}, onError: (_) {});
    return taken;
  }

  Future<Taken> _takeAll() async {
    final phone = _ref.read(quickAddProvider);
    if (phone == null) {
      return (
        added: const <QuickEntry>[],
        ticked: const <SavedTick>[],
        lost: 0,
      );
    }
    // Read now, because the app may be locked by the time it is needed. Saving
    // then fails, and they stay where they are.
    final save = _saver();
    final store = _ref.read(ledgerStoreProvider);
    final ticks = _ref.read(tickStoreProvider);
    final added = <QuickEntry>[];
    final ticked = <SavedTick>[];
    var lost = 0;
    for (final (:id, :entry) in await phone.take()) {
      try {
        if (entry == null || entry.id != id) {
          lost++;
        } else {
          switch (entry) {
            case final QuickEntry entry:
              if (await save(entry)) added.add(entry);
            case final HomeTick tick:
              if (await ticks.save(tick) case final saved?) ticked.add(saved);
          }
        }
        await phone.done([id]);
      } on Object {
        // It stays where it is and is tried again. Those behind it do not have
        // to wait for it.
      }
    }
    // Undone on the widget while they were on their way, or since.
    final undone = await phone.undone();
    if (undone.isNotEmpty) {
      await _takeBack(store, ticks, undone);
      await phone.forgetUndone(undone);
      added.removeWhere((entry) => undone.contains(entry.id));
      ticked.removeWhere((one) => undone.contains(one.tick.id));
    }
    return (added: added, ticked: ticked, lost: lost);
  }

  /// The usual one that was tapped before the PIN.
  Future<Taken> takeHeld() async {
    final entry = await _ref.read(quickAddProvider)?.takeHeld();
    final isAdded = entry != null && await _saver()(entry);
    return (added: [if (isAdded) entry], ticked: const <SavedTick>[], lost: 0);
  }

  Future<bool> Function(QuickEntry entry) _saver() {
    final settings = _ref.read(settingsStoreProvider);
    final store = _ref.read(ledgerStoreProvider);
    final currency = _ref.read(moneyFormatProvider).currency;
    return (entry) async {
      await settings.setCurrency(currency);
      return store.addOnce(entry, calendar: await settings.calendar());
    };
  }

  Future<void> undo(Taken taken) =>
      _takeBack(_ref.read(ledgerStoreProvider), _ref.read(tickStoreProvider), [
        for (final entry in taken.added) entry.id,
        for (final one in taken.ticked) one.tick.id,
      ]);

  static Future<void> _takeBack(
    LedgerStore store,
    TickStore ticks,
    List<String> ids,
  ) async {
    for (final id in ids) {
      if (await ticks.undo(id)) continue;
      // It may never have been saved, or be deleted already.
      if (await store.entry(id) != null) await store.deleteEntry(id);
    }
  }
}
