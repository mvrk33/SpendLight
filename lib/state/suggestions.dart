import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/stores/history_store.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/settings_store.dart';
import '../domain/bill_habits.dart';
import '../domain/calendar.dart';
import '../domain/double_check.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import '../domain/note_memory.dart';
import '../domain/spending_history.dart';
import '../domain/suggestions.dart';
import '../domain/usual_expenses.dart';
import '../domain/yearly_costs.dart';
import 'providers.dart';

/// Has a value once the page that asks for it has been drawn. What takes long to
/// read waits for this, so that no page opens later because of a suggestion.
final firstFrameProvider = FutureProvider.autoDispose<void>(
  (ref) => WidgetsBinding.instance.endOfFrame,
);

/// Past expenses, null until they are read. Only open pages keep them, so
/// locking the app removes them from memory.
final historyProvider = StreamProvider.autoDispose<SpendingHistory>((ref) {
  final db = ref.watch(databaseProvider);
  if (!ref.watch(firstFrameProvider).hasValue) return const Stream.empty();
  return HistoryStore(db).watch();
});

/// Which suggestions are wanted. While this is loading nothing is suggested, or
/// something that was turned off would flash up.
final choicesProvider = StreamProvider<SuggestionChoices>(
  (ref) => ref.watch(settingsStoreProvider).watchSuggestions(),
);

/// Categories that may be suggested, by ID: those on offer, without cash and
/// card bills, which can hold anything.
final suggestedCategoriesProvider =
    Provider.autoDispose<Map<String, CategoryRow>>(
      (ref) => suggestedCategories(ref.watch(categoriesProvider).value),
    );

Map<String, CategoryRow> suggestedCategories(List<CategoryRow>? offered) => {
  for (final category in offered ?? const <CategoryRow>[])
    if (!unsortedCategories.contains(category.builtIn)) category.id: category,
};

/// True after a card of the Month screen was answered, until the app is opened
/// again. See [firstSuggestion].
final hasAnsweredProvider = NotifierProvider<HasAnswered, bool>(
  HasAnswered.new,
);

class HasAnswered extends Notifier<bool> {
  @override
  bool build() {
    // Already when the app goes away, so that nothing jumps when it is back.
    final listener = AppLifecycleListener(onHide: ref.invalidateSelf);
    ref.onDispose(listener.dispose);
    return false;
  }

  void set(bool hasAnswered) => state = hasAnswered;
}

/// Takes back what was just done. Works on after the page has closed.
typedef Undo = Future<void> Function();

/// Other expenses of [month] that probably belong in a new category too. [from]
/// and [to] are category IDs.
typedef MoreToMove = ({
  List<String> ids,
  String note,
  String from,
  String to,
  Period month,
});

/// Everything an answer to a suggestion does. Nothing else changes amounts or
/// remembers a No.
final suggestionActionsProvider = Provider(SuggestionActions.new);

class SuggestionActions {
  SuggestionActions(this._ref);

  final Ref _ref;

  /// Notes whose other expenses were offered since the app was started. Only
  /// their hashes: no words of a note stay in memory after locking.
  final _offered = <int>{};

  SettingsStore get _settings => _ref.read(settingsStoreProvider);
  LedgerStore get _ledger => _ref.read(ledgerStoreProvider);
  Day get _today => _ref.read(todayProvider);

  /// Before anything is saved, or the next question would show for a moment.
  void _answered(bool hasAnswered) =>
      _ref.read(hasAnsweredProvider.notifier).set(hasAnswered);

  /// One of the switches in the settings.
  Future<void> turn(SuggestionKind kind, {required bool on}) => _settings
      .changeSuggestions(_today, (choices) => choices.turned(kind, on: on));

  /// "Stop these". [isCard] on the Month screen, where nothing else may appear
  /// right after it.
  Future<Undo> stop(Set<SuggestionKind> kinds, {bool isCard = false}) async {
    final settings = _settings;
    final today = _today;
    // Other questions wait until the next day only after one of their own.
    final isBill = kinds.contains(SuggestionKind.bills);
    if (isCard) _answered(true);
    late SuggestionChoices before;
    await settings.changeSuggestions(today, (choices) {
      before = choices;
      return kinds.fold(
        isCard && !isBill ? choices.answered(today) : choices,
        (now, kind) => now.turned(kind, on: false),
      );
    });
    return () async {
      if (isCard) _answered(false);
      await settings.changeSuggestions(
        today,
        (choices) => kinds
            .where(before.wants)
            .fold(
              isCard ? choices.answered(before.answeredOn) : choices,
              (now, kind) => now.turned(kind, on: true),
            ),
      );
    };
  }

  /// "Ask again about everything I said No to".
  Future<void> askAgain() =>
      _settings.changeSuggestions(_today, (choices) => choices.afresh);

