/// How a goal fills up month by month, for the chart on its page.
library;

import 'calendar.dart';

/// What a goal holds at the end of a month.
final class GoalStep {
  const GoalStep(this.month, this.amount);

  final Period month;
  final int amount;
}

/// One step for every month from [first] until the goal has its [target], at
/// the same amount each month. Empty when it never gets there, or already has.
List<GoalStep> goalSteps({
  required int saved,
  required int target,
  required int monthly,
  required Period first,
  required MonthCalendar calendar,
}) {
  final steps = <GoalStep>[];
  if (monthly <= 0) return steps;
  var month = first;
  var amount = saved;
  while (amount < target) {
    // Fifty years. Anything later is not a plan.
    if (steps.length == 600) return const [];
    if (steps.isNotEmpty) month = calendar.after(month);
    amount += monthly;
    steps.add(GoalStep(month, amount < target ? amount : target));
  }
  return steps;
}

/// At most [most] of the [steps], equally far apart so that the chart rises as
/// evenly as the money does. The last one always stays: it is the answer.
List<GoalStep> someSteps(List<GoalStep> steps, int most) {
  assert(most > 0);
  final every = (steps.length / most).ceil();
  return [
    for (var i = every - 1; i < steps.length + every - 1; i += every)
      steps[i < steps.length ? i : steps.length - 1],
  ];
}
