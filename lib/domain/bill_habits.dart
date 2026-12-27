/// Learns from what was really paid: a better amount for a bill, and expenses
/// that come every month and could be a bill. It only suggests. Nothing changes
/// until the user taps.
library;

import 'calendar.dart';
import 'copy_plan.dart';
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
typedef NewBill = ({
  String name,
  String categoryId,
  int planned,
  int? dueDay,

  /// One payment for each, as in [CopyRow.dueDates].
  List<Day?> dueDates,
});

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
  NewBill billIn(Period period, MonthCalendar calendar) => (
    name: label,
    categoryId: categoryId,
    planned: amount,
    dueDay: dueDay,
    dueDates: paymentsIn(period, calendar: calendar, dueDay: dueDay),
  );
}

const _months = 3;

/// The most days between the earliest and the latest time in the month.
const _daysApart = 7;

/// Expenses that were added once in each of the three months that end with
/// [last], the largest first. [offered] holds the categories that may be
/// suggested, and [bills] everything that is a bill already.
///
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

  final ids = {for (final month in months) month.id};
  final groups = <String, List<PastExpense>>{};
  for (final expense in history.newestFirst) {
    if (expense.key.isNotEmpty && ids.contains(expense.monthId)) {
      (groups[expense.key] ??= []).add(expense);
    }
  }

  final found = <MonthlyExpense>[];
  for (final MapEntry(:key, value: group) in groups.entries) {
    final latest = group.first;
    final categoryId = latest.categoryId;
    if (group.length != _months ||
        {for (final e in group) e.monthId}.length != _months ||
        categoryId == null ||
        !offered.contains(categoryId)) {
      continue;
    }
    // One odd payment is enough to leave it alone.
    if (group.any(
      (e) =>
          e.categoryId != categoryId ||
          e.fromGoal > 0 ||
          e.hasMoneyBack ||
          e.amount * 100 < salary,
    )) {
      continue;
    }
    final amount = (group.map((e) => e.amount).toList()..sort())[1];
    if (group.any((e) => !_isNear(e.amount, amount))) continue;

    // Counted from the start of the month, so that the 31st and the 1st are
    // close where they are.
    final times = [
      for (final e in group)
        (
          day: e.day,
          after: e.day.daysSince(
            months.firstWhere((m) => m.id == e.monthId).start,
          ),
        ),
    ]..sort((a, b) => a.after.compareTo(b.after));
    if (times.last.after - times.first.after > _daysApart) continue;

    final label = usualSpelling(group);
    if (bills.any(
      (bill) =>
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
        dueDay: times[1].day.day,
        latest: latest,
      ),
    );
  }
  return found..sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
  });
}

/// Within a tenth of [other].
bool _isNear(int amount, int other) => (amount - other).abs() * 10 <= other;
