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
    final others = summary.spent - needsSpent - wantsSpent;
    return PayPlan(
      total: summary.moneyToUse,
      payments: summary.fixed,
      needs: needs,
      wants: wants,
      later: later,
      needsSpent: needsSpent,
      wantsSpent: wantsSpent,
      rest:
          summary.moneyToUse -
          summary.fixed -
          needs -
          wants -
          later -
          math.max<int>(others, 0) -
          math.max<int>(summary.lent, 0),
    );
  }

  final int total;
  final int payments;
  final int needs;
  final int wants;
  final int later;

  /// Everyday things only, without bills.
  final int needsSpent;
  final int wantsSpent;

  /// What has no part yet. Below zero when the parts are more than there is.
  final int rest;
}
