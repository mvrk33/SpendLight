import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/month_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../state/updates.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/money_tint.dart';
import '../../ui/sheet.dart';
import '../../ui/suggestion_card.dart';
import 'decisions.dart';

/// Decides when the one question of the Month screen shows, and gives it to
/// [builder], or else what there is to say about updates. A new one never comes
/// while a finger is on the page, where it would move what is about to be tapped.
class SuggestionPlace extends ConsumerStatefulWidget {
  const SuggestionPlace({required this.builder, super.key});

  final Widget Function(BuildContext context, Widget? card, Widget? update)
  builder;

  @override
  ConsumerState<SuggestionPlace> createState() => _SuggestionPlaceState();
}

class _SuggestionPlaceState extends ConsumerState<SuggestionPlace> {
  final _fingers = <int>{};
  MonthCard? _shown;
  UpdateCard? _update;

  /// Runs while a card is new. What is tapped then was meant for something else.
  Timer? _isNew;

  void _touched(PointerEvent event) => _fingers.add(event.pointer);

  void _released(PointerEvent event) {
    _fingers.remove(event.pointer);
    // Something may have waited for this.
    if (_fingers.isEmpty &&
        (ref.read(monthCardProvider)?.id != _shown?.id ||
            ref.read(updateCardProvider)?.id != _update?.id)) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _isNew?.cancel();
    super.dispose();
  }

  /// [card], unless it is another one than [shown] and has to wait.
  T? _next<T extends Object>(T? card, T? shown, String Function(T card) idOf) {
    if (card == null) return null;
    if (shown != null && idOf(card) == idOf(shown)) return card;
    if (_fingers.isNotEmpty) return null;
    _isNew?.cancel();
    _isNew = Timer(const Duration(milliseconds: 300), () {});
    return card;
  }

  bool _isTooSoon() => _isNew?.isActive ?? false;

  @override
  Widget build(BuildContext context) {
    _shown = _next(ref.watch(monthCardProvider), _shown, (card) => card.id);
    _update = _next(ref.watch(updateCardProvider), _update, (card) => card.id);
    return Listener(
      onPointerDown: _touched,
      onPointerUp: _released,
      onPointerCancel: _released,
      child: widget.builder(
        context,
        switch (_shown) {
          final card? => _card(card),
          null => null,
        },
        switch (_update) {
          final card? => UpdateDecision(
            key: ValueKey(card.id),
            card: card,
            isNew: _isTooSoon,
          ),
          null => null,
        },
      ),
    );
  }

  Widget _card(MonthCard card) {
    final words = cardWords(context, card, ref.watch(moneyFormatProvider));
    final categories = ref.watch(suggestedCategoriesProvider);
    final category = switch (card) {
      CountedTwiceCard(:final category) => category,
      MonthlyCard(:final expense) => categories[expense.categoryId],
      YearlyCard() => null,
    };
    VoidCallback after(VoidCallback answer) => () {
      if (!_isTooSoon()) answer();
    };
    return SuggestionCard(
      key: ValueKey(card.id),
      icon: switch (card) {
        CountedTwiceCard() => categoryIcon(
          icon: category?.icon,
          builtIn: category?.builtIn,
        ),
        // As it looks once it is a bill.
        MonthlyCard(:final expense) => billIcon(
          expense.label,
          icon: category?.icon,
          builtIn: category?.builtIn,
        ),
        YearlyCard() => AppIcon.calendar,
      },
      tint: card is YearlyCard
          ? MoneyTint.saving
          : categoryTint(bucket: category?.bucket, builtIn: category?.builtIn),
      text: words.title,
      reason: words.reason,
      accept: words.yes,
      onAccept: after(() => _accept(card, words.done)),
      onDecline: after(() => _decline(card)),
      onStop: after(() => _stop(card)),
    );
  }

  /// Runs an answer and offers to undo it, or says that it could not be saved.
  Future<void> _answer(
    String? done,
    Future<Undo?> Function(SuggestionActions actions) answer,
  ) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final undo = await answer(ref.read(suggestionActionsProvider));
      // Without one something had changed meanwhile, and nothing was done.
      if (undo != null) showUndo(messenger, texts, done!, undo);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  void _accept(MonthCard card, String? done) => switch (card) {
    CountedTwiceCard(:final pair) => _answer(
      done,
      (actions) => actions.samePayment(pair),
    ),
    MonthlyCard(:final expense) => _answer(
      done,
      (actions) => actions.makeFixed(expense),
    ),
    // The question is settled once the goal is saved.
    YearlyCard(:final cost) => context.push('/goals/new?cost=${cost.id}'),
  };

  void _decline(MonthCard card) => _answer(null, (actions) async {
    await switch (card) {
      CountedTwiceCard(:final pair) => actions.notSamePayment(pair),
      MonthlyCard(:final expense) => actions.notMonthly(expense),
      YearlyCard(:final cost) => actions.settleYearly(cost),
    };
    return null;
  });

  void _stop(MonthCard card) => _answer(
    Texts.of(context).suggestionsStopped,
    (actions) => actions.stop({card.kind}, isCard: true),
  );
}
