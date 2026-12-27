import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';

void main() {
  final startDays = [
    for (var day = 1; day <= 28; day++) StartDay(day),
    StartDay.last,
  ];

  test('Day reads and writes ISO dates, and refuses impossible ones', () {
    expect(Day.parse('2028-02-29').toString(), '2028-02-29');
    expect(Day.tryParse('2027-02-29'), isNull);
    expect(Day.tryParse('2027-13-01'), isNull);
    expect(Day.tryParse('27-1-1'), isNull);
    expect(() => Day(2027, 2, 30), throwsArgumentError);
  });

  test('Day counts across year ends', () {
    expect(Day(2026, 12, 31).addDays(1), Day(2027, 1, 1));
    expect(Day(2027, 1, 1).daysSince(Day(2026, 1, 1)), 365);
  });

  test('periods never leave a gap or overlap, for every start day', () {
    for (final startDay in startDays) {
      var period = Period.startingIn(2026, 1, startDay);
      for (var i = 0; i < 60; i++) {
        final next = Period.containing(period.end, startDay);
        expect(next.start, period.end, reason: 'start day ${startDay.day}');
        expect(next.id, isNot(period.id));
        period = next;
      }
    }
  });

  test('every day is in the period that claims it', () {
    for (final startDay in startDays) {
      for (var i = 0; i < 800; i++) {
        final day = Day(2027, 1, 1).addDays(i);
        expect(Period.containing(day, startDay).contains(day), isTrue);
      }
    }
  });

  test('a late start is named after the following month', () {
    expect(Period.startingIn(2027, 1, const StartDay(25)).label, (
      year: 2027,
      month: 2,
    ));
    expect(Period.startingIn(2026, 12, StartDay.last).label, (
      year: 2027,
      month: 1,
    ));
    expect(Period.startingIn(2027, 3, const StartDay(1)).label, (
      year: 2027,
      month: 3,
    ));
  });

  test('days left includes today and is null outside the month', () {
    final april = Period.startingIn(2027, 4, const StartDay(1));
    expect(april.daysLeft(Day(2027, 4, 1)), 30);
    expect(april.daysLeft(Day(2027, 4, 12)), 19);
    expect(april.daysLeft(Day(2027, 4, 30)), 1);
    expect(april.daysLeft(Day(2027, 5, 1)), isNull);
  });

  group('due dates', () {
    test('the 31st becomes 28 February and returns to 31 March', () {
      const startDay = StartDay(1);
      List<Day> due(int month) =>
          dueDatesIn(Period.startingIn(2027, month, startDay), 31, startDay);
      expect(due(1), [Day(2027, 1, 31)]);
      expect(due(2), [Day(2027, 2, 28)]);
      expect(due(3), [Day(2027, 3, 31)]);
    });

    test('fall exactly once in every ordinary month', () {
      for (final startDay in startDays) {
        for (var dueDay = 1; dueDay <= 31; dueDay++) {
          var period = Period.startingIn(2026, 1, startDay);
          Day? previous;
          for (var i = 0; i < 48; i++) {
            final dates = dueDatesIn(period, dueDay, startDay);
            final where = 'start ${startDay.day}, due $dueDay, $period';
            expect(dates, hasLength(1), reason: where);
            expect(period.contains(dates.single), isTrue, reason: where);
            if (previous != null) {
              expect(dates.single > previous, isTrue, reason: where);
            }
            previous = dates.single;
            period = Period.containing(period.end, startDay);
          }
        }
      }
    });

    test('can fall twice in the long month after a start day change', () {
      final long = Period(Day(2027, 1, 1), Day(2027, 2, 25));
      expect(dueDatesIn(long, 5, const StartDay(25)), [
        Day(2027, 1, 5),
        Day(2027, 2, 5),
      ]);
      expect(dueDatesIn(long, 28, const StartDay(25)), [Day(2027, 1, 28)]);
    });
  });
}
