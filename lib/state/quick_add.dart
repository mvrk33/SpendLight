import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/quick/quick_add.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/tick_store.dart';
import '../domain/calendar.dart';
import '../domain/card_due.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import '../domain/note_memory.dart';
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
///
/// [known] is how many receipts were there before, and [undone] are the IDs of
/// what was taken back again.
typedef Taken = ({
  List<QuickEntry> added,
  List<SavedTick> ticked,
  int known,
  int lost,
  List<String> undone,
});

/// What came in [before] and [now], without what was taken back since.
Taken takenTogether(Taken? before, Taken now) => before == null
    ? now
    : (
        added: [
          for (final entry in before.added)
            if (!now.undone.contains(entry.id)) entry,
          ...now.added,
        ],
        ticked: [
          for (final one in before.ticked)
            if (!now.undone.contains(one.tick.id)) one,
          ...now.ticked,
        ],
        known: before.known + now.known,
        lost: before.lost + now.lost,
        undone: now.undone,
      );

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
        known: 0,
        lost: 0,
        undone: const <String>[],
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
    var known = 0;
    for (final (:id, :entry) in await phone.take()) {
      var isKnown = false;
      try {
        if (entry == null || entry.id != id) {
          lost++;
        } else {
          switch (entry) {
            case final QuickEntry entry:
              if (await save(entry)) added.add(entry);
            case final SharedReceipt receipt:
              if (await ticks.stillCounts(receipt.id)) {
                isKnown = true;
                break;
              }
              final bill = await _billOf(receipt);
              if (bill?.isPaid ?? false) {
                isKnown = true;
                break;
              }
              final paid = bill == null
                  ? null
                  : await ticks.save(bill.tick, isExact: true);
              if (paid != null) {
                ticked.add(paid);
                break;
              }
              final entry = await _sorted(receipt);
              if (entry == null) {
                lost++;
              } else if (await save(entry) ||
                  await store.bringBack(entry.id, sharedAt: entry.at)) {
                added.add(entry);
              } else {
                isKnown = true;
              }
            case final HomeTick tick:
              if (await ticks.save(tick) case final saved?) ticked.add(saved);
          }
        }
        if (isKnown) known++;
        await phone.done([id], known: isKnown);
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
    return (
      added: added,
      ticked: ticked,
      known: known,
      lost: lost,
      undone: undone,
    );
  }

  /// The bill among [items] that [receipt] is about: the one that was chosen for
  /// this name before, one with the same name, or that of the card. Which card it
  /// is, is seen among [all] bills of the month: the only one that is still open
  /// can be that of another bank.
  static FixedItemRow? _fitting(
    List<FixedItemRow> items,
    SharedReceipt receipt,
    String? chosen, {
    required List<FixedItemRow> all,
  }) {
    final words = cardWords(receipt.note);
    bool isNamed(FixedItemRow item) =>
        item.categoryId == 'builtin-cardBill' &&
        cardWords(item.name).intersection(words).isNotEmpty;
    final hasNamed = all.any(isNamed);
    final cards = [
      for (final item in items)
        if (item.categoryId == 'builtin-cardBill' &&
            (!hasNamed || isNamed(item)))
          item,
    ];
    return items.where((item) => item.seriesId == chosen).firstOrNull ??
        items
            .where(
              (item) =>
                  chosen == null &&
                  matchNames(item.name, receipt.note) == NameMatch.exact,
            )
            .firstOrNull ??
        (receipt.isCardBill && chosen == null && cards.length == 1
            ? cards.single
            : null);
  }

  /// How many days before or after the payment a bill may have been ticked by
  /// hand and still be the same money.
  static const _sameMoney = 3;

  /// The bill that [receipt] pays. With [isPaid] it was ticked off by hand
  /// already, and nothing is left to do. Null when there is none.
  Future<({HomeTick tick, bool isPaid})?> _billOf(SharedReceipt receipt) async {
    final settings = _ref.read(settingsStoreProvider);
    final store = _ref.read(ledgerStoreProvider);
    if (await _currency() != 'INR') return null;
    final calendar = await settings.calendar();
    // What a card asks for holds purchases and EMIs that count already.
    final dues = await settings.cardDues();
    int adds(FixedItemRow item) =>
        dues[item.id]?.restOf(receipt.amount) ?? receipt.amount;
    final chosen = (await settings.payeeBills())[noteKey(receipt.note)];
    final period = calendar.containing(receipt.day);
    for (final month in [period, calendar.after(period)]) {
      final items = (await store.month(month, calendar)).fixed;
      final paid = _fitting(
        [
          for (final item in items)
            if (item.status == FixedStatus.paid &&
                (item.actual ?? item.planned) == adds(item))
              if (item.paidAt case final at?
                  when Day.of(DateTime.fromMillisecondsSinceEpoch(at))
                          .daysSince(receipt.day)
                          .abs() <=
                      _sameMoney)
                item,
        ],
        receipt,
        chosen,
        all: items,
      );
      final open = _fitting(
        [
          for (final item in items)
            if (item.status == FixedStatus.open && item.fromGoal == 0)
              // Rent for the first is often paid a few days before.
              if (month == period ||
                  (item.dueDate?.daysSince(receipt.day) ?? 99) <= 7)
                item,
        ],
        receipt,
        chosen,
        all: items,
      );
      final found = paid ?? open;
      if (found == null) continue;
      return (
        isPaid: paid != null,
        tick: HomeTick(
          id: receipt.id,
          kind: TickKind.paid,
          about: found.id,
          amount: adds(found),
          day: receipt.day,
          at: await store.paidAtOn(
            receipt.day,
            monthId: found.monthId,
            recordedAt: receipt.at,
          ),
        ),
      );
    }
    return null;
  }

  /// With the category that the same name had before, or what its words say. Null
  /// where the app counts in another currency.
  Future<QuickEntry?> _sorted(SharedReceipt receipt) async {
    if (await _currency() != 'INR') return null;
    // Without a listener they would be gone again before they are there.
    final keptCategories = _ref.listen(categoriesProvider.future, (_, _) {});
    final keptHistory = _ref.listen(historyProvider.future, (_, _) {});
    final SpendingHistory history;
    final List<CategoryRow> all;
    try {
      all = await keptCategories.read();
      history = await keptHistory.read();
    } finally {
      keptCategories.close();
      keptHistory.close();
    }
    final categories = suggestedCategories(all);
    String? builtIn(String key, [Iterable<CategoryRow>? among]) =>
        (among ?? categories.values)
            .where((c) => c.builtIn == key && c.name == null)
            .firstOrNull
            ?.id;
    // These say nothing about what was bought, so they are never suggested.
    final kept = all.where((c) => c.archivedAt == null);
    if (receipt.isCardBill) {
      return receipt.inCategory(builtIn('cardBill', kept));
    }
    final remembered = categoryFor(
      history,
      receipt.note,
      offered: {...categories.keys},
      builtIn: builtIn,
      isOnceEnough: true,
    );
    return receipt.inCategory(remembered?.categoryId ?? builtIn('other', kept));
  }

  /// The usual one that was tapped before the PIN.
  Future<Taken> takeHeld() async {
    final entry = await _ref.read(quickAddProvider)?.takeHeld();
    final isAdded = entry != null && await _saver()(entry);
    return (
      added: [if (isAdded) entry],
      ticked: const <SavedTick>[],
      known: 0,
      lost: 0,
      undone: const <String>[],
    );
  }

  /// Asked for directly. Right after the start the money format still has the
  /// currency of the region of the phone.
  Future<String> _currency() async {
    final usual = _ref.read(defaultCurrencyProvider);
    return await _ref.read(settingsStoreProvider).currency() ?? usual;
  }

  Future<bool> Function(QuickEntry entry) _saver() {
    final settings = _ref.read(settingsStoreProvider);
    final store = _ref.read(ledgerStoreProvider);
    final currency = _currency();
    return (entry) async {
      await settings.setCurrency(await currency);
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
