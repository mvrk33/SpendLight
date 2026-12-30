/// The one calculation behind every total in the app.
///
/// Screens, charts, exports and reminders must take their totals from
/// [MonthSummary]. Nothing else may add up money for a month.
library;

import 'calendar.dart';
import 'models.dart';

/// Everything that happened, or is planned, in one month.
final class MonthInput {
  const MonthInput({
    required this.period,
    this.salary,
    this.salaryState = SalaryState.expected,
    this.salaryReceivedAt,
    this.carryIn = 0,
    this.previous,
    this.ahead = const [],
    this.check,
    this.fixed = const [],
    this.entries = const [],
    this.goalMoves = const [],
    this.debtMoves = const [],
  });

  final Period period;

  /// Null when the user has not set a salary yet.
  final int? salary;
  final SalaryState salaryState;

  /// Confirmed by the user. Negative when an overspend was carried over.
  final int carryIn;

  /// When the salary was marked as received, in UTC milliseconds.
  final int? salaryReceivedAt;

  /// What was still open in the month before.
  final PreviousMonth? previous;

  /// What was settled for later months. It counts there, but a balance check of
  /// this month can have seen it already.
  final List<EarlyMoney> ahead;

  /// The latest balance check. Earlier ones no longer matter, because each one
  /// looks at the whole month so far.
  final BalanceCheck? check;
  final List<FixedItem> fixed;
  final List<Entry> entries;
  final List<GoalMove> goalMoves;

  /// Only those that touch the money of this month.
  final List<DebtMove> debtMoves;

  /// What the user should have had at [moment], going by what is recorded.
  ///
  /// Worked out again from the records every time rather than kept, so logging
  /// a forgotten purchase later shrinks the missing amount by itself, and
  /// taking it back restores it.
  int expectedAt(BalanceCheck moment) {
    bool isBefore(Entry entry) =>
        entry.day < moment.day ||
        (entry.day == moment.day && entry.recordedAt <= moment.at);

    // What was carried over says what the month before had left on paper. Its
    // unpaid bills were still in hand, and a salary that had not come was not.
    var expected = carryIn;
    if (previous case final before?) {
      for (final item in before.fixed) {
        if (item.status == FixedStatus.open ||
            (item.status == FixedStatus.paid &&
                (item.paidAt ?? 0) > moment.at)) {
          expected += item.charge;
        }
      }
      if (before.isInCarry && before.salaryReceivedAt > moment.at) {
        expected -= before.salary;
      }
    }
    // The next salary can come, and the next rent can go, before this month ends.
    for (final early in ahead) {
      if (early.at <= moment.at) expected -= early.charge;
    }
    if (salaryState == SalaryState.received &&
        (salaryReceivedAt ?? 0) <= moment.at) {
      expected += salary ?? 0;
    }
    for (final entry in entries.where(isBefore)) {
      expected += entry.kind == EntryKind.income ? entry.amount : -entry.spent;
    }
    for (final item in fixed) {
      if (item.status == FixedStatus.paid && (item.paidAt ?? 0) <= moment.at) {
        expected -= item.charge;
      }
    }
    for (final move in goalMoves) {
      final day = move.day;
      // Without a day it is only planned, so it comes after any check.
      if (day != null &&
          (day < moment.day ||
              (day == moment.day && move.recordedAt <= moment.at))) {
        expected -= move.charge;
      }
    }
    for (final move in debtMoves) {
      if (move.day < moment.day ||
          (move.day == moment.day && move.recordedAt <= moment.at)) {
        expected -= move.charge;
      }
    }
    return expected;
  }
}

/// A bill or a salary of a later month, by the moment it was settled.
final class EarlyMoney {
  const EarlyMoney({required this.charge, required this.at});

  /// What it took out of the money in hand. Below zero for a salary.
  final int charge;

  /// In UTC milliseconds.
  final int at;
}

/// The part of the month before that matters for the money in hand.
final class PreviousMonth {
  const PreviousMonth({
    this.fixed = const [],
    this.salary = 0,
    this.salaryReceivedAt = 0,
    this.isInCarry = false,
  });

  final List<FixedItem> fixed;
  final int salary;

  /// Zero unless it was marked as received.
  final int salaryReceivedAt;

  /// Whether the amount that was carried over already includes that salary.
  final bool isInCarry;
}

final class MonthSummary {
  const MonthSummary._({
    required this.salaryCounted,
    required this.extraIncome,
    required this.carryIn,
    required this.balanceAdjustment,
    required this.fixed,
    required this.fixedPaid,
    required this.fixedOpen,
    required this.goals,
    required this.lent,
    required this.everyday,
    required this.untracked,
    required this.spentToday,
    required this.daysLeft,
    required this.paidFromGoals,
    required this.needs,
    required this.wants,
    required this.unsorted,
    required this.byCategory,
    required this.byMember,
    required this.openByCategory,
    required this.everydayByDay,
    required this.hasSalary,
    required this.salaryNotReceived,
  });

