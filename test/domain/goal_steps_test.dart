import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_steps.dart';

void main() {
  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.withId('2027-04');

  List<GoalStep> steps(List<int> missing, {int saved = 6000}) => goalSteps(
    saved: saved,
    target: 24000,
    missing: missing,
    first: april,
    calendar: calendar,
  );

  test('every month adds what the plan gives it', () {
    final all = steps([14400, 10800, 7200, 3600, 0]);
    expect(all.map((s) => s.amount), [9600, 13200, 16800, 20400, 24000]);
    expect(all.first.month, april);
    expect(all.last.month.id, '2027-08');
  });

  test('months that add nothing are left out', () {
    // April is done already, and in May another goal comes first.
    final all = steps([18000, 18000, 9000, 0]);
    expect(all.map((s) => s.month.id), ['2027-06', '2027-07']);
    expect(all.map((s) => s.amount), [15000, 24000]);
  });

  test('there is nothing to show without a way to the end', () {
    expect(steps(const []), isEmpty);
    expect(steps([0], saved: 24000), isEmpty);
  });

  test('months are left out evenly and the last one stays', () {
    final all = steps([for (var i = 23; i >= 0; i--) i * 1000], saved: 0);
    List<int> kept(int most) => [
      for (final step in someSteps(all, most)) all.indexOf(step) + 1,
    ];
    expect(all, hasLength(24));
    expect(kept(5), [5, 10, 15, 20, 24]);
    expect(kept(1), [24]);
    expect(kept(24), [for (var i = 1; i <= 24; i++) i]);
    expect(kept(60), hasLength(24));
    expect(someSteps(const [], 5), isEmpty);
  });

  group('the next amount a month', () {
    int? next(int? amount, {bool up = true, int missing = 1800000}) =>
        nextPace(amount, up: up, missing: missing, unit: 100);

    test('moves in round steps, and back the same way', () {
      expect(next(360000), 380000);
      expect(next(380000), 400000);
      expect(next(400000, up: false), 380000);
      expect(next(166700), 170000);
      expect(next(166700, up: false), 160000);
      expect(next(1000000), 1100000);
      expect(next(1000000, up: false), 900000);
    });

    test('never asks for more than is missing, or for nothing', () {
      expect(next(1750000), 1800000);
      expect(next(1800000), isNull);
      expect(next(100, up: false), isNull);
      expect(next(200, up: false), 100);
    });

    test('starts at about a year', () {
      expect(next(null), 100000);
      expect(next(0, missing: 4500000), 200000);
      expect(next(null, missing: 50), 50);
      expect(next(null, up: false), isNull);
      expect(next(null, missing: 0), isNull);
    });
  });
}
