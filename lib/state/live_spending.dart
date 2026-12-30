import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/tables.dart' show nowMillis;
import '../data/live/live_spending.dart';
import '../data/stores/occasion_store.dart';
import '../domain/live_spending.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/icons.dart';
import '../ui/live_look.dart';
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

/// The expenses behind it, newest first.
final _shoppingExpensesProvider = StreamProvider.autoDispose
    .family<List<OccasionExpense>, LiveShopping>(
      (ref, shopping) => ref
          .watch(occasionStoreProvider)
          .watchAddedSince(shopping.id, on: shopping.day),
    );

/// The last of [expenses], and for an occasion the first of its costs that still
/// has to be paid.
LiveDetails liveDetails(
  Iterable<OccasionExpense> expenses, {
  OccasionView? occasion,
}) {
  final open = occasion?.costs
      .where((c) => !c.sum.isSettled && (c.sum.open > 0 || c.sum.spent <= 0))
      .firstOrNull;
  return (
    latest: [
      for (final OccasionExpense(:entry, :cameBack, :category) in expenses)
        // Nothing was spent on what came back completely.
        if (entry.amount > cameBack)
          (
            name: entry.note,
            categoryName: category?.name,
            builtIn: category?.builtIn,
            icon: category?.icon,
            amount: entry.amount - cameBack,
          ),
    ].take(liveLatest).toList(),
    next: open == null
        ? null
        : (
            name: open.name,
            categoryName: null,
            builtIn: _builtIn(open.row.categoryId),
            icon: null,
            amount: open.sum.open,
          ),
  );
}

/// The built-in categories have an ID that says which one it is.
String? _builtIn(String? categoryId) {
  const mark = 'builtin-';
  return categoryId != null && categoryId.startsWith(mark)
      ? categoryId.substring(mark.length)
      : null;
}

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
  // Hidden amounts hide what they were for as well, so it is not even read.
  final hasDetails =
      choice.hasDetails && !ref.watch(hideAmountsProvider).requireValue;
  final LiveState? state;
  switch (choice) {
    case LiveOccasion(:final occasionId):
      final all = ref.watch(occasionsProvider).value;
      if (all == null) return null;
      final view = all.where((o) => o.id == occasionId).firstOrNull;
      final expenses = hasDetails
          ? ref.watch(occasionExpensesProvider(occasionId)).value
          : const <OccasionExpense>[];
      if (expenses == null) return null;
      state = view == null
          ? null
          : LiveState.occasion(
              choice,
              name: view.name,
              kind: view.row.kind,
              start: view.row.startDay,
              end: view.row.endDay,
              isDone: view.isDone,
              spent: view.sum.spent,
              budget: view.sum.budget,
              today: today,
              details: hasDetails
                  ? liveDetails(expenses, occasion: view)
                  : noLiveDetails,
            );
    case LiveShopping():
      final spent = ref.watch(_shoppingSpentProvider(choice)).value;
      final expenses = hasDetails
          ? ref.watch(_shoppingExpensesProvider(choice)).value
          : const <OccasionExpense>[];
      if (spent == null || expenses == null) return null;
      state = LiveState.shopping(
        choice,
        spent: spent,
        today: today,
        details: liveDetails(expenses),
      );
  }
  return state == null ? NothingLive(choice.id) : LiveNow(state);
});

/// Puts it into words. While amounts are hidden there is none in them, nothing
/// that was bought, and neither the picture nor the colour says more.
LiveNote liveNote(Texts texts, LiveState state, MoneyFormat format) {
  // Nothing was typed yet on the sheet that starts it.
  final budget = state.budget == 0 ? null : state.budget;
  final name = state.name ?? texts.liveShopping;
  final text = format.isHidden
      ? texts.homeWidgetHidden
      : budget == null
      ? texts.liveSpent(format(state.spent))
      : texts.liveSpentOf(format(state.spent), format(budget));
  // What the widget adds is for no occasion, so it only counts for shopping.
  final canWait = !format.isHidden && state.kind == null;
  final left = budget == null ? null : state.left;
  final look = liveLook(state.kind, isHidden: format.isHidden);
  final details = format.isHidden ? noLiveDetails : state.details;
  return LiveNote(
    id: state.id,
    until: '${state.until}',
    // An occasion counts all that was spent on it, also before today.
    title: state.name == null ? texts.liveToday(name) : name,
    text: text,
    waiting: canWait ? texts.liveWaiting(text) : '',
    waitingRest: canWait ? texts.liveWaitingRest : '',
    sum: format.isHidden ? '' : format(state.spent),
    measure: format.isHidden
        ? ''
        : budget == null
        ? texts.liveSpentWord
        : texts.liveOf(format(budget)),
    rest: format.isHidden || left == null
        ? ''
        : left < 0
        ? texts.liveOverBy(format(-left))
        : texts.amountLeft(format(left)),
    short: format.isHidden ? '' : format.short(state.spent),
    // A bar would give away how much it is.
    done: format.isHidden ? null : state.done,
    limit: format.isHidden ? null : state.limit,
    picture: look.picture.name,
    colour: _rgb(look.colour),
    overColour: _rgb(liveOverColour),
    latest: [
      for (final one in details.latest) _row(texts, one, format, one.name),
    ],
    next: switch (details.next) {
      final next? => _row(texts, next, format, texts.liveNext(next.name)),
      null => null,
    },
    isOnLockScreen: state.isOnLockScreen,
    channel: texts.live,
    add: texts.add,
    end: texts.liveEnd,
  );
}

int _rgb(Color colour) => colour.toARGB32() & 0xFFFFFF;

/// More is never seen, and it is all kept in a file.
const _longestName = 40;

LiveRow _row(Texts texts, LiveExpense one, MoneyFormat format, String words) {
  final note = words.trim().replaceAll(RegExp(r'\s+'), ' ');
  final name = note.isEmpty
      ? categoryName(texts, name: one.categoryName, builtIn: one.builtIn)
      : note;
  final icon = categoryIcon(icon: one.icon, builtIn: one.builtIn);
  return LiveRow(
    name: name.characters.length <= _longestName
        ? name
        : '${name.characters.take(_longestName - 1)}…',
    // A cost without a plan has none.
    amount: one.amount == 0 ? '' : format(one.amount),
    picture: (hasPicture(icon) ? icon : AppIcon.wallet).name,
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
