import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart' show builtInCategories;
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/spending_history.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/yearly_costs.dart';

final today = Day(2027, 4, 12);
const salary = 100000;
const all = SuggestionChoices();

void main() {
  group('just paid', () {
    var count = 0;
    PastExpense spent(
      String note, {
      Day? day,
      int amount = 12400,
      int fromGoal = 0,
      bool hasMoneyBack = false,
    }) => PastExpense(
      id: '${count++}',
      monthId: '${day ?? today}'.substring(0, 7),
      day: day ?? today,
      amount: amount,
      note: note,
      categoryId: 'family',
      fromGoal: fromGoal,
      hasMoneyBack: hasMoneyBack,
    );

    YearlyCost? asked(
      List<PastExpense> expenses, {
      int? salary = salary,
      List<String> planned = const [],
      SuggestionChoices choices = all,
      StartDay startDay = const StartDay(1),
    }) => yearlyCostJustPaid(
      SpendingHistory(
        expenses..sort((a, b) => b.day.compareTo(a.day)),
        coversFrom: Day(2026, 4, 1),
      ),
      today: today,
      calendar: MonthCalendar(startDay),
      salary: salary,
      planned: planned,
      choices: choices,
    );

    test('asks for clear words only', () {
      for (final note in [
        'LIC premium',
        'health insurance',
        'School fees, Anu',
        'Car service 2',
        'Policy premium',
        'गाड़ी का बीमा',
        'स्कूल की फ़ीस',
        'Bike ki service',
      ]) {
        expect(asked([spent(note)])?.name, note);
      }
      for (final note in [
        'premium petrol',
        'YouTube Premium',
        'police',
        'cinema admission',
        'policy',
        'Scar service',
        '',
      ]) {
        expect(asked([spent(note)]), isNull, reason: note);
      }
    });

    test('needs a salary and an amount that matters', () {
      expect(asked([spent('LIC')], salary: null), isNull);
      expect(asked([spent('LIC')], salary: 0), isNull);
      expect(asked([spent('LIC', amount: 999)]), isNull);
      expect(asked([spent('LIC', amount: 1000)]), isNotNull);
    });

    test('leaves out what is old, still to come, or not all paid', () {
      expect(asked([spent('LIC', day: today.addDays(-8))]), isNull);
      expect(asked([spent('LIC', day: today.addDays(-7))]), isNotNull);
      expect(asked([spent('LIC', day: today.addDays(1))]), isNull);
      expect(asked([spent('LIC', fromGoal: 5)]), isNull);
      expect(asked([spent('LIC', hasMoneyBack: true)]), isNull);
    });

    test('is not asked for what comes every month', () {
      PastExpense fees(int month) =>
          spent('School fees', day: Day(2027, month, 5));
      expect(asked([fees(1), fees(2), fees(3), spent('School fees')]), isNull);
      expect(asked([fees(1), fees(3), spent('School fees')]), isNull);
      expect(asked([fees(3), spent('School fees')]), isNotNull);
      // Twice in one month is one month.
      expect(asked([fees(3), fees(3), spent('School fees')]), isNotNull);
    });

    test('is not asked for what comes more than once a year', () {
      PastExpense fees(int year, int month) =>
          spent('School fees', day: Day(year, month, 5));
      expect(asked([fees(2027, 1), spent('School fees')]), isNull);
      expect(asked([fees(2026, 10), spent('School fees')]), isNull);
      // A year ago, or the insurance of a second car last month.
      expect(asked([fees(2026, 4), spent('School fees')]), isNotNull);
      expect(asked([fees(2026, 5), spent('School fees')]), isNotNull);
      expect(asked([fees(2027, 3), spent('School fees')]), isNotNull);
    });

    test('goes by the months of the user', () {
      final fees = [
        spent('School fees', day: Day(2027, 3, 11)),
        spent('School fees', day: Day(2027, 3, 9)),
        spent('School fees'),
      ];
      expect(asked([...fees]), isNotNull);
      expect(asked([...fees], startDay: const StartDay(10)), isNull);
    });

    test('is not asked when there is a goal or a bill for it', () {
      expect(asked([spent('LIC premium')], planned: ['LIC']), isNull);
      expect(asked([spent('LIC premium')], planned: ['Rent']), isNotNull);
    });

    test('remembers No, and asks once in seven days', () {
      final expenses = [
        spent('LIC premium', day: today.addDays(-2)),
        spent('Road tax'),
      ];
      // The first question stays until it is answered.
      final first = asked(expenses)!;
      expect(first.name, 'LIC premium');
      SuggestionChoices no(int daysAgo, {SuggestionChoices from = all}) =>
          SuggestionChoices.fromStored(
            from
                .sayingNo(
                  SuggestionKind.yearly,
                  first.about,
                  today.addDays(-daysAgo),
                )
                .toStored(today),
          );
      expect(asked(expenses, choices: no(0)), isNull);
      expect(asked(expenses, choices: no(6)), isNull);
      expect(asked(expenses, choices: no(7))!.name, 'Road tax');
      expect(asked([expenses.last], choices: no(300)), isNull);
      // The clock was a year ahead when it was answered.
      expect(asked(expenses, choices: no(-365))!.name, 'Road tax');
      // A No to something else does not count.
      expect(
        asked(
          expenses,
          choices: all.sayingNo(SuggestionKind.monthly, 'lic premium', today),
        ),
        isNotNull,
      );
      final off = all.turned(SuggestionKind.yearly, on: false);
      expect(asked(expenses, choices: off), isNull);
    });
  });

  test('comes again counted from the day it was paid', () {
    YearlyCost paid(Day day) => YearlyCost(
      id: '',
      about: '',
      name: '',
      amount: 1,
      paidOn: day,
      years: 0,
    );
    final august = paid(Day(2026, 8, 31));
    final then = Day(2026, 9, 2);
    expect(august.next(then), Day(2027, 8, 31));
    expect(august.next(then, months: 6), Day(2027, 2, 28));
    expect(august.next(then, months: 3), Day(2026, 11, 30));
    expect(august.next(then, months: 24), Day(2028, 8, 31));
    expect(paid(Day(2028, 2, 29)).next(Day(2028, 3, 1)), Day(2029, 2, 28));
    // Never in the past, however long ago it was.
    expect(paid(Day(2026, 6, 12)).next(today, months: 3), Day(2027, 6, 12));
    expect(paid(Day(2026, 6, 12)).next(today, months: 5), Day(2027, 4, 12));
  });

  group('coming up', () {
    PastPayment paid(
      String name, {
      Day? day,
      int amount = 14200,
      String? builtIn = 'transport',
    }) {
      final on = day ?? Day(2026, 6, 12);
      return PastPayment(
        id: '$name $on',
        monthId: '$on'.substring(0, 7),
        day: on,
        amount: amount,
        name: name,
        builtIn: builtIn,
      );
    }

    List<YearlyCost> coming(
      List<PastPayment> payments, {
      List<(Day, bool)> also = const [],
      int? salary = salary,
      List<String> planned = const [],
      SuggestionChoices choices = all,
    }) => yearlyCostsComing(
      YearAgo(
        payments: payments,
        seen: [
          for (final p in payments) ...[
            (key: p.key, monthId: p.monthId, day: p.day, isPaid: true),
            for (final (day, isPaid) in also)
              (
                key: p.key,
                monthId: '$day'.substring(0, 7),
                day: day,
                isPaid: isPaid,
              ),
          ],
        ],
      ),
      today: today,
      salary: salary,
      planned: planned,
      choices: choices,
    );

    test('shows clear words after one year', () {
      final [cost] = coming([paid('Car insurance')]);
      expect(
        (cost.name, cost.amount, cost.next(today), cost.years),
        ('Car insurance', 14200, Day(2027, 6, 12), 1),
      );
      expect(
        coming([paid('Health insurance', builtIn: 'health')]),
        hasLength(1),
      );
    });

    test('never shows one large expense of a year ago', () {
      for (final (name, category) in [
        ('Wedding', 'family'),
        ('Sofa', 'home'),
        ('Hospital', 'health'),
        ('Flight', 'fun'),
        ('', 'family'),
      ]) {
        expect(coming([paid(name, builtIn: category)]), isEmpty, reason: name);
      }
    });

    test('shows what was also paid two years ago, give or take weeks', () {
      final gift = [paid('Birthday gift', builtIn: 'gifts')];
      expect(coming(gift, also: [(Day(2025, 5, 22), true)]).single.years, 2);
      expect(coming(gift, also: [(Day(2025, 7, 3), true)]), hasLength(1));
      expect(coming(gift, also: [(Day(2025, 5, 21), true)]), isEmpty);
      expect(coming(gift, also: [(Day(2025, 7, 4), true)]), isEmpty);
      // A bill that was never paid says nothing.
      expect(coming(gift, also: [(Day(2025, 6, 12), false)]), isEmpty);
      expect(
        coming(
          [paid('Hospital', builtIn: 'health')],
          also: [(Day(2025, 6, 12), true)],
        ),
        isEmpty,
      );
    });

    test('leaves out what is there in another month', () {
      final cost = [paid('Car insurance')];
      for (final day in [
        Day(2026, 3, 12),
        Day(2026, 7, 1),
        Day(2027, 4, 2),
        Day(2027, 6, 1),
      ]) {
        expect(coming(cost, also: [(day, false)]), isEmpty, reason: '$day');
      }
      expect(coming(cost, also: [(Day(2026, 3, 11), true)]), hasLength(1));
      expect(coming(cost, also: [(Day(2026, 6, 2), true)]), hasLength(1));
    });

    test('looks 14 to 90 days ahead', () {
      List<YearlyCost> on(Day day) => coming([paid('Road tax', day: day)]);
      expect(on(Day(2026, 4, 25)), isEmpty);
      expect(on(Day(2026, 4, 26)), hasLength(1));
      expect(on(Day(2026, 7, 11)), hasLength(1));
      expect(on(Day(2026, 7, 12)), isEmpty);
    });

    test('needs a salary and a large amount', () {
      expect(coming([paid('LIC')], salary: null), isEmpty);
      expect(coming([paid('LIC')], salary: 0), isEmpty);
      expect(coming([paid('LIC', amount: 4999)]), isEmpty);
      expect(coming([paid('LIC', amount: 5000)]), hasLength(1));
    });

    test('leaves out Cash, Card bill, goals and bills', () {
      expect(coming([paid('LIC', builtIn: 'cash')]), isEmpty);
      expect(coming([paid('LIC', builtIn: 'cardBill')]), isEmpty);
      expect(coming([paid('LIC premium')], planned: ['Lic']), isEmpty);
      final keys = {for (final (key, _) in builtInCategories) key};
      expect(keys, containsAll(['cash', 'cardBill', 'health']));
    });

    test('shows the nearest two, and the next after Not this year', () {
      final costs = [
        paid('Road tax', day: Day(2026, 7, 1)),
        paid('LIC', day: Day(2026, 5, 1)),
        paid('Bike service', day: Day(2026, 6, 1)),
      ];
      final found = coming(costs);
      expect([for (final c in found) c.name], ['LIC', 'Bike service']);
      final no = all.sayingNo(SuggestionKind.yearly, found.first.about, today);
      expect(
        [for (final c in coming(costs, choices: no)) c.name],
        ['Bike service', 'Road tax'],
      );
      final off = all.turned(SuggestionKind.yearly, on: false);
      expect(coming(costs, choices: off), isEmpty);
    });

    test('knows names in Indian scripts', () {
      final gift = paid('ദീപാവലി സമ്മാനം', builtIn: 'gifts');
      expect(coming([gift], also: [(Day(2025, 6, 20), true)]), hasLength(1));
      expect(
        coming(
          [gift],
          also: [(Day(2025, 6, 20), true)],
          planned: ['സമ്മാനം ദീപാവലി'],
        ),
        isEmpty,
      );
      expect(coming([paid('LIC किस्त')]), hasLength(1));
    });

    test('shows the next one instead of what is planned', () {
      final costs = [
        paid('LIC', day: Day(2026, 5, 1)),
        paid('Bike service', day: Day(2026, 6, 1)),
        paid('Road tax', day: Day(2026, 7, 1)),
      ];
      expect(
        [
          for (final c in coming(costs, planned: ['LIC premium'])) c.name,
        ],
        ['Bike service', 'Road tax'],
      );
    });

    test('keeps its promise of 14 to 90 days at every date', () {
      for (var i = 0; i < 366 * 4; i++) {
        final now = Day(2027, 1, 1).addDays(i);
        final window = yearAgoWindow(now);
        for (final day in [window.start, window.lastDay]) {
          final cost = YearlyCost(
            id: 'id',
            about: '',
            name: '',
            amount: 1,
            paidOn: day,
            years: 1,
          );
          // A leap day in between can move it by one.
          expect(
            cost.next(now).daysSince(now),
            inInclusiveRange(13, 91),
            reason: '$now $day',
          );
          // Three weeks around the day two years ago have to be read as well.
          final before = Day.clamped(day.year - 1, day.month, day.day);
          expect(yearlySeenFrom(now) <= before.addDays(-21), isTrue);
        }
      }
    });

    test('is quick with many different costs', () {
      final many = [
        for (var i = 0; i < 2500; i++)
          paid(
            'Gift ${String.fromCharCodes([97 + i % 26, 97 + i ~/ 26 % 26, 97 + i ~/ 676])}',
            day: Day(2026, 5, 1),
          ),
      ];
      final past = YearAgo(
        payments: many,
        seen: [
          for (final p in many)
            for (var i = 0; i < 9; i++)
              (
                key: p.key,
                monthId: '2025-05',
                day: Day(2025, 5, 1),
                isPaid: true,
              ),
        ],
      );
      final watch = Stopwatch()..start();
      final found = yearlyCostsComing(
        past,
        today: today,
        salary: salary,
        planned: [for (var i = 0; i < 50; i++) 'Some goal $i'],
        choices: all,
      );
      expect(found, hasLength(2));
      expect(watch.elapsedMilliseconds, lessThan(500));
    });

    test('shows two payments in one month once, with the latest', () {
      final [cost] = coming([
        paid('LIC', day: Day(2026, 6, 20), amount: 9000),
        paid('lic', day: Day(2026, 6, 2)),
      ]);
      expect((cost.amount, cost.paidOn), (9000, Day(2026, 6, 20)));
    });
  });
}
