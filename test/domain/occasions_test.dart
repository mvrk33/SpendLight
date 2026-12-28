import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/occasions.dart';

void main() {
  group('a cost', () {
    test('is open for what is planned and not paid yet', () {
      const cost = OccasionCost(planned: 5000, spent: 3000);
      expect((cost.open, cost.over, cost.under), (2000, 0, 0));
    });

    test('is over once more is paid than planned', () {
      const cost = OccasionCost(planned: 5000, spent: 6200);
      expect((cost.open, cost.over, cost.under), (0, 1200, 0));
    });

    test('is only under once it is settled', () {
      const cost = OccasionCost(planned: 5000, spent: 3000, isSettled: true);
      expect((cost.open, cost.over, cost.under), (0, 0, 2000));
    });

    test('without an amount is never over', () {
      const cost = OccasionCost(planned: 0, spent: 700);
      expect((cost.open, cost.over, cost.under), (0, 0, 0));
    });
  });

  group('the sum', () {
    const costs = [
      OccasionCost(planned: 5000, spent: 3000),
      OccasionCost(planned: 4000, spent: 4500),
      OccasionCost(planned: 2000, spent: 1500, isSettled: true),
      OccasionCost(planned: 0, spent: 0),
    ];

    test('adds what is still open to what was spent', () {
      const sum = OccasionSum(budget: 12000, costs: costs, other: 800);
      expect(sum.planned, 11000);
      expect(sum.spent, 9800);
      expect(sum.open, 2000);
      expect(sum.expected, 11800);
      expect(sum.spare, 200);
    });

    test('says how much is missing, and nothing without a budget', () {
      expect(
        const OccasionSum(budget: 11000, costs: costs, other: 800).spare,
        -800,
      );
      expect(
        const OccasionSum(budget: null, costs: costs, other: 800).spare,
        null,
      );
    });
  });

  group('time', () {
    final start = Day(2027, 11, 5);
    final end = Day(2027, 11, 9);
    OccasionTime on(Day today, {Day? end}) =>
        occasionTime(start: start, end: end, today: today);

    test('counts to the first day, the days of it, and since the last', () {
      expect(on(Day(2027, 11, 4), end: end), (
        phase: OccasionPhase.ahead,
        days: 1,
      ));
      expect(on(start, end: end), (phase: OccasionPhase.running, days: 1));
      expect(on(end, end: end), (phase: OccasionPhase.running, days: 5));
      expect(on(Day(2027, 11, 10), end: end), (
        phase: OccasionPhase.past,
        days: 1,
      ));
    });

    test('one day needs no end', () {
      expect(on(start), (phase: OccasionPhase.running, days: 1));
      expect(on(Day(2027, 11, 6)), (phase: OccasionPhase.past, days: 1));
    });

    test('a wedding is near for much longer than a festival', () {
      bool near(OccasionKind kind, Day today) =>
          isOccasionNear(kind: kind, start: start, end: end, today: today);
      expect(near(OccasionKind.festival, start.addDays(-30)), isTrue);
      expect(near(OccasionKind.festival, start.addDays(-31)), isFalse);
      expect(near(OccasionKind.wedding, start.addDays(-180)), isTrue);
      expect(near(OccasionKind.wedding, start.addDays(-181)), isFalse);
      expect(near(OccasionKind.festival, end.addDays(14)), isTrue);
      expect(near(OccasionKind.festival, end.addDays(15)), isFalse);
    });
  });

  group('the last time', () {
    PastOccasion past(String name, int year, List<(String, int)> costs) => (
      name: name,
      kind: OccasionKind.festival,
      start: Day(year, 11, 1),
      costs: [for (final (name, paid) in costs) (name: name, paid: paid)],
    );
    Map<String, int> before(String name, List<PastOccasion> others) =>
        paidLastTime(
          name: name,
          kind: OccasionKind.festival,
          start: Day(2027, 10, 29),
          others: others,
        );

    test('is the latest earlier one of the same name', () {
      expect(
        before('Diwali 2027', [
          past('Diwali 2025', 2025, [('Clothes', 100)]),
          past('Diwali 2026', 2026, [('Clothes', 300), ('Sweets', 200)]),
          past('Holi', 2026, [('Clothes', 900)]),
          past('Diwali 2028', 2028, [('Clothes', 700)]),
        ]),
        {'clothes': 300, 'sweets': 200},
      );
    });

    test('leaves out what nothing was paid for, and adds up the same name', () {
      expect(
        before('diwali', [
          past('Diwali', 2026, [('Gifts', 100), ('gifts!', 50), ('Lights', 0)]),
        ]),
        {'gifts': 150},
      );
    });

    test('keeps costs apart that only differ in a number', () {
      expect(
        before('Diwali', [
          past('Diwali', 2026, [('Hotel 1', 100), ('Hotel 2', 50)]),
        ]),
        {'hotel 1': 100, 'hotel 2': 50},
      );
    });

    test('says nothing for a name without letters', () {
      expect(
        before('2027', [
          past('2026', 2026, [('A', 1)]),
        ]),
        isEmpty,
      );
    });
  });

  group('the next one', () {
    test('is a year later, as long, and with the new year in its name', () {
      expect(
        nextOccasion(
          name: 'Diwali 2026',
          start: Day(2026, 11, 8),
          end: Day(2026, 11, 11),
          today: Day(2027, 4, 12),
        ),
        (start: Day(2027, 11, 8), end: Day(2027, 11, 11), name: 'Diwali 2027'),
      );
    });

    test('takes a year in its name along that comes after its start', () {
      String next(String name) => nextOccasion(
        name: name,
        start: Day(2026, 12, 31),
        end: Day(2027, 1, 1),
        today: Day(2027, 4, 12),
      ).name;
      expect(next('New Year 2027'), 'New Year 2028');
      expect(next('Goa 2026/2027'), 'Goa 2027/2028');
      expect(next('School of 1998, room 20261'), 'School of 1998, room 20261');
    });

    test('is never in the past', () {
      final next = nextOccasion(
        name: 'Trip',
        start: Day(2024, 2, 29),
        end: null,
        today: Day(2027, 4, 12),
      );
      expect(next, (start: Day(2028, 2, 29), end: null, name: 'Trip'));
    });
  });

  test('no starting list names a cost twice', () {
    for (final starter in Starter.values) {
      expect(starter.costs.toSet(), hasLength(starter.costs.length));
    }
  });
}
