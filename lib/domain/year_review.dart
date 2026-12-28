/// What the page about a year says. Every amount of a month comes from
/// [MonthSummary]. Here months are only put together, picked and compared, and
/// nothing is said where a comparison would not be fair.
library;

import 'dart:math';

import 'bill_rhythm.dart';
import 'calendar.dart';
import 'insight_rules.dart';
import 'models.dart';
import 'month_rules.dart';

/// The months that carry the name of [year], oldest first. A longer month with
/// two names belongs to the year of its first one.
List<Period> monthsOfYear(int year, MonthCalendar calendar) {
  var month = calendar.containing(Day(year, 1, 15));
  while (month.label.year < year) {
    month = calendar.after(month);
  }
  return [
    for (; month.label.year == year; month = calendar.after(month)) month,
  ];
}

/// The months of the year before from the first to the last name of [months],
/// for [YearComparison]. Nothing before [oldest], where nothing was saved.
///
/// Without gaps, also when a longer month of this year stands for two names.
List<Period> sameMonthsBefore(
  List<Period> months,
  MonthCalendar calendar, {
  required Period oldest,
}) {
  if (months.isEmpty) return const [];
  final first = months.first.label.month;
  final last = months.last.label.month;
  return [
    for (final month in monthsOfYear(months.first.label.year - 1, calendar))
      if (month.start >= oldest.start &&
          month.label.month >= first &&
          month.label.month <= last)
        month,
  ];
}

/// A month as it counts in its year.
final class YearMonth {
  const YearMonth._(this.month, this.state, this._carried);

  final InsightMonth month;
  final MonthState state;

  /// The part of what it brought over that is already in an earlier month of
  /// the year, and would count twice.
  final int _carried;

  Period get period => month.period;
  MonthSummary get summary => month.summary;

  /// What it brought over from months that are not in the year.
  int get broughtIn => summary.carryIn - _carried;

  int get moneyIn => summary.moneyIn - _carried;
  int get bills => summary.fixed;
  int get spending => summary.spent;
  int get setAside => summary.goals;
  int get lent => summary.lent;
  int get left => summary.left - _carried;

  /// Not all of its spending was logged, so it really cost more.
  bool get isPartial =>
      state == MonthState.startedPartway || state == MonthState.nothingLogged;
}

/// The months that count, added up. Their columns add up to the same.
final class YearTotals {
  const YearTotals._({
    required this.moneyIn,
    required this.broughtIn,
    required this.bills,
    required this.spending,
    required this.setAside,
    required this.lent,
    required this.left,
    required this.untracked,
    required this.paidFromGoals,
    required this.byCategory,
  });

  factory YearTotals._of(Iterable<YearMonth> months) {
    int sum(int Function(YearMonth month) of) =>
        months.fold(0, (sum, month) => sum + of(month));
    final categories = <String?, int>{};
    for (final month in months) {
      month.summary.byCategory.forEach(
        (id, amount) => categories[id] = (categories[id] ?? 0) + amount,
      );
    }
    return YearTotals._(
      moneyIn: sum((m) => m.moneyIn),
      broughtIn: sum((m) => m.broughtIn),
      bills: sum((m) => m.bills),
      spending: sum((m) => m.spending),
      setAside: sum((m) => m.setAside),
      lent: sum((m) => m.lent),
      left: sum((m) => m.left),
      untracked: sum((m) => m.summary.untracked),
      paidFromGoals: sum((m) => m.summary.paidFromGoals),
      byCategory: categories,
    );
  }

  final int moneyIn;

  /// The part of [moneyIn] that was left over before, or below zero what was
  /// overspent. The year before has it as well.
  final int broughtIn;
  final int bills;
  final int spending;

  /// Less what was taken out of goals again, so it can be below zero.
  final int setAside;

  /// Lent and given back, less what came back or was borrowed. Below zero when
  /// that brought in more.
  final int lent;
  final int left;

  /// The part of [spending] that balance checks found.
  final int untracked;

  /// Not in [bills] or [spending]. It counted when it was set aside.
  final int paidFromGoals;

  /// Bills and spending together. Null is spending without a category.
  final Map<String?, int> byCategory;

  int get billsAndSpending => bills + spending;

