import 'dart:math' as math;

import 'models.dart';
import 'month_rules.dart';

/// All money of a month in four parts: payments, needs, wants, and what is kept
/// for later. The limits say how large the parts for needs and wants are. Without
/// one a part is what was spent on it so far.
final class PayPlan {
  const PayPlan({
    required this.total,
    required this.payments,
    required this.needs,
    required this.wants,
    required this.later,
    required this.unsorted,
    required this.untracked,
    required this.lent,
    required this.needsSpent,
    required this.wantsSpent,
    required this.rest,
  });

  factory PayPlan.of(
    MonthSummary summary, {
    required Iterable<FixedItem> bills,
    int? needLimit,
    int? wantLimit,
    int? goalAmount,
  }) {
    // A limit is for bills as well, which have a part of their own here.
    int inBills(Bucket bucket) => bills
        .where((bill) => bill.bucket == bucket)
        .fold(0, (sum, bill) => sum + bill.charge);
    final needBills = inBills(Bucket.need);
    final wantBills = inBills(Bucket.want);
    int part(int spent, int? limit, int ofBills) =>
        math.max(math.max(spent, 0), (limit ?? 0) - ofBills);
    final needsSpent = summary.needs - needBills;
    final wantsSpent = summary.wants - wantBills;
    final needs = part(needsSpent, needLimit, needBills);
    final wants = part(wantsSpent, wantLimit, wantBills);
    final later = math.max(summary.goals, goalAmount ?? 0);
    final unsorted =
        summary.spent - summary.untracked - needsSpent - wantsSpent;
    final others = math.max(unsorted, 0);
    final lent = math.max(summary.lent, 0);
    return PayPlan(
      total: summary.moneyToUse,
      payments: summary.fixed,
      needs: needs,
      wants: wants,
      later: later,
      unsorted: others,
      untracked: summary.untracked,
      lent: lent,
      needsSpent: needsSpent,
      wantsSpent: wantsSpent,
      rest:
          summary.moneyToUse -
          summary.fixed -
          needs -
          wants -
          later -
          others -
          summary.untracked -
          lent,
    );
  }

  final int total;
  final int payments;
  final int needs;
  final int wants;
  final int later;

  /// What is neither need nor want, such as the bill of a card.
  final int unsorted;

  /// Spending that was not logged.
  final int untracked;
  final int lent;

  /// Everyday things only, without bills.
  final int needsSpent;
  final int wantsSpent;

  /// What has no part yet. Below zero when the parts are more than there is.
  final int rest;
}
