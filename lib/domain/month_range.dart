/// How the month may end if the rest of it goes like earlier months. It says a
/// range and never one number, because nobody can know one.
library;

import 'calendar.dart';
import 'insight_rules.dart';
import 'money.dart';

final class MonthRange {
  const MonthRange._({
    required this.low,
    required this.high,
    required this.days,
    required this.leastSpent,
    required this.mostSpent,
    required this.months,
    required this.areLatest,
    required this.goalsToCome,
  });

  /// Null when an honest range is not possible. [older] holds the
  /// [lookBack] months before [now], oldest first, and [goalAmount] is the
  /// monthly amount for goals.
  static MonthRange? of(
    InsightMonth now, {
    required List<InsightMonth> older,
    required Day today,
    required Day? firstLogged,
    int? goalAmount,
  }) {
    final summary = now.summary;
    final days = now.period.daysLeft(today);
    if (days == null ||
        days < _fewestLeft ||
        now.period.length - days < _fewestDone ||
        now.needsSetup ||
        // Late, not set or nothing: nobody knows yet what comes in.
        summary.salaryCounted == 0 ||
        summary.isOver) {
      return null;
    }

    bool isLike(InsightMonth month) =>
        (month.period.length - now.period.length).abs() <= _similar &&
        stateOf(month, today: today, firstLogged: firstLogged) ==
            MonthState.full;
    final alike = older.where(isLike).toList();
    if (alike.length < _fewestMonths) return null;
    final spent = [for (final month in alike) _spentAtEnd(month, days)]..sort();

    // What was already spent today is part of the days that are left. Without
    // this, the range would drop with every usual purchase. More money back
    // than spending is not, or a refund would only count tomorrow.
    final already = _orZero(
      summary.everyday - summary.everydayThrough(today.addDays(-1)),
    );
    int endAfter(int amount) =>
        summary.left + already - (amount > already ? amount : already);
    final low = endAfter(spent.last);
    final high = endAfter(spent.first);
    // One amount is no range. It mostly means that today alone took more than
    // the end of any earlier month, as if nothing would be spent after it.
    if (low == high) return null;
    // So wide that it says nothing, mostly because of one unusual month.
    if ((high - low) * 2 > summary.moneyIn) return null;

    return MonthRange._(
      low: _down(low, 2),
      high: _up(high, 2),
      days: days,
      leastSpent: _down(spent.first, 3),
      mostSpent: _up(spent.last, 3),
      months: alike.length,
      areLatest: older.reversed.take(alike.length).every(isLike),
      goalsToCome: _orZero((goalAmount ?? 0) - _orZero(summary.goals)),
    );
  }

  static const lookBack = 6;
  static const _fewestMonths = 3;
  static const _fewestDone = 3;
  static const _fewestLeft = 2;

  /// Ordinary months differ by up to three days.
  static const _similar = 3;

  /// What would be left at the end, rounded away from each other. Below zero
  /// is that much over. Open bills are already taken off.
  final int low;
  final int high;

  /// Days left, with today.
  final int days;

  /// Spent in as many last days of the earlier months, rounded like the range
  /// but finer.
  final int leastSpent;
  final int mostSpent;

  /// How many earlier months this comes from.
  final int months;

  /// Whether those are the latest months, with none left out in between.
  final bool areLatest;

  /// Planned for goals and not set aside yet, so not taken off here.
  final int goalsToCome;
}

/// What the last [days] days of a month took. Missing money has no date, so
/// every day gets an equal part of it.
int _spentAtEnd(InsightMonth month, int days) {
  final InsightMonth(:summary, :period) = month;
  final before = period.end.addDays(-days - 1);
  return _orZero(
    summary.everyday -
        summary.everydayThrough(before) +
        summary.untracked * days ~/ period.length,
  );
}

int _orZero(int amount) => amount < 0 ? 0 : amount;

/// Keeps the first [digits] digits. Always towards less, also below zero.
int _down(int amount, int digits) {
  var step = 1;
  while (amount.abs() ~/ step >= pow10(digits)) {
    step *= 10;
  }
  return amount - amount % step;
}

int _up(int amount, int digits) => -_down(-amount, digits);
