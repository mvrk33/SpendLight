import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/event_counter/event_counter.dart';
import '../domain/event_link.dart';
import '../domain/models.dart';
import 'goals.dart';
import 'loans.dart';
import 'occasions.dart';
import 'providers.dart';
import 'reminders.dart';

/// Null where the two cannot talk to each other, such as on an iPhone.
final eventCounterProvider = Provider<EventCounter?>(
  (ref) => Platform.isAndroid ? const PlatformEventCounter() : null,
);

/// Asked again whenever the app comes back, because apps are installed and
/// removed outside of it.
final hasEventCounterProvider = FutureProvider<bool>((ref) async {
  final app = ref.watch(eventCounterProvider);
  if (app == null) return false;
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  return app.isInstalled();
});

/// What the user shares with it.
final linkSharingProvider = StreamProvider<LinkSharing>(
  (ref) => ref.watch(settingsStoreProvider).watchLinkSharing(),
);

/// The occasion of each event.
final eventLinksProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(settingsStoreProvider).watchEventLinks(),
);

/// The goal that saves for each event.
final eventGoalsProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(settingsStoreProvider).watchEventGoals(),
);

/// What Event Counter may see. [file] is null when that is nothing. [isGone] means
/// that something is shared with an app that is certainly not there any more.
typedef LinkPlan = ({Map<String, Object?>? file, bool isGone});

/// Null means that this is not known right now, such as while the app is locked,
/// and that nothing may change.
final linkPlanProvider = Provider.autoDispose<LinkPlan?>((ref) {
  const nothing = (file: null, isGone: false);
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return nothing;
  final sharing = ref.watch(linkSharingProvider).value;
  final installed = ref.watch(hasEventCounterProvider);
  final isInstalled = installed.value;
  if (sharing == null || isInstalled == null) return null;
  if (!sharing.dates) return nothing;
  // Nothing is kept outside the database for an app that is not there.
  if (!isInstalled) {
    // An older answer, or one that failed, proves nothing.
    return (file: null, isGone: !installed.isLoading && !installed.hasError);
  }

  final isHidden = ref.watch(hideAmountsProvider).value;
  final bills = ref.watch(reminderInputProvider).value;
  final loans = ref.watch(loansProvider).value;
  final links = ref.watch(eventLinksProvider).value;
  final savings = ref.watch(eventGoalsProvider).value;
  final occasions = ref.watch(occasionsProvider).value;
  // Otherwise the usual currency would be written down for a moment, or the
  // month would be the wrong one.
  if (isHidden == null ||
      bills == null ||
      loans == null ||
      links == null ||
      savings == null ||
      occasions == null ||
      !ref.watch(chosenCurrencyProvider).hasValue ||
      !ref.watch(calendarProvider).hasValue) {
    return null;
  }
  final period = ref.watch(currentPeriodProvider);
  final goals = ref.watch(goalsProvider(period));
  if (!goals.hasValue) return null;
  final today = ref.watch(todayProvider);
  final shares = {
    for (final share in ref.watch(goalPlanProvider(period))?.shares ?? const [])
      share.id: share.needed,
  };
  return (
    isGone: false,
    file: linkFile(
      today: today,
      write: sharing.amounts && !isHidden
          ? ref.watch(moneyFormatProvider).call
          : null,
      dates: [
        ...bills.next(today),
        for (final view in loans)
          // What rounding leaves after the last EMI has no day of its own.
          if (!view.isClosed && !view.isLittleLeft)
            if (view.schedule(today).last case final last?)
              (
                kind: LinkKind.loan,
                id: view.loan.id,
                name: view.loan.name,
                day: last,
                amount: null,
              ),
        for (final view in goals.requireValue)
          if (view.isActive)
            if (view.goal.date case final date?)
              (
                kind: LinkKind.goal,
                id: view.goal.id,
                name: view.goal.name,
                day: date,
                amount: view.goal.target,
              ),
      ],
      goals: [
        for (final MapEntry(key: eventId, value: id) in savings.entries)
          for (final view in goals.requireValue)
            if (view.goal.id == id)
              (
                id: id,
                eventId: eventId,
                name: view.goal.name,
                target: view.goal.target,
                saved: view.saved,
                now: max((shares[id] ?? 0) - max(view.setAsideNow, 0), 0),
                isDone: view.goal.state == GoalState.done,
              ),
      ],
      budgets: [
        for (final MapEntry(key: eventId, value: id) in links.entries)
          for (final view in occasions)
            if (view.id == id)
              (
                id: id,
                eventId: eventId,
                name: view.name,
                budget: view.sum.budget,
                spent: view.sum.spent,
              ),
      ],
    ),
  );
});

/// What forms that Event Counter asked for are filled in with.
///
/// The address of a page is told to the phone and outlives the page while the
/// app is locked, so it holds only a number, and the name waits in here. Nothing
/// of it was ever entered in Spendlight.
final askedFormsProvider = Provider((ref) => AskedForms());

class AskedForms {
  final _wishes = <LinkWish>[];

  /// The number for the address.
  String add(LinkWish wish) {
    _wishes.add(wish);
    return '${_wishes.length - 1}';
  }

  /// Null for an ordinary form.
  LinkWish? operator [](String? number) {
    final index = int.tryParse(number ?? '');
    return index == null || index < 0 || index >= _wishes.length
        ? null
        : _wishes[index];
  }
}
