/// How a goal fills up month by month, for its page.
library;

import 'calendar.dart';

/// What a goal holds at the end of a month.
final class GoalStep {
  const GoalStep(this.month, this.amount);

  final Period month;
  final int amount;
}

/// How a goal with [saved] in it grows to its [target]. [missing] is what is
/// still missing at the end of [first] and of every month after it, as in
/// `GoalShare.missing`. Months that add nothing are left out.
List<GoalStep> goalSteps({
  required int saved,
  required int target,
  required List<int> missing,
  required Period first,
  required MonthCalendar calendar,
}) {
  final steps = <GoalStep>[];
  var month = first;
  var amount = saved;
  for (final (index, rest) in missing.indexed) {
    if (index > 0) month = calendar.after(month);
    if (target - rest <= amount) continue;
    amount = target - rest;
    steps.add(GoalStep(month, amount));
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

/// The next larger or smaller amount a month for a goal, in round steps of about
/// a tenth. [amount] is null or zero while none is chosen, and then [missing]
/// decides where to start: at about a year. [unit] is one rupee in paise. Null
/// when there is nothing further in that direction.
int? nextPace(
  int? amount, {
  required bool up,
  required int missing,
  required int unit,
}) {
  final now = amount ?? 0;
  if (now <= 0) {
    if (!up || missing <= 0) return null;
    final start = _roundStep(missing ~/ 12, unit);
    return start < missing ? start : missing;
  }
  final step = _roundStep(now ~/ 10, unit);
  if (up) {
    if (now >= missing) return null;
    final next = (now ~/ step + 1) * step;
    return next < missing ? next : missing;
  }
  final next = (now - 1) ~/ step * step;
  return next > 0 ? next : null;
}

/// The largest of 1, 2, 5, 10, 20, 50 and so on units that is not above [size].
int _roundStep(int size, int unit) {
  var best = unit;
  for (var tens = unit; tens <= size; tens *= 10) {
    for (final times in const [1, 2, 5]) {
      if (tens * times <= size) best = tens * times;
    }
  }
  return best;
}
