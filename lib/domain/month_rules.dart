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
    this.carryIn = 0,
    this.balanceAdjustment = 0,
    this.untracked = 0,
    this.fixed = const [],
    this.entries = const [],
    this.goalMoves = const [],
  }) : assert(untracked >= 0);

  final Period period;

  /// Null when the user has not set a salary yet.
  final int? salary;
  final SalaryState salaryState;

  /// Confirmed by the user. Negative when an overspend was carried over.
  final int carryIn;

  /// Extra money found by a balance check. It is not income.
  final int balanceAdjustment;

  /// Missed spending found by a balance check.
  final int untracked;
  final List<FixedItem> fixed;
  final List<Entry> entries;
  final List<GoalMove> goalMoves;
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
    required this.everyday,
    required this.untracked,
    required this.spentToday,
    required this.daysLeft,
    required this.paidFromGoals,
    required this.needs,
    required this.wants,
    required this.unsorted,
    required this.hasSalary,
    required this.salaryNotReceived,
  });

  factory MonthSummary.of(MonthInput input, {required Day today}) {
    var extraIncome = 0;
    var everyday = 0;
    var spentToday = 0;
    var paidFromGoals = 0;
    final buckets = <Bucket?, int>{};

    void addToBucket(Bucket? bucket, int amount) =>
        buckets[bucket] = (buckets[bucket] ?? 0) + amount;

    for (final entry in input.entries) {
      if (entry.kind == EntryKind.income) {
        extraIncome += entry.amount;
        continue;
      }
      everyday += entry.spent;
      if (entry.day == today) spentToday += entry.spent;
      paidFromGoals += entry.kind == EntryKind.expense
          ? entry.fromGoal
          : -entry.fromGoal;
      addToBucket(entry.bucket, entry.spent);
    }

    var fixedPaid = 0;
    var fixedOpen = 0;
    for (final item in input.fixed) {
      if (item.status == FixedStatus.paid) {
        fixedPaid += item.charge;
      } else {
        fixedOpen += item.charge;
      }
      paidFromGoals += item.coveredByGoal;
      addToBucket(item.bucket, item.charge);
    }

    addToBucket(null, input.untracked);

    final salary = input.salary ?? 0;
    return MonthSummary._(
      hasSalary: input.salary != null,
      salaryCounted: input.salaryState == SalaryState.late ? 0 : salary,
      salaryNotReceived: input.salaryState == SalaryState.received ? 0 : salary,
      extraIncome: extraIncome,
      carryIn: input.carryIn,
      balanceAdjustment: input.balanceAdjustment,
      fixed: fixedPaid + fixedOpen,
      fixedPaid: fixedPaid,
      fixedOpen: fixedOpen,
      goals: input.goalMoves.fold(0, (sum, move) => sum + move.charge),
      everyday: everyday,
      untracked: input.untracked,
      spentToday: spentToday,
      daysLeft: input.period.daysLeft(today),
      paidFromGoals: paidFromGoals,
      needs: buckets[Bucket.need] ?? 0,
      wants: buckets[Bucket.want] ?? 0,
      unsorted: buckets[null] ?? 0,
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

  int get savings => goals;

  int get moneyIn => salaryCounted + extraIncome + carryIn + balanceAdjustment;

  int get spent => everyday + untracked;

  int get left => moneyIn - fixed - goals - spent;

  bool get isOver => left < 0;

  /// What was left before anything was spent today. The daily figure uses this
  /// so that it stays the same for the whole day.
  int get leftAtStartOfDay => left + spentToday;

  /// Null outside the current month, where "per day" has no meaning.
  int? get perDay {
    final days = daysLeft;
    if (days == null) return null;
    return leftAtStartOfDay <= 0 ? 0 : leftAtStartOfDay ~/ days;
  }
}
