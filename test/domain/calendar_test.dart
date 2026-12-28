import 'dart:math';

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
          MonthCalendar(startDay)
              .dueDatesIn(Period.startingIn(2027, month, startDay), 31);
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
            final dates = MonthCalendar(startDay).dueDatesIn(period, dueDay);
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

    test('fall once for every calendar month, whatever changes', () {
      for (final from in startDays) {
        for (final to in startDays) {
          for (final today in [Day(2027, 1, 12), Day(2027, 1, 31)]) {
            final calendar = MonthCalendar(from).changedTo(to, today);
            for (final dueDay in [1, 5, 15, 27, 28, 29, 30, 31]) {
              final dates = <Day>[];
              var period = calendar.containing(Day(2026, 11, 15));
              while (period.start < Day(2027, 8, 1)) {
                dates.addAll(calendar.dueDatesIn(period, dueDay));
                period = calendar.after(period);
              }
              final where = 'start ${from.day} to ${to.day}, due $dueDay';
              for (var i = 1; i < dates.length; i++) {
                final gap = dates[i].daysSince(dates[i - 1]);
                expect(gap, inInclusiveRange(27, 32), reason: where);
              }
            }
          }
        }
      }
    });
  });

  group('changing the start day', () {
    final today = Day(2027, 1, 12);

    void expectNoGaps(MonthCalendar calendar) {
      var period = calendar.containing(Day(2026, 6, 1));
      final ids = <String>{period.id};
      while (period.end < Day(2029, 1, 1)) {
        final next = calendar.after(period);
        expect(next.start, period.end);
        expect(calendar.before(next), period);
        expect(ids.add(next.id), isTrue, reason: 'repeated ${next.id}');
        for (var i = 0; i < next.length; i++) {
          expect(calendar.containing(next.start.addDays(i)), next);
        }
        period = next;
      }
    }

    test('keeps the past and runs the current month on', () {
      final calendar = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(25), today);
      expect(
        calendar.containing(Day(2026, 12, 25)),
        Period(Day(2026, 12, 1), Day(2027, 1, 1)),
      );
      final now = Period(Day(2027, 1, 1), Day(2027, 2, 25));
      expect(calendar.containing(today), now);
      expect(calendar.containing(Day(2027, 2, 20)), now);
      expect(calendar.after(now), Period(Day(2027, 2, 25), Day(2027, 3, 25)));
    });

    test('never leaves a gap, an overlap or a repeated month', () {
      for (final from in startDays) {
        for (final to in startDays) {
          expectNoGaps(MonthCalendar(from).changedTo(to, today));
        }
      }
    });

    test('trying several days does not stretch the month', () {
      final once = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(25), today);
      final many = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(10), today)
          .changedTo(StartDay.last, today)
          .changedTo(const StartDay(25), today);
      expect(many.containing(today), once.containing(today));
      final back = many.changedTo(const StartDay(1), today);
      expect(back.containing(today), Period(Day(2027, 1, 1), Day(2027, 2, 1)));
    });

    test('can happen again later', () {
      final calendar = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(25), today)
          .changedTo(const StartDay(5), Day(2027, 9, 1));
      expectNoGaps(calendar);
      expect(calendar.current, const StartDay(5));
    });

    test('is the same after saving and loading', () {
      final calendar = MonthCalendar(const StartDay(1))
          .changedTo(StartDay.last, today);
      final loaded = MonthCalendar.fromStored(calendar.toStored());
      for (var i = 0; i < 500; i++) {
        final day = Day(2026, 11, 1).addDays(i);
        expect(loaded.containing(day), calendar.containing(day));
      }
    });
  });

  test('a longer month carries both names, so none is skipped', () {
    for (final from in startDays) {
      for (final to in startDays) {
        final calendar = MonthCalendar(from).changedTo(to, Day(2027, 1, 12));
        var period = calendar.containing(Day(2026, 11, 15));
        var last = period.secondLabel ?? period.label;
        for (var i = 0; i < 8; i++) {
          period = calendar.after(period);
          final next = DateTime.utc(last.year, last.month + 1);
          expect(
            (period.label.year, period.label.month),
            (next.year, next.month),
            reason: 'start ${from.day} to ${to.day}, $period',
          );
          last = period.secondLabel ?? period.label;
        }
      }
    }
  });

  test('no day, name or due date is lost, however often the start changes', () {
    final random = Random(3);
    final stored = [1, 15, 16, 25, 28, 31];
    for (var run = 0; run < 150; run++) {
      StartDay any() =>
          StartDay.fromStored(stored[random.nextInt(stored.length)]);
      var calendar = MonthCalendar(any());
      var day = Day(2023, 1 + random.nextInt(12), 1 + random.nextInt(28));
      for (var i = random.nextInt(4); i > 0; i--) {
        final changed = calendar.changedTo(any(), day);
        // Any other is refused, because it would split a month.
        if (changed.containing(day).start == calendar.containing(day).start) {
          calendar = changed;
        }
        day = day.addDays(1 + random.nextInt(120));
      }
      final reason = '${calendar.toStored()}';
      final due = {
        for (final day in [1, 15, 28, 29, 30, 31]) day: <int>[],
      };
      int? name;
      for (
        var period = calendar.containing(Day(2022, 11, 10));
        period.start < Day(2028, 4, 1);
        period = calendar.after(period)
      ) {
        expect(calendar.containing(period.lastDay), period, reason: reason);
        expect(calendar.withId(period.id), period, reason: reason);
        final label = period.label.year * 12 + period.label.month;
        if (name != null) expect(label, name + 1, reason: reason);
        name = period.secondLabel == null ? label : label + 1;
        for (final MapEntry(:key, :value) in due.entries) {
          for (final date in calendar.dueDatesIn(period, key)) {
            expect(period.contains(date), isTrue, reason: reason);
            value.add(date.year * 12 + date.month);
          }
        }
      }
      for (final MapEntry(:key, value: months) in due.entries) {
        expect(months, [
          for (var i = 0; i < months.length; i++) months.first + i,
        ], reason: '$reason, due on $key');
      }
    }
  });
}
