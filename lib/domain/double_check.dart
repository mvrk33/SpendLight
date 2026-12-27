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
  if (!hasNote && _isCommon(history, amount, today)) return null;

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

  final found = <({FixedItem bill, int? away})>[
    for (final bill in _clearlyOpen(month))
      if (bill.planned > 0 && fits(bill))
        (
          bill: bill,
          away: switch (bill.dueDate) {
            final due? => today.daysSince(due).abs(),
            null => null,
          },
        ),
  ];
  if (found.isEmpty) return null;
  // Without a due date only when there is nothing else.
  const far = 1000;
  found.sort((a, b) => (a.away ?? far).compareTo(b.away ?? far));
  if (found.length > 1 && found[0].away == found[1].away) return null;
  final bill = found.first.bill;
  return choices.saidNo(SuggestionKind.bills, bill.id) ? null : bill;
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
    // Two different notes are two different things.
    if (key.isNotEmpty && expense.key.isNotEmpty
        ? key == expense.key
        : categoryId == expense.categoryId) {
      found = AlreadyAdded(expense);
      break;
    }
  }
  if (found == null && month.period.contains(day)) {
    int? nearest;
    for (final bill in month.fixed) {
      final paidAt = bill.paidAt;
      if (bill.status != FixedStatus.paid || paidAt == null) continue;
      if (bill.cost != amount || !_isSameThing(bill, key, categoryId)) continue;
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
/// still open. A pair counts only when neither side fits anything else.
CountedTwice? countedTwice(
  MonthInput month,
  SpendingHistory history, {
  required Day today,
  required SuggestionChoices choices,
}) {
  if (!choices.wants(SuggestionKind.bills)) return null;
  if (!month.period.contains(today)) return null;

  final expenses = [
    for (final expense in history.newestFirst)
      if (expense.monthId == month.period.id &&
          expense.fromGoal == 0 &&
          !expense.hasMoneyBack)
        expense,
  ];
  final pairs = <CountedTwice>[
    for (final bill in _clearlyOpen(month))
      if (bill.fromGoal == 0)
        for (final expense in expenses)
          if (_isPaymentOf(bill, expense))
            CountedTwice(bill: bill, expense: expense),
  ];
  CountedTwice? latest;
  for (final pair in pairs) {
    final isOnly = !pairs.any(
      (other) =>
          !identical(other, pair) &&
          (other.bill.id == pair.bill.id ||
              other.expense.id == pair.expense.id),
    );
    if (!isOnly || choices.saidNo(SuggestionKind.bills, pair.bill.id)) continue;
    if (latest == null || pair.expense.day > latest.expense.day) latest = pair;
  }
  return latest;
}

bool _isPaymentOf(FixedItem bill, PastExpense expense) {
  final due = bill.dueDate;
  return _isClose(expense.amount, bill.planned) &&
      (due == null || expense.day.daysSince(due).abs() <= 7) &&
      _isSameThing(bill, expense.key, expense.categoryId);
}

/// Open bills, without those that are also open in the month before. Nobody can
/// tell which of the two months was paid, and the wrong one would be worse than
/// saying nothing.
Iterable<FixedItem> _clearlyOpen(MonthInput month) {
  final before = {
    for (final bill in month.previous?.fixed ?? const <FixedItem>[])
      if (bill.status == FixedStatus.open) ?bill.seriesId,
  };
  return month.fixed.where(
    (bill) =>
        bill.status == FixedStatus.open && !before.contains(bill.seriesId),
  );
}

/// By name, or by category when there is no note to go by.
bool _isSameThing(FixedItem bill, String key, String? categoryId) => key.isEmpty
    ? bill.categoryId == categoryId
    : matchNames(bill.name, key) != NameMatch.none;

/// A tenth more or less.
bool _isClose(int amount, int planned) =>
    (amount - planned).abs() * 10 <= planned;

/// An amount that is spent now and then says nothing about a bill.
bool _isCommon(SpendingHistory history, int amount, Day today) {
  var count = 0;
  for (final expense in history.newestFirst) {
    final age = today.daysSince(expense.day);
    if (age >= 0 && age < 90 && expense.amount == amount && ++count == 2) {
      return true;
    }
  }
  return false;
}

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
    if (expense.day == day ||
        expense.amount != amount ||
        expense.categoryId != categoryId) {
      continue;
    }
    if (!once.add(expense.day)) twice.add(expense.day);
  }
  return twice.length >= 2;
}
