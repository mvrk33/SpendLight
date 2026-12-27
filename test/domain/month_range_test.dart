import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/money.dart';
import 'package:spendlight/domain/month_range.dart';
import 'package:spendlight/domain/month_rules.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));

/// 19 days are left, with this one.
final today = Day(2027, 4, 12);

var _count = 0;
Entry spend(
  int amount,
  Day day, {
  EntryKind kind = EntryKind.expense,
  int fromGoal = 0,
}) => Entry(
  id: '${_count++}',
  kind: kind,
  amount: amount,
  day: day,
  fromGoal: fromGoal,
);

InsightMonth month(
  Period period,
  List<Entry> entries, {
  int? salary = 100000,
  SalaryState salaryState = SalaryState.expected,
  List<FixedItem> fixed = const [],
  List<GoalMove> goalMoves = const [],
  BalanceCheck? check,
  bool needsSetup = false,
  Day? on,
}) => InsightMonth(
  period: period,
  summary: MonthSummary.of(
    MonthInput(
      period: period,
      salary: salary,
      salaryState: salaryState,
      salaryReceivedAt: salaryState == SalaryState.received ? 0 : null,
      entries: entries,
      fixed: fixed,
      goalMoves: goalMoves,
      check: check,
    ),
    today: on ?? today,
  ),
  isEmpty: entries.isEmpty && fixed.isEmpty && check == null,
  needsSetup: needsSetup,
  hasSpending: entries.any((e) => e.amount > e.fromGoal),
  hasGoalPurchases: entries.any((e) => e.fromGoal > 0),
);

/// The months before [now], which spent these amounts on their last day. Null
/// is a month without anything.
List<InsightMonth> older(
  List<int?> oldestFirst, {
  Period? now,
  MonthCalendar? by,
}) => [
  for (final (i, amount) in oldestFirst.indexed)
    () {
      final period = (by ?? calendar).step(
        now ?? april,
        i - oldestFirst.length,
      );
      return month(period, [if (amount != null) spend(amount, period.lastDay)]);
    }(),
];

MonthRange? range(
  InsightMonth now,
  List<InsightMonth> older, {
  Day? on,
  Day? firstLogged,
  int? goalAmount,
}) => MonthRange.of(
  now,
  older: older,
  today: on ?? today,
  firstLogged: firstLogged ?? Day(2020, 1, 1),
  goalAmount: goalAmount,
);

(int, int)? ends(MonthRange? range) =>
    range == null ? null : (range.low, range.high);

