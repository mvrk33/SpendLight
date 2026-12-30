import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_pace.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/pay_plan.dart';

void main() {
  final april = MonthCalendar(const StartDay(1)).containing(Day(2027, 4, 1));

  MonthSummary month(
    List<(int, int)> spent, {
    int day = 10,
    int? salary = 3000000,
    BalanceCheck? check,
  }) => MonthSummary.of(
    MonthInput(
      period: april,
      salary: salary,
      salaryState: SalaryState.received,
      check: check,
      entries: [
        for (final (i, (on, amount)) in spent.indexed)
          Entry(
            id: '$i',
            kind: EntryKind.expense,
            amount: amount,
            day: Day(2027, 4, on),
            bucket: i.isEven ? Bucket.need : Bucket.want,
          ),
      ],
    ),
    today: Day(2027, 4, day),
  );

  MonthPace? pace(MonthSummary summary, {int day = 10, Day? first}) =>
      MonthPace.of(
        summary,
        period: april,
        today: Day(2027, 4, day),
        firstLogged: first,
      );

  group('the pace', () {
    test('is an even part of the money for each day', () {
      final now = pace(
        month([(1, 200000), (5, 300000)]),
        first: Day(2027, 1, 1),
      )!;
      expect(now.budget, 3000000);
      expect(now.spent, hasLength(10));
      expect((now.spent.first, now.spent.last), (200000, 500000));
      expect(now.plannedByNow, 1000000);
      expect(now.ahead, 500000);
    });

    test('begins with the first expense of all', () {
      final now = pace(month([(8, 100000)]), first: Day(2027, 4, 8))!;
      expect((now.start, now.days, now.spent.length), (7, 10, 3));
      // Three of the 23 days that were left.
      expect(now.plannedByNow, 3000000 * 3 ~/ 23);
    });

    test('is below zero when more was spent than planned', () {
      final now = pace(month([(2, 2000000)]), first: Day(2027, 1, 1))!;
      expect(now.ahead, -1000000);
    });

    test('says nothing where nothing can be compared', () {
      final usual = month([(1, 100)]);
      expect(pace(usual), isNull);
      expect(pace(usual, day: 10, first: Day(2027, 4, 11)), isNull);
      expect(pace(month([], salary: null), first: Day(2027, 1, 1)), isNull);
      expect(
        MonthPace.of(
          usual,
          period: april,
          today: Day(2027, 5, 1),
          firstLogged: Day(2027, 1, 1),
        ),
        isNull,
      );
    });
  });

  group('the plan for the pay', () {
    const rent = FixedItem(
      id: 'rent',
      name: 'Rent',
      planned: 1000000,
      bucket: Bucket.need,
    );
    MonthSummary summary({List<GoalMove> moves = const []}) => MonthSummary.of(
      MonthInput(
        period: april,
        salary: 3000000,
        fixed: const [rent],
        goalMoves: moves,
        entries: [
          Entry(
            id: 'a',
            kind: EntryKind.expense,
            amount: 200000,
            day: Day(2027, 4, 2),
            bucket: Bucket.need,
          ),
          Entry(
            id: 'b',
            kind: EntryKind.expense,
            amount: 100000,
            day: Day(2027, 4, 2),
            bucket: Bucket.want,
          ),
        ],
      ),
      today: Day(2027, 4, 10),
    );

    test('takes the bills out of the limit for needs', () {
      final plan = PayPlan.of(
        summary(),
        bills: const [rent],
        needLimit: 1800000,
        wantLimit: 700000,
        goalAmount: 500000,
      );
      expect(plan.payments, 1000000);
      expect((plan.needs, plan.needsSpent), (800000, 200000));
      expect((plan.wants, plan.wantsSpent), (700000, 100000));
      expect(plan.later, 500000);
      expect(plan.rest, 0);
    });

    test('takes what was spent where there is no limit, or more', () {
      final plan = PayPlan.of(summary(), bills: const [rent], wantLimit: 50000);
      expect((plan.needs, plan.wants), (200000, 100000));
      expect(plan.rest, 1700000);
    });
  });
}
