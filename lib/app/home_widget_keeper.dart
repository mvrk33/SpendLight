import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/db/database_home.dart';
import '../data/home_widget/home_widget.dart';
import '../domain/home_widget_plan.dart';
import '../domain/live_spending.dart';
import '../domain/widget_cards.dart';
import '../l10n/app_localizations.dart';
import '../state/home_widget.dart';
import '../state/language.dart';
import '../state/occasions.dart';
import '../state/quick_add.dart';
import '../state/providers.dart';
import '../state/reminders.dart';
import '../state/updates.dart';
import '../state/widget_cards.dart';
import 'card_teller.dart';
import 'quick_add_keeper.dart';
import 'waiting_wish.dart';

/// Keeps the widget on the home screen the same as the month, and opens the page
/// for an expense when one is asked for from outside the app: by the widget, the
/// icon of the app, the quick settings or the live notification. It sits above every page, because what
/// is left can change on any of them.
class HomeWidgetKeeper extends ConsumerStatefulWidget {
  const HomeWidgetKeeper({
    required this.router,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<HomeWidgetKeeper> createState() => _HomeWidgetKeeperState();
}

class _HomeWidgetKeeperState extends ConsumerState<HomeWidgetKeeper> {
  static const _addPage = '/entry/new';

  late final AppLifecycleListener _lifecycle;

  /// What the phone was told last, to leave it alone when nothing changed.
  Object? _told;

  /// The words it was told last.
  Object? _spoken;

  /// The same for the smaller widgets.
  late final _cards = CardTeller(ref.read(homeWidgetProvider));

  /// Waits until the app is unlocked.
  late final _wish = WaitingWish<AskedPage>(ref.read(clockProvider));

  @override
  void initState() {
    super.initState();
    ref
        .read(homeWidgetProvider)
        ?.listen(onAsked: _takeAsked, onChanged: _onChanged);
    // It can be out of sight while the phone's own page unlocks it.
    _lifecycle = AppLifecycleListener(
      onShow: () {
        if (_wish.comeBack()) ref.read(hasBegunProvider.notifier).set();
      },
    );
    widget.router.routerDelegate.addListener(_followSoon);
    _takeAsked();
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_followSoon);
    _lifecycle.dispose();
    super.dispose();
  }

  /// The phone has thrown away what it was told with the last widget.
  void _onChanged() {
    if (!mounted) return;
    ref.invalidate(homeWidgetStatusProvider);
    setState(() {
      _told = null;
      _cards.forget();
    });
    _drawUnseen().ignore();
  }

  /// A widget is added while the home screen covers the app, and an app that
  /// cannot be seen draws nothing by itself. What the widget needs is worked out
  /// while drawing, so a few frames are asked for until it was told.
  Future<void> _drawUnseen() async {
    final binding = WidgetsBinding.instance;
    for (var i = 0; i < 20; i++) {
      final hasTold = _told != null && _cards.hasTold;
      if (!mounted || binding.framesEnabled || hasTold) return;
      binding.scheduleForcedFrame();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> _takeAsked() async {
    try {
      final asked = await ref.read(homeWidgetProvider)?.takeAsked();
      if (asked == null || !mounted) return;
      _wish.value = asked;
      ref.read(hasBegunProvider.notifier).set();
      await _follow();
    } on Object {
      // The app has opened, and adding is one tap away.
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
    // The first questions come first, and the page must not follow them later.
    if (needsSetup) {
      _wish.value = null;
      return;
    }
    // Right after the start there is no page yet. Without one below it, this
    // one could never be closed.
    if (_pages.isEmpty) return;
    _wish.value = null;
    if (wish == AskedPage.addUsual) {
      final taker = ref.read(quickTakerProvider);
      final taken = await taker.takeHeld();
      if (mounted && _isOpen) showTaken(context, taker, taken);
      return;
    }
    final page = switch (wish) {
      AskedPage.add => _addPage,
      AskedPage.openCard => await _cardPage(),
      _ => await _livePage(wish),
    };
    // It may have been locked meanwhile.
    if (page == null || !mounted || !_isOpen) return;
    // One that is being typed is not covered with an empty one.
    final path = Uri.parse(page).path;
    if (_pages.any((open) => open.matchedLocation == path)) return;
    unawaited(widget.router.push(page));
  }

  Future<String?> _cardPage() async {
    final card = await ref.read(homeWidgetProvider)?.takeCard();
    if (card == null) return null;
    if (card case (kind: WidgetKind.bill, about: final id?)) {
      await _showMonthOf(id);
    }
    return pathOfCard(card);
  }

  /// The page of bills opens on a month, and a bill can be of another one.
  Future<void> _showMonthOf(String billId) async {
    final bill = await ref.read(ledgerStoreProvider).fixedItem(billId);
    if (bill == null || !mounted || !_isOpen) return;
    final calendar = await ref.read(settingsStoreProvider).calendar();
    if (!mounted) return;
    final offset = monthOffsetOf(
      'bills/${bill.monthId}',
      calendar,
      ref.read(todayProvider),
    );
    if (offset != null) ref.read(monthOffsetProvider.notifier).show(offset);
  }

  /// For what the live notification keeps in view. It can have ended a moment
  /// ago, and then there is no page to show.
  Future<String?> _livePage(AskedPage wish) async {
    final isAdding = wish == AskedPage.addLive;
    switch (await ref.read(settingsStoreProvider).live()) {
      case LiveOccasion(:final occasionId):
        final view = await ref.read(occasionStoreProvider).one(occasionId);
        if (view == null || view.isDone) return isAdding ? _addPage : null;
        return isAdding
            ? '$_addPage?occasion=$occasionId'
            : '/occasions/item/$occasionId';
      case LiveShopping():
        return isAdding ? _addPage : '/live/shopping';
      case null:
        return isAdding ? _addPage : null;
    }
  }

  Future<void> _tell(HomeWidgetPlan plan, List<HomeUsual> usuals) async {
    final phone = ref.read(homeWidgetProvider);
    if (phone == null) return;
    final texts = Texts.of(context);
    final format = ref.read(moneyFormatProvider);
    final notes = switch (plan) {
      NothingForHome() => null,
      DaysForHome(:final days) => [
        for (final day in days) homeWidgetNote(texts, day, format),
      ],
    };
    final usual = [
      for (final one in notes == null ? const <HomeUsual>[] : usuals)
        homeWidgetUsual(texts, one, format),
    ];
    final all = notes == null
        ? ''
        : [
            texts.homeWidgetLater,
            for (final one in usual) '${one.toJson()}',
            for (final n in notes)
              '${n.day} ${n.label} ${n.amount} ${n.line} ${n.lit}',
          ].join('\n');
    if (all == _told) return;
    _told = all;
    try {
      if (notes == null) {
        await phone.clear();
      } else {
        await phone.replace(notes, later: texts.homeWidgetLater, usual: usual);
      }
    } on Object {
      // Something newer may have been told since.
      if (_told != all) return;
      // Tried again with the next change, or when the app starts.
      _told = null;
      // Until then the home screen would go on showing the old amounts.
      if (notes != null) await _takeBack(phone);
    }
  }

  /// Also while the app is locked: they say nothing about anybody's money.
  Future<void> _speak() async {
    final texts = Texts.of(context);
    final words = (
      add: texts.add,
      hidden: texts.homeWidgetHidden,
      open: texts.homeWidgetLater,
      undo: texts.undo,
      added: texts.homeAdded,
      addedWhat: texts.homeAddedWhat('{}'),
      waiting: texts.homeWaiting,
    );
    if (words == _spoken) return;
    _spoken = words;
    try {
      await ref
          .read(homeWidgetProvider)
          ?.speak(
            add: words.add,
            hidden: words.hidden,
            open: words.open,
            undo: words.undo,
            added: words.added,
            addedWhat: words.addedWhat,
            waiting: words.waiting,
          );
    } on Object {
      // Tried again when the app starts. Until then they stay as they are.
    }
  }

  Future<void> _takeBack(HomeWidget phone) async {
    try {
      await phone.clear();
    } on Object {
      // Nothing more can be done from here.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(homeWidgetProvider) == null) return widget.child;
    // Looked at again after each change, because either can be ready before
    // anybody listens to it.
    if (ref.watch(openResultProvider).value is DatabaseOpened) {
      ref.watch(needsSetupProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _follow().ignore();
      });
    }
    ref.watch(moneyFormatProvider);
    // Another language changes every word.
    Texts.of(context);
    // Or English would be told for a moment before the chosen one is known.
    if (ref.watch(chosenLanguageProvider).hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _speak();
        _cards.speak(Texts.of(context)).ignore();
      });
    }
    final cards = ref.watch(cardPlanProvider);
    if (cards != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _cards.tell(context, cards, ref.read(moneyFormatProvider)).ignore();
      });
    }
    final plan = ref.watch(homeWidgetPlanProvider);
    // Not read for nothing: they need all past expenses.
    final usuals = plan is DaysForHome
        ? ref.watch(homeUsualsProvider)
        : const <HomeUsual>[];
    if (plan != null && usuals != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell(plan, usuals);
      });
    }
    return widget.child;
  }
}
