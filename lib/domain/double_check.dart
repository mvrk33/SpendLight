/// Notices when the same payment would be counted twice. An open bill already
/// lowers what is left, so logging its payment as an expense takes it out a
/// second time.
library;

import 'calendar.dart';
import 'models.dart';
import 'month_rules.dart';
import 'note_key.dart';
import 'spending_history.dart';
import 'suggestions.dart';

/// The open bill that a new expense seems to be, or null when that is not
/// clear. Only for an expense of today.
///
/// "No" is remembered as [SuggestionKind.bills] with the ID of the bill, for
/// this and for [countedTwice], so nobody is asked twice about one bill.
FixedItem? openBillFor(
  MonthInput month,
  SpendingHistory history, {
  required int amount,
  required String note,
  required Day day,
  required Day today,
  required SuggestionChoices choices,
  bool hasGoal = false,
}) {
  if (!choices.wants(SuggestionKind.bills)) return null;
  if (hasGoal || day != today || !month.period.contains(today)) return null;

  final hasNote = noteKey(note).isNotEmpty;
  bool fits(FixedItem bill) {
    final late = switch (bill.dueDate) {
      final due? => today.daysSince(due),
      null => null,
    };
    if (!hasNote) {
      return amount == bill.planned && late != null && late >= -5 && late <= 10;
    }
    if (late != null && late.abs() > 15) return false;
    return switch (matchNames(bill.name, note)) {
      NameMatch.exact =>
        amount * 2 >= bill.planned && amount * 2 <= bill.planned * 3,
      NameMatch.partly => _isClose(amount, bill.planned),
      NameMatch.none => false,
    };
  }

  // Without a due date only when there is nothing else.
  const far = 1000;
  final found = [
    for (final bill in _open(month))
      if (bill.planned > 0 && fits(bill))
        (
          bill: bill,
          away: switch (bill.dueDate) {
            final due? => today.daysSince(due).abs(),
            null => far,
          },
        ),
  ]..sort((a, b) => a.away.compareTo(b.away));
  if (found.isEmpty) return null;
  if (found.length > 1 && found[0].away == found[1].away) return null;
  if (!hasNote && _isCommon(history, amount, today)) return null;
  final bill = found.first.bill;
  return _mayAsk(month, choices, bill) ? bill : null;
}

/// What a new expense seems to repeat.
sealed class AlreadyThere {
  const AlreadyThere();
}

final class AlreadyAdded extends AlreadyThere {
  const AlreadyAdded(this.expense);

  /// Its time is only known when [PastExpense.minuteOfDay] is.
  final PastExpense expense;
}

final class AlreadyPaid extends AlreadyThere {
  const AlreadyPaid(this.bill);

  final FixedItem bill;
}

/// What is already there for an expense that is about to be saved. Ask before
/// saving, or the expense finds itself. [month] is the month of [day].
AlreadyThere? alreadyThere(
  MonthInput month,
  SpendingHistory history, {
  required int amount,
  required String note,
  required String? categoryId,
  required Day day,
  required SuggestionChoices choices,
  bool hasGoal = false,
}) {
  if (!choices.wants(SuggestionKind.twice) || hasGoal) return null;

  final key = noteKey(note);
  AlreadyThere? found;
  for (final expense in history.on(day, amount)) {
    // Two different notes are two different things. An amount such as 21,194
    // does not come twice on a day by chance, whatever the category is.
    if (key.isNotEmpty && expense.key.isNotEmpty
        ? key == expense.key
        : categoryId == expense.categoryId || _isRare(amount)) {
      found = AlreadyAdded(expense);
      break;
    }
  }
  if (found == null && month.period.contains(day)) {
    int? nearest;
    for (final bill in month.fixed) {
      final paidAt = bill.paidAt;
      if (bill.status != FixedStatus.paid || paidAt == null) continue;
      if (bill.cost != amount ||
          !(_isSameThing(bill, key, categoryId) ||
              key.isEmpty && _isRare(amount))) {
        continue;
      }
      final paidOn = Day.of(DateTime.fromMillisecondsSinceEpoch(paidAt));
      final away = day.daysSince(paidOn).abs();
      if (away > 7 || (nearest != null && away >= nearest)) continue;
      nearest = away;
      found = AlreadyPaid(bill);
    }
  }
  if (found == null) return null;
  return _isOftenTwice(history, amount, categoryId, day) ? null : found;
}

/// An open bill and an expense that seem to be one payment.
final class CountedTwice {
  const CountedTwice({required this.bill, required this.expense});

  final FixedItem bill;
  final PastExpense expense;
}

