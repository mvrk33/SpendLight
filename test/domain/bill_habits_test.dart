import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/bill_habits.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/spending_history.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final may = calendar.after(april);

void main() {
  group('a better amount', () {
    /// [paid] is newest first and ends in April. Null is only ticked.
    BetterAmount? better(
      List<int?> paid, {
      int planned = 1000,
      int? lastMay,
      MonthCalendar? months,
      Period? to,
    }) {
      final by = months ?? calendar;
      final target = to ?? may;
      return betterAmount(
        CopyRow(
          source: CopySource(
            seriesId: 's',
            name: 'Power',
            planned: planned,
            actual: paid.firstOrNull,
            categoryId: 'home',
          ),
          state: CopyState.ready,
          dueDates: const [null],
        ),
        paid: [
          for (final (i, amount) in paid.indexed)
            BillPayment(period: by.step(target, -i - 1), actual: amount),
          if (lastMay != null)
            BillPayment(period: by.step(target, -12), actual: lastMay),
        ],
        to: target,
      );
    }

    test('is a new price after two times', () {
      final found = better([1099, 1099, 1000])!;
      expect((found.amount, found.reason), (1099, AmountReason.sameTwice));
      expect(better([1000, 1000]), isNull);
    });

    test('is not learned from one unusual bill', () {
      for (final paid in [
        [1900],
        [1900, 1000],
        [1900, 1000, 1000],
        [1000, 1900, 1000],
      ]) {
        expect(
          better(paid)?.reason,
          paid.first == 1000 ? null : AmountReason.lastPaid,
          reason: '$paid',
        );
      }
    });

    test('is the middle of three that are all higher or all lower', () {
      final up = better([2880, 3900, 2750], planned: 2500)!;
      expect((up.amount, up.reason), (2880, AmountReason.middle));
      expect(up.outOf, [2750, 2880, 3900]);
      expect(better([700, 800, 900])!.amount, 800);
      expect(better([1100, 990, 1200])!.reason, AmountReason.lastPaid);
      // Five percent is enough, a little less is not.
      expect(better([1040, 1050, 1060])!.amount, 1050);
      expect(better([1040, 1049, 1060])!.reason, AmountReason.lastPaid);
    });

    test('needs amounts that were really entered', () {
      expect(better([null, null, null]), isNull);
      expect(better([null, 1099, 1099, 1099]), isNull);
      expect(better([1099, null, 1099, 1100])!.reason, AmountReason.lastPaid);
      expect(better([1200, 1100, null])!.reason, AmountReason.lastPaid);
    });

    test('follows the season', () {
      final found = better([2000, 2200, 2100], planned: 2100, lastMay: 4100)!;
      expect((found.amount, found.reason), (4100, AmountReason.season));
      // Not a season: about the same as always, or a steady rent.
      expect(
        better([2000, 2200, 2100], planned: 2100, lastMay: 2625)!.reason,
        AmountReason.lastPaid,
      );
      expect(better([2100, 2100, 2100], planned: 2100, lastMay: 900), isNull);
      // Already planned for the season.
      expect(better([2000, 2200, 2100], planned: 4100, lastMay: 4100), isNull);
    });

    test('says nothing about a season it does not know', () {
      final paid = [2000, 2200, 2100];
      BetterAmount? season(Period period, int? amount) => betterAmount(
        const CopyRow(
          source: CopySource(
            seriesId: 's',
            name: 'Power',
            planned: 2100,
            categoryId: 'home',
          ),
          state: CopyState.ready,
          dueDates: [null],
        ),
        paid: [
          for (final (i, amount) in paid.indexed)
            BillPayment(period: calendar.step(may, -i - 1), actual: amount),
          BillPayment(period: period, actual: amount),
        ],
        to: may,
      );
      expect(season(calendar.step(may, -12), 4100), isNotNull);
      expect(season(calendar.step(may, -12), null), isNull);
      expect(season(calendar.step(may, -11), 4100), isNull);
      expect(season(calendar.step(may, -13), 4100), isNull);
    });

    test('can be nothing, and can come from nothing', () {
      expect(better([0, 0, 0])!.amount, 0);
      expect(better([0, 0, 0], planned: 0), isNull);
      expect(better([5, 7, 6], planned: 0)!.amount, 6);
    });

    test('knows last year by name after a new start day', () {
      // May 2026 ran on until 24 June, so it is June as well.
      final changed = calendar.changedTo(const StartDay(25), Day(2026, 5, 9));
      final june = changed.containing(Day(2027, 5, 25));
      expect(june.label, (year: 2027, month: 6));
      final found = betterAmount(
        const CopyRow(
          source: CopySource(
            seriesId: 's',
            name: 'Power',
            planned: 2100,
            categoryId: 'home',
          ),
          state: CopyState.ready,
          dueDates: [null],
        ),
        paid: [
          for (final (i, amount) in [2000, 2200, 2100].indexed)
            BillPayment(period: changed.step(june, -i - 1), actual: amount),
          BillPayment(
            period: changed.containing(Day(2026, 5, 9)),
            actual: 4100,
          ),
        ],
        to: june,
      );
      expect(found!.reason, AmountReason.season);
    });

    test('without payments is only what was paid last', () {
      BetterAmount? plain(int? actual) => betterAmount(
        CopyRow(
          source: CopySource(
            seriesId: 's',
            name: 'Power',
            planned: 1000,
            actual: actual,
            categoryId: 'home',
          ),
          state: CopyState.ready,
          dueDates: const [null],
        ),
        paid: const [],
        to: may,
      );
      expect(plain(1099)!.reason, AmountReason.lastPaid);
      expect(plain(1000), isNull);
      expect(plain(null), isNull);
    });
  });

  group('monthly expenses', () {
    var count = 0;
    PastExpense spent(
      Day day, {
      String note = 'Gym',
      int amount = 120000,
      String? category = 'health',
      int fromGoal = 0,
      bool hasMoneyBack = false,
      bool isForOccasion = false,
      bool isForLoan = false,
      bool isSplit = false,
      MonthCalendar? months,
    }) => PastExpense(
      id: '${count++}',
      monthId: (months ?? calendar).containing(day).id,
      day: day,
      amount: amount,
      note: note,
      categoryId: category,
      fromGoal: fromGoal,
      hasMoneyBack: hasMoneyBack,
      isForOccasion: isForOccasion,
      isForLoan: isForLoan,
      isSplit: isSplit,
    );

    /// Once each in February, March and April.
    List<PastExpense> threeTimes({
      String note = 'Gym',
      List<int> amounts = const [120000, 120000, 120000],
      List<int> days = const [5, 5, 5],
      List<String?> categories = const ['health', 'health', 'health'],
    }) => [
      for (var i = 0; i < 3; i++)
        spent(
          Day(2027, 2 + i, days[i]),
          note: note,
          amount: amounts[i],
          category: categories[i],
        ),
    ];

    List<MonthlyExpense> monthly(
      List<PastExpense> expenses, {
      int? salary = 6000000,
      List<KnownBill> bills = const [],
      Period? last,
      MonthCalendar? months,
      Day? coversFrom,
    }) => monthlyExpenses(
      SpendingHistory(
        expenses..sort((a, b) => b.day.compareTo(a.day)),
        coversFrom: coversFrom ?? Day(2026, 4, 1),
      ),
      last: last ?? april,
      calendar: months ?? calendar,
      salary: salary,
      offered: const {'health', 'family', 'transport', 'groceries'},
      bills: bills,
    );

    group('every few months', () {
      List<MonthlyExpense> seldom(
        List<PastExpense> expenses, {
        Period? now,
        List<KnownBill> bills = const [],
        MonthCalendar? months,
      }) => seldomExpenses(
        SpendingHistory(
          expenses..sort((a, b) => b.day.compareTo(a.day)),
          coversFrom: Day(2026, 1, 1),
        ),
        now: now ?? april,
        calendar: months ?? calendar,
        salary: 6000000,
        offered: const {'health', 'family'},
        bills: bills,
      );
      List<PastExpense> fees(
        List<Day> days, {
        List<int> amounts = const [1200000, 1200000, 1200000, 1200000],
      }) => [
        for (final (i, day) in days.indexed)
          spent(day, note: 'School fees', amount: amounts[i]),
      ];

      test('are found with how often they come', () {
        for (final every in [2, 3, 6]) {
          final found = seldom(
            fees([
              for (final ago in [0, 1, 2])
                Day.clamped(2027, 4 - ago * every, 10 - ago),
            ]),
          ).single;
          expect(
            (found.every, found.dueDay, found.label, found.amount),
            (every, 9, 'School fees', 1200000),
          );
          expect(found.latest.day, Day(2027, 4, 10));
        }
      });

      test('need three times with the same time between', () {
        final [a, b, c] = [
          Day(2027, 4, 10),
          Day(2027, 1, 10),
          Day(2026, 10, 10),
        ];
        expect(seldom(fees([a, b, c])), hasLength(1));
        expect(seldom(fees([a, b])), isEmpty);
        // Every four months is no choice for a bill.
        expect(seldom(fees([a, Day(2026, 12, 10), Day(2026, 8, 10)])), isEmpty);
        expect(seldom(fees([a, b, Day(2026, 9, 10)])), isEmpty);
        // Twice in one month, and one a month before the first of them.
        expect(seldom(fees([a, b, b, c])), isEmpty);
        expect(seldom(fees([a, b, c, Day(2026, 9, 10)])), isEmpty);
        expect(seldom(fees([a, b, c, Day(2026, 7, 10)])), hasLength(1));
        // Not in this month, so there is nothing to make a bill of.
        expect(seldom(fees([a, b, c]), now: may), isEmpty);
      });

      test('are as strict as those of every month', () {
        final days = [Day(2027, 4, 10), Day(2027, 1, 10), Day(2026, 10, 10)];
        expect(
          seldom(fees(days, amounts: [1200000, 1500000, 1200000])),
          isEmpty,
        );
        expect(seldom(fees([days[0], Day(2027, 1, 25), days[2]])), isEmpty);
        expect(
          seldom(
            fees(days),
            bills: [(name: 'School fees', categoryId: 'family', amount: 5)],
          ),
          isEmpty,
        );
        // Never at the same time as one of every month.
        expect(monthly(fees(days)), isEmpty);
        expect(seldom(threeTimes()), isEmpty);
      });

      test('go by the months of the user', () {
        final by25 = MonthCalendar(const StartDay(25));
        final found = seldom(
          [
            for (final (day, id) in [
              (Day(2027, 3, 27), '2027-04'),
              (Day(2026, 12, 28), '2027-01'),
              (Day(2026, 9, 26), '2026-10'),
            ])
              PastExpense(
                id: id,
                monthId: by25.containing(day).id,
                day: day,
                amount: 1200000,
                note: 'School fees',
                categoryId: 'family',
              ),
          ],
          now: by25.containing(Day(2027, 3, 27)),
          months: by25,
        ).single;
        expect((found.every, found.dueDay), (3, 27));
      });
    });

    test('leave out what is paid extra on a loan', () {
      List<PastExpense> extra({required bool isForLoan}) => [
        for (var month = 2; month <= 4; month++)
          spent(Day(2027, month, 5), note: 'Car loan', isForLoan: isForLoan),
      ];
      expect(monthly(extra(isForLoan: false)), hasLength(1));
      expect(monthly(extra(isForLoan: true)), isEmpty);
    });

    test('come once in each of three months in a row', () {
      final gym = threeTimes(amounts: [115000, 125000, 120000], days: [3, 9, 5])
        ..add(spent(Day(2027, 1, 5)));
      final found = monthly(gym).single;
      expect(
        (found.key, found.label, found.categoryId, found.amount, found.dueDay),
        ('gym', 'Gym', 'health', 120000, 5),
      );
      expect(found.latest.day, Day(2027, 4, 5));
      expect(monthly(threeTimes().sublist(1)), isEmpty);
      // January, February and April.
      expect(
        monthly([spent(Day(2027, 1, 5)), ...threeTimes()..removeAt(1)]),
        isEmpty,
      );
      expect(
        monthly([
          ...threeTimes(note: 'Vegetables'),
          spent(Day(2027, 3, 20), note: 'vegetables'),
        ]),
        isEmpty,
      );
      // May is not over, so for May they are the three before it.
      expect(monthly(threeTimes(), last: may), isEmpty);
    });

    test('are close in amount and in time', () {
      expect(monthly(threeTimes(amounts: [100000, 90000, 110000])), isNotEmpty);
      expect(monthly(threeTimes(amounts: [100000, 89999, 110000])), isEmpty);
      expect(monthly(threeTimes(days: [3, 10, 5])), isNotEmpty);
      expect(monthly(threeTimes(days: [3, 11, 5])), isEmpty);
    });

    test('leave out what is no bill', () {
      expect(monthly(threeTimes(note: '')), isEmpty);
      expect(monthly(threeTimes(note: '500')), isEmpty);
      for (final categories in [
        ['health', 'family', 'health'],
        ['cash', 'cash', 'cash'],
        [null, null, null],
      ]) {
        expect(monthly(threeTimes(categories: categories)), isEmpty);
      }
      for (final odd in [
        spent(Day(2027, 4, 5), fromGoal: 1),
        spent(Day(2027, 4, 5), hasMoneyBack: true),
        spent(Day(2027, 4, 5), isForOccasion: true),
        spent(Day(2027, 4, 5), isSplit: true),
      ]) {
        expect(monthly([...threeTimes().take(2), odd]), isEmpty);
      }
    });

    test('need a salary, and one percent of it', () {
      expect(monthly(threeTimes(), salary: null), isEmpty);
      expect(monthly(threeTimes(), salary: 0), isEmpty);
      expect(monthly(threeTimes(), salary: 12000000), isNotEmpty);
      expect(monthly(threeTimes(), salary: 12000001), isEmpty);
    });

    test('leave out what is a bill already', () {
      List<MonthlyExpense> beside(String name, String category, int amount) =>
          monthly(
            threeTimes(),
            bills: [(name: name, categoryId: category, amount: amount)],
          );
      expect(beside('Gym membership', 'family', 900), isEmpty);
      expect(beside('Yoga', 'health', 125000), isEmpty);
      expect(beside('Yoga', 'health', 90000), isNotEmpty);
      expect(beside('Yoga', 'family', 120000), isNotEmpty);
    });

    test('say nothing when a month was not read in full', () {
      expect(monthly(threeTimes(), coversFrom: Day(2027, 2, 1)), isNotEmpty);
      expect(monthly(threeTimes(), coversFrom: Day(2027, 3, 1)), isEmpty);
      expect(
        monthlyExpenses(
          SpendingHistory.empty,
          last: april,
          calendar: calendar,
          salary: 6000000,
          offered: const {'health'},
          bills: const [],
        ),
        isEmpty,
      );
    });

    test('are offered with the largest first', () {
      final found = monthly([
        ...threeTimes(),
        ...threeTimes(note: 'Tuition', amounts: [300000, 300000, 300000]),
      ]);
      expect(found.map((e) => e.label), ['Tuition', 'Gym']);
    });

    test('go by budget month, whatever day it starts on', () {
      final from25 = MonthCalendar(const StartDay(25));
      // 30 March and 1 May are in neighbouring months, two days apart.
      final around = [
        for (final day in [Day(2027, 2, 27), Day(2027, 3, 30), Day(2027, 5, 1)])
          spent(day, months: from25),
      ];
      expect(
        monthly(
          around,
          months: from25,
          last: from25.containing(Day(2027, 5, 1)),
        ).single.dueDay,
        30,
      );
      expect(monthly(around, last: may), isEmpty);

      final fromLast = MonthCalendar(StartDay.last);
      final onLast = [
        for (final day in [
          Day(2027, 2, 28),
          Day(2027, 3, 31),
          Day(2027, 4, 30),
        ])
          spent(day, months: fromLast),
      ];
      expect(
        monthly(
          onLast,
          months: fromLast,
          last: fromLast.containing(Day(2027, 4, 30)),
        ),
        hasLength(1),
      );
    });

    test('are not guessed from one longer month', () {
      // March ran on until 24 April, and has two payments.
      final changed = calendar.changedTo(const StartDay(25), Day(2027, 3, 9));
      final gym = [
        for (var month = 1; month <= 5; month++)
          spent(Day(2027, month, 5), months: changed),
      ];
      expect(changed.containing(Day(2027, 4, 5)).id, '2027-03');
      for (final day in [Day(2027, 4, 5), Day(2027, 5, 5)]) {
        expect(
          monthly(gym, months: changed, last: changed.containing(day)),
          isEmpty,
        );
      }
    });

    test('become a bill with the dates of its month', () {
      final gym = monthly(threeTimes(days: [20, 23, 21])).single;
      expect(gym.dueDay, 21);
      final bill = gym.billIn(may, calendar);
      expect((bill.name, bill.planned), ('Gym', 120000));
      expect(bill.dueDates, [Day(2027, 5, 21)]);
    });

    test('at the end of a month are not due earlier each time', () {
      expect(monthly(threeTimes(days: [28, 31, 30])).single.dueDay, 31);

      final fromLast = MonthCalendar(StartDay.last);
      for (final days in [
        [Day(2027, 1, 31), Day(2027, 2, 28), Day(2027, 3, 31)],
        [Day(2027, 2, 28), Day(2027, 3, 31), Day(2027, 4, 30)],
        [Day(2027, 2, 28), Day(2027, 4, 1), Day(2027, 4, 30)],
      ]) {
        final last = fromLast.containing(days.last);
        final gym = monthly(
          [for (final day in days) spent(day, months: fromLast)],
          months: fromLast,
          last: last,
        ).single;
        // On the first days of the month, not four weeks later.
        final next = fromLast.after(last);
        final due = gym.billIn(next, fromLast).dueDates.single!;
        expect(due.daysSince(next.start), lessThan(2), reason: '$days');
      }
    });

    test('become a bill also in a month without such a date', () {
      final changed = MonthCalendar(StartDay.last)
          .changedTo(const StartDay(28), Day(2027, 1, 20));
      final short = changed.containing(Day(2027, 2, 1));
      expect(changed.dueDatesIn(short, 28), isEmpty);
      final gym = monthly(threeTimes(days: [28, 28, 28])).single;
      expect(gym.billIn(short, changed).dueDates, [null]);
    });

    test('are left alone once added in the month being planned', () {
      final gym = [...threeTimes(), spent(Day(2027, 5, 2))];
      expect(monthly(gym), isEmpty);
      // On the Month screen they are still offered, with May as the last one.
      expect(monthly(gym, last: may), hasLength(1));
    });

    test('are a bill already when only the usual words are the same', () {
      List<MonthlyExpense> fees(String bill) => monthly(
        threeTimes(note: 'Fees'),
        bills: [(name: bill, categoryId: 'family', amount: 900)],
      );
      expect(fees('FEES!'), isEmpty);
      expect(fees('School fees'), hasLength(1));
    });

    test('work in Indian scripts', () {
      // Once with an invisible joiner, as some keyboards add it.
      final milk = [
        for (final (i, note) in [
          'दूध वाला',
          'दूध वाला!',
          'दू\u200Dध वाला',
        ].indexed)
          spent(Day(2027, 2 + i, 5), note: note, category: 'groceries'),
      ];
      final found = monthly(milk).single;
      expect(found.key, 'दूध वाला');
      expect(
        monthly(
          milk,
          bills: [(name: 'दूध', categoryId: 'family', amount: 900)],
        ),
        isEmpty,
      );
      // The marks are part of the word: these are two different things.
      expect(
        monthly([
          ...threeTimes(note: 'பால்'),
          ...threeTimes(note: 'பாலா', days: [6, 6, 6]),
        ]),
        hasLength(2),
      );
    });

    test('work with small numbers, for currencies without decimals', () {
      expect(
        monthly(threeTimes(amounts: [10, 11, 9]), salary: 900).single.amount,
        10,
      );
      expect(monthly(threeTimes(amounts: [9, 10, 8]), salary: 800), isEmpty);
    });

    test('are found among many other expenses', () {
      final found = monthly([
        ...threeTimes(),
        for (var i = 0; i < 24000; i++)
          spent(
            Day(2027, 4, 30).addDays(-(i ~/ 70)),
            note: ['Tea', 'Bus', 'Gym snack', 'Shop $i', ''][i % 5],
            amount: 60000 + i,
          ),
      ]);
      expect(found.single.label, 'Gym');
    });
  });
}
