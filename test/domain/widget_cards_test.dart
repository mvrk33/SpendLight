import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/occasions.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/domain/widget_cards.dart';

final april = Period.startingIn(2027, 4, const StartDay(1)); // 30 days
final today = Day(2027, 4, 12); // a Monday

Entry spent(int amount, Day day, {String? category}) => Entry(
  id: '$day $amount',
  kind: EntryKind.expense,
  amount: amount,
  day: day,
  categoryId: category,
  recordedAt: 0,
);

MonthInput month({
  int salary = 60000,
  List<Entry> entries = const [],
  List<FixedItem> fixed = const [],
}) => MonthInput(period: april, salary: salary, entries: entries, fixed: fixed);

OpenBill bill(String name, Day? due, {int amount = 1000, String? itemId}) =>
    (seriesId: name, itemId: itemId, name: name, amount: amount, due: due);

PlannedOccasion occasion(String id, Day start, {Day? end, int? budget}) => (
  id: id,
  name: id,
  kind: OccasionKind.festival,
  start: start,
  end: end,
  budget: budget,
  spent: 0,
);

void main() {
  group('today', () {
    test('what the day still has, and a new one tomorrow', () {
      final input = month(entries: [spent(1000, today)]);
      final now = todayLeft(input, today)!;
      expect((now.perDay, now.spent, now.left), (3157, 1000, 2157));
      expect(now.lit, 2157 * wholeBar ~/ 3157);
      final next = todayLeft(input, today.addDays(1))!;
      expect((next.perDay, next.spent, next.left), (59000 ~/ 18, 0, 3277));
      expect(next.lit, wholeBar);
    });

    test('more than the day had is below zero', () {
      final now = todayLeft(month(entries: [spent(5000, today)]), today)!;
      expect((now.left, now.lit), (3157 - 5000, 0));
    });

    test('nothing after the month', () {
      final days = eachDay(
        from: today,
        until: Day(2027, 6, 1),
        answer: (day) => todayLeft(month(), day),
      );
      expect(days.length, 19);
      expect(days.last.day, Day(2027, 4, 30));
    });
  });

  group('next bill', () {
    test('the one that waits longest, and those without a day last', () {
      final late = bill('Rent', Day(2027, 4, 5));
      final soon = bill('Internet', Day(2027, 4, 15));
      final open = bill('Maid', null);
      expect(nextBill([open, soon, late]), late);
      expect(nextBill([open, soon]), soon);
      expect(nextBill([open]), open);
      expect(nextBill(const []), isNull);
    });

    test('one that is saved or settled is not expected again', () {
      final saved = bill('Rent', Day(2027, 4, 5), itemId: 'a');
      final bills = openBills(
        saved: [saved],
        expected: [
          bill('Rent', Day(2027, 4, 5)),
          bill('Internet', Day(2027, 4, 15)),
          bill('Rent', Day(2027, 5, 5)),
        ],
        settled: {('Internet', Day(2027, 4, 15))},
      );
      expect(bills, [saved, bill('Rent', Day(2027, 5, 5))]);
    });

    test(
      'one that is only expected is named until the month ends or it is due',
      () {
        Day until(Day? due, {String? itemId}) => billShownUntil(
          due == null && itemId == null
              ? null
              : bill('Rent', due, itemId: itemId),
          today: today,
          lastDay: april.lastDay,
        );
        expect(until(null), april.lastDay);
        expect(until(Day(2027, 4, 15)), april.lastDay);
        expect(until(Day(2027, 5, 5)), Day(2027, 5, 5));
        expect(until(Day(2028, 1, 5)), today.addDays(farthestAhead));
        // Only the user can say that one that is saved was paid.
        expect(
          until(Day(2027, 4, 15), itemId: 'a'),
          today.addDays(farthestAhead),
        );
        expect(until(null, itemId: 'a'), april.lastDay);
      },
    );
  });

  group('a festival or a trip', () {
    final diwali = occasion('diwali', Day(2027, 4, 20), end: Day(2027, 4, 22));
    final goa = occasion('goa', Day(2027, 5, 10));

    test('the next one, until it is over and another one comes', () {
      ({String id, OccasionTime time})? on(Day day, {String? chosen}) {
        final found = occasionOn([goa, diwali], day, chosen: chosen);
        return found == null ? null : (id: found.occasion.id, time: found.time);
      }

      expect(on(today), (
        id: 'diwali',
        time: (phase: OccasionPhase.ahead, days: 8),
      ));
      expect(on(Day(2027, 4, 22)), (
        id: 'diwali',
        time: (phase: OccasionPhase.running, days: 3),
      ));
      expect(on(Day(2027, 4, 23))!.id, 'goa');
      expect(on(Day(2027, 5, 11)), isNull);
      // The chosen one stays before others that come first.
      expect(on(today, chosen: 'goa')!.id, 'goa');
      // One that is gone or over leaves its place to the next.
      expect(on(today, chosen: 'gone')!.id, 'diwali');
      expect(on(Day(2027, 4, 23), chosen: 'diwali')!.id, 'goa');
    });

    test('those of the month leave the list when they are over', () {
      List<String> on(Day day) => [
        for (final one in occasionsLeftIn(april, [goa, diwali], day)) one.id,
      ];
      expect(on(today), ['diwali']);
      expect(on(Day(2027, 4, 22)), ['diwali']);
      expect(on(Day(2027, 4, 23)), isEmpty);
      // One that goes on from the month before is still there.
      final holi = occasion('holi', Day(2027, 3, 30), end: Day(2027, 4, 2));
      expect(occasionsLeftIn(april, [holi], Day(2027, 4, 1)).single.id, 'holi');
    });
  });

  group('this week', () {
    final byDay = {
      Day(2027, 4, 11): 900, // Sunday before
      Day(2027, 4, 12): 200,
      Day(2027, 4, 13): 400,
      Day(2027, 4, 14): -50,
      Day(2027, 4, 17): 300,
    };

    test('from Monday to the day itself', () {
      final wednesday = weekSpent(byDay, Day(2027, 4, 14));
      expect(wednesday.total, 550);
      expect(
        [for (final bar in wednesday.bars) bar.height],
        [500, 1000, 0, 0, 0, 0, 0],
      );
      expect(wednesday.bars.first.day, Day(2027, 4, 12));
      // What is entered for Saturday counts on Saturday.
      expect(weekSpent(byDay, Day(2027, 4, 16)).total, 550);
      expect(weekSpent(byDay, Day(2027, 4, 17)).total, 850);
    });

    test('an empty one has no bars', () {
      final week = weekSpent(const {}, today);
      expect(week.total, 0);
      expect(week.bars.every((bar) => bar.height == 0), isTrue);
    });
  });

  test('where it went has no bills that nobody has paid', () {
    FixedItem fixed(String id, int amount, FixedStatus status) => FixedItem(
      id: id,
      name: id,
      planned: amount,
      status: status,
      categoryId: 'home',
    );
    final summary = MonthSummary.of(
      month(
        entries: [
          spent(600, today, category: 'food'),
          spent(300, today, category: 'fun'),
          spent(10, today, category: 'gifts'),
          spent(20, today, category: 'health'),
        ],
        fixed: [
          fixed('rent', 400, FixedStatus.paid),
          fixed('water', 9000, FixedStatus.open),
        ],
      ),
      today: today,
    );
    expect(whereItWent(summary), [
      (categoryId: 'food', spent: 600, width: wholeBar),
      (categoryId: 'home', spent: 400, width: 666),
      (categoryId: 'fun', spent: 300, width: 500),
      (categoryId: 'health', spent: 20, width: 33),
    ]);
    expect(whereItWent(MonthSummary.of(month(), today: today)), isEmpty);
  });

  test('whom a split shows', () {
    expect(personToShow([0, -200, 500, 900]), 2);
    expect(personToShow([0, -200]), 1);
    expect(personToShow([0]), isNull);
    expect(personToShow(const []), isNull);
  });

  test('bars of goals and loans', () {
    expect(goalPart(0, 100), 0);
    expect(goalPart(1, 100000), 1);
    expect(goalPart(120, 100), wholeBar);
    expect(loanPart(balance: 75, original: 100), 250);
    expect(loanPart(balance: 75, original: null), isNull);
    // The bank can want more than was borrowed.
    expect(loanPart(balance: 110, original: 100), 0);
  });

  test('days that say the same are kept as one', () {
    WidgetCard card(String big) => WidgetCard(title: 'Next bill', big: big);
    final spans = cardSpans([
      (day: today, answer: card('Rent')),
      (day: today.addDays(1), answer: card('Rent')),
      (day: today.addDays(2), answer: card('Water')),
    ], jsonEncode);
    expect(spans, [
      {
        'from': '2027-04-12',
        'until': '2027-04-13',
        'card': {'title': 'Next bill', 'big': 'Rent'},
      },
      {
        'from': '2027-04-14',
        'until': '2027-04-14',
        'card': {'title': 'Next bill', 'big': 'Water'},
      },
    ]);
  });

  group('from the home screen', () {
    test('a tick comes back as it was', () {
      final tick = HomeTick(
        id: 'one',
        kind: TickKind.gotBack,
        about: 'ravi',
        amount: 50000,
        day: today,
        at: 7,
      );
      final read = FromHome.fromJson(jsonDecode(jsonEncode(tick.toJson())));
      expect(read, isA<HomeTick>());
      expect((read! as HomeTick).toJson(), tick.toJson());
    });

    test('anything unclear is nothing', () {
      final good = {
        'id': 'one',
        'kind': 'paid',
        'about': 'rent',
        'amount': 1,
        'day': '2027-04-12',
        'at': 7,
      };
      expect(FromHome.fromJson(good), isNotNull);
      for (final (key, value) in [
        ('id', ''),
        ('kind', 'stolen'),
        ('about', ''),
        ('amount', 0),
        ('day', 'today'),
        ('at', null),
      ]) {
        expect(FromHome.fromJson({...good, key: value}), isNull, reason: key);
      }
    });

    test('the four kinds that are used most, in their own order', () {
      const all = ['groceries', 'eatingOut', 'transport', 'shopping', 'health'];
      expect(usualBuiltIns(all), firstTiles);
      // One that is not in use any more leaves its place to another.
      expect(usualBuiltIns([...all]..remove('health')), all.take(4));
      expect(
        usualBuiltIns(
          all,
          used: [
            for (final key in ['health', 'health', 'transport', 'own', null])
              key == null ? null : 'builtin-$key',
          ],
        ),
        ['eatingOut', 'transport', 'shopping', 'health'],
      );
      expect(usualBuiltIns(const ['home']), ['home']);
    });
  });
}
