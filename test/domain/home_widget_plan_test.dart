import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/home_widget_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final april = Period.startingIn(2027, 4, const StartDay(1)); // 30 days
final today = Day(2027, 4, 12);

MonthInput month({int salary = 60000, List<Entry> entries = const []}) =>
    MonthInput(period: april, salary: salary, entries: entries);

Entry spent(int amount, Day day) => Entry(
  id: '$day',
  kind: EntryKind.expense,
  amount: amount,
  day: day,
  recordedAt: 0,
);

void main() {
  test('every day until the month ends, and none after it', () {
    final days = planHomeWidget(month(), today: today);
    expect(days.length, 19);
    expect(days.first.day, today);
    expect(days.last.day, Day(2027, 4, 30));
    expect(days.last.daysLeft, 1);
    expect(planHomeWidget(month(), today: Day(2027, 5, 1)), isEmpty);
    expect(planHomeWidget(month(), today: Day(2027, 3, 31)), isEmpty);
    expect(
      planHomeWidget(month(), today: Day(2027, 4, 30)).single.perDay,
      60000,
    );
  });

  test('each day says what the app itself would say then', () {
    final input = month(
      entries: [
        spent(3000, Day(2027, 4, 2)),
        spent(1900, today),
        // Entered ahead of its day.
        spent(500, Day(2027, 4, 20)),
      ],
    );
    for (final day in planHomeWidget(input, today: today)) {
      final summary = MonthSummary.of(input, today: day.day);
      expect(day.left, summary.left);
      expect(day.perDay, summary.perDay);
      expect(day.daysLeft, summary.daysLeft);
    }
  });

  test('what was spent today changes the days after it, not today', () {
    final days = planHomeWidget(
      month(entries: [spent(1900, today)]),
      today: today,
    );
    expect(days[0].left, 58100);
    expect(days[0].perDay, 60000 ~/ 19);
    expect(days[1].left, 58100);
    expect(days[1].perDay, 58100 ~/ 18);
  });

  test('the light is the part of the money that is left', () {
    HomeWidgetDay on(int amount) => planHomeWidget(
      month(entries: [spent(amount, Day(2027, 4, 2))]),
      today: today,
    ).first;
    expect(on(45000).lit, 250);
    // A little can still be seen, and nothing glows for nothing.
    expect(on(59999).lit, 1);
    expect(on(60000).lit, 0);
    expect(on(60000).isOver, isFalse);
    final over = on(61000);
    expect((over.lit, over.left, over.perDay), (0, -1000, 0));
    expect(over.isOver, isTrue);
  });

  test('a longer month after a change of the start day is planned whole', () {
    final calendar = MonthCalendar(const StartDay(1))
        .changedTo(const StartDay(25), today);
    final period = calendar.containing(today);
    final days = planHomeWidget(
      MonthInput(period: period, salary: 60000),
      today: today,
    );
    expect(days.last.day, period.lastDay);
    expect(days.length, period.daysLeft(today));
  });
}