void main() {
  test('three full months give a range, two do not', () {
    final now = month(april, [spend(40000, april.start)]);
    expect(range(now, older([20000, 10000])), isNull);
    expect(range(now, older([null, null, null, 20000, 10000])), isNull);
    final found = range(now, older([20000, 15000, 10000]))!;
    expect(ends(found), (40000, 50000));
    expect((found.leastSpent, found.mostSpent), (10000, 20000));
    expect((found.days, found.months, found.areLatest), (19, 3, true));
  });

  test('says when a month in between was left out', () {
    final now = month(april, []);
    MonthRange found(List<int?> spent) => range(now, older(spent))!;
    var r = found([10000, 11000, null, 12000]);
    expect((r.months, r.areLatest), (3, false));
    r = found([10000, 11000, 12000, null]);
    expect((r.months, r.areLatest), (3, false));
    // Nothing is missing in between when only the oldest does not count.
    r = found([null, 10000, 11000, 12000]);
    expect((r.months, r.areLatest), (3, true));
  });

  test('a month begun partway or without spending does not count', () {
    final now = month(april, []);
    final months = older([90000, 10000, 11000, 12000]);
    final first = months.first.period.start;
    var r = range(now, months, firstLogged: first.addDays(5))!;
    expect((r.months, r.mostSpent), (3, 12000));
    // Logging from the third day on missed next to nothing.
    final wide = range(now, months, firstLogged: first.addDays(2));
    expect(wide, isNull, reason: 'The 90,000 count and are too unusual');

    const rent = FixedItem(id: 'r', name: 'Rent', planned: 30000);
    final usual = older([10000, 11000, 12000, 13000]);
    final third = usual[2].period;
    final onlyBills = month(third, [], fixed: [rent]);
    r = range(now, [...usual.take(2), onlyBills, usual.last])!;
    expect((r.months, r.areLatest), (3, false));
    final notSetUp = month(third, [spend(1, third.start)], needsSetup: true);
    r = range(now, [...usual.take(2), notSetUp, usual.last])!;
    expect(r.months, 3);
  });

  test('months of 28, 30 and 31 days compare the same number of days', () {
    // From December to March, 19 days before the end and one day earlier.
    final months = [
      for (var i = -4; i < 0; i++)
        () {
          final period = calendar.step(april, i);
          return month(period, [
            spend(10000 - i * 1000, period.end.addDays(-19)),
            spend(70000, period.end.addDays(-20)),
          ]);
        }(),
    ];
    expect({for (final m in months) m.period.length}, {31, 28});
    final r = range(month(april, []), months)!;
    expect((r.leastSpent, r.mostSpent), (11000, 14000));
    expect(ends(r), (86000, 89000));
  });

  test('works with any start day', () {
    for (final startDay in [const StartDay(25), StartDay.last]) {
      final by = MonthCalendar(startDay);
      final now = by.containing(today);
      final r = range(
        month(now, []),
        older([10000, 20000, 30000], now: now, by: by),
      )!;
      expect(ends(r), (70000, 90000));
      expect(r.days, now.end.daysSince(today));
    }
  });

  test('says nothing in the longer month after a new start day', () {
    final by = calendar.changedTo(const StartDay(15), today);
    final now = by.containing(today);
    expect(now.length, 44);
    final months = older([10000, 11000, 12000], now: now, by: by);
    expect(range(month(now, []), months), isNull);

    // It is no measure for the months after it either.
    final later = by.step(now, 3);
    final on = later.start.addDays(10);
    final r = range(
      month(later, [], on: on),
      older([10000, 11000, 12000, 90000, 13000, 14000], now: later, by: by),
      on: on,
    )!;
    expect((r.months, r.areLatest, r.mostSpent), (5, false, 14000));
  });

  test('a usual expense today changes nothing, a large one does', () {
    final months = older([10000, 15000, 20000]);
    final earlier = spend(30000, april.start);
    (int, int)? after(List<Entry> entries) =>
        ends(range(month(april, [earlier, ...entries]), months));
    expect(after([]), (50000, 60000));
    expect(after([spend(9000, today)]), (50000, 60000));
    // Logged ahead is the same.
    expect(after([spend(9000, today.addDays(4))]), (50000, 60000));
    expect(after([spend(18000, today)]), (50000, 52000));
    // Today took more than the end of any month. Nothing is left to compare.
    expect(after([spend(20000, today)]), isNull);
    expect(after([spend(30000, today)]), isNull);
    // Tomorrow it was spent before the days that are left.
    expect(after([spend(9000, today.addDays(-1))]), (41000, 51000));
  });

  test('money that comes back today counts at once', () {
    final months = older([10000, 15000, 20000]);
    final r = range(
      month(april, [
        spend(30000, april.start),
        spend(5000, today, kind: EntryKind.moneyBack),
      ]),
      months,
    );
    expect(ends(r), (55000, 65000));
  });

  test('more money back than spending at the end counts as nothing', () {
    final period = calendar.before(april);
    final months = [
      ...older([10000, 10000, 10000]).take(2),
      month(period, [
        spend(20000, period.start),
        spend(8000, period.lastDay, kind: EntryKind.moneyBack),
      ]),
    ];
    final r = range(month(april, []), months)!;
    expect((r.leastSpent, r.high), (0, 100000));
  });

  test('missing money is shared by days and counted once', () {
    final march = calendar.before(april);
    // 31,000 are missing, so 1,000 a day.
    final checked = month(
      march,
      [spend(2000, march.lastDay)],
      salaryState: SalaryState.received,
      check: BalanceCheck(inHand: 67000, day: march.lastDay, at: 1),
    );
    expect(checked.summary.untracked, 31000);
    final r = range(month(april, []), [
      ...older([25000, 23000, 1]).take(2),
      checked,
    ])!;
    expect((r.leastSpent, r.mostSpent), (21000, 25000));

    // This month's is already gone from what is left.
    final now = month(
      april,
      [spend(10000, april.start)],
      salaryState: SalaryState.received,
      check: BalanceCheck(inHand: 80000, day: today, at: 1),
    );
    expect(now.summary.untracked, 10000);
    expect(ends(range(now, older([5000, 6000, 8000]))), (72000, 75000));
  });

  test('goal money is taken off once, and the rest of the plan is told', () {
    final months = older([10000, 11000, 12000]);
    MonthRange after(List<GoalMove> moves, {int? goalAmount = 10000}) => range(
      month(april, [], goalMoves: moves),
      months,
      goalAmount: goalAmount,
    )!;
    GoalMove move(GoalMoveKind kind, int amount) =>
        GoalMove(kind: kind, amount: amount, day: today);
    var r = after([]);
    expect((r.high, r.goalsToCome), (90000, 10000));
    r = after([move(GoalMoveKind.setAside, 4000)]);
    expect((r.high, r.goalsToCome), (86000, 6000));
    r = after([move(GoalMoveKind.setAside, 12000)]);
    expect((r.high, r.goalsToCome), (78000, 0));
    // Taking money out does not make the plan any bigger.
    r = after([move(GoalMoveKind.takeOut, 5000)]);
    expect((r.high, r.goalsToCome), (95000, 10000));
    expect(after([], goalAmount: null).goalsToCome, 0);
  });

  test('what a goal paid for is not spending', () {
    final period = calendar.before(april);
    final months = [
      ...older([10000, 11000, 1]).take(2),
      month(period, [
        spend(12000, period.lastDay),
        spend(500000, period.lastDay, fromGoal: 500000),
      ]),
    ];
    final r = range(
      month(april, [spend(80000, today, fromGoal: 80000)]),
      months,
    );
    expect(ends(r), (88000, 90000));
  });

  test('open bills are already taken off', () {
    const rent = FixedItem(id: 'r', name: 'Rent', planned: 30000);
    final r = range(
      month(april, [], fixed: [rent]),
      older([10000, 11000, 12000]),
    );
    expect(ends(r), (58000, 60000));
  });

  test('one unusual month hides a range that would say nothing', () {
    final now = month(april, []);
    expect(ends(range(now, older([10000, 10000, 60000]))), (40000, 90000));
    expect(range(now, older([10000, 10000, 60001])), isNull);
  });

  test('says nothing without a fair base', () {
    final months = older([10000, 11000, 12000]);
    MonthRange? on(int day) {
      final date = Day(2027, 4, day);
      return range(month(april, [], on: date), months, on: date);
    }

    expect([on(3), on(30)], [null, null]);
    expect([on(4)?.days, on(29)?.days], [27, 2]);
    expect(range(month(april, []), months, on: Day(2027, 5, 1)), isNull);
    expect(range(month(april, [], salary: null), months), isNull);
    // Zero is what someone without a regular income enters. More may come.
    final irregular = [spend(90000, april.start, kind: EntryKind.income)];
    expect(range(month(april, irregular, salary: 0), months), isNull);
    for (final (state, expected) in [
      (SalaryState.expected, isNotNull),
      (SalaryState.received, isNotNull),
      (SalaryState.late, isNull),
    ]) {
      expect(range(month(april, [], salaryState: state), months), expected);
    }
    expect(range(month(april, [], needsSetup: true), months), isNull);
    final over = month(april, [spend(100001, april.start)]);
    expect(range(over, months), isNull);
  });

  test('rounds outwards, below zero too', () {
    (int, int)? left(int left, List<int> spent) => ends(
      range(month(april, [spend(100000 - left, april.start)]), older(spent)),
    );
    expect(left(20000, [16880, 15000, 10570]), (3100, 9500));
    expect(left(10000, [12340, 10000, 5570]), (-2400, 4500));
    expect(left(10000, [15990, 15000, 12340]), (-6000, -2300));
    expect(left(10000, [10000, 9995, 9930]), (0, 70));
    expect(left(99000, [500, 300, 1]), (98000, 99000));
    // An amount without decimals is a small number, but works the same.
    expect(left(100, [97, 95, 1]), (3, 99));
    // The amounts behind it are rounded one digit finer.
    final r = range(month(april, []), older([13874, 15000, 20351]))!;
    expect((r.leastSpent, r.mostSpent), (13800, 20400));
  });

  test('one amount is no range', () {
    final now = month(april, []);
    expect(range(now, older([10000, 10000, 10000])), isNull);
    expect(ends(range(now, older([10000, 10000, 10001]))), (89000, 90000));
  });

  test('stays true for the largest amounts', () {
    final r = range(
      month(april, [], salary: maxAmountMinor),
      older([maxAmountMinor ~/ 4, maxAmountMinor ~/ 2, 1]),
    )!;
    expect(ends(r), (maxAmountMinor ~/ 2, maxAmountMinor));
  });

  test('holds for any months, start days and days', () {
    final random = Random(7);
    var shown = 0;
    for (var i = 0; i < 3000; i++) {
      var by = MonthCalendar(
        random.nextInt(4) == 0
            ? StartDay.last
            : StartDay(1 + random.nextInt(28)),
      );
      final on = Day(2027, 1, 1).addDays(random.nextInt(800));
      if (random.nextInt(3) == 0) {
        by = by.changedTo(
          StartDay(1 + random.nextInt(28)),
          on.addDays(-random.nextInt(200)),
        );
      }
      final period = by.containing(on);
      // From yen to large amounts with decimals.
      final unit = [1, 100, 1000][random.nextInt(3)];
      List<Entry> some(Period period, int most) => [
        for (var n = random.nextInt(most); n > 0; n--)
          spend(
            (1 + random.nextInt(900)) * unit,
            period.start.addDays(random.nextInt(period.length)),
            kind: random.nextInt(8) == 0
                ? EntryKind.moneyBack
                : EntryKind.expense,
          ),
      ];
      final months = [
        for (var back = -MonthRange.lookBack; back < 0; back++)
          month(by.step(period, back), some(by.step(period, back), 20), on: on),
      ];
      final entries = some(period, 12);
      final now = month(period, entries, salary: 20000 * unit, on: on);
      final r = range(now, months, on: on);
      if (r == null) continue;
      shown++;
      expect(r.low, lessThan(r.high));
      expect(r.leastSpent, lessThan(r.mostSpent));
      expect(r.leastSpent, greaterThanOrEqualTo(0));
      expect(r.days, inInclusiveRange(2, period.length - 3));
      expect(r.months, inInclusiveRange(3, MonthRange.lookBack));

      // What fits into the lowest end moves nothing, however it is logged.
      final already =
          now.summary.everyday - now.summary.everydayThrough(on.addDays(-1));
      final room = r.leastSpent - already;
      if (already < 0 || room < 1) continue;
      final more = month(
        period,
        [...entries, spend(1 + random.nextInt(room), on)],
        salary: 20000 * unit,
        on: on,
      );
      if (more.summary.isOver) continue;
      expect(ends(range(more, months, on: on)), ends(r));
    }
    expect(shown, greaterThan(500));
  });
}
