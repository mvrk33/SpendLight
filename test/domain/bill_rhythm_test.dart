import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

const month = BillRepeat.month;
const week = BillRepeat.week;

void main() {
  final calendar = MonthCalendar(const StartDay(1));

  /// All dates in [count] months in a row, starting with the one of [from].
  List<Day> datesFrom(
    BillRhythm rhythm,
    Day from,
    int count, [
    MonthCalendar? other,
  ]) {
    final months = other ?? calendar;
    var period = months.containing(from);
    final dates = <Day>[];
    for (var i = 0; i < count; i++) {
      final here = rhythm.datesIn(period, months);
      expect(here.every(period.contains), isTrue);
      dates.addAll(here);
      period = months.after(period);
    }
    return dates;
  }

  List<String> texts(Iterable<Day> dates) => [for (final d in dates) '$d'];

  test('an ordinary monthly bill comes as it always did', () {
    const rhythm = BillRhythm(month, 1, null, dueDay: 31);
    final february = calendar.containing(Day(2027, 2, 3));
    expect(
      rhythm.datesIn(february, calendar),
      calendar.dueDatesIn(february, 31),
    );
    expect(rhythm.nextFrom(Day(2027, 2, 28)), Day(2027, 2, 28));
    expect(rhythm.nextFrom(Day(2027, 3, 1)), Day(2027, 3, 31));
    const early = BillRhythm(month, 1, null, dueDay: 5);
    expect(early.nextFrom(Day(2027, 12, 6)), Day(2028, 1, 5));
  });

  test('without any day there is nothing to say', () {
    for (final repeat in BillRepeat.values) {
      final rhythm = BillRhythm(repeat, 1, null);
      expect(
        rhythm.datesIn(calendar.containing(Day(2027, 1, 1)), calendar),
        isEmpty,
      );
      expect(rhythm.nextFrom(Day(2027, 1, 1)), isNull);
    }
  });

  group('months', () {
    test('every three months, and not before the first day', () {
      final fees = BillRhythm(month, 3, Day(2027, 4, 10));
      expect(texts(datesFrom(fees, Day(2027, 1, 1), 13)), [
        '2027-04-10',
        '2027-07-10',
        '2027-10-10',
        '2028-01-10',
      ]);
    });

    test('once a year, also for 29 February', () {
      final insurance = BillRhythm(month, 12, Day(2028, 2, 29));
      expect(texts(datesFrom(insurance, Day(2028, 1, 1), 50)), [
        '2028-02-29',
        '2029-02-28',
        '2030-02-28',
        '2031-02-28',
        '2032-02-29',
      ]);
      expect(insurance.nextFrom(Day(2031, 3, 1)), Day(2032, 2, 29));
    });

    test('the 31st returns after a short month', () {
      final rhythm = BillRhythm(month, 1, Day(2027, 1, 31));
      expect(texts(datesFrom(rhythm, Day(2027, 1, 1), 5)), [
        '2027-01-31',
        '2027-02-28',
        '2027-03-31',
        '2027-04-30',
        '2027-05-31',
      ]);
      expect(rhythm.nextFrom(Day(2027, 3, 1)), Day(2027, 3, 31));
    });

    test('the 31st is known also when it begins in a short month', () {
      final rhythm = BillRhythm(month, 3, Day(2027, 4, 30), dueDay: 31);
      expect(texts(datesFrom(rhythm, Day(2027, 4, 1), 7)), [
        '2027-04-30',
        '2027-07-31',
        '2027-10-31',
      ]);
      expect(rhythm.nextFrom(Day(2027, 5, 1)), Day(2027, 7, 31));
      // Any other difference is not about short months, so the first day counts.
      final other = BillRhythm(month, 3, Day(2027, 4, 12), dueDay: 31);
      expect(other.nextFrom(Day(2027, 5, 1)), Day(2027, 7, 12));
    });

    test('months that start on the 25th', () {
      final salaryMonths = MonthCalendar(const StartDay(25));
      final rhythm = BillRhythm(month, 2, Day(2027, 4, 26));
      final period = salaryMonths.containing(Day(2027, 5, 10));
      expect(rhythm.datesIn(period, salaryMonths), [Day(2027, 4, 26)]);
      expect(rhythm.datesIn(salaryMonths.after(period), salaryMonths), isEmpty);
    });

    test('the 30th that begins a day early there does not stay early', () {
      final last = MonthCalendar(StartDay.last);
      final april = last.containing(Day(2027, 4, 10));
      final first = last.dueDatesIn(april, 30).single;
      expect(first, Day(2027, 4, 29));
      final rhythm = BillRhythm(month, 3, first, dueDay: 30);
      expect(texts(datesFrom(rhythm, first, 7, last)), [
        '2027-04-29',
        '2027-07-30',
        '2027-10-30',
      ]);
      expect(rhythm.nextFrom(Day(2027, 5, 1)), Day(2027, 7, 30));
    });

    test('the first day is never lost where months start on the last day', () {
      final last = MonthCalendar(StartDay.last);
      final first = Day(2027, 4, 30);
      final rhythm = BillRhythm(month, 2, first, dueDay: 30);
      expect(texts(datesFrom(rhythm, first, 5, last)), [
        '2027-04-30',
        '2027-06-29',
        '2027-08-30',
      ]);
      // Begun a day early, it does not come on the 30th as well.
      final early = BillRhythm(month, 2, Day(2027, 4, 29), dueDay: 30);
      expect(early.nextFrom(first), Day(2027, 6, 30));
    });

    test('months that start on the last day keep the 30th', () {
      final last = MonthCalendar(StartDay.last);
      final rhythm = BillRhythm(month, 1, Day(2027, 1, 30));
      final dates = datesFrom(rhythm, Day(2027, 1, 5), 14, last);
      expect(dates, hasLength(14));
      // 30 April would already be the first day of May.
      expect(dates, contains(Day(2027, 4, 29)));
      expect(rhythm.datesIn(last.containing(Day(2027, 5, 10)), last), [
        Day(2027, 5, 30),
      ]);
    });
  });

  group('weeks', () {
    test('four or five times a month', () {
      final maid = BillRhythm(week, 1, Day(2027, 4, 2));
      expect(texts(datesFrom(maid, Day(2027, 4, 1), 1)), [
        '2027-04-02',
        '2027-04-09',
        '2027-04-16',
        '2027-04-23',
        '2027-04-30',
      ]);
      expect(datesFrom(maid, Day(2027, 5, 1), 1), hasLength(4));
      expect(datesFrom(maid, Day(2027, 3, 1), 1), isEmpty);
    });

    test('every twelve weeks can miss a month', () {
      final rhythm = BillRhythm(week, 12, Day(2027, 4, 2));
      expect(texts(datesFrom(rhythm, Day(2027, 4, 1), 6)), [
        '2027-04-02',
        '2027-06-25',
        '2027-09-17',
      ]);
    });

    test('the next one is the day itself or a later one', () {
      final rhythm = BillRhythm(week, 2, Day(2027, 4, 2));
      expect(rhythm.nextFrom(Day(2026, 1, 1)), Day(2027, 4, 2));
      expect(rhythm.nextFrom(Day(2027, 4, 2)), Day(2027, 4, 2));
      expect(rhythm.nextFrom(Day(2027, 4, 3)), Day(2027, 4, 16));
      expect(rhythm.nextFrom(Day(2027, 4, 16)), Day(2027, 4, 16));
    });
  });

  test('what makes no sense is refused', () {
    expect(() => BillRhythm(week, 0, null), throwsA(isA<AssertionError>()));
    expect(() => BillRhythm(week, 13, null), throwsA(isA<AssertionError>()));
    expect(
      () => BillRhythm(month, 1, null, dueDay: 32),
      throwsA(isA<AssertionError>()),
    );
  });

  test('no date is missed or counted twice, whatever the months', () {
    final random = Random(7);
    for (var run = 0; run < 400; run++) {
      final first = Day(2027, 1, 1).addDays(random.nextInt(800));
      final repeat = BillRepeat.values[random.nextInt(2)];
      final every = 1 + random.nextInt(12);
      final rhythm = BillRhythm(repeat, every, first);
      StartDay anyStart() => random.nextInt(8) == 0
          ? StartDay.last
          : StartDay(1 + random.nextInt(28));
      final start = anyStart();
      var months = MonthCalendar(start);
      final changes = random.nextBool();
      if (changes) {
        months = months.changedTo(
          anyStart(),
          first.addDays(random.nextInt(400)),
        );
      }
      final from = months.containing(first.addDays(-random.nextInt(90)));
      final seen = datesFrom(rhythm, from.start, 40, months);

      // The simplest way to count, one round after the other.
      final end = months.step(from, 40).start;
      final expected = <Day>[];
      for (var round = 0; ; round++) {
        final date = repeat == week
            ? first.addDays(7 * every * round)
            : Day.clamped(first.year, first.month + every * round, first.day);
        if (date >= end) break;
        expected.add(date);
      }
      final reason = '$repeat $every from $first, months on ${start.day}';
      final usesLastDay = months.toStored().any((c) => c['day'] == 31);
      if (repeat == week || !usesLastDay) {
        expect(seen, expected, reason: reason);
      } else {
        // Such months can have a date one day earlier, so also one across the
        // very end or beginning.
        expect((seen.length - expected.length).abs() <= 1, isTrue);
        for (final (i, date) in seen.indexed) {
          if (i >= expected.length) break;
          expect(expected[i].daysSince(date), inInclusiveRange(0, 1));
        }
      }
      expect({...seen}, hasLength(seen.length), reason: reason);

      final day = first.addDays(random.nextInt(900) - 60);
      expect(
        rhythm.nextFrom(day),
        repeat == week
            ? Iterable<int>.generate(200)
                  .map((i) => first.addDays(7 * every * i))
                  .firstWhere((date) => date >= day)
            : Iterable<int>.generate(80)
                  .map(
                    (i) => Day.clamped(
                      first.year,
                      first.month + every * i,
                      first.day,
                    ),
                  )
                  .firstWhere((date) => date >= day),
        reason: '$reason, next from $day',
      );
    }
  });
}
