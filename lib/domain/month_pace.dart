import 'dart:math' as math;

import 'calendar.dart';
import 'month_rules.dart';

/// Everyday spending of the month in progress against an even plan: all that
/// may be spent beside bills and goals, shared out over the days.
final class MonthPace {
  const MonthPace._({
    required this.spent,
    required this.budget,
    required this.start,
    required this.length,
  });

  /// Null where there is nothing to compare: another month, no salary, no money
  /// for everyday things, or no expense yet. [firstLogged] is the first day with any expense
  /// at all. What came before it is not known, so the plan begins there.
  static MonthPace? of(
    MonthSummary summary, {
    required Period period,
    required Day today,
    required Day? firstLogged,
  }) {
    if (!period.contains(today) || !summary.hasSalary) return null;
    if (firstLogged == null || firstLogged > today) return null;
    final budget = summary.left + summary.spent;
    if (budget <= 0) return null;
    final from = firstLogged > period.start ? firstLogged : period.start;
    final start = from.daysSince(period.start);
    final days = today.daysSince(period.start) + 1;
    return MonthPace._(
      budget: budget,
      start: start,
      length: period.length,
      spent: [
        for (var day = start; day < days; day++)
          summary.everydayThrough(period.start.addDays(day)) +
              // Nobody knows on which day it went.
              (day == days - 1 ? summary.untracked : 0),
      ],
    );
  }

  /// Up to and including each day from [start] on, today last.
  final List<int> spent;

  /// For the whole month.
  final int budget;

  /// How many days of the month were over when the plan began.
  final int start;

  /// Days of the month.
  final int length;

  /// Finished days of the month, and today.
  int get days => start + spent.length;

  /// What the plan allows up to and including today.
  int get plannedByNow => budget * spent.length ~/ math.max(length - start, 1);

  /// Above zero when less was spent than planned.
  int get ahead => plannedByNow - spent.last;
}