/// The latest expense of the current month that looks like a bill which is
/// still open, or else one with nearly the amount of a bill, whatever it is
/// called and also when that was ticked: a transfer for an EMI has the name of
/// whoever got it. A pair counts only when neither side fits anything else.
CountedTwice? countedTwice(
  MonthInput month,
  SpendingHistory history, {
  required Day today,
  required SuggestionChoices choices,
}) {
  if (!choices.wants(SuggestionKind.bills)) return null;
  if (!month.period.contains(today)) return null;

  final open = _open(month).toList();
  final all = [
    for (final bill in month.fixed)
      if (bill.status != FixedStatus.skipped) bill,
  ];
  return _onlyPair(month, history, choices, open, _isPaymentOf) ??
      _onlyPair(month, history, choices, all, _isSameSum);
}

CountedTwice? _onlyPair(
  MonthInput month,
  SpendingHistory history,
  SuggestionChoices choices,
  List<FixedItem> bills,
  bool Function(FixedItem bill, PastExpense expense) isSame,
) {
  final pairs = [
    for (final expense in history.newestFirst)
      if (expense.monthId == month.period.id &&
          expense.fromGoal == 0 &&
          !expense.hasMoneyBack &&
          !expense.isForOccasion &&
          !expense.isForLoan &&
          !expense.isSplit)
        for (final bill in _nearest([
          for (final bill in bills)
            if (isSame(bill, expense)) bill,
        ], expense.day))
          CountedTwice(bill: bill, expense: expense),
  ];
  // How many others each bill and each expense fits, by ID.
  final fits = <String, int>{};
  for (final CountedTwice(:bill, :expense) in pairs) {
    for (final id in [bill.id, expense.id]) {
      fits[id] = (fits[id] ?? 0) + 1;
    }
  }
  for (final pair in pairs) {
    final CountedTwice(:bill, :expense) = pair;
    if (fits[bill.id] == 1 &&
        fits[expense.id] == 1 &&
        bill.fromGoal == 0 &&
        _mayAsk(month, choices, bill)) {
      return pair;
    }
  }
  return null;
}

/// Without the payments of a bill that lie further from [day] than another one of
/// it. Those of a weekly bill are close together.
Iterable<FixedItem> _nearest(List<FixedItem> bills, Day day) {
  int away(FixedItem bill) => bill.dueDate?.daysSince(day).abs() ?? 0;
  return bills.where(
    (bill) => !bills.any(
      (other) =>
          other.seriesId != null &&
          other.seriesId == bill.seriesId &&
          away(other) < away(bill),
    ),
  );
}

bool _isPaymentOf(FixedItem bill, PastExpense expense) {
  final due = bill.dueDate;
  return _isClose(expense.amount, bill.planned) &&
      (due == null || expense.day.daysSince(due).abs() <= 7) &&
      _isSameThing(bill, expense.key, expense.categoryId);
}

/// Within a hundredth, for amounts that do not come twice by chance: large ones
/// that are not a round hundred, or the very same.
bool _isSameSum(FixedItem bill, PastExpense expense) =>
    bill.cost >= 200000 &&
    (expense.amount - bill.cost).abs() * 100 <= bill.cost &&
    (expense.amount % 10000 != 0 || expense.amount == bill.cost);

Iterable<FixedItem> _open(MonthInput month) =>
    month.fixed.where((bill) => bill.status == FixedStatus.open);

/// Not after a No, and not when the bill is also open in the month before.
/// Nobody can tell which of the two months was paid, and the wrong one would
/// be worse than saying nothing.
///
/// Ask this last. A bill that may not be asked about can still be the one that
/// was paid, so it must not make another one look certain.
bool _mayAsk(MonthInput month, SuggestionChoices choices, FixedItem bill) {
  final series = bill.seriesId;
  final before = month.previous?.fixed ?? const <FixedItem>[];
  return !choices.saidNo(SuggestionKind.bills, bill.id) &&
      (series == null ||
          !before.any(
            (item) =>
                item.seriesId == series && item.status == FixedStatus.open,
          ));
}

/// By name, or by category when there is no note to go by.
bool _isSameThing(FixedItem bill, String key, String? categoryId) => key.isEmpty
    ? bill.categoryId == categoryId
    : matchNames(bill.name, key) != NameMatch.none;

/// A tenth more or less.
bool _isClose(int amount, int planned) =>
    (amount - planned).abs() * 10 <= planned;

/// An amount that is spent now and then says nothing about a bill.
bool _isCommon(SpendingHistory history, int amount, Day today) =>
    history.newestFirst
        .where((expense) {
          if (expense.amount != amount) return false;
          final age = today.daysSince(expense.day);
          return age >= 0 && age < 90;
        })
        .take(2)
        .length ==
    2;

/// A thousand or more, and not a round hundred.
bool _isRare(int amount) => amount >= 100000 && amount % 10000 != 0;

/// Two equal bus fares a day are normal for some.
bool _isOftenTwice(
  SpendingHistory history,
  int amount,
  String? categoryId,
  Day day,
) {
  final once = <Day>{};
  final twice = <Day>{};
  for (final expense in history.newestFirst) {
    if (expense.amount != amount ||
        expense.categoryId != categoryId ||
        expense.day == day) {
      continue;
    }
    if (!once.add(expense.day)) twice.add(expense.day);
  }
  return twice.length >= 2;
}
