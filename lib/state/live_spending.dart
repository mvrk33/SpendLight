import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/tables.dart' show nowMillis;
import '../data/live/live_spending.dart';
import '../domain/live_spending.dart';
import '../l10n/app_localizations.dart';
import '../ui/money_format.dart';
import 'occasions.dart';
import 'providers.dart';

/// Null where there is none, such as on an iPhone. Nothing offers it then.
final liveSpendingProvider = Provider<LiveSpending?>(
  (ref) => Platform.isAndroid ? const PlatformLiveSpending() : null,
);

/// What the user keeps in view. It can have ended while the app was locked, and
/// `LiveKeeper` finds that out.
final liveChoiceProvider = StreamProvider<LiveChoice?>(
  (ref) => ref.watch(settingsStoreProvider).watchLive(),
);

/// What was spent since shopping began.
final _shoppingSpentProvider = StreamProvider.autoDispose
    .family<int, LiveShopping>(
      (ref, shopping) => ref
          .watch(ledgerStoreProvider)
          .watchSpentSince(shopping.id, on: shopping.day),
    );

/// What the phone may show. Null means that this is not known right now, such as
/// while the app is locked, and that nothing may change.
final livePlanProvider = Provider.autoDispose<LivePlan?>((ref) {
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return const NothingLive();
  final read = ref.watch(liveChoiceProvider);
  if (!read.hasValue) return null;
  final choice = read.value;
  if (choice == null) return const NothingLive();
  // Otherwise amounts or the usual currency would be shown for a moment.
  if (!ref.watch(hideAmountsProvider).hasValue ||
      !ref.watch(chosenCurrencyProvider).hasValue) {
    return null;
  }
  final today = ref.watch(todayProvider);
  final LiveState? state;
  switch (choice) {
    case LiveOccasion(:final occasionId):
      final all = ref.watch(occasionsProvider).value;
      if (all == null) return null;
      final view = all.where((o) => o.id == occasionId).firstOrNull;
      state = view == null
          ? null
          : LiveState.occasion(
              choice,
              name: view.name,
              start: view.row.startDay,
              end: view.row.endDay,
              isDone: view.isDone,
              spent: view.sum.spent,
              budget: view.sum.budget,
              today: today,
            );
    case LiveShopping():
      final spent = ref.watch(_shoppingSpentProvider(choice)).value;
      if (spent == null) return null;
      state = LiveState.shopping(choice, spent: spent, today: today);
  }
  return state == null ? NothingLive(choice.id) : LiveNow(state);
});

/// Puts it into words. No amount is in them while amounts are hidden.
LiveNote liveNote(Texts texts, LiveState state, MoneyFormat format) {
  // Nothing was typed yet on the sheet that starts it.
  final budget = state.budget == 0 ? null : state.budget;
  final name = state.name ?? texts.liveShopping;
  final text = format.isHidden
      ? texts.homeWidgetHidden
      : budget == null
      ? texts.liveSpent(format(state.spent))
      : texts.liveSpentOf(format(state.spent), format(budget));
  return LiveNote(
    id: state.id,
    until: '${state.until}',
    title: state.hasBegun ? texts.liveToday(name) : name,
    text: text,
    // What the widget adds is for no occasion, so it only counts for shopping.
    waiting: format.isHidden || state.name != null
        ? ''
        : texts.liveWaiting(text),
    short: format.isHidden ? '' : format.short(state.spent),
    // A bar would give away how much it is.
    done: format.isHidden ? null : state.done,
    isOnLockScreen: state.isOnLockScreen,
    channel: texts.live,
    add: texts.add,
    end: texts.liveEnd,
  );
}

/// Starts and ends it. Only for a tap of the user.
final liveActionsProvider = Provider((ref) => LiveActions(ref));

class LiveActions {
  const LiveActions(this._ref);

  final Ref _ref;

  static int newId() => nowMillis();

  /// Whether the phone shows it. It is asked first, so that what it refuses
  /// never seems to be in view.
  Future<bool> start(LiveChoice choice, LiveNote note) async {
    // Read now, because the phone may ask something meanwhile.
    final phone = _ref.read(liveSpendingProvider)!;
    final store = _ref.read(settingsStoreProvider);
    final reminders = _ref.read(reminderSchedulerProvider);
    if (!await phone.start(note)) {
      await reminders.ask();
      if (!await phone.start(note)) return false;
    }
    try {
      await store.setLive(choice);
    } on Object {
      await phone.end();
      rethrow;
    }
    return true;
  }

  Future<void> end() async {
    final store = _ref.read(settingsStoreProvider);
    await _ref.read(liveSpendingProvider)?.end();
    await store.setLive(null);
  }
}
