import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final april = Period.startingIn(2027, 4, const StartDay(1)); // 30 days
final firstDay = Day(2027, 4, 1);

FixedItem fixed(
  int planned, {
  int? actual,
  FixedStatus status = FixedStatus.open,
  int fromGoal = 0,
  Bucket? bucket,
}) => FixedItem(
  id: 'f',
  name: 'Item',
  planned: planned,
  actual: actual,
  status: status,
  fromGoal: fromGoal,
  bucket: bucket,
);

Entry entry(
  int amount, {
  EntryKind kind = EntryKind.expense,
  Day? day,
  int fromGoal = 0,
  Bucket? bucket,
}) => Entry(
  id: 'e',
  kind: kind,
  amount: amount,
  day: day ?? firstDay,
  fromGoal: fromGoal,
  bucket: bucket,
);

const setAside = GoalMoveKind.setAside;

MonthSummary summary({
  int? salary = 60000,
  SalaryState salaryState = SalaryState.expected,
  int carryIn = 0,
  int balanceAdjustment = 0,
  int untracked = 0,
  List<FixedItem> fixed = const [],
  List<Entry> entries = const [],
  List<GoalMove> goalMoves = const [],
  Day? today,
}) => MonthSummary.of(
  MonthInput(
    period: april,
    salary: salary,
    salaryState: salaryState,
    carryIn: carryIn,
    balanceAdjustment: balanceAdjustment,
    untracked: untracked,
    fixed: fixed,
    entries: entries,
    goalMoves: goalMoves,
  ),
  today: today ?? firstDay,
);

