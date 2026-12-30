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
  int? paidAt,
  String? category,
}) => FixedItem(
  paidAt: paidAt,
  categoryId: category,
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
  int recordedAt = 0,
}) => Entry(
  recordedAt: recordedAt,
  id: 'e',
  kind: kind,
  amount: amount,
  day: day ?? firstDay,
  fromGoal: fromGoal,
  bucket: bucket,
);

const setAside = GoalMoveKind.setAside;

DebtMove debt(DebtMoveKind kind, int amount, {Day? day, int recordedAt = 0}) =>
    DebtMove(
      kind: kind,
      amount: amount,
      day: day ?? firstDay,
      recordedAt: recordedAt,
    );

MonthSummary summary({
  int? salary = 60000,
  SalaryState salaryState = SalaryState.expected,
  int carryIn = 0,
  BalanceCheck? check,
  int? salaryReceivedAt,
  PreviousMonth? previous,
  List<FixedItem> fixed = const [],
  List<Entry> entries = const [],
  List<GoalMove> goalMoves = const [],
  List<DebtMove> debtMoves = const [],
  Day? today,
}) => MonthSummary.of(
  MonthInput(
    period: april,
    salary: salary,
    salaryState: salaryState,
    carryIn: carryIn,
    check: check,
    salaryReceivedAt: salaryReceivedAt,
    previous: previous,
    fixed: fixed,
    entries: entries,
    goalMoves: goalMoves,
    debtMoves: debtMoves,
  ),
  today: today ?? firstDay,
);

