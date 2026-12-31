import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/double_check.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/money.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/spending_history.dart';
import 'package:spendlight/domain/suggestions.dart';

final today = Day(2027, 4, 12);
final april = Period.startingIn(2027, 4, const StartDay(1));

var _count = 0;
PastExpense spent(
  int amount, {
  String note = '',
  Day? day,
  String? category = 'utilities',
  int fromGoal = 0,
  bool hasMoneyBack = false,
  bool isForOccasion = false,
  bool isForLoan = false,
  bool isSplit = false,
  String monthId = '2027-04',
}) => PastExpense(
  id: 'e${_count++}',
  monthId: monthId,
  day: day ?? today,
  amount: amount,
  note: note,
  categoryId: category,
  fromGoal: fromGoal,
  hasMoneyBack: hasMoneyBack,
  isForOccasion: isForOccasion,
  isForLoan: isForLoan,
  isSplit: isSplit,
);

/// [due] is in days from today.
FixedItem bill(
  String name,
  int planned, {
  int? due = 0,
  FixedStatus status = FixedStatus.open,
  int? actual,
  int paidAgo = 0,
  int fromGoal = 0,
  String category = 'utilities',
}) => FixedItem(
  id: name,
  seriesId: name,
  name: name,
  planned: planned,
  actual: actual,
  status: status,
  fromGoal: fromGoal,
  categoryId: category,
  dueDate: due == null ? null : today.addDays(due),
  paidAt: status == FixedStatus.paid
      ? DateTime(2027, 4, 12 - paidAgo, 9).millisecondsSinceEpoch
      : null,
);

SpendingHistory history(List<PastExpense> expenses) => SpendingHistory(
  expenses..sort((a, b) => b.day.compareTo(a.day)),
  coversFrom: Day(2026, 4, 1),
);

MonthInput month(List<FixedItem> bills, {List<FixedItem>? before}) =>
    MonthInput(
      period: april,
      fixed: bills,
      previous: before == null ? null : PreviousMonth(fixed: before),
    );

