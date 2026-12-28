/// Learns from what was really paid: a better amount for a bill, and expenses
/// that come every month and could be a bill. It only suggests. Nothing changes
/// until the user taps.
library;

import 'dart:math';

import 'bill_rhythm.dart';
import 'calendar.dart';
import 'copy_plan.dart';
import 'models.dart';
import 'note_key.dart';
import 'spending_history.dart';

/// One time a bill was paid from the money of the month.
final class BillPayment {
  const BillPayment({required this.period, required this.actual});

  final Period period;

  /// Null when it was only ticked. That says nothing about the amount.
  final int? actual;
}

/// Why an amount is offered for a bill.
enum AmountReason {
  /// The last two payments were the same.
  sameTwice,

  /// It was that a year ago, and the bill changes with the season.
  season,

  /// The middle one of the last three.
  middle,

  /// Paid in the month that is being copied.
  lastPaid,
}

final class BetterAmount {
  const BetterAmount(this.amount, this.reason, {this.outOf = const []});

  final int amount;
  final AmountReason reason;

  /// For [AmountReason.middle], the last three amounts, smallest first.
  final List<int> outOf;
}

/// What to offer instead of the planned amount when a bill is copied to the
/// month [to]. Null when the plan already fits.
///
/// [paid] holds the payments of this bill, newest first. Without them only the
/// amount of the month being copied is left. Leave them out when these
/// suggestions are off or amounts are hidden.
BetterAmount? betterAmount(
  CopyRow bill, {
  required List<BillPayment> paid,
  required Period to,
}) {
  final planned = bill.source.planned;
  final two = _latest(paid, 2);
  if (two != null && two.first == two.last && two.first != planned) {
    return BetterAmount(two.first, AmountReason.sameTwice);
  }
  if (_latest(paid, 3) case final three?) {
    three.sort();
    final [low, middle, high] = three;
    final before = low == high ? null : _yearBefore(paid, to);
    if (before != null && (before - middle).abs() * 4 > middle) {
      // Planned like that already. The last months must not talk it down.
      return before == planned
          ? null
          : BetterAmount(before, AmountReason.season);
    }
    if ((low > planned || high < planned) &&
        (middle - planned).abs() * 20 >= planned) {
      return BetterAmount(middle, AmountReason.middle, outOf: three);
    }
  }
  final last = bill.differentActual;
  return last == null ? null : BetterAmount(last, AmountReason.lastPaid);
}

/// The last [count] amounts. Null when there are fewer, or when one of them is
/// not known.
List<int>? _latest(List<BillPayment> paid, int count) {
  final amounts = [for (final payment in paid.take(count)) ?payment.actual];
  return amounts.length == count ? amounts : null;
}

/// What was paid in the month of the same name last year.
int? _yearBefore(List<BillPayment> paid, Period to) {
  final name = (year: to.label.year - 1, month: to.label.month);
  for (final payment in paid) {
    // A longer month after a new start day has two names.
    if (payment.period.label == name || payment.period.secondLabel == name) {
      return payment.actual;
    }
  }
  return null;
}

/// A bill that is already there, in a month or in the list being copied.
typedef KnownBill = ({String name, String? categoryId, int amount});

/// A fixed expense that is about to be added to one month.
final class NewBill {
  NewBill(
    Period period, {
    required MonthCalendar calendar,
    required this.name,
    required this.categoryId,
    required this.planned,
    this.dueDay,
    this.rhythm,
    this.lastDay,
    this.reminder = BillReminder.toPay,
    this.isTyped = false,
  }) : dueDates = paymentsIn(
         period,
         calendar: calendar,
         dueDay: dueDay,
         rhythm: rhythm,
         lastDay: lastDay,
       ) {
    // It comes later, and is kept until then.
    if (!(rhythm?.isOrdinary ?? true)) return;
    // A month cut short by a new start day can have no such date. What was
    // chosen must be there all the same.
    if (dueDates.isEmpty) dueDates.add(null);
  }

  final String name;
  final String categoryId;

  /// Can still be changed until the bill is added.
  int planned;
  final int? dueDay;

  /// Null when it comes every month on [dueDay].
  final BillRhythm? rhythm;
  final Day? lastDay;
  final BillReminder reminder;

  /// Whether somebody wrote it down. It is then wanted beside another bill of
  /// the same name too.
  final bool isTyped;

  /// One payment for each, as in [CopyRow.dueDates]. Empty for a bill that is
  /// first due in a later month.
  final List<Day?> dueDates;
}

