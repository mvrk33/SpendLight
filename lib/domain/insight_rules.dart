/// What the Insights screen says about a month. It sorts, picks and compares,
/// and never adds up money itself: every amount comes from [MonthSummary].
library;

import 'calendar.dart';
import 'month_rules.dart';

/// A month as Insights sees it.
final class InsightMonth {
  const InsightMonth({
    required this.period,
    required this.summary,
    required this.isEmpty,
    required this.needsSetup,
    required this.hasSpending,
    this.hasGoalPurchases = false,
    this.hasUsualBills = false,
    this.yearlyBills = const {},
  });

  final Period period;
  final MonthSummary summary;

  /// No bills, spending, goal money, money lent or borrowed, or balance check.
  /// Income alone says nothing about where money went.
  final bool isEmpty;

  /// Its bills are not known yet, so its totals are far too low.
  final bool needsSetup;

  /// Some everyday spending came out of this month's own money.
  final bool hasSpending;

  /// A goal paid for part of the everyday spending.
  final bool hasGoalPurchases;

  /// Has bills that come every month or more often.
  final bool hasUsualBills;

  /// The bills in it that come once a year, by their series.
  final Set<String> yearlyBills;
}

enum MonthState {
  empty,

  /// Still going on. All its bills count already, but its spending does not.
  soFar,
  notSetUp,

  /// The first month of logging, begun when it was well under way.
  startedPartway,

  /// Bills, but no spending. That is hardly ever the whole story.
  nothingLogged,
  full,
}

/// Logging that begins later than this many days into a month missed something.
const _lateStart = 2;

bool _startedPartway(InsightMonth month, Day? firstLogged) =>
    firstLogged != null &&
    month.period.contains(firstLogged) &&
    firstLogged.daysSince(month.period.start) > _lateStart;

MonthState stateOf(
  InsightMonth month, {
  required Day today,
  required Day? firstLogged,
}) {
  if (month.isEmpty) return MonthState.empty;
  if (month.period.contains(today)) return MonthState.soFar;
  if (month.needsSetup) return MonthState.notSetUp;
  if (_startedPartway(month, firstLogged)) return MonthState.startedPartway;
  if (!month.hasSpending &&
      !month.hasGoalPurchases &&
      month.summary.untracked == 0) {
    return MonthState.nothingLogged;
  }
  return MonthState.full;
}

/// The categories of a month in the order they are drawn.
final class CategoryBars {
  const CategoryBars._({
    required this.shown,
    required this.folded,
    required this.foldedAmount,
    required this.negative,
    required this.longest,
  });

  /// [order] is the user's own order of categories, which settles ties.
  factory CategoryBars.of(
    MonthSummary summary,
    List<String> order, {
    bool isFolded = true,
  }) {
    int place(String? id) {
      final index = id == null ? -1 : order.indexOf(id);
      return index < 0 ? order.length : index;
    }

    int compare(String? a, String? b) {
      final amounts = summary.byCategory[b]!.compareTo(summary.byCategory[a]!);
      return amounts != 0 ? amounts : place(a).compareTo(place(b));
    }

    final ids = summary.byCategory.keys;
    final positive = [
      for (final id in ids)
        if (summary.byCategory[id]! > 0) id,
    ]..sort(compare);
    final negative = [
      for (final id in ids)
        if (summary.byCategory[id]! < 0) id,
    ]..sort(compare);
    // One row more than fits is better than a row that hides a single category.
    final cut = isFolded && positive.length > most ? most - 1 : positive.length;
    final folded = positive.sublist(cut);
    final foldedAmount = summary.inCategories(folded);
    final longest = [
      if (positive.isNotEmpty) summary.byCategory[positive.first]!,
      foldedAmount,
      summary.untracked,
    ].reduce((a, b) => a > b ? a : b);
    return CategoryBars._(
      shown: positive.sublist(0, cut),
      folded: folded,
      foldedAmount: foldedAmount,
      negative: negative,
      longest: longest,
    );
  }

  static const most = 12;

  /// Largest first. Null is spending without a category.
  final List<String?> shown;

  /// The smallest ones, as one row. Empty or at least two.
  final List<String?> folded;
  final int foldedAmount;

  /// More came back than was spent. These have no bar.
  final List<String?> negative;

