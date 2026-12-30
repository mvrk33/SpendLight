import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/event_link.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';

final today = Day(2027, 4, 12);
final end = Day(2027, 7, 1);

ReminderBill bill(String id, Day? due, {bool isOpen = true, int planned = 5}) =>
    ReminderBill(
      seriesId: id,
      name: id,
      planned: planned,
      dueDate: due,
      isOpen: isOpen,
    );

CopySource yearly(String id, Day first, {Day? lastDay}) => CopySource(
  seriesId: id,
  name: id,
  planned: 5,
  categoryId: 'home',
  rhythm: BillRhythm(BillRepeat.month, 12, first),
  lastDay: lastDay,
);

void main() {
  group('sharing', () {
    test('is off until there is a clear yes', () {
      for (final stored in [
        null,
        true,
        'yes',
        {'dates': 1},
      ]) {
        expect(LinkSharing.fromStored(stored), const LinkSharing());
      }
      const all = LinkSharing(dates: true, amounts: true);
      expect(
        LinkSharing.fromStored(jsonDecode(jsonEncode(all.toStored()))),
        all,
      );
    });

    test('has no amounts without dates', () {
      expect(const LinkSharing(amounts: true).amounts, isFalse);
      expect(LinkSharing.fromStored({'amounts': true}).amounts, isFalse);
    });

    test('damaged links are left out', () {
      expect(eventLinksFrom({'a': 'b', 'c': 1}), {'a': 'b'});
      expect(eventLinksFrom('x'), isEmpty);
    });
  });

  group('a wish', () {
    test('is read with what fits, and without the rest', () {
      final wish =
          LinkWish.from({
                'what': 'occasion',
                'name': 'Goa',
                'day': '2027-02-30',
                'kind': 'war',
                'eventId': '7',
              })!
              as OccasionWish;
      expect(
        (wish.name, wish.day, wish.kind, wish.eventId),
        ('Goa', null, null, '7'),
      );
      final good =
          LinkWish.from({
                'what': 'occasion',
                'day': '2027-05-01',
                'kind': 'trip',
              })!
              as OccasionWish;
      expect(
        (good.day, good.kind, good.eventId),
        (Day(2027, 5, 1), OccasionKind.trip, null),
      );
      expect(LinkWish.from({'what': 'goal', 'name': 'x'}), isA<GoalWish>());
      expect(LinkWish.from({'what': 'expense'}), isA<ExpenseWish>());
      expect(LinkWish.from({'what': 'erase'}), isNull);
      expect(LinkWish.from({}), isNull);
    });

    test('opens only what has a kind and an ID', () {
      LinkWish? open(String id) => LinkWish.from({'what': 'open', 'id': id});
      final wish = open('bill:a:b')! as OpenWish;
      expect((wish.kind, wish.id), (LinkKind.bill, 'a:b'));
      expect(open('person:1'), isNull);
      expect(open('/erase'), isNull);
      expect(open(''), isNull);
    });
  });

  group('the next day of a bill', () {
    List<(String, String)> next(
      List<ReminderBill> bills, [
      List<CopySource> sources = const [],
      Map<String, Set<Day>> settled = const {},
    ]) => [
      for (final date in nextBills(
        bills: bills,
        sources: sources,
        settled: settled,
        today: today,
        end: end,
      ))
        (date.id, '${date.day}'),
    ];

    test('are the open ones from today on, each once', () {
      expect(
        next([
          bill('rent', Day(2027, 5, 3)),
          bill('rent', Day(2027, 4, 3)),
          bill('rent', today),
          bill('power', Day(2027, 4, 20), isOpen: false),
          bill('power', Day(2027, 5, 20)),
          bill('milk', null),
        ]),
        [
          ('rent', '2027-05-03'),
          ('rent', '2027-04-12'),
          ('power', '2027-05-20'),
        ],
      );
    });

    test('is looked for further ahead when it seldom comes', () {
      expect(
        next(
          [bill('car', Day(2027, 4, 20), isOpen: false)],
          [
            yearly('car', Day(2026, 4, 20)),
            yearly('house', Day(2026, 12, 5)),
            yearly('over', Day(2026, 12, 5), lastDay: Day(2027, 1, 1)),
          ],
        ),
        [
          ('car', '2028-04-20'),
          ('car', '2029-04-20'),
          ('house', '2027-12-05'),
          ('house', '2028-12-05'),
        ],
      );
    });

    test('step over what was paid or skipped far ahead', () {
      expect(
        next(
          [],
          [yearly('car', Day(2026, 9, 15))],
          {
            'car': {Day(2027, 9, 15)},
          },
        ),
        [('car', '2028-09-15'), ('car', '2029-09-15')],
      );
    });

    test('reach about three months ahead', () {
      final days = next(
        [bill('rent', Day(2027, 5, 1)), bill('rent', Day(2027, 6, 1))],
        const [
          CopySource(
            seriesId: 'rent',
            name: 'rent',
            planned: 5,
            categoryId: 'home',
            dueDay: 1,
          ),
        ],
      );
      expect(
        [for (final (_, day) in days) day],
        ['2027-05-01', '2027-06-01', '2027-07-01'],
      );
    });

    test('has no amount while nobody knows it', () {
      expect(
        nextBills(
          bills: [bill('water', today, planned: 0)],
          sources: const [],
          settled: const {},
          today: today,
          end: end,
        ).single.amount,
        isNull,
      );
    });
  });

  group('the file', () {
    final dates = <LinkDate>[
      (
        kind: LinkKind.goal,
        id: 'g',
        name: 'New phone',
        day: Day(2027, 6, 1),
        amount: 3000000,
      ),
      (kind: LinkKind.loan, id: 'l', name: 'Car', day: today, amount: null),
      (
        kind: LinkKind.bill,
        id: 'old',
        name: 'Old',
        day: Day(2027, 4, 11),
        amount: 77,
      ),
    ];
    final budgets = <LinkBudget>[
      (id: 'o', eventId: 'e', name: 'Goa', budget: 5000000, spent: 1800000),
      (id: 'p', eventId: 'f', name: 'Party', budget: null, spent: 4400),
    ];

    test('is what the contract says', () {
      expect(
        linkFile(
          dates: dates,
          budgets: budgets,
          goals: [
            (
              id: 'g',
              eventId: 'e#milestone:1000 days',
              name: 'Gift',
              target: 300000,
              saved: 50000,
              now: 100000,
              isDone: false,
            ),
          ],
          today: today,
          write: (amount) => 'Rs $amount',
        ),
        {
          'version': 1,
          'amounts': true,
          'dates': [
            {
              'id': 'loan:l',
              'kind': 'loan',
              'name': 'Car',
              'day': '2027-04-12',
            },
            {
              'id': 'goal:g',
              'kind': 'goal',
              'name': 'New phone',
              'day': '2027-06-01',
              'amount': 'Rs 3000000',
            },
          ],
          'budgets': [
            {
              'id': 'occasion:o',
              'eventId': 'e',
              'name': 'Goa',
              'planned': 'Rs 5000000',
              'spent': 'Rs 1800000',
              'part': 0.36,
            },
            {
              'id': 'occasion:p',
              'eventId': 'f',
              'name': 'Party',
              'spent': 'Rs 4400',
            },
          ],
          'goals': [
            {
              'id': 'goal:g',
              'eventId': 'e#milestone:1000 days',
              'name': 'Gift',
              'planned': 'Rs 300000',
              'saved': 'Rs 50000',
              'now': 'Rs 100000',
              'part': 0.16,
            },
          ],
        },
      );
    });

    test('has no amount in it, and no part, unless that is wanted', () {
      final file = linkFile(dates: dates, budgets: budgets, today: today);
      expect(file['amounts'], isFalse);
      expect(file['budgets'], [
        {'id': 'occasion:o', 'eventId': 'e', 'name': 'Goa'},
        {'id': 'occasion:p', 'eventId': 'f', 'name': 'Party'},
      ]);
      final text = jsonEncode(file);
      for (final secret in ['3000000', '5000000', '1800000', '0.36', '4400']) {
        expect(text, isNot(contains(secret)));
      }
    });

    test('never says that a budget is used up before it is', () {
      final file = linkFile(
        dates: const [],
        budgets: [
          (id: 'o', eventId: 'e', name: 'Goa', budget: 1000, spent: 999),
          (id: 'p', eventId: 'f', name: 'Goa', budget: 1000, spent: 1500),
        ],
        today: today,
        write: (amount) => '$amount',
      );
      expect(
        [for (final b in file['budgets']! as List) (b as Map)['part']],
        [0.99, 1.5],
      );
    });
  });
}