/// Something the user adds by hand once every month.
final class MonthlyExpense {
  const MonthlyExpense({
    required this.key,
    required this.label,
    required this.categoryId,
    required this.amount,
    required this.dueDay,
    required this.latest,
  });

  /// See [noteKey]. Tells it apart, also after a restart.
  final String key;

  /// As the user writes it.
  final String label;
  final String categoryId;

  /// The middle one of the three.
  final int amount;

  /// 1 to 31.
  final int dueDay;

  /// The one in the last of the three months.
  final PastExpense latest;

  /// The bill it becomes in [period].
  NewBill billIn(Period period, MonthCalendar calendar) => NewBill(
    period,
    calendar: calendar,
    name: label,
    categoryId: categoryId,
    planned: amount,
    dueDay: dueDay,
  );
}

const _months = 3;

/// The most days between the earliest and the latest time in the month.
const _daysApart = 7;

/// Expenses that were added once in each of the three months that end with
/// [last], the largest first. [offered] holds the categories that may be
/// suggested, and [bills] everything that is a bill already.
///
/// What was already added by hand in the month after [last] is left out.
/// Expenses without a note never count. Three equal round amounts are often
/// chance, and the bill would have no name.
List<MonthlyExpense> monthlyExpenses(
  SpendingHistory history, {
  required Period last,
  required MonthCalendar calendar,
  required int? salary,
  required Set<String> offered,
  required List<KnownBill> bills,
}) {
  // Without a salary nothing tells what is too small to ask about.
  if (salary == null || salary <= 0) return const [];
  final months = [
    for (var ago = 0; ago < _months; ago++) calendar.step(last, -ago),
  ];
  final from = history.coversFrom;
  if (from == null || months.last.start < from) return const [];

  final byId = {for (final month in months) month.id: month};
  final next = calendar.after(last).id;
  final found = <MonthlyExpense>[];
  for (final key in history.keys) {
    final all = history.withKey(key);
    final group = [
      for (final expense in all)
        if (byId.containsKey(expense.monthId)) expense,
    ];
    if (group.length != _months ||
        {for (final e in group) e.monthId}.length != _months) {
      continue;
    }
    // Paid by hand already in the month being planned. A bill on top of that
    // would count it twice.
    if (all.any((e) => e.monthId == next)) continue;

    final latest = group.first;
    final categoryId = latest.categoryId;
    if (categoryId == null || !offered.contains(categoryId)) continue;
    // One odd payment is enough to leave it alone.
    if (group.any(
      (e) =>
          e.categoryId != categoryId ||
          e.fromGoal > 0 ||
          e.hasMoneyBack ||
          e.isForOccasion ||
          // As a bill it would no longer lower the loan.
          e.isForLoan ||
          e.isSplit ||
          e.amount * 100 < salary,
    )) {
      continue;
    }
    final amount = (group.map((e) => e.amount).toList()..sort())[1];
    if (group.any((e) => !_isNear(e.amount, amount))) continue;

    // Counted from the start of the month, so that the 31st and the 1st are
    // close where they are.
    final after = [
      for (final e in group) e.day.daysSince(byId[e.monthId]!.start),
    ]..sort();
    if (after.last - after.first > _daysApart) continue;

    final label = usualSpelling(group);
    if (bills.any(
      (bill) =>
          // The same words, also when they say little, such as "Fees".
          noteKey(bill.name) == key ||
          matchNames(bill.name, label) != NameMatch.none ||
          (bill.categoryId == categoryId && _isNear(amount, bill.amount)),
    )) {
      continue;
    }
    found.add(
      MonthlyExpense(
        key: key,
        label: label,
        categoryId: categoryId,
        amount: amount,
        dueDay: _dueDay(group, byId, calendar),
        latest: latest,
      ),
    );
  }
  return found..sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
  });
}

/// The day of one of them that comes closest to all, the latest in a draw. That
/// is the middle one, but for the end of a month: 28 February, 31 March and 30
/// April mean the 31st. Where months start on their last day, the 28th would be
/// four weeks too late.
int _dueDay(
  List<PastExpense> group,
  Map<String, Period> months,
  MonthCalendar calendar,
) {
  int daysOff(int dueDay) => group.fold(0, (sum, e) {
    final month = months[e.monthId]!;
    return sum +
        calendar
            .dueDatesIn(month, dueDay)
            .map((date) => date.daysSince(e.day).abs())
            .fold(month.length, min);
  });
  return group
      .map((e) => e.day.day)
      .reduce((a, b) => daysOff(b) < daysOff(a) ? b : a);
}

/// Within a tenth of [other].
bool _isNear(int amount, int other) => (amount - other).abs() * 10 <= other;
