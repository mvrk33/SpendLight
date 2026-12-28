import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/year_review.dart';

final calendar = MonthCalendar(const StartDay(1));
final today = Day(2027, 12, 31);

Period month(int number, [int year = 2027]) =>
    calendar.containing(Day(year, number, 1));

/// A month with [bills] and [spent], and 1000 of salary.
InsightMonth lived(
  Period period, {
  int bills = 400,
  int spent = 300,
  int saved = 0,
  int lent = 0,
  int yearly = 0,
  int carryIn = 0,
  int salary = 1000,
  String? category = 'food',
  bool needsSetup = false,
  Day? on,
}) => InsightMonth(
  period: period,
  summary: MonthSummary.of(
    MonthInput(
      period: period,
      salary: salary,
      salaryState: SalaryState.received,
      carryIn: carryIn,
      fixed: [
        if (bills > 0)
          FixedItem(
            id: 'rent',
            name: 'Rent',
            planned: bills,
            categoryId: 'home',
            status: FixedStatus.paid,
          ),
        if (yearly > 0)
          FixedItem(
            id: 'insurance',
            name: 'Insurance',
            planned: yearly,
            categoryId: 'health',
            status: FixedStatus.paid,
          ),
      ],
      entries: [
        if (spent > 0)
          Entry(
            id: 'a',
            kind: EntryKind.expense,
            amount: spent,
            day: period.start,
            categoryId: category,
          ),
      ],
      goalMoves: [
        if (saved != 0)
          GoalMove(
            kind: saved > 0 ? GoalMoveKind.setAside : GoalMoveKind.takeOut,
            amount: saved.abs(),
            day: period.start,
          ),
      ],
      debtMoves: [
        if (lent != 0)
          DebtMove(
            kind: lent > 0 ? DebtMoveKind.lent : DebtMoveKind.borrowed,
            amount: lent.abs(),
            day: period.start,
          ),
      ],
    ),
    today: on ?? today,
  ),
  isEmpty: bills == 0 && spent == 0 && saved == 0,
  needsSetup: needsSetup,
  hasSpending: spent > 0,
  hasUsualBills: bills > 0,
  yearlyBills: {if (yearly > 0) 'insurance'},
);

YearReview review(
  List<InsightMonth> months, {
  List<InsightMonth> before = const [],
  Day? on,
  Day? firstLogged,
  Map<String, Set<int>> yearlyBills = const {},
}) => YearReview.of(
  year: 2027,
  months: months,
  before: before,
  today: on ?? today,
  firstLogged: firstLogged,
  yearlyBills: yearlyBills,
);