  int inCategories(Iterable<String?> ids) =>
      ids.fold(0, (sum, id) => sum + (byCategory[id] ?? 0));

  /// The categories with something in them, largest first. [order] is the user's
  /// own order, which settles ties.
  List<String?> categories(List<String> order) {
    int place(String? id) {
      final index = id == null ? -1 : order.indexOf(id);
      return index < 0 ? order.length : index;
    }

    return [
      for (final MapEntry(:key, :value) in byCategory.entries)
        if (value != 0) key,
    ]..sort((a, b) {
      final amounts = byCategory[b]!.compareTo(byCategory[a]!);
      return amounts != 0 ? amounts : place(a).compareTo(place(b));
    });
  }
}

/// How much a category differs from the year before.
typedef CategoryChange = ({String? id, int now, int before});

typedef _Pair = ({YearMonth now, YearMonth before});

/// The same months of two years beside each other: only those that are complete
/// in both, and about as long.
final class YearComparison {
  const YearComparison._({
    required this.months,
    required this.now,
    required this.before,
    required this.changes,
  });

  /// Null when there are too few such months.
  ///
  /// [yearly] holds the years in which each bill of once a year comes.
  static YearComparison? _of(
    List<YearMonth> now,
    List<YearMonth> before, {
    required Map<String, Set<int>> yearly,
  }) {
    bool isWhole(YearMonth month) =>
        month.state == MonthState.full && month.period.secondLabel == null;
    final whole = {
      for (final month in before)
        if (isWhole(month)) month.period.label.month: month,
    };
    final all = [
      for (final month in now)
        if (isWhole(month))
          if (whole[month.period.label.month] case final same?
              when (month.period.length - same.period.length).abs() <=
                      _similar &&
                  // Before the first bill was added, they were only missing. One
                  // that comes once a year says nothing about the others.
                  month.month.hasUsualBills == same.month.hasUsualBills)
            (now: month, before: same),
    ];
    final pairs = _withoutMoved(all, yearly);
    if (pairs.length < _least) return null;
    final nowTotals = YearTotals._of([for (final pair in pairs) pair.now]);
    final beforeTotals = YearTotals._of([
      for (final pair in pairs) pair.before,
    ]);
    final changes = <CategoryChange>[
      for (final id in {
        ...nowTotals.byCategory.keys,
        ...beforeTotals.byCategory.keys,
      })
        (
          id: id,
          now: nowTotals.byCategory[id] ?? 0,
          before: beforeTotals.byCategory[id] ?? 0,
        ),
    ];
    int size(CategoryChange change) => (change.now - change.before).abs();
    return YearComparison._(
      months: [for (final pair in pairs) pair.now.period],
      now: nowTotals,
      before: beforeTotals,
      changes: [
        for (final change
            in changes..sort((a, b) {
              final bySize = size(b).compareTo(size(a));
              return bySize != 0 ? bySize : '${a.id}'.compareTo('${b.id}');
            }))
          if (size(change) > 0 &&
              size(change) * _smallPart >= beforeTotals.billsAndSpending)
            change,
      ].take(_most).toList(),
    );
  }

  /// Leaves out the months with a yearly bill that came in both years, but in
  /// one of them in a month that is not compared. Paid in March last year and in
  /// May this year, it would make the first three months look cheaper now.
  static List<_Pair> _withoutMoved(
    List<_Pair> all,
    Map<String, Set<int>> yearly,
  ) {
    var pairs = all;
    for (var count = -1; count != pairs.length;) {
      count = pairs.length;
      for (final MapEntry(key: id, value: years) in yearly.entries) {
        bool isIn(YearMonth month) => month.month.yearlyBills.contains(id);
        final year = pairs.firstOrNull?.now.period.label.year;
        if (year == null || !years.containsAll([year, year - 1])) continue;
        if (pairs.where((p) => isIn(p.now)).length ==
            pairs.where((p) => isIn(p.before)).length) {
          continue;
        }
        pairs = [
          for (final pair in pairs)
            if (isIn(pair.now) == isIn(pair.before)) pair,
        ];
      }
    }
    return pairs;
  }

  /// One or two months say nothing about a year.
  static const _least = 3;

  /// Ordinary months differ by up to three days.
  static const _similar = 3;

  /// A fiftieth, so 2 percent. Less is no change worth naming.
  static const _smallPart = 50;
  static const _most = 5;

