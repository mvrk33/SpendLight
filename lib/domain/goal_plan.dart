/// Shares the monthly amount for goals out, most important goal first, and says
/// when each goal will be reached.
library;

import 'calendar.dart';
import 'money.dart';

/// What the planner needs to know about a goal.
final class PlannedGoal {
  const PlannedGoal({
    required this.id,
    required this.missing,
    this.date,
    this.monthly,
    this.setAsideNow = 0,
  }) : assert(missing >= 0),
       assert(setAsideNow >= 0);

  final String id;

  /// Still to be set aside at the start of this month, so before
  /// [setAsideNow]. Money already spent on the goal does not come back in: a
  /// paid deposit is progress, not a loss.
  final int missing;

  /// The day the money is needed.
  final Day? date;

  /// A fixed amount a month. With a [date] it is the least the goal asks for, so
  /// that it can be ready early but never late.
  final int? monthly;

  /// Set aside this month, less what was taken out again. Zero when more was
  /// taken out: that is then simply missing.
  final int setAsideNow;
}

final class GoalShare {
  const GoalShare({
    required this.id,
    required this.needed,
    required this.share,
    required this.suggested,
    required this.reachedIn,
    this.missing = const [],
  });

  final String id;

  /// What it needs this month to be on time.
  final int needed;

  /// Its part of the monthly amount.
  final int share;

  /// [share] without what was already set aside this month.
  final int suggested;

  /// The month in which it will be complete. Null when that is not in sight.
  final Period? reachedIn;

  /// What is still missing at the end of this month and of each one after it,
  /// up to nothing in [reachedIn]. Empty when that is not in sight.
  final List<int> missing;

  bool get isShort => share < needed;
}

final class GoalPlan {
  const GoalPlan(this.shares, {required this.unused, this.possible});

  /// [goals] in order of importance. [amount] is for each month, and [most] is
  /// what this month can really spare. [free] is what is left of that after
  /// everything set aside so far, so that no money is offered twice. Goals with a
  /// date ask for multiples of [step], so that nobody has to set 1,666.67 aside.
  factory GoalPlan.of(
    List<PlannedGoal> goals, {
    required int amount,
    required Period now,
    required MonthCalendar calendar,
    int? most,
    int? free,
    int step = 1,
  }) {
    final months = [now];
    Period month(int index) {
      while (months.length <= index) {
        months.add(calendar.after(months.last));
      }
      return months[index];
    }

    final missing = [for (final goal in goals) goal.missing];
    final reached = List<Period?>.filled(goals.length, null);
    final rest = [for (final _ in goals) <int>[]];
    for (final (i, goal) in goals.indexed) {
      if (goal.missing - goal.setAsideNow <= 0) reached[i] = now;
    }

    int needIn(int goal, int index) {
      final PlannedGoal(:date, :monthly) = goals[goal];
      if (missing[goal] <= 0) return 0;
      var need = monthly ?? 0;
      if (date != null) {
        // This month and every later one that starts by then.
        var left = 1;
        while (left < _longest && month(index + left).start <= date) {
          left++;
        }
        final inTime = ceilDiv(ceilDiv(missing[goal], left), step) * step;
        if (inTime > need) need = inTime;
      }
      return need < missing[goal] ? need : missing[goal];
    }

    /// Gives every goal what it needs, from the top, until nothing is left.
    List<int> shareOut(int index, int money) {
      var left = money < 0 ? 0 : money;
      return [
        for (var i = 0; i < goals.length; i++)
          () {
            final need = needIn(i, index);
            final share = need < left ? need : left;
            left -= share;
            return share;
          }(),
      ];
    }

    final possible = most == null || most > amount ? amount : most;
    final needs = [for (var i = 0; i < goals.length; i++) needIn(i, 0)];
    final first = shareOut(0, possible);

    // What was already done this month counts, whatever the plan says.
    for (var i = 0; i < goals.length; i++) {
      final done = goals[i].setAsideNow;
      missing[i] -= done > first[i] ? done : first[i];
      rest[i].add(missing[i] < 0 ? 0 : missing[i]);
      if (missing[i] <= 0) reached[i] ??= now;
    }
    for (var index = 1; index < _longest; index++) {
      if (missing.every((m) => m <= 0)) break;
      final shares = shareOut(index, amount);
      if (shares.every((s) => s == 0)) break;
      for (var i = 0; i < goals.length; i++) {
        if (missing[i] <= 0) continue;
        missing[i] -= shares[i];
        rest[i].add(missing[i]);
        if (missing[i] <= 0) reached[i] = month(index);
      }
    }

    var total = 0;
    var room = free == null || free > 0 ? free : 0;
    final suggested = <int>[];
    for (final (i, goal) in goals.indexed) {
      final done = goal.setAsideNow;
      total += done > first[i] ? done : first[i];
      var more = first[i] > done ? first[i] - done : 0;
      if (room != null) {
        if (more > room) more = room;
        room -= more;
      }
      suggested.add(more);
    }
    return GoalPlan(
      [
        for (final (i, goal) in goals.indexed)
          GoalShare(
            id: goal.id,
            needed: needs[i],
            share: first[i],
            suggested: suggested[i],
            reachedIn: reached[i],
            missing: reached[i] == null ? const [] : rest[i],
          ),
      ],
      unused: possible > total ? possible - total : 0,
      possible: possible < amount ? (possible < 0 ? 0 : possible) : null,
    );
  }

  /// Fifty years. Anything later is not a plan.
  static const _longest = 600;

  final List<GoalShare> shares;

  /// What this month can spare, when that is less than the monthly amount.
  final int? possible;

  /// Part of the monthly amount that no goal needs. It stays free to spend.
  final int unused;

  int get suggested => shares.fold(0, (sum, share) => sum + share.suggested);
}

/// Splits [income] into needs, wants and savings. The parts always add up.
({int needs, int wants, int savings}) splitIncome(
  int income, {
  required int needs,
  required int wants,
  required int savings,
}) {
  final [a, b, c] = allocate(income, [needs, wants, savings]);
  return (needs: a, wants: b, savings: c);
}
