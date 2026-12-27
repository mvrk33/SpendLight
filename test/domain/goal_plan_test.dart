import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_plan.dart';

final calendar = MonthCalendar(const StartDay(1));
final january = calendar.containing(Day(2027, 1, 1));

GoalPlan plan(List<PlannedGoal> goals, int amount, {int? most, Period? now}) =>
    GoalPlan.of(
      goals,
      amount: amount,
      now: now ?? january,
      calendar: calendar,
      most: most,
    );

PlannedGoal goal(
  String id,
  int missing, {
  Day? date,
  int? monthly,
  int now = 0,
}) => PlannedGoal(
  id: id,
  missing: missing,
  date: date,
  monthly: monthly,
  setAsideNow: now,
);

void main() {
  final five = [
    goal('buffer', 30000, monthly: 1000),
    goal('laptop', 24000, date: Day(2027, 4, 30)),
    goal('gift', 10000, date: Day(2027, 5, 31)),
    goal('trip', 36000, date: Day(2027, 12, 31)),
    goal('headphones', 8000, monthly: 2000),
  ];

  test('the example in the plan', () {
    final result = plan(five, 10000);
    expect(result.shares.map((s) => s.share), [1000, 6000, 2000, 1000, 0]);
    expect(result.shares.map((s) => s.needed), [1000, 6000, 2000, 3000, 2000]);
    expect(result.shares.map((s) => s.isShort), [
      false, false, false, true, true, //
    ]);
    final reached = {for (final s in result.shares) s.id: s.reachedIn?.id};
    expect(reached['laptop'], '2027-04');
    expect(reached['gift'], '2027-05');
    expect(reached['headphones'], '2027-08');
    expect(reached['trip'], '2027-12');
    expect(reached['buffer'], '2029-06');
  });

  test('a different order moves the dates', () {
    final result = plan([five[4], ...five.take(4)], 10000);
    final reached = {for (final s in result.shares) s.id: s.reachedIn?.id};
    expect(reached['headphones'], '2027-04');
    expect(result.shares.first.share, 2000);
  });

  test('never more than the month can spare', () {
    expect(plan(five, 10000, most: 3000).suggested, 3000);
    expect(plan(five, 10000, most: 0).suggested, 0);
    expect(plan(five, 10000, most: -5000).suggested, 0);
    // One tight month delays, but later months have the full amount again.
    expect(plan(five, 10000, most: 0).shares.last.reachedIn, isNotNull);
  });

  test('what no goal needs stays free', () {
    final result = plan([goal('a', 3000, monthly: 1000)], 10000);
    expect((result.suggested, result.unused), (1000, 9000));
    expect(plan([], 10000).unused, 10000);
  });

  test('money already set aside this month is not asked for again', () {
    final half = plan([
      goal('a', 12000, date: Day(2027, 4, 1), now: 1000),
    ], 9000);
    expect(
      (half.shares.single.share, half.shares.single.suggested),
      (3000, 2000),
    );
    final more = plan([
      goal('a', 12000, date: Day(2027, 4, 1), now: 6000),
    ], 9000);
    expect(more.shares.single.suggested, 0);
    // The 6,000 that is missing is spread over the months that are left.
    expect(more.shares.single.reachedIn!.id, '2027-04');
  });

  test('a date that has passed needs everything now', () {
    final late = plan([goal('a', 5000, date: Day(2026, 11, 1))], 2000);
    expect(late.shares.single.needed, 5000);
    expect(late.shares.single.reachedIn!.id, '2027-03');
  });

  test('without a plan there is no promise', () {
    final idea = plan([goal('someday', 5000)], 2000).shares.single;
    expect((idea.share, idea.reachedIn), (0, null));
    expect(
      plan([goal('a', 5000, monthly: 10)], 0).shares.single.reachedIn,
      isNull,
    );
    expect(plan([goal('done', 0)], 0).shares.single.reachedIn, january);
  });

  test('following the suggestions reaches every dated goal in time', () {
    final random = Random(5);
    for (var run = 0; run < 300; run++) {
      final months = 1 + random.nextInt(24);
      final missing = 1 + random.nextInt(100000);
      var period = january;
      for (var i = 1; i < months; i++) {
        period = calendar.after(period);
      }
      var left = missing;
      var now = january;
      for (var i = 0; i < months; i++) {
        final share = plan(
          [goal('a', left, date: period.lastDay)],
          1000000,
          now: now,
        ).shares.single;
        expect(share.share, lessThanOrEqualTo(left));
        left -= share.share;
        now = calendar.after(now);
      }
      expect(left, 0);
    }
  });

  test('income splits without a remainder', () {
    final split = splitIncome(6000001, needs: 50, wants: 30, savings: 20);
    expect(split.needs + split.wants + split.savings, 6000001);
    expect(split.savings, 1200000);
  });

  test('goals with a date ask for whole amounts', () {
    final shares = GoalPlan.of(
      [PlannedGoal(id: 'a', missing: 500000, date: Day(2027, 4, 30))],
      amount: 1000000,
      now: calendar.containing(Day(2027, 2, 1)),
      calendar: calendar,
      step: 100,
    ).shares;
    expect(shares.single.needed, 166700);
    expect(shares.single.reachedIn!.id, '2027-04');
  });

  test('money that went to one goal is not offered to another', () {
    final now = calendar.containing(Day(2027, 4, 1));
    GoalPlan of({required int free}) => GoalPlan.of(
      const [
        PlannedGoal(id: 'a', missing: 90000, monthly: 1000, setAsideNow: 3000),
        PlannedGoal(id: 'b', missing: 90000, monthly: 3000),
      ],
      amount: 4000,
      now: now,
      calendar: calendar,
      most: 4000,
      free: free,
    );
    expect(of(free: 1000).shares.map((s) => s.suggested), [0, 1000]);
    expect(of(free: -500).suggested, 0);
    // The month has more, for example from a bonus. Then b still gets its part.
    expect(of(free: 50000).suggested, 3000);
    // Nothing of the monthly amount is left over either.
    expect(of(free: 1000).unused, 0);
  });

  test('a goal with a date and an amount is early, and never late', () {
    final june = Day(2027, 6, 30);
    GoalShare of(int monthly) => plan([
      goal('a', 12000, date: june, monthly: monthly),
    ], 10000).shares.single;
    // 2,000 a month is enough until June.
    expect((of(4000).needed, of(4000).reachedIn!.id), (4000, '2027-03'));
    expect((of(500).needed, of(500).reachedIn!.id), (2000, '2027-06'));
    expect(of(50000).needed, 12000);
  });

  test('says how much is missing after each month', () {
    final [first, second, idea] = plan([
      goal('a', 6000, monthly: 3000),
      goal('b', 5000, monthly: 3000),
      goal('c', 5000),
    ], 4000).shares;
    expect(first.missing, [3000, 0]);
    expect(second.missing, [4000, 3000, 0]);
    expect(idea.missing, isEmpty);
    // More than planned was set aside this month already.
    final share = plan([goal('a', 6000, monthly: 3000, now: 5000)], 4000);
    expect(share.shares.single.missing, [1000, 0]);
  });
}