  factory MonthSummary.of(MonthInput input, {required Day today}) {
    var extraIncome = 0;
    var everyday = 0;
    var spentToday = 0;
    var paidFromGoals = 0;
    final buckets = <Bucket?, int>{};
    final categories = <String?, int>{};
    final openBills = <String?, int>{};
    final members = <String?, int>{};
    final days = <Day, int>{};

    void addToBucket(Bucket? bucket, int amount) =>
        buckets[bucket] = (buckets[bucket] ?? 0) + amount;

    for (final entry in input.entries) {
      if (entry.kind == EntryKind.income) {
        extraIncome += entry.amount;
        continue;
      }
      everyday += entry.spent;
      days[entry.day] = (days[entry.day] ?? 0) + entry.spent;
      if (entry.day == today) spentToday += entry.spent;
      paidFromGoals += entry.kind == EntryKind.expense
          ? entry.fromGoal
          : -entry.fromGoal;
      addToBucket(entry.bucket, entry.spent);
      categories[entry.categoryId] =
          (categories[entry.categoryId] ?? 0) + entry.spent;
      members[entry.memberId] = (members[entry.memberId] ?? 0) + entry.spent;
    }

    var fixedPaid = 0;
    var fixedOpen = 0;
    for (final item in input.fixed) {
      if (item.status == FixedStatus.paid) {
        fixedPaid += item.charge;
      } else {
        fixedOpen += item.charge;
        openBills[item.categoryId] =
            (openBills[item.categoryId] ?? 0) + item.charge;
      }
      paidFromGoals += item.coveredByGoal;
      addToBucket(item.bucket, item.charge);
      categories[item.categoryId] =
          (categories[item.categoryId] ?? 0) + item.charge;
      members[item.memberId] = (members[item.memberId] ?? 0) + item.charge;
    }

    // Missing money was spent on something. Extra money is not income, only a
    // correction.
    final check = input.check;
    final gap = check == null ? 0 : input.expectedAt(check) - check.inHand;
    final untracked = gap > 0 ? gap : 0;
    addToBucket(null, untracked);

    final salary = input.salary ?? 0;
    return MonthSummary._(
      hasSalary: input.salary != null,
      salaryCounted: input.salaryState == SalaryState.late ? 0 : salary,
      salaryNotReceived: input.salaryState == SalaryState.received ? 0 : salary,
      extraIncome: extraIncome,
      carryIn: input.carryIn,
      balanceAdjustment: gap < 0 ? -gap : 0,
      fixed: fixedPaid + fixedOpen,
      fixedPaid: fixedPaid,
      fixedOpen: fixedOpen,
      goals: input.goalMoves.fold(0, (sum, move) => sum + move.charge),
      lent: input.debtMoves.fold(0, (sum, move) => sum + move.charge),
      everyday: everyday,
      untracked: untracked,
      spentToday: spentToday,
      daysLeft: input.period.daysLeft(today),
      paidFromGoals: paidFromGoals,
      needs: buckets[Bucket.need] ?? 0,
      wants: buckets[Bucket.want] ?? 0,
      unsorted: buckets[null] ?? 0,
      byCategory: categories,
      byMember: members,
      openByCategory: openBills,
      everydayByDay: days,
    );
  }

  final bool hasSalary;
  final int salaryCounted;

  /// Salary that is expected or late. Late salary is not in [moneyIn].
  final int salaryNotReceived;
  final int extraIncome;
  final int carryIn;
  final int balanceAdjustment;

  final int fixed;
  final int fixedPaid;
  final int fixedOpen;
  final int goals;

  /// Lent and given back, less what came back or was borrowed. Below zero when
  /// that brought in more than it took.
  final int lent;

  /// Everyday spending that was logged, after money back.
  final int everyday;
  final int untracked;
  final int spentToday;

  /// Null for past and future months.
  final int? daysLeft;

  /// Shown on its own line. It was already counted when it was set aside.
  final int paidFromGoals;

  final int needs;
  final int wants;
  final int unsorted;

  /// Bills and spending together, without what goals paid for.
  final Map<String?, int> byCategory;

  /// The same by whom it was for. Null is everyone.
  final Map<String?, int> byMember;

  /// The part of [byCategory] that is bills nobody has paid yet. Together the
  /// same as [fixedOpen].
  final Map<String?, int> openByCategory;

  /// Everyday spending by the day it happened.
  final Map<Day, int> everydayByDay;

  /// Everything but goals and what was lent. The same as needs, wants and unsorted together.
  int get billsAndSpending => fixed + spent;

  int inCategories(Iterable<String?> ids) =>
      ids.fold(0, (sum, id) => sum + (byCategory[id] ?? 0));

  /// Everyday spending up to and including [day].
  int everydayThrough(Day day) => everydayByDay.entries.fold(
    0,
    (sum, entry) => entry.key <= day ? sum + entry.value : sum,
  );

  int get savings => goals;

  int get moneyIn => salaryCounted + extraIncome + carryIn + balanceAdjustment;

  /// What the parts of the month are parts of. Money that was taken out of
  /// goals, that was borrowed, or that came back for earlier months, can be
  /// spent as well.
  int get moneyToUse =>
      moneyIn +
      (goals < 0 ? -goals : 0) +
      (lent < 0 ? -lent : 0) +
      (spent < 0 ? -spent : 0);

  int get spent => everyday + untracked;

  int get left => moneyIn - fixed - goals - spent - lent;

  bool get isOver => left < 0;

  /// What was left before anything was spent today. The daily figure uses this
  /// so that it stays the same for the whole day.
  int get leftAtStartOfDay => left + spentToday;

  /// The part of today. Null outside the current month, where "per day" has no
  /// meaning.
  int? get perDay {
    final days = daysLeft;
    if (days == null) return null;
    return leftAtStartOfDay <= 0 ? 0 : leftAtStartOfDay ~/ days;
  }

  /// What there is for each day, and for how many. It includes today, and stays
  /// the same while today's part is being spent. Whoever spent more than that has
  /// less for the other days, so it then says what they still have.
  ({int amount, int days})? get pace {
    final (days, each) = (daysLeft, perDay);
    if (days == null || each == null) return null;
    if (days == 1 || spentToday <= each) return (amount: each, days: days);
    return (amount: left <= 0 ? 0 : left ~/ (days - 1), days: days - 1);
  }
}