void main() {
  test('bills not paid yet are known for each category', () {
    final month = summary(
      fixed: [
        fixed(100, category: 'home'),
        fixed(30, category: 'home'),
        fixed(70, category: 'home', status: FixedStatus.paid),
        fixed(50, category: 'loans', status: FixedStatus.skipped),
        fixed(40, fromGoal: 15),
      ],
    );
    expect(month.openByCategory['home'], 130);
    expect(month.byCategory['home'], 200);
    expect(month.openByCategory['loans'], 0);
    expect(month.openByCategory[null], 25);
    expect(month.openByCategory.values.reduce((a, b) => a + b), 155);
    expect(month.fixedOpen, 155);
  });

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

  group('bills', () {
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

  group('lent and borrowed', () {
    test('takes money out, and brings it back', () {
      for (final (kind, left) in [
        (DebtMoveKind.lent, 59000),
        (DebtMoveKind.gotBack, 61000),
        (DebtMoveKind.borrowed, 61000),
        (DebtMoveKind.paidBack, 59000),
      ]) {
        final s = summary(debtMoves: [debt(kind, 1000)]);
        expect((s.left, s.lent), (left, 60000 - left), reason: '$kind');
        // Neither spending nor income.
        expect((s.spent, s.moneyIn, s.billsAndSpending), (0, 60000, 0));
      }
    });

    test('lending and getting it back changes nothing', () {
      final s = summary(
        debtMoves: [
          debt(DebtMoveKind.lent, 700),
          debt(DebtMoveKind.gotBack, 700),
        ],
      );
      expect((s.lent, s.left), (0, 60000));
    });

    test('borrowed money can be spent, and is part of the whole', () {
      final s = summary(
        debtMoves: [debt(DebtMoveKind.borrowed, 5000)],
        entries: [entry(63000)],
      );
      expect((s.left, s.isOver, s.moneyToUse), (2000, false, 65000));
      expect(
        summary(debtMoves: [debt(DebtMoveKind.lent, 5000)]).moneyToUse,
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

    test('says what is really there after a day that cost too much', () {
      final today = Day(2027, 4, 12);
      final morning = summary(today: today);
      final (amount: part, :days) = morning.pace!;
      expect((part, days), (morning.perDay, 19));
      MonthSummary after(int spent) => summary(
        entries: [entry(spent, day: today)],
        today: today,
      );
      // Today's part, up to the last bit of it.
      expect(after(part).pace, (amount: part, days: 19));
      // From here on it is about the days from tomorrow on, without a jump.
      final more = after(part + 18).pace!;
      expect(more.days, 18);
      expect(more.amount, inInclusiveRange(part - 1, part));
      final much = after(part * 10);
      expect(much.pace, (amount: much.left ~/ 18, days: 18));
      expect(much.pace!.amount * 18, lessThanOrEqualTo(much.left));
      expect(after(morning.left + 1).pace, (amount: 0, days: 18));
      // On the last day there is no other one.
      final last = Day(2027, 4, 30);
      expect(
        summary(
          entries: [entry(900, day: last)],
          today: last,
        ).pace!.days,
        1,
      );
    });

    test('has no meaning outside the current month', () {
      expect(summary(today: Day(2027, 3, 31)).perDay, isNull);
      expect(summary(today: Day(2027, 3, 31)).pace, isNull);
      expect(summary(today: Day(2027, 5, 1)).perDay, isNull);
    });
  });

  group('balance check', () {
    const paid = FixedStatus.paid;
    const received = SalaryState.received;
    final day12 = Day(2027, 4, 12);
    BalanceCheck check(int inHand) =>
        BalanceCheck(inHand: inHand, day: day12, at: 50);

    test('missing money becomes untracked spending', () {
      // 20,000 in, 6,600 paid and 4,000 spent leave 9,400 in hand, of which
      // 4,000 is for bills.
      MonthSummary month({BalanceCheck? check, List<Entry> later = const []}) =>
          summary(
            salary: 20000,
            salaryState: received,
            fixed: [
              fixed(6600, status: paid),
              fixed(4000),
            ],
            entries: [entry(4000), ...later],
            check: check,
            today: day12,
          );
      expect(month().left, 5400);
      final checked = month(check: check(7100));
      expect((checked.untracked, checked.left), (2300, 3100));

      // A forgotten purchase explains part of it.
      final explained = month(
        check: check(7100),
        later: [entry(800, day: Day(2027, 4, 9), recordedAt: 99)],
      );
      expect((explained.untracked, explained.left), (1500, 3100));

      // A purchase after the check is new spending, also on the same day.
      for (final day in [day12, Day(2027, 4, 13)]) {
        final after = month(
          check: check(7100),
          later: [entry(800, day: day, recordedAt: 99)],
        );
        expect((after.untracked, after.left), (2300, 2300));
      }
    });

    test('money that was lent is not missing', () {
      MonthSummary month(DebtMoveKind kind, int inHand, {Day? day, int? at}) =>
          summary(
            salary: 20000,
            salaryState: received,
            debtMoves: [debt(kind, 3000, day: day, recordedAt: at ?? 0)],
            check: check(inHand),
            today: day12,
          );
      final lent = month(DebtMoveKind.lent, 17000);
      expect((lent.untracked, lent.left), (0, 17000));
      final borrowed = month(DebtMoveKind.borrowed, 23000);
      expect((borrowed.balanceAdjustment, borrowed.left), (0, 23000));
      final unsaid = month(DebtMoveKind.borrowed, 20000);
      expect((unsaid.untracked, unsaid.left), (3000, 20000));

      // Lent after the check, so all of it was still there.
      for (final (day, at) in [(day12, 51), (Day(2027, 4, 13), 0)]) {
        final later = month(DebtMoveKind.lent, 20000, day: day, at: at);
        expect((later.untracked, later.left), (0, 17000));
      }
      final before = month(DebtMoveKind.lent, 17000, day: day12, at: 50);
      expect((before.untracked, before.left), (0, 17000));
    });

    test('starting in the middle of a month', () {
      final s = summary(
        salary: 50000,
        salaryState: received,
        fixed: [
          fixed(20000, status: paid),
          fixed(8000),
        ],
        check: check(12000),
        today: day12,
      );
      expect(s.left, 4000);
    });

    test('a bill paid before the check is not counted twice', () {
      MonthSummary month(int? paidAt) => summary(
        salary: 20000,
        salaryState: received,
        fixed: [
          fixed(
            4000,
            status: paidAt == null ? FixedStatus.open : paid,
            paidAt: paidAt,
          ),
        ],
        check: check(16000),
        today: day12,
      );
      expect((month(null).untracked, month(null).left), (4000, 12000));
      expect((month(50).untracked, month(50).left), (0, 16000));
      expect((month(51).untracked, month(51).left), (4000, 12000));
    });

    test('salary that arrives after the check is new money', () {
      MonthSummary month(SalaryState state, int? at) => summary(
        salary: 20000,
        salaryState: state,
        salaryReceivedAt: at,
        carryIn: 3000,
        check: check(1000),
        today: day12,
      );
      expect(month(SalaryState.expected, null).untracked, 2000);
      expect(month(SalaryState.expected, null).left, 21000);
      expect(month(received, 60).left, 21000);
      // Had it been there already, far more would be missing.
      expect(month(received, 40).left, 1000);
    });

    test('money for last month\'s unpaid rent is still in hand', () {
      MonthSummary month(FixedStatus status, {int? paidAt}) => summary(
        salary: null,
        carryIn: 5000,
        previous: PreviousMonth(
          fixed: [fixed(15000, status: status, paidAt: paidAt)],
        ),
        check: check(20000),
        today: day12,
      );
      expect(month(FixedStatus.open).left, 5000);
      expect(month(paid, paidAt: 60).left, 5000);
      // Paid before, so the 15,000 really are more than expected.
      expect(month(paid, paidAt: 40).left, 20000);
    });

    test('last month\'s salary that came after the check is new money', () {
      MonthSummary month({required int carryIn, required bool isInCarry}) =>
          summary(
            salary: null,
            carryIn: carryIn,
            previous: PreviousMonth(
              salary: 60000,
              salaryReceivedAt: 60,
              isInCarry: isInCarry,
            ),
            check: check(2000),
            today: day12,
          );
      expect(month(carryIn: 2000, isInCarry: false).left, 2000);
      final decidedAgain = month(carryIn: 62000, isInCarry: true);
      expect((decidedAgain.left, decidedAgain.untracked), (62000, 0));
    });

    test('extra money is a correction, not income', () {
      final s = summary(
        salary: 20000,
        salaryState: received,
        check: check(20500),
        today: day12,
      );
      expect((s.balanceAdjustment, s.extraIncome, s.untracked), (500, 0, 0));
      expect(s.left, 20500);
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
        check: random.nextBool()
            ? BalanceCheck(
                inHand: random.nextInt(90000),
                day: firstDay.addDays(random.nextInt(30)),
                at: random.nextInt(100),
              )
            : null,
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
        debtMoves: List.generate(
          random.nextInt(5),
          (_) => debt(
            pick(DebtMoveKind.values),
            1 + random.nextInt(3000),
            day: firstDay.addDays(random.nextInt(30)),
            recordedAt: random.nextInt(100),
          ),
        ),
        today: firstDay.addDays(random.nextInt(30)),
      );

      expect(s.fixed + s.goals + s.spent + s.lent + s.left, s.moneyIn);
      expect(
        s.needs + s.wants + s.savings + s.unsorted,
        s.fixed + s.goals + s.spent,
      );
      // What the arc stands for is as much as its parts, unless it is over.
      if (!s.isOver) {
        expect(
          [
            s.fixed,
            s.goals,
            s.spent,
            s.lent,
            s.left,
          ].fold(0, (sum, part) => sum + max(part, 0)),
          s.moneyToUse,
        );
      }
      expect(s.perDay, greaterThanOrEqualTo(0));
    }
  });

  test('a check knows what was settled early for the month after', () {
    MonthSummary checked(int inHand, List<EarlyMoney> ahead) => MonthSummary.of(
      MonthInput(
        period: april,
        salary: 60000,
        salaryState: SalaryState.received,
        ahead: ahead,
        check: BalanceCheck(inHand: inHand, day: april.lastDay, at: 100),
      ),
      today: april.lastDay,
    );
    const salary = EarlyMoney(charge: -60000, at: 90);
    const rent = EarlyMoney(charge: 20000, at: 100);
    for (final (inHand, ahead) in [
      (120000, [salary]),
      (40000, [rent]),
      (100000, [salary, rent]),
      // After the check it was not seen.
      (60000, const [EarlyMoney(charge: 20000, at: 101)]),
    ]) {
      final s = checked(inHand, ahead);
      expect((s.untracked, s.balanceAdjustment, s.left), (0, 0, 60000));
    }
  });
}