  Future<void> _sayNo(
    SuggestionKind kind,
    String about, {
    bool isCard = false,
  }) {
    final today = _today;
    if (isCard) _answered(true);
    return _settings.changeSuggestions(today, (choices) {
      final next = choices.sayingNo(kind, about, today);
      return isCard ? next.answered(today) : next;
    });
  }

  // Adding an expense

  /// "Hide this one".
  Future<void> hideUsual(UsualExpense usual) =>
      _sayNo(SuggestionKind.usual, usual.key);

  /// "Not for Petrol".
  Future<void> notFor(RememberedCategory remembered) =>
      _sayNo(SuggestionKind.notes, remembered.key);

  /// Ticks [bill] instead of adding an expense. [at] comes from `whenPaid`,
  /// which has to be asked first.
  Future<Undo> tick(FixedItemRow bill, {required int amount, int? at}) async {
    final ledger = _ledger;
    await ledger.markPaid(
      bill.id,
      actual: amount == bill.planned ? null : amount,
      paidAt: at,
    );
    return () => ledger.markOpen(bill.id);
  }

  /// What a new expense seems to repeat. Ask before it is saved, or it finds
  /// itself. [month] is the month of [day]. It only decides what the message
  /// says: the expense is saved in any case.
  AlreadyThere? repeated(
    MonthData month, {
    required int amount,
    required String note,
    required String? categoryId,
    required Day day,
    bool hasGoal = false,
  }) {
    final history = _ref.read(historyProvider).value;
    final choices = _ref.read(choicesProvider).value;
    if (history == null || choices == null) return null;
    return alreadyThere(
      month.input(),
      history,
      amount: amount,
      note: note,
      categoryId: categoryId,
      day: day,
      choices: choices,
      hasGoal: hasGoal,
    );
  }

  /// What to offer after an expense was changed. [before] is how it was until
  /// then. Asks only once for each note until the app is started again.
  Future<MoreToMove?> moreToMove(EntryRow before) async {
    final ledger = _ledger;
    if (!(await _settings.suggestions()).wants(SuggestionKind.notes)) {
      return null;
    }
    final ids = await ledger.othersLike(before);
    if (ids.isEmpty) return null;
    final after = await ledger.entry(before.id);
    final (from, to) = (before.categoryId, after?.categoryId);
    if (after == null || from == null || to == null) return null;
    if (!_offered.add(noteKey(after.note).hashCode)) return null;
    return (
      ids: ids,
      note: after.note.trim(),
      from: from,
      to: to,
      month: await ledger.periodOf(after.monthId),
    );
  }

  /// "Move them too". Null when none of them was there any more.
  Future<({int moved, Undo undo})?> moveToo(MoreToMove more) async {
    final ledger = _ledger;
    final move = await ledger.moveToCategory(more.ids, more.to);
    return move.moved == 0
        ? null
        : (moved: move.moved, undo: () => ledger.undoMove(move));
  }

  // The card on the Month screen

  /// "Yes, same payment". Null when something changed meanwhile and nothing was
  /// done.
  Future<Undo?> samePayment(CountedTwice pair) async {
    final ledger = _ledger;
    _answered(true);
    if (pair.bill.status == FixedStatus.paid) {
      // It is ticked already, so only the expense goes.
      final removed = await ledger.deleteEntry(pair.expense.id);
      return () => ledger.restoreEntries(removed);
    }
    final paid = await ledger.payWithEntry(
      billId: pair.bill.id,
      entryId: pair.expense.id,
    );
    return paid == null ? null : () => ledger.undoPayWithEntry(paid);
  }

  /// "No". Nobody is asked about this bill again, also not while typing.
  Future<void> notSamePayment(CountedTwice pair) {
    _answered(true);
    return _sayNo(SuggestionKind.bills, pair.bill.id);
  }

  /// "Make it a bill". Null when something changed meanwhile and nothing was
  /// done.
  Future<Undo?> makeFixed(MonthlyExpense expense) async {
    final ledger = _ledger;
    final settings = _settings;
    final today = _today;
    _answered(true);
    final move = await _ref.read(databaseProvider).transaction(() async {
      final move = await ledger.moveSpendingToFixed(
        expense.latest.id,
        name: expense.label,
        dueDay: expense.dueDay,
        every: expense.every,
        calendar: await settings.calendar(),
      );
      if (move != null) {
        await settings.changeSuggestions(
          today,
          (choices) => choices.answered(today),
        );
      }
      return move;
    });
    return move == null ? null : () => ledger.undoMoveToFixed(move);
  }

  Future<void> notMonthly(MonthlyExpense expense) =>
      _sayNo(SuggestionKind.monthly, expense.key, isCard: true);

  /// "No" and "Not this year". Also call it once a goal for [cost] was saved: it
  /// can have another name, and the question would come back.
  Future<void> settleYearly(YearlyCost cost) =>
      // One that was just paid is asked about on the Month screen.
      _sayNo(SuggestionKind.yearly, cost.about, isCard: cost.years == 0);
}