void main() {
  group('the months of a year', () {
    test('go by their name, whatever day they start on', () {
      for (final day in [1, 2, 15, 16, 25, 28, 31]) {
        final months = monthsOfYear(
          2027,
          MonthCalendar(StartDay.fromStored(day)),
        );
        expect(
          [for (final m in months) m.label.month],
          [for (var i = 1; i <= 12; i++) i],
          reason: 'starting on $day',
        );
        expect({for (final m in months) m.label.year}, {2027});
      }
    });

    test('leave none out and count none twice when the start changes', () {
      for (final to in [1, 10, 16, 25, 31]) {
        for (final from in [1, 14, 28]) {
          for (final changed in [Day(2026, 12, 20), Day(2027, 1, 3)]) {
            final calendar = MonthCalendar(StartDay(from))
                .changedTo(StartDay.fromStored(to), changed);
            final all = [
              for (final year in [2025, 2026, 2027, 2028])
                ...monthsOfYear(year, calendar),
            ];
            for (var i = 1; i < all.length; i++) {
              expect(all[i].start, all[i - 1].end, reason: '$from to $to');
            }
          }
        }
      }
    });

    test('of the year before are only those that can be compared', () {
      final before = sameMonthsBefore(
        [month(1), month(2), month(3)],
        calendar,
        oldest: month(2, 2026),
      );
      expect([for (final m in before) m.id], ['2026-02', '2026-03']);
    });

    test('of the year before have no gap after a new start day', () {
      // March runs on into April, so no month of 2027 is called April.
      final changed = MonthCalendar(const StartDay(10))
          .changedTo(const StartDay(20), Day(2027, 3, 12));
      final months = monthsOfYear(2027, changed);
      expect([for (final m in months) m.label.month], isNot(contains(4)));
      final before = sameMonthsBefore(
        months,
        changed,
        oldest: monthsOfYear(2026, changed).first,
      );
      expect(before, monthsOfYear(2026, changed));
    });
  });

  group('the sum', () {
    test('adds up, also over its months', () {
      final year = review([
        lived(month(1), saved: 100),
        lived(month(2), bills: 500, spent: 200),
        lived(month(3), spent: 900, saved: -50),
      ]);
      final totals = year.totals;
      expect(totals.moneyIn, 3000);
      expect(totals.bills, 1300);
      expect(totals.spending, 1400);
      expect(totals.setAside, 50);
      expect(totals.left, 250);
      expect(
        totals.left,
        totals.moneyIn - totals.bills - totals.spending - totals.setAside,
      );
      expect(totals.byCategory, {'home': 1300, 'food': 1400});
      expect(totals.categories(['home', 'food']), ['food', 'home']);
    });

    test('has a place for what was lent or borrowed', () {
      final year = review([
        lived(month(1), lent: 100),
        lived(month(2), saved: 50),
        lived(month(3), lent: -20),
      ]);
      final totals = year.totals;
      expect([for (final m in year.months) m.lent], [100, 0, -20]);
      expect(totals.lent, 80);
      expect(
        totals.left,
        totals.moneyIn -
            totals.bills -
            totals.spending -
            totals.setAside -
            totals.lent,
      );
      // It is no spending.
      expect(totals.billsAndSpending, 2100);
    });

    test('counts money that was brought over only once', () {
      final year = review([
        // From December, so it did come in for this year.
        lived(month(1), carryIn: 70),
        lived(month(2), carryIn: 370),
        lived(month(3), carryIn: 670),
      ]);
      expect(year.totals.moneyIn, 3070);
      expect(year.totals.left, 3070 - 2100);
      expect(year.totals.broughtIn, 70);
      expect(year.hasInnerCarry, isTrue);
      expect([for (final m in year.months) m.left], [370, 300, 300]);
      // What March had left is what the year has left.
      expect(year.months.last.summary.left, year.totals.left);
    });

    test('keeps what came over from a month that does not count', () {
      final year = review([
        lived(month(1)),
        lived(month(2), needsSetup: true),
        lived(month(3), carryIn: 200),
      ]);
      expect(year.totals.moneyIn, 2200);
      expect(year.totals.broughtIn, 200);
      expect(year.hasInnerCarry, isFalse);
    });

    test('counts once what passed through a month that does not count', () {
      final year = review([
        lived(month(1)),
        // Nothing but its salary and the 300 that January had left.
        lived(month(2), bills: 0, spent: 0, carryIn: 300),
        lived(month(3), carryIn: 1300),
      ]);
      expect(year.totals.moneyIn, 3000);
      expect(year.totals.broughtIn, 1000);
      expect(year.totals.left, year.months.last.summary.left);
      // Started fresh, March has nothing of January in it.
      final fresh = review([
        lived(month(1)),
        lived(month(2), bills: 0, spent: 0, carryIn: 300),
        lived(month(3)),
      ]);
      expect(fresh.totals.moneyIn, 2000);
      expect(fresh.totals.left, 600);
    });

    test('takes no salary from months with nothing in them', () {
      final year = review([
        lived(month(1), bills: 0, spent: 0),
        lived(month(2)),
      ]);
      expect(year.totals.moneyIn, 1000);
      expect(year.leftOut, isEmpty);
      expect(review([lived(month(1), bills: 0, spent: 0)]).isEmpty, isTrue);
    });

    test('names months without bills instead of counting them', () {
      final year = review([
        lived(month(1)),
        lived(month(2), bills: 0, needsSetup: true),
        // Also the current one.
        lived(month(3), bills: 0, needsSetup: true),
      ], on: Day(2027, 3, 5));
      expect([for (final m in year.leftOut) m.id], ['2027-02', '2027-03']);
      expect(year.totals.spending, 300);
      expect(year.isGoingOn, isTrue);
    });

    test('says which months are not the whole story', () {
      final year = review([
        lived(month(4)),
        lived(month(5), spent: 0),
        lived(month(6)),
      ], firstLogged: Day(2027, 4, 12));
      expect([for (final m in year.partial) m.id], ['2027-04', '2027-05']);
      expect(year.isGoingOn, isFalse);
    });
  });

  group('the most expensive month', () {
    test('is the one with the most bills and spending', () {
      final year = review([
        lived(month(1)),
        lived(month(2), spent: 800),
        lived(month(3)),
      ]);
      expect(year.mostExpensive?.period, month(2));
    });

    test('is not named when it is alone, shared, or longer than others', () {
      expect(review([lived(month(1))]).mostExpensive, isNull);
      expect(review([lived(month(1)), lived(month(2))]).mostExpensive, isNull);
      final long = Period(Day(2027, 1, 1), Day(2027, 3, 1));
      expect(
        review([lived(long, spent: 900), lived(month(3))]).mostExpensive,
        isNull,
      );
    });
  });

  group('the year before', () {
    List<InsightMonth> year(
      int year,
      List<int> months, {
      int spent = 300,
      int bills = 400,
    }) => [
      for (final number in months)
        lived(month(number, year), spent: spent, bills: bills),
    ];

    test('is compared by equal months that are complete', () {
      final comparison = review(
        [
          ...year(2027, [1, 2, 3, 4], spent: 350),
          lived(month(5), spent: 0),
        ],
        before: year(2026, [2, 3, 4, 5]),
        firstLogged: Day(2026, 1, 1),
      ).comparison!;
      expect(
        [for (final m in comparison.months) m.id],
        ['2027-02', '2027-03', '2027-04'],
      );
      expect(comparison.now.billsAndSpending, 2250);
      expect(comparison.before.billsAndSpending, 2100);
      expect(comparison.changes, [(id: 'food', now: 1050, before: 900)]);
    });

    test('leaves out the month that is going on', () {
      final now = year(2027, [1, 2, 3]);
      final before = year(2026, [1, 2, 3]);
      expect(
        review(now, before: before, on: Day(2027, 3, 30)).comparison,
        isNull,
      );
      expect(
        review(now, before: before, on: Day(2027, 4, 1)).comparison,
        isNotNull,
      );
    });

    test('is not compared with fewer than three months', () {
      final shown = review(year(2027, [1, 2]), before: year(2026, [1, 2]));
      expect(shown.comparison, isNull);
      expect(shown.hasYearBefore, isTrue);
      expect(review(year(2027, [1, 2, 3])).hasYearBefore, isFalse);
    });

    test('is not compared by a month of another length', () {
      final comparison = review([
        ...year(2027, [1, 2, 3]),
        lived(Period(Day(2027, 4, 1), Day(2027, 5, 10))),
      ], before: year(2026, [1, 2, 3, 4])).comparison!;
      expect(comparison.months, hasLength(3));
    });

    test('is not compared by months from before bills were added', () {
      final now = year(2027, [1, 2, 3]);
      final before = year(2026, [1, 2, 3], bills: 0);
      expect(review(now, before: before).comparison, isNull);
      // Someone who never adds bills can compare all the same.
      final without = year(2027, [1, 2, 3], bills: 0);
      expect(review(without, before: before).comparison, isNotNull);
    });

    group('with a bill of once a year', () {
      List<InsightMonth> quarter(int year, {int? withBill}) => [
        for (final number in [1, 2, 3, 4])
          lived(month(number, year), yearly: number == withBill ? 5000 : 0),
      ];
      List<int>? compared(
        int? now,
        int? before, {
        Set<int> years = const {2026, 2027},
      }) => review(
        quarter(2027, withBill: now),
        before: quarter(2026, withBill: before),
        yearlyBills: {'insurance': years},
      ).comparison?.months.map((m) => m.label.month).toList();

      test('is fair when it came in both', () {
        expect(compared(3, 3), [1, 2, 3, 4]);
        expect(compared(2, 3), [1, 2, 3, 4]);
      });

      test('leaves its month out when it came in another one', () {
        // Due in May this year, so it is still to come.
        expect(compared(null, 3), [1, 2, 4]);
        expect(compared(1, null), [2, 3, 4]);
      });

      test('shows one that is new, or that has ended', () {
        expect(compared(1, null, years: {2027}), [1, 2, 3, 4]);
        expect(compared(null, 1, years: {2026}), [1, 2, 3, 4]);
      });

      test('does not take it for the bills of every month', () {
        final before = [
          for (final number in [1, 2, 3])
            lived(month(number, 2026), bills: 0, yearly: 5000),
        ];
        final now = [
          for (final number in [1, 2, 3]) lived(month(number), yearly: 5000),
        ];
        expect(review(now, before: before).comparison, isNull);
      });
    });

    test('names only categories that differ enough, up or down', () {
      final comparison = review(
        [
          for (final number in [1, 2, 3])
            lived(month(number), bills: 10010, spent: 500, category: 'fun'),
        ],
        before: [
          for (final number in [1, 2, 3])
            lived(month(number, 2026), bills: 10000, spent: 900),
        ],
      ).comparison!;
      expect(comparison.changes, [
        (id: 'food', now: 0, before: 2700),
        (id: 'fun', now: 1500, before: 0),
      ]);
    });
  });

  group('bills that went up', () {
    List<BillPrice> paid(
      Map<Period, int> amounts, {
      Map<Period, int> planned = const {},
      String id = 'a',
      BillRhythm rhythm = const BillRhythm.monthly(null),
    }) => [
      for (final MapEntry(key: period, value: amount) in amounts.entries)
        BillPrice(
          seriesId: id,
          name: 'Bill $id',
          period: period,
          amount: amount,
          planned: planned[period] ?? 100,
          day: period.start,
          rhythm: rhythm,
        ),
    ];

    test('are found by their new price', () {
      final bill = dearerBills(
        paid({month(1): 100, month(2): 100, month(3): 109, month(4): 109}),
        2027,
      ).single;
      expect((bill.before, bill.now, bill.more), (100, 109, 9));
      expect(bill.since, month(3));
    });

    test('also when that was in January', () {
      final bill = dearerBills(
        paid({
          month(11, 2026): 100,
          month(12, 2026): 100,
          month(1): 120,
          month(2): 120,
        }),
        2027,
      ).single;
      expect(bill.since, month(1));
    });

    test('but not when it was the year before', () {
      final prices = paid({
        month(10, 2026): 100,
        month(11, 2026): 100,
        month(12, 2026): 120,
        month(1): 120,
      });
      expect(dearerBills(prices, 2027), isEmpty);
    });

    test('one payment counts only as the plan says', () {
      final amounts = {month(1): 100, month(2): 100, month(3): 130};
      expect(dearerBills(paid(amounts), 2027), isEmpty);
      expect(
        dearerBills(paid(amounts, planned: {month(3): 130}), 2027).single.now,
        130,
      );
    });

    test('a bill that changes every time has no price', () {
      expect(
        dearerBills(
          paid({
            month(1): 210,
            month(2): 180,
            month(3): 260,
            month(4): 340,
            month(5): 340,
          }),
          2027,
        ),
        isEmpty,
      );
    });

    test('cheaper ones and those that came back down are left out', () {
      expect(
        dearerBills([
          ...paid({month(1): 100, month(2): 100, month(3): 90, month(4): 90}),
          ...paid({
            month(1): 100,
            month(2): 100,
            month(3): 150,
            month(4): 150,
            month(5): 100,
            month(6): 100,
          }, id: 'b'),
        ], 2027),
        isEmpty,
      );
    });

    test('one of once a year needs no second payment', () {
      const yearly = BillRhythm(BillRepeat.month, 12, null);
      final bill = dearerBills(
        paid({month(3, 2026): 100, month(4): 130}, rhythm: yearly),
        2027,
      ).single;
      expect((bill.before, bill.now, bill.since), (100, 130, month(4)));
      expect(dearerBills(paid({month(4): 130}, rhythm: yearly), 2027), isEmpty);
      expect(
        dearerBills(
          paid({month(3, 2026): 100, month(3): 100}, rhythm: yearly),
          2027,
        ),
        isEmpty,
      );
    });

    test('a bill that comes less often now did not go up', () {
      BillPrice week(Day day, int amount) => BillPrice(
        seriesId: 'maid',
        name: 'Maid',
        period: calendar.containing(day),
        amount: amount,
        planned: amount,
        day: day,
      );
      expect(
        dearerBills([
          for (var i = 0; i < 9; i++) week(Day(2027, 1, 1).addDays(i * 7), 500),
          week(Day(2027, 3, 12), 2200),
          week(Day(2027, 4, 12), 2200),
        ], 2027),
        isEmpty,
      );
      // Every month before, and all at once now.
      expect(
        dearerBills(
          paid({
            for (var i = 1; i <= 12; i++) month(i, 2026): 100,
            month(1): 1200,
          }, rhythm: const BillRhythm(BillRepeat.month, 12, null)),
          2027,
        ),
        isEmpty,
      );
      // Paid on the 28th until now, and on the 5th from here on.
      expect(
        dearerBills([
          for (final (day, amount) in [
            (Day(2027, 2, 28), 100),
            (Day(2027, 3, 28), 100),
            (Day(2027, 4, 5), 120),
            (Day(2027, 5, 5), 120),
          ])
            week(day, amount),
        ], 2027).single.more,
        20,
      );
    });

    test('a weekly one goes by what each payment costs', () {
      const weekly = BillRhythm(BillRepeat.week, 1, null);
      final bill = dearerBills([
        for (var i = 0; i < 12; i++)
          BillPrice(
            seriesId: 'maid',
            name: 'Maid',
            period: calendar.containing(Day(2027, 1, 1).addDays(i * 7)),
            amount: i < 6 ? 500 : 600,
            planned: 500,
            day: Day(2027, 1, 1).addDays(i * 7),
            rhythm: weekly,
          ),
      ], 2027).single;
      expect((bill.before, bill.now, bill.since), (500, 600, month(2)));
    });

    test('the largest rise is first', () {
      final bills = dearerBills([
        ...paid({month(1): 100, month(2): 100, month(3): 110, month(4): 110}),
        ...paid({
          month(1): 100,
          month(2): 100,
          month(3): 150,
          month(4): 150,
        }, id: 'b'),
      ], 2027);
      expect([for (final bill in bills) bill.more], [50, 10]);
    });
  });

  group('finished goals', () {
    GoalPast goal(
      List<(Period, int)> moves, {
      int opening = 0,
      bool isDone = false,
    }) => GoalPast(
      name: 'Trip',
      type: GoalType.trip,
      target: 1000,
      opening: opening,
      isDone: isDone,
      moves: [
        for (final (period, charge) in moves) (period: period, charge: charge),
      ],
    );

    test('are those that got everything in this year', () {
      final found = finishedGoals([
        goal([(month(11, 2026), 600), (month(2), 400)]),
        goal([(month(11, 2026), 1000), (month(2), 100)]),
        goal([(month(2), 999)]),
        goal([(month(3), 1)], opening: 1000),
      ], 2027);
      expect([for (final goal in found) goal.period], [month(2)]);
    });

    test('are not those whose money was taken out again', () {
      final moves = [(month(2), 1000), (month(3), -200)];
      expect(finishedGoals([goal(moves)], 2027), isEmpty);
      // Then it was what was left over at the end.
      expect(
        finishedGoals([goal(moves, isDone: true)], 2027).single.period,
        month(2),
      );
      expect(
        finishedGoals([
          goal([...moves, (month(6), 200)]),
        ], 2027).single.period,
        month(6),
      );
    });

    test('are not those that were given up', () {
      expect(
        finishedGoals([
          goal([(month(2), 300), (month(3), -300)], isDone: true),
        ], 2027),
        isEmpty,
      );
    });
  });

  test('a leftover that goes from month to month counts once', () {
    final random = Random(2);
    for (var run = 0; run < 200; run++) {
      var carryIn = 0;
      final months = <InsightMonth>[];
      for (var number = 1; number <= 12; number++) {
        final now = lived(
          month(number),
          bills: random.nextInt(900),
          spent: 1 + random.nextInt(900),
          saved: 1 + random.nextInt(300),
          lent: 1 + random.nextInt(300),
          carryIn: carryIn,
        );
        months.add(now);
        carryIn = random.nextInt(4) == 0 ? 0 : now.summary.left;
      }
      final totals = YearReview.of(
        year: 2027,
        months: months,
        before: const [],
        today: today,
        firstLogged: null,
      ).totals;
      expect((totals.moneyIn, totals.broughtIn), (12000, 0));
      expect(
        totals.bills +
            totals.spending +
            totals.setAside +
            totals.lent +
            totals.left,
        totals.moneyIn,
      );
    }
  });
}