  /// The amount with the longest bar.
  final int longest;

  /// The category to name in the summary, when one clearly stands out.
  String? top(MonthSummary summary) {
    if (shown.length < 2) return null;
    final first = summary.byCategory[shown[0]]!;
    return first > summary.byCategory[shown[1]]! &&
            first > summary.untracked &&
            first <= summary.billsAndSpending
        ? shown[0]
        : null;
  }
}

/// The categories of a month that get a block of their own on the map of the
/// month, and the ones that are too small for that.
final class CategoryBlocks {
  const CategoryBlocks._({
    required this.shown,
    required this.folded,
    required this.foldedAmount,
    required this.negative,
  });

  /// [most] is how many blocks there is room for, the one for spending nobody
  /// logged and the one for the rest included. At least three.
  factory CategoryBlocks.of(
    MonthSummary summary,
    List<String> order, {
    int most = 6,
  }) {
    assert(most >= 3);
    final bars = CategoryBars.of(summary, order, isFolded: false);
    final all = bars.shown;
    final room = most - (summary.untracked > 0 ? 1 : 0);
    final big = all
        .where(
          (id) =>
              summary.byCategory[id]! * _smallPart >= summary.billsAndSpending,
        )
        .length;
    var cut = big < 2 ? 2 : big;
    if (all.length > room && cut > room - 1) cut = room - 1;
    // A block that hides a single category saves nothing.
    if (cut >= all.length - 1 && all.length <= room) cut = all.length;
    final folded = all.sublist(cut);
    return CategoryBlocks._(
      shown: all.sublist(0, cut),
      folded: folded,
      foldedAmount: summary.inCategories(folded),
      negative: bars.negative,
    );
  }

  /// A twenty-fifth, so 4 percent. Drawn true to size, less than that has no
  /// room for a name.
  static const _smallPart = 25;

  /// Largest first. Null is spending without a category.
  final List<String?> shown;

  /// The small ones, as one block. Empty or at least two.
  final List<String?> folded;
  final int foldedAmount;

  /// More came back than was spent. These have no size.
  final List<String?> negative;
}

enum NoPace {
  /// Two days say nothing yet.
  tooEarly,
  nothingBefore,

  /// The month before was only logged from some day on.
  startedPartway,

  /// The month before is too short to compare with.
  longerMonth,
}

/// Everyday spending up to a day, beside the same number of days of the month
/// before. Equal days since the month began, because months mostly start on
/// payday, and never a day that is still going on.
final class Pace {
  const Pace._({
    required this.days,
    required this.amount,
    this.beforeDays,
    this.beforeAmount,
    this.reason,
  });

  factory Pace.of(
    InsightMonth now, {
    required InsightMonth before,
    required Day today,
    required Day? firstLogged,
  }) {
    final isFinished = now.period.end <= today;
    final done = isFinished
        ? now.period.length
        : today.daysSince(now.period.start);
    final length = before.period.length;
    final reason = done < 3
        ? NoPace.tooEarly
        : !before.hasSpending
        ? NoPace.nothingBefore
        : _startedPartway(before, firstLogged)
        ? NoPace.startedPartway
        : done > length + _similar
        ? NoPace.longerMonth
        : null;
    if (reason != null) {
      return Pace._(
        days: done,
        // Alone, everything so far counts, also what was logged today.
        amount: now.summary.everydayThrough(
          isFinished ? now.period.lastDay : today,
        ),
        reason: reason,
      );
    }
    // Whole months of about the same length are compared whole.
    final beforeDays = isFinished && length >= done && length - done <= _similar
        ? length
        : done < length
        ? done
        : length;
    return Pace._(
      days: done,
      amount: now.summary.everydayThrough(now.period.start.addDays(done - 1)),
      beforeDays: beforeDays,
      beforeAmount: before.summary.everydayThrough(
        before.period.start.addDays(beforeDays - 1),
      ),
    );
  }

  /// Ordinary months differ by up to three days.
  static const _similar = 3;

  /// How many days [amount] covers.
  final int days;
  final int amount;

  /// Null when there is nothing fair to compare with. See [reason].
  final int? beforeDays;
  final int? beforeAmount;
  final NoPace? reason;
}
