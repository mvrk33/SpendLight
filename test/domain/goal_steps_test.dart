import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_steps.dart';

void main() {
  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.withId('2027-04');

  List<GoalStep> steps({int saved = 6000, int monthly = 3600}) => goalSteps(
    saved: saved,
    target: 24000,
    monthly: monthly,
    first: april,
    calendar: calendar,
  );

  test('every month adds the same until the goal is complete', () {
    final all = steps();
    expect(all.map((s) => s.amount), [9600, 13200, 16800, 20400, 24000]);
    expect(all.first.month, april);
    expect(all.last.month.id, '2027-08');
  });

  test('the last month adds only what is missing', () {
    expect(steps(monthly: 10000).map((s) => s.amount), [16000, 24000]);
  });

  test('there is nothing to show without a way to the end', () {
    expect(steps(monthly: 0), isEmpty);
    expect(steps(saved: 24000), isEmpty);
    // More than fifty years.
    expect(steps(saved: 0, monthly: 1), isEmpty);
  });

  test('months are left out evenly and the last one stays', () {
    final all = steps(saved: 0, monthly: 1000);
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
}
