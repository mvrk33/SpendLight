import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/db/database_home.dart';
import '../data/event_counter/event_counter.dart';
import '../domain/event_link.dart';
import '../state/event_counter.dart';
import '../state/goals.dart';
import '../state/loans.dart';
import '../state/occasions.dart';
import '../state/providers.dart';
import '../state/updates.dart';
import '../features/settings/link_question.dart';
import 'waiting_wish.dart';

/// Keeps what Event Counter may see the same as the data, and opens what it asks
/// for once the app is unlocked. It sits above every page, because all of it can
/// change on any of them.
class EventCounterKeeper extends ConsumerStatefulWidget {
  const EventCounterKeeper({
    required this.router,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<EventCounterKeeper> createState() => _EventCounterKeeperState();
}

class _EventCounterKeeperState extends ConsumerState<EventCounterKeeper> {
  late final AppLifecycleListener _lifecycle;

  /// What was written down last, to leave it alone when nothing changed.
  String? _told;

  /// Waits until the app is unlocked.
  late final _wish = WaitingWish<LinkWish>(ref.read(clockProvider));

  @override
  void initState() {
    super.initState();
    ref.read(eventCounterProvider)?.listen(_takeWish);
    // It can be out of sight while the phone's own page unlocks it.
    _lifecycle = AppLifecycleListener(
      onShow: () {
        if (_wish.comeBack()) ref.read(hasBegunProvider.notifier).set();
      },
    );
    widget.router.routerDelegate.addListener(_followSoon);
    _takeWish();
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_followSoon);
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _takeWish() async {
    try {
      final asked = await ref.read(eventCounterProvider)?.takeWish();
      if (asked == null || !mounted) return;
      _wish.value = LinkWish.from(asked);
      if (_wish.value == null) return;
      ref.read(hasBegunProvider.notifier).set();
      await _follow();
    } on Object {
      // The app has opened. That is most of what a wish is for.
    }
  }

  /// The first page has just been put there, in the middle of a frame.
  void _followSoon() {
    if (_wish.value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow().ignore();
    });
  }

  bool get _isOpen => ref.read(openResultProvider).value is DatabaseOpened;

  List<RouteMatchBase> get _pages =>
      widget.router.routerDelegate.currentConfiguration.matches;

  Future<void> _follow() async {
    final wish = _wish.value;
    if (wish == null || !_isOpen) return;
    final needsSetup = ref.read(needsSetupProvider).value;
    if (needsSetup == null) return;
    // The first questions come first. What was asked for opens after them.
    if (needsSetup) return _wish.hold();
    // A form needs to know when months start. And without a page below it, the
    // next one could never be closed.
    if (ref.read(calendarProvider).value == null || _pages.isEmpty) return;
    _wish.value = null;
    await _askOnce(wish);
    if (!mounted || !_isOpen) return;
    final page = await _pageFor(wish);
    // It may have been locked meanwhile.
    if (page == null || !mounted || !_isOpen) return;
    // Something may be half typed in what is open. It waits below.
    if ('${widget.router.state.uri}' != page) {
      unawaited(widget.router.push(page));
    }
  }

  /// The first time something is planned from there, whether it may see the
  /// result. The app is unlocked by then. Later it is asked no more.
  Future<void> _askOnce(LinkWish wish) async {
    if (wish is OpenWish || wish is SharingWish) return;
    final store = ref.read(settingsStoreProvider);
    if (await store.hasLinkAnswer()) return;
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final sharing = await askLinkSharing(context);
    // Tapped away is no answer.
    if (sharing != null) await store.setLinkSharing(sharing);
  }

  /// Null when it is not there any more, or is open already.
  Future<String?> _pageFor(LinkWish wish) async {
    switch (wish) {
      case OccasionWish(:final eventId):
        if (eventId != null) {
          final links = await ref.read(settingsStoreProvider).eventLinks();
          if (links[eventId] case final id?) {
            final page = await _occasion(id);
            if (page != null) return page;
          }
        }
        return _form('/occasions/new', wish);
      case GoalWish(:final eventId):
        if (eventId != null) {
          final goals = await ref.read(settingsStoreProvider).eventGoals();
          if (goals[eventId] case final id?) {
            final page = await _goal(id);
            if (page != null) return page;
          }
        }
        return _form('/goals/new', wish);
      case ExpenseWish(:final eventId):
        final form = _form('/entry/new', wish);
        if (eventId == null || form == null) return form;
        final links = await ref.read(settingsStoreProvider).eventLinks();
        final id = links[eventId];
        // It counts in the budget that was made for the event.
        return id == null || await _occasion(id) == null
            ? form
            : '$form&occasion=$id';
      case SharingWish():
        return '/settings/event-counter';
      case OpenWish(kind: LinkKind.occasion, :final id):
        return _occasion(id);
      case OpenWish(kind: LinkKind.goal, :final id):
        return _goal(id);
      case OpenWish(kind: LinkKind.loan, :final id):
        final loan = await ref.read(loanStoreProvider).one(id);
        return loan == null ? null : '/loans/item/${loan.loan.id}';
      case OpenWish(kind: LinkKind.bill, :final id):
        return _bill(id);
    }
  }

  Future<String?> _goal(String id) async {
    final goal = await ref
        .read(goalStoreProvider)
        .one(id, ref.read(currentPeriodProvider));
    return goal == null ? null : '/goals/item/${goal.goal.id}';
  }

  Future<String?> _occasion(String id) async {
    final occasion = await ref.read(occasionStoreProvider).one(id);
    return occasion == null ? null : '/occasions/item/${occasion.id}';
  }

  Future<String?> _bill(String seriesId) async {
    final store = ref.read(ledgerStoreProvider);
    final today = ref.read(todayProvider);
    final item = await store.paymentToShow(seriesId, today);
    if (item != null && item.isNext) return '/bills/item/${item.id}';
    // Paid for now, and due again in a later month. Whichever month was looked
    // at last has nothing to do with it.
    final month = ref.read(currentPeriodProvider);
    final bill = await store.billWithRhythm(seriesId);
    if (bill?.nextFrom(month.end) != null) {
      return '/bills/series/${bill!.seriesId}?month=${month.id}';
    }
    return item == null ? null : '/bills/item/${item.id}';
  }

  /// One that is open for the same already is not covered with another.
  String? _form(String path, LinkWish wish) {
    final forms = ref.read(askedFormsProvider);
    for (final page in _pages) {
      if (page is! ImperativeRouteMatch) continue;
      final number = page.matches.uri.queryParameters['asked'];
      if (forms[number]?.isSameAs(wish) ?? false) return null;
    }
    return '$path?asked=${forms.add(wish)}';
  }

  Future<void> _tell(LinkPlan plan) async {
    final app = ref.read(eventCounterProvider);
    if (app == null) return;
    if (plan.isGone) {
      // Or it would see everything again as soon as it is installed once more.
      ref.read(settingsStoreProvider).forgetLinkSharing().ignore();
    }
    final file = plan.file;
    final all = file == null ? '' : jsonEncode(file);
    if (all == _told) return;
    _told = all;
    try {
      if (file == null) {
        await app.clear();
      } else {
        await app.share(file);
      }
    } on Object {
      // Something newer may have been told since.
      if (_told != all) return;
      // Tried again with the next change, or when the app starts.
      _told = null;
      // Until then Event Counter would go on seeing what was true before.
      if (file != null) await _takeBack(app);
    }
  }

  Future<void> _takeBack(EventCounter app) async {
    try {
      await app.clear();
    } on Object {
      // Nothing more can be done from here.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(eventCounterProvider) == null) return widget.child;
    // Everything a wish has to wait for. Looked at again after each change,
    // because one of them can be ready before anybody listens to it.
    if (ref.watch(openResultProvider).value is DatabaseOpened) {
      ref
        ..watch(needsSetupProvider)
        ..watch(calendarProvider);
      _followSoon();
    }
    final plan = ref.watch(linkPlanProvider);
    if (plan != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell(plan);
      });
    }
    return widget.child;
  }
}