void main() {
  group('the example in the plan', () {
    final goals = [const GoalMove(kind: setAside, amount: 10000)];

    test('starts with 18,000 left, 600 a day', () {
      final s = summary(fixed: [fixed(32000)], goalMoves: goals);
      expect(s.left, 18000);
      expect(s.perDay, 600);
    });

    test('shows 8,500 left, 447 a day, on day 12', () {
      final s = summary(
        fixed: [fixed(32000)],
        goalMoves: goals,
        entries: [entry(9500, day: Day(2027, 4, 5))],
        today: Day(2027, 4, 12),
      );
      expect(s.left, 8500);
      expect(s.daysLeft, 19);
      expect(s.perDay, 447);
    });
  });

  group('fixed expenses', () {
    test('paying the planned amount changes nothing', () {
      final before = summary(fixed: [fixed(8000)]);
      final after = summary(
        fixed: [fixed(8000, actual: 8000, status: FixedStatus.paid)],
      );
      expect(after.left, before.left);
      expect(after.fixedPaid, 8000);
      expect(after.fixedOpen, 0);
    });

    test('paying 200 more takes 200, not the whole bill again', () {
      final before = summary(fixed: [fixed(8000)]);
      final after = summary(
        fixed: [fixed(8000, actual: 8200, status: FixedStatus.paid)],
      );
      expect(after.left, before.left - 200);
    });

    test('skipping gives the money back to the month', () {
      expect(
        summary(fixed: [fixed(1000, status: FixedStatus.skipped)]).left,
        60000,
      );
    });
  });

  group('goals', () {
    test('a yearly bill saved for monthly costs its price once', () {
      // Eleven months of saving, then a last month with the bill itself.
      var charged = 0;
      for (var month = 0; month < 11; month++) {
        final s = summary(
          goalMoves: [const GoalMove(kind: setAside, amount: 100)],
        );
        charged += s.moneyIn - s.left;
      }
      final last = summary(
        goalMoves: [const GoalMove(kind: setAside, amount: 100)],
        fixed: [
          fixed(1200, actual: 1200, status: FixedStatus.paid, fromGoal: 1200),
        ],
      );
      charged += last.moneyIn - last.left;
      expect(charged, 1200);
    });

    test('a purchase takes only what the goal did not cover', () {
      expect(summary(entries: [entry(7000, fromGoal: 7000)]).left, 60000);
      final s = summary(entries: [entry(20000, fromGoal: 17000)]);
      expect(s.left, 57000);
      expect(s.paidFromGoals, 17000);
    });

    test('taking money out raises what is left', () {
      expect(
        summary(
          goalMoves: [const GoalMove(kind: GoalMoveKind.takeOut, amount: 2000)],
        ).left,
        62000,
      );
    });

    test('a goal cannot cover more than a bill cost', () {
      expect(
        summary(
          fixed: [
            fixed(500, actual: 400, status: FixedStatus.paid, fromGoal: 500),
          ],
        ).left,
        60000,
      );
    });
  });

  group('income', () {
    test('late salary is not counted until it arrives', () {
      final late = summary(
        salary: 50000,
        salaryState: SalaryState.late,
        carryIn: 3200,
        fixed: [fixed(12000)],
      );
      expect(late.left, -8800);
      expect(late.isOver, isTrue);
      expect(late.perDay, 0);
      expect(late.salaryNotReceived, 50000);
    });

    test('expected salary counts, and says it has not arrived', () {
      final s = summary();
      expect(s.moneyIn, 60000);
      expect(s.salaryNotReceived, 60000);
      expect(summary(salaryState: SalaryState.received).salaryNotReceived, 0);
    });

    test('money back is less spending, never income', () {
      final s = summary(
        entries: [
          entry(2400, bucket: Bucket.want),
          entry(1600, kind: EntryKind.moneyBack, bucket: Bucket.want),
        ],
      );
      expect(s.moneyIn, 60000);
      expect(s.spent, 800);
      expect(s.wants, 800);
    });

    test('money back on a goal purchase returns to the goal first', () {
      final s = summary(
        entries: [
          entry(1000, fromGoal: 700),
          entry(800, kind: EntryKind.moneyBack, fromGoal: 700),
        ],
      );
      expect(s.spent, 200);
      expect(s.paidFromGoals, 0);
    });

    test('a missing salary is not the same as zero', () {
      expect(summary(salary: null).hasSalary, isFalse);
      expect(summary(salary: 0).hasSalary, isTrue);
    });
  });

  group('per day', () {
    test('stays the same while spending today', () {
      final morning = summary(today: Day(2027, 4, 12));
      final evening = summary(
        entries: [entry(900, day: Day(2027, 4, 12))],
        today: Day(2027, 4, 12),
      );
      expect(evening.perDay, morning.perDay);
      expect(evening.left, morning.left - 900);
    });

    test('has no meaning outside the current month', () {
      expect(summary(today: Day(2027, 3, 31)).perDay, isNull);
      expect(summary(today: Day(2027, 5, 1)).perDay, isNull);
    });
  });

  test('both money equations hold on random months', () {
    final random = Random(42);
    T pick<T>(List<T> from) => from[random.nextInt(from.length)];

    for (var run = 0; run < 3000; run++) {
      final s = summary(
        salary: random.nextInt(100000),
        salaryState: pick(SalaryState.values),
        carryIn: random.nextInt(10000) - 5000,
        balanceAdjustment: random.nextInt(500),
        untracked: random.nextInt(3000),
        fixed: List.generate(random.nextInt(12), (_) {
          final planned = random.nextInt(9000);
          return fixed(
            planned,
            actual: random.nextBool() ? random.nextInt(9000) : null,
            status: pick(FixedStatus.values),
            fromGoal: random.nextInt(3) == 0 ? random.nextInt(9000) : 0,
            bucket: pick([null, ...Bucket.values]),
          );
        }),
        entries: List.generate(random.nextInt(40), (_) {
          final kind = pick(EntryKind.values);
          final amount = 1 + random.nextInt(4000);
          return entry(
            amount,
            kind: kind,
            day: firstDay.addDays(random.nextInt(30)),
            fromGoal: kind != EntryKind.income && random.nextInt(4) == 0
                ? random.nextInt(amount + 1)
                : 0,
            bucket: pick([null, ...Bucket.values]),
          );
        }),
        goalMoves: List.generate(
          random.nextInt(5),
          (_) => GoalMove(
            kind: pick(GoalMoveKind.values),
            amount: 1 + random.nextInt(3000),
          ),
        ),
        today: firstDay.addDays(random.nextInt(30)),
      );

      expect(s.fixed + s.goals + s.spent + s.left, s.moneyIn);
      expect(
        s.needs + s.wants + s.savings + s.unsorted,
        s.fixed + s.goals + s.spent,
      );
      expect(s.perDay, greaterThanOrEqualTo(0));
    }
  });
}