void main() {
  const all = SuggestionChoices();

  group('an expense being typed', () {
    String? asks(
      int amount,
      List<FixedItem> bills, {
      String note = '',
      List<FixedItem>? before,
      List<PastExpense>? past,
      Day? day,
      Day? now,
      bool hasGoal = false,
      SuggestionChoices choices = all,
    }) => openBillFor(
      month(bills, before: before),
      history(past ?? []),
      amount: amount,
      note: note,
      day: day ?? now ?? today,
      today: now ?? today,
      hasGoal: hasGoal,
      choices: choices,
    )?.id;

    test('is a bill of the same amount around its due date', () {
      for (final (due, expected) in [
        (5, 'Internet'),
        (6, null),
        (-10, 'Internet'),
        (-11, null),
        (null, null),
      ]) {
        final bills = [bill('Internet', 1000, due: due)];
        expect(asks(1000, bills), expected, reason: 'due in $due');
      }
      expect(asks(999, [bill('Internet', 1000)]), isNull);
      // Digits alone are no note.
      expect(asks(1000, [bill('Internet', 1000)], note: '12'), 'Internet');
    });

    test('is a bill of the same name with about its amount', () {
      final internet = [bill('Internet', 1000, due: 15)];
      for (final (note, amount, expected) in [
        ('internet', 1100, 'Internet'),
        ('internet', 500, 'Internet'),
        ('internet', 499, null),
        ('internet', 1500, 'Internet'),
        ('internet', 1600, null),
        ('Jio internet', 1100, 'Internet'),
        ('Jio internet', 1101, null),
        ('bill', 1000, null),
        ('Shoes', 1000, null),
      ]) {
        expect(
          asks(amount, internet, note: note),
          expected,
          reason: '$note $amount',
        );
      }
      expect(asks(1000, [bill('Bill', 1000)], note: 'bill'), isNull);
      expect(
        asks(2500, [bill('School fees', 5000)], note: 'School shoes'),
        isNull,
      );
      for (final (due, expected) in [(16, null), (-16, null), (null, 'Gym')]) {
        expect(asks(900, [bill('Gym', 900, due: due)], note: 'gym'), expected);
      }
    });

    test('is not asked about when the month before is open too', () {
      final now = Day(2027, 4, 2);
      final bills = [bill('Electricity', 1000, due: -8)];
      expect(asks(1000, bills, note: 'electricity', now: now), 'Electricity');
      expect(
        asks(1000, bills, note: 'electricity', now: now, before: bills),
        isNull,
      );
      expect(
        asks(
          1000,
          bills,
          note: 'electricity',
          now: now,
          before: [bill('Electricity', 1000, status: FixedStatus.paid)],
        ),
        'Electricity',
      );
    });

    test('says nothing by an amount that is common', () {
      final bills = [bill('Internet', 1000)];
      List<PastExpense> past(int ago) => [
        spent(1000, day: today.addDays(-3), category: 'food'),
        spent(1000, day: today.addDays(-ago), category: 'fun'),
      ];
      expect(asks(1000, bills, past: past(89)), isNull);
      expect(asks(1000, bills, past: past(90)), 'Internet');
      expect(asks(1000, bills, past: past(3), note: 'internet'), 'Internet');
    });

    test('takes the nearest of two bills, and none when they tie', () {
      expect(
        asks(500, [bill('Netflix', 500, due: 3), bill('Spotify', 500, due: 1)]),
        'Spotify',
      );
      final tied = [bill('Netflix', 500, due: 2), bill('Spotify', 500, due: 2)];
      expect(asks(500, tied), isNull);
      expect(
        asks(500, [
          bill('Jio mobile', 500, due: null),
          bill('Airtel mobile', 500, due: 15),
        ], note: 'mobile'),
        'Airtel mobile',
      );
      expect(
        asks(500, [
          bill('Jio mobile', 500, due: null),
          bill('Airtel mobile', 500, due: null),
        ], note: 'mobile'),
        isNull,
      );
    });

    test('is not another bill because the nearest may not be asked about', () {
      final jio = bill('Jio mobile', 500, due: 1);
      final airtel = bill('Airtel mobile', 500, due: 4);
      expect(asks(500, [jio, airtel], note: 'mobile'), 'Jio mobile');
      expect(asks(500, [jio, airtel], note: 'mobile', before: [jio]), isNull);
      expect(
        asks(
          500,
          [jio, airtel],
          note: 'mobile',
          choices: all.sayingNo(SuggestionKind.bills, 'Jio mobile', today),
        ),
        isNull,
      );
      // The other one was named, so that is clear.
      expect(
        asks(500, [jio, airtel], note: 'airtel', before: [jio]),
        'Airtel mobile',
      );
    });

    test('is found in Indian scripts', () {
      for (final (name, note) in [
        ('बिजली का बिल', 'बिजली'),
        ('மின்சாரம்', 'மின்சாரம் '),
        ('ഇന്റര്\u200Dനെറ്റ്', 'ഇന്റര്നെറ്റ്'),
        ('ఇంటి అద్దె', 'అద్దె'),
      ]) {
        expect(asks(1000, [bill(name, 1000)], note: note), name);
        expect(asks(1000, [bill(name, 1000)], note: 'दूध'), isNull);
      }
    });

    test('works in tiny and in the largest amounts', () {
      expect(asks(5, [bill('Gym', 5)], note: 'City gym'), 'Gym');
      expect(asks(6, [bill('Gym', 5)], note: 'City gym'), isNull);
      const most = maxAmountMinor;
      expect(asks(most, [bill('Gym', most)], note: 'gym'), 'Gym');
      expect(asks(most ~/ 2 - 1, [bill('Gym', most)], note: 'gym'), isNull);
    });

    test('is never a bill without an amount or one that is done', () {
      expect(asks(0, [bill('Internet', 0)], note: 'internet'), isNull);
      for (final status in [FixedStatus.paid, FixedStatus.skipped]) {
        expect(asks(1000, [bill('Internet', 1000, status: status)]), isNull);
      }
    });

    test('has to be of today, without a goal, and wanted', () {
      final bills = [bill('Internet', 1000)];
      expect(asks(1000, bills, day: today.addDays(-1)), isNull);
      expect(asks(1000, bills, now: Day(2027, 5, 1)), isNull);
      expect(asks(1000, bills, hasGoal: true), isNull);
      expect(
        asks(
          1000,
          bills,
          choices: all.sayingNo(SuggestionKind.bills, 'Internet', today),
        ),
        isNull,
      );
      expect(
        asks(1000, bills, choices: all.turned(SuggestionKind.bills, on: false)),
        isNull,
      );
    });
  });

  group('an expense about to be saved', () {
    AlreadyThere? found(
      List<PastExpense> past, {
      List<FixedItem> bills = const [],
      int amount = 1000,
      String note = '',
      String? category = 'utilities',
      Day? day,
      bool hasGoal = false,
      SuggestionChoices choices = all,
    }) => alreadyThere(
      month(bills),
      history(past),
      amount: amount,
      note: note,
      categoryId: category,
      day: day ?? today,
      hasGoal: hasGoal,
      choices: choices,
    );

    test('is there already with the same note, or without one', () {
      final milk = spent(1000, note: 'Milk', category: 'food');
      for (final (note, category, isFound) in [
        ('milk!', 'groceries', true),
        ('', 'food', true),
        ('', 'groceries', false),
        ('Bread', 'food', false),
      ]) {
        final result = found([milk], note: note, category: category);
        expect(
          result,
          isFound
              ? isA<AlreadyAdded>().having((a) => a.expense, 'expense', milk)
              : isNull,
          reason: '$note in $category',
        );
      }
    });

    test('has to have the same day and amount', () {
      expect(found([spent(1000)]), isNotNull);
      expect(found([spent(1001)]), isNull);
      expect(found([spent(1000, day: today.addDays(-1))]), isNull);
    });

    test('is a bill that was ticked in the same days', () {
      FixedItem paid(int ago, {int? actual, int planned = 1000}) => bill(
        'Internet',
        planned,
        actual: actual,
        paidAgo: ago,
        status: FixedStatus.paid,
      );
      expect(
        found([], bills: [paid(7)]),
        isA<AlreadyPaid>().having((a) => a.bill.id, 'bill', 'Internet'),
      );
      expect(found([], bills: [paid(8)]), isNull);
      expect(found([], bills: [paid(-7)]), isNotNull);
      expect(found([], bills: [paid(0)], note: 'Jio internet'), isNotNull);
      expect(found([], bills: [paid(0)], category: 'food'), isNull);
      expect(found([], bills: [paid(0, actual: 900)]), isNull);
      expect(found([], bills: [paid(0, actual: 1000, planned: 9)]), isNotNull);
      expect(found([], bills: [bill('Internet', 1000)]), isNull);
      // The same category, but something else.
      expect(found([], bills: [paid(0)], note: 'Gas cylinder'), isNull);
      // The bills of another month.
      expect(found([], bills: [paid(-19)], day: Day(2027, 5, 1)), isNull);
    });

    test('is said once, about the latest, and before any bill', () {
      final past = [spent(1000, note: 'Tea'), spent(1000), spent(1000)];
      final paid = bill('Internet', 1000, status: FixedStatus.paid);
      expect(
        found(past, bills: [paid]),
        isA<AlreadyAdded>().having((a) => a.expense, 'expense', past.first),
      );
      expect(
        found(
          [spent(1000, note: 'Gas')],
          bills: [paid],
          note: 'internet',
        ),
        isA<AlreadyPaid>(),
      );
    });

    test('is found in Indian scripts, and different notes stay apart', () {
      final past = [spent(1000, note: 'दूध')];
      expect(found(past, note: 'दूध!'), isNotNull);
      expect(found(past, note: 'दही'), isNull);
    });

    test('is fine when it often comes twice a day', () {
      List<PastExpense> fares(int days) => [
        spent(1000),
        for (var ago = 1; ago <= days; ago++) ...[
          spent(1000, day: today.addDays(-ago)),
          spent(1000, day: today.addDays(-ago)),
        ],
      ];
      expect(found(fares(1)), isNotNull);
      expect(found(fares(2)), isNull);
      expect(
        found([...fares(1), spent(1000), spent(1000)]),
        isNotNull,
        reason: 'the day itself does not count',
      );
    });

    test('has to be without a goal, and wanted', () {
      expect(found([spent(1000)], hasGoal: true), isNull);
      expect(
        found([
          spent(1000),
        ], choices: all.turned(SuggestionKind.twice, on: false)),
        isNull,
      );
    });
  });

  group('the Month screen', () {
    (String, String)? found(
      List<FixedItem> bills,
      List<PastExpense> past, {
      List<FixedItem>? before,
      Day? now,
      SuggestionChoices choices = all,
    }) {
      final pair = countedTwice(
        month(bills, before: before),
        history(past),
        today: now ?? today,
        choices: choices,
      );
      return pair == null ? null : (pair.bill.id, pair.expense.id);
    }

    test('finds a large sum that is nearly a bill, ticked or not', () {
      final emi = bill('Home loan EMI', 5650000, status: FixedStatus.paid);
      for (final (amount, isFound) in [
        (5645500, true),
        (5650000, true),
        // A round one is something else, and so is one further away.
        (5640000, false),
        (5545500, false),
      ]) {
        final expense = spent(amount, note: 'Ravi', category: 'other');
        expect(
          found([emi], [expense]),
          isFound ? ('Home loan EMI', expense.id) : null,
          reason: '$amount',
        );
      }
      expect(found([bill('Bus', 1000)], [spent(1001, note: 'x')]), isNull);
    });

    test('finds a bill that was also added as an expense', () {
      final power = bill('Electricity', 2500);
      for (final (expense, isFound) in [
        (spent(2480), true),
        (spent(2250), true),
        (spent(2249), false),
        (spent(2750), true),
        (spent(2751), false),
        (spent(2500, category: 'food'), false),
        (spent(2500, note: 'electricity', category: 'food'), true),
        (spent(2500, note: 'Gas cylinder'), false),
        (spent(2500, day: today.addDays(-7)), true),
        (spent(2500, day: today.addDays(-8)), false),
        (spent(2500, fromGoal: 1), false),
        (spent(2500, hasMoneyBack: true), false),
        (spent(2500, isForOccasion: true), false),
        (spent(2500, isForLoan: true), false),
        (spent(2500, isSplit: true), false),
        (spent(2500, monthId: '2027-03'), false),
      ]) {
        expect(
          found([power], [expense]),
          isFound ? ('Electricity', expense.id) : null,
          reason: '${expense.amount} ${expense.note} ${expense.day}',
        );
      }
      expect(
        found(
          [bill('Electricity', 2500, due: null)],
          [spent(2500, day: april.start)],
        ),
        isNotNull,
      );
    });

    test('leaves out bills that are done, unclear or from a goal', () {
      final past = [spent(2500)];
      final open = bill('Electricity', 2500);
      expect(found([open], past), isNotNull);
      expect(found([open], past, before: [open]), isNull);
      expect(found([open], past, now: april.end), isNull);
      expect(
        found([bill('Electricity', 2500, status: FixedStatus.paid)], past),
        isNull,
      );
      expect(found([bill('Electricity', 2500, fromGoal: 1)], past), isNull);
    });

    test('says nothing when more than one could be meant', () {
      final power = bill('Electricity', 2500);
      final water = bill('Water', 2500);
      expect(found([power], [spent(2500), spent(2400)]), isNull);
      expect(found([power, water], [spent(2500)]), isNull);
      // Two clear pairs: the latest first, the other one after an answer.
      final older = spent(2500, note: 'water', day: today.addDays(-2));
      final newer = spent(2500, note: 'electricity');
      expect(found([water, power], [older, newer]), ('Electricity', newer.id));
      expect(
        found(
          [water, power],
          [older, newer],
          choices: all.sayingNo(SuggestionKind.bills, 'Electricity', today),
        ),
        ('Water', older.id),
      );
    });

    test('does not settle on what is left when a bill may not be asked', () {
      final power = bill('Electricity', 2500);
      final water = bill('Water', 2500);
      final past = [spent(2500)];
      expect(found([power, water], past, before: [water]), isNull);
      expect(found([power, bill('Water', 2500, fromGoal: 2500)], past), isNull);
      expect(
        found(
          [power, water],
          past,
          choices: all.sayingNo(SuggestionKind.bills, 'Water', today),
        ),
        isNull,
      );
    });

    test('follows a month that starts on another day', () {
      final period = Period.containing(today, const StartDay(25));
      CountedTwice? pairOn(Day now) => countedTwice(
        MonthInput(period: period, fixed: [bill('Rent', 2500, due: -14)]),
        history([
          spent(2500, note: 'rent', day: Day(2027, 3, 29), monthId: period.id),
        ]),
        today: now,
        choices: all,
      );
      expect(period.id, '2027-03');
      expect(pairOn(today)?.bill.id, 'Rent');
      expect(pairOn(Day(2027, 4, 24)), isNotNull);
      expect(pairOn(Day(2027, 4, 25)), isNull);
    });

    test('means the nearest payment of a weekly bill', () {
      FixedItem maid(int due) => FixedItem(
        id: 'maid $due',
        seriesId: 'maid',
        name: 'Maid',
        planned: 500,
        dueDate: today.addDays(due),
      );
      final bills = [maid(-6), maid(1), maid(8)];
      final pair = countedTwice(
        month(bills),
        history([spent(500, note: 'Maid')]),
        today: today,
        choices: all,
      );
      expect(pair!.bill.id, 'maid 1');
      // Halfway between two nobody can tell.
      expect(found([maid(-3), maid(3)], [spent(500, note: 'Maid')]), isNull);
    });

    test('stays quick with 24,000 expenses, even when all of them fit', () {
      final many = history([for (var i = 0; i < 24000; i++) spent(2500)]);
      final bills = [for (var i = 0; i < 20; i++) bill('Bill $i', 2500)];
      final watch = Stopwatch()..start();
      expect(
        countedTwice(month(bills), many, today: today, choices: all),
        isNull,
      );
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('remembers No after a restart, and can be turned off', () {
      final bills = [bill('Electricity', 2500)];
      final no = SuggestionChoices.fromStored(
        all
            .sayingNo(SuggestionKind.bills, 'Electricity', today)
            .toStored(today),
      );
      expect(found(bills, [spent(2500)], choices: no), isNull);
      expect(
        found(bills, [
          spent(2500),
        ], choices: all.turned(SuggestionKind.bills, on: false)),
        isNull,
      );
    });
  });
}