  /// Of the later year.
  final List<Period> months;

  /// Without money that came in: it would hold what one of the months brought
  /// over from a month that is not here.
  final YearTotals now;
  final YearTotals before;

  /// Largest first, up or down.
  final List<CategoryChange> changes;
}

/// One time a bill was paid.
final class BillPrice {
  const BillPrice({
    required this.seriesId,
    required this.name,
    required this.period,
    required this.amount,
    required this.planned,
    required this.day,
    this.rhythm = const BillRhythm.monthly(null),
  });

  final String seriesId;
  final String name;
  final Period period;

  /// When it was due, or the first day of [period] without such a day.
  final Day day;

  /// How often the bill comes now.
  final BillRhythm rhythm;

  /// The whole price, also what a goal paid of it.
  final int amount;
  final int planned;

  /// Whether so little time was between [other] and this one that the bill came
  /// more often then. Its price for a week is no price for a month.
  bool isTooSoonAfter(BillPrice other) =>
      max(
            day.daysSince(other.day),
            period.start.daysSince(other.period.start),
          ) *
          4 <
      rhythm.daysApart * 3;
}

/// A bill with a fixed price that is higher than when the year began.
final class DearerBill {
  const DearerBill({
    required this.name,
    required this.before,
    required this.now,
    required this.since,
  });

  final String name;
  final int before;
  final int now;

  /// The first month with the new price.
  final Period since;

  int get more => now - before;
}

/// The bills whose price went up in [year], the largest rise first. [paid] is in
/// the order they were paid and holds the year before as well, so that a rise in
/// January is seen.
///
/// Only bills with a price that stays the same. Electricity is higher in summer
/// every year, and one odd payment is no new price. Only what comes once a year
/// has a price that was paid once.
List<DearerBill> dearerBills(List<BillPrice> paid, int year) {
  final bySeries = <String, List<BillPrice>>{};
  for (final price in paid) {
    (bySeries[price.seriesId] ??= []).add(price);
  }
  return [for (final prices in bySeries.values) ?_dearer(prices, year)]
    ..sort((a, b) {
      final byRise = b.more.compareTo(a.more);
      return byRise != 0 ? byRise : a.name.compareTo(b.name);
    });
}

DearerBill? _dearer(List<BillPrice> all, int year) {
  var start = all.length - 1;
  while (start > 0 && !all[start].isTooSoonAfter(all[start - 1])) {
    start--;
  }
  final prices = all.sublist(start);
  // The same price time after time is one step.
  final steps = <List<BillPrice>>[];
  for (final price in prices) {
    if (steps.isNotEmpty && steps.last.last.amount == price.amount) {
      steps.last.add(price);
    } else {
      steps.add([price]);
    }
  }
  final last = steps.last;
  if (last.last.period.label.year != year) return null;
  final before = steps.lastIndexWhere(
    (step) => step.any((price) => price.period.label.year < year),
  );
  final first = before < 0 ? 0 : before;
  // Paid once so far, it only counts when the plan says the same.
  bool isKept(List<BillPrice> step) =>
      step.length > 1 || step.single.rhythm.isYearly;
  if (!steps.sublist(first, steps.length - 1).every(isKept) ||
      !isKept(last) && last.single.planned != last.single.amount) {
    return null;
  }
  final from = steps[first].first.amount;
  if (last.last.amount <= from) return null;
  return DearerBill(
    name: last.last.name,
    before: from,
    now: last.last.amount,
    since: last.first.period,
  );
}

/// A goal with everything that was set aside for it or taken out, oldest first.
final class GoalPast {
  const GoalPast({
    required this.name,
    required this.type,
    required this.target,
    required this.opening,
    required this.isDone,
    required this.moves,
  });

  final String name;
  final GoalType type;
  final int target;

  /// Saved before the goal was made.
  final int opening;

  /// Ended by the user.
  final bool isDone;
  final List<({Period period, int charge})> moves;
}

/// A goal that got all of its money.
typedef FinishedGoal = ({
  String name,
  GoalType type,
  int target,
  Period period,
});

