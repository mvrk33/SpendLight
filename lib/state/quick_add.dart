import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quick/quick_add.dart';
import '../domain/quick_entry.dart';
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

/// What the widget may do. [settings] is null when that is nothing.
typedef QuickPlan = ({QuickSettings? settings});

/// Null means that this is not known right now, such as while the app is locked,
/// and that nothing may change.
final quickPlanProvider = Provider.autoDispose<QuickPlan?>((ref) {
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return (settings: null);
  final isUsed = ref.watch(homeWidgetStatusProvider).value?.isUsed;
  final withoutPin = ref.watch(addWithoutPinProvider).value;
  final categories = ref.watch(categoriesProvider).value;
  final look = ref.watch(lookProvider).value;
  final language = ref.watch(chosenLanguageProvider);
  final lock = ref.watch(lockProvider).value;
  if (isUsed == null ||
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
  // With only own categories there would be none to choose.
  if (!isUsed || builtIns.isEmpty) return (settings: null);
  return (
    settings: QuickSettings(
      currency: ref.watch(moneyFormatProvider).currency,
      region: ref.watch(deviceLocaleProvider).toLanguageTag(),
      language: ref.watch(appLocaleProvider).languageCode,
      look: look,
      builtIns: builtIns,
      withoutPin: withoutPin && lock.hasLock,
    ),
  );
});

/// What came in from the home screen.
typedef Taken = ({List<QuickEntry> added, int lost});

final quickTakerProvider = Provider((ref) => QuickTaker(ref));

/// Saves what was added on the home screen, each of them once.
class QuickTaker {
  QuickTaker(this._ref);

  final Ref _ref;
  Future<Taken>? _taking;

  /// Everything that waits. Two that ask at the same time get the same answer
  /// only once: the second one gets nothing.
  Future<Taken> takeAll() async {
    if (_taking != null) return (added: const <QuickEntry>[], lost: 0);
    try {
      return await (_taking = _takeAll());
    } finally {
      _taking = null;
    }
  }

  Future<Taken> _takeAll() async {
    final phone = _ref.read(quickAddProvider);
    if (phone == null) return (added: const <QuickEntry>[], lost: 0);
    // Read now, because the app may be locked by the time it is needed. Saving
    // then fails, and they stay where they are.
    final save = _saver();
    final added = <QuickEntry>[];
    var lost = 0;
    for (final (:id, :entry) in await phone.take()) {
      if (entry == null || entry.id != id) {
        lost++;
      } else if (await save(entry)) {
        added.add(entry);
      }
      await phone.done([id]);
    }
    return (added: added, lost: lost);
  }

  /// The usual one that was tapped before the PIN.
  Future<Taken> takeHeld() async {
    final entry = await _ref.read(quickAddProvider)?.takeHeld();
    final isAdded = entry != null && await _saver()(entry);
    return (added: [if (isAdded) entry], lost: 0);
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

  Future<void> undo(List<QuickEntry> entries) async {
    final store = _ref.read(ledgerStoreProvider);
    for (final entry in entries) {
      await store.deleteEntry(entry.id);
    }
  }
}
