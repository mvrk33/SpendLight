/// What the widget on the home screen may say on each of the coming days.
///
/// The database is closed while the app is locked, so the widget cannot look
/// anything up. The open app therefore works out every day until the month ends,
/// as if nothing new was logged. After that nothing true can be said.
library;

import 'calendar.dart';
import 'month_rules.dart';

/// What the widget shows on one day.
final class HomeWidgetDay {
  const HomeWidgetDay({
    required this.day,
    required this.left,
    required this.perDay,
    required this.perDayFor,
    required this.daysLeft,
    required this.lit,
  });

  /// The parts [lit] counts in.
  static const whole = 1000;

  final Day day;

  /// Negative when the month is over its plan.
  final int left;
  final int perDay;

  /// How many days there is [perDay] for.
  final int perDayFor;

  /// Including [day] itself.
  final int daysLeft;

  /// How much of the bar is yellow: what is left, out of [whole] parts
  /// of all the money of the month.
  final int lit;

  bool get isOver => left < 0;
}

/// What may be kept for the widget. Null, in place of one of these, means that
/// this is not known right now and that nothing may change.
sealed class HomeWidgetPlan {
  const HomeWidgetPlan();
}

/// No widget, or no amounts on it. Nothing leaves the encrypted database.
final class NothingForHome extends HomeWidgetPlan {
  const NothingForHome();
}

/// The user wants amounts on the home screen. Without any [days], such as in a
/// month whose bills are not known yet, the widget only offers to open the app.
final class DaysForHome extends HomeWidgetPlan {
  const DaysForHome(this.days);

  final List<HomeWidgetDay> days;
}

/// Every day from [today] to the last one of the month. Empty when [today] is
/// not in that month.
List<HomeWidgetDay> planHomeWidget(MonthInput input, {required Day today}) {
  if (!input.period.contains(today)) return const [];
  return [
    for (var day = today; day < input.period.end; day = day.addDays(1))
      _on(day, MonthSummary.of(input, today: day)),
  ];
}

HomeWidgetDay _on(Day day, MonthSummary summary) {
  final left = summary.left;
  final all = summary.moneyToUse;
  final pace = summary.pace!;
  return HomeWidgetDay(
    day: day,
    left: left,
    perDay: pace.amount,
    perDayFor: pace.days,
    daysLeft: summary.daysLeft!,
    lit: left <= 0 || all <= 0
        ? 0
        : (left * HomeWidgetDay.whole ~/ all).clamp(1, HomeWidgetDay.whole),
  );
}