/// The goals that reached their target in [year], in that order. A goal that was
/// ended before is not among them. When it was ended is not known, and it may
/// have been given up.
List<FinishedGoal> finishedGoals(List<GoalPast> goals, int year) {
  final found = <FinishedGoal>[];
  for (final goal in goals) {
    if (goal.opening >= goal.target) continue;
    var saved = goal.opening;
    Period? reached;
    for (final move in goal.moves) {
      saved += move.charge;
      if (saved >= goal.target) reached ??= move.period;
      // Taken out again, it has to get there once more. What is left over when
      // a goal ends also goes back, and that changes nothing.
      if (saved < goal.target && !goal.isDone) reached = null;
    }
    if (reached != null && reached.label.year == year) {
      found.add((
        name: goal.name,
        type: goal.type,
        target: goal.target,
        period: reached,
      ));
    }
  }
  return found..sort((a, b) {
    final byMonth = a.period.start.compareTo(b.period.start);
    return byMonth != 0 ? byMonth : a.name.compareTo(b.name);
  });
}

final class YearReview {
  const YearReview._({
    required this.year,
    required this.months,
    required this.leftOut,
    required this.totals,
    required this.isGoingOn,
    required this.hasInnerCarry,
    required this.mostExpensive,
    required this.comparison,
    required this.hasYearBefore,
  });

  /// [months] and [before] are oldest first, without gaps between them.
  factory YearReview.of({
    required int year,
    required List<InsightMonth> months,
    required List<InsightMonth> before,
    required Day today,
    required Day? firstLogged,
    Map<String, Set<int>> yearlyBills = const {},
  }) {
    final counted = _counted(months, today, firstLogged);
    final countedBefore = _counted(before, today, firstLogged);
    return YearReview._(
      year: year,
      months: counted,
      leftOut: [
        for (final month in months)
          if (!month.isEmpty && month.needsSetup) month.period,
      ],
      totals: YearTotals._of(counted),
      isGoingOn: months.any((month) => month.period.contains(today)),
      hasInnerCarry: counted.any((month) => month._carried != 0),
      mostExpensive: _mostExpensive(counted),
      comparison: YearComparison._of(
        counted,
        countedBefore,
        yearly: yearlyBills,
      ),
      hasYearBefore: countedBefore.isNotEmpty,
    );
  }

  final int year;

  /// Those that count, oldest first. A month with nothing in it does not: its
  /// salary alone would look like money left over.
  final List<YearMonth> months;

  /// Months whose bills are not known yet. With them, far too much would seem
  /// to be left.
  final List<Period> leftOut;
  final YearTotals totals;

  /// The current month is one of this year.
  final bool isGoingOn;

  /// Something was brought over between two months of the year.
  final bool hasInnerCarry;

  /// Null when none clearly stands out.
  final YearMonth? mostExpensive;

  /// Null when it would not be fair.
  final YearComparison? comparison;

  /// The year before has something in the same months.
  final bool hasYearBefore;

  bool get isEmpty => months.isEmpty;

  List<Period> get partial => [
    for (final month in months)
      if (month.isPartial) month.period,
  ];

  static List<YearMonth> _counted(
    List<InsightMonth> months,
    Day today,
    Day? firstLogged,
  ) {
    final counted = <YearMonth>[];
    InsightMonth? last;
    var carried = 0;
    for (final month in months) {
      final carryIn = month.summary.carryIn;
      if (carryIn == 0 || last?.period.end != month.period.start) {
        carried = 0;
      } else if (counted.lastOrNull?.month == last) {
        carried = carryIn;
      }
      // Otherwise the month before does not count, and only passed on what it
      // had got itself from one that does.
      last = month;
      if (month.isEmpty || month.needsSetup) continue;
      counted.add(
        YearMonth._(
          month,
          stateOf(month, today: today, firstLogged: firstLogged),
          carried,
        ),
      );
    }
    return counted;
  }

  static YearMonth? _mostExpensive(List<YearMonth> months) {
    int cost(YearMonth month) => month.summary.billsAndSpending;
    if (months.length < 2) return null;
    final sorted = [...months]..sort((a, b) => cost(b).compareTo(cost(a)));
    final first = sorted.first;
    // A longer month after a new start day costs more for that alone.
    return cost(first) > cost(sorted[1]) &&
            cost(first) > 0 &&
            first.period.secondLabel == null
        ? first
        : null;
  }
}
