/// Answers "can I buy this?" while the price is being typed.
library;

import 'calendar.dart';
import 'models.dart';
import 'month_rules.dart';

enum Leaves {
  enough,

  /// It costs more than the month has left.
  tooMuch,

  /// A goal pays all of it, and nothing was lent with it, so nothing leaves the
  /// month.
  goalPays,
}

/// What the month would have left after one more expense.
final class WhatItLeaves {
  const WhatItLeaves._({required this.kind, required this.left, this.perDay});

  /// Compares the month as it is with the month [after] it holds [expense] too.
  /// Null when there is nothing certain to say.
  static WhatItLeaves? of({
    required MonthInput before,
    required MonthInput after,
    required Entry expense,
    required Day today,
  }) {
    final daysLeft = before.period.daysLeft(today);
    if (daysLeft == null ||
        !before.period.contains(expense.day) ||
        expense.day > today) {
      return null;
    }
    if (before.salary == null || before.salaryState == SalaryState.late) {
      return null;
    }
    if (mayBeMissing(before, expense.day)) return null;
    // The month already says that it is over.
    if (MonthSummary.of(before, today: today).isOver) return null;

    final MonthSummary(:left, :lent) = MonthSummary.of(after, today: today);
    final isShared = lent != MonthSummary.of(before, today: today).lent;
    // The daily figure of the month includes today. This one starts tomorrow,
    // because today's money is what is being spent.
    final perDay = daysLeft > 1 && left > 0 ? left ~/ (daysLeft - 1) : 0;
    return WhatItLeaves._(
      kind: expense.spent == 0 && !isShared
          ? Leaves.goalPays
          : left < 0
          ? Leaves.tooMuch
          : Leaves.enough,
      left: left,
      perDay: perDay > 0 ? perDay : null,
    );
  }

  final Leaves kind;

  /// Below zero when it is too much.
  final int left;

  /// For each day from tomorrow on. Null on the last day, and when there is
  /// nothing to divide.
  final int? perDay;

  /// How much more it costs than there is.
  int get over => left < 0 ? -left : 0;
}

/// Whether a purchase on [day] could be part of what the balance check of that
/// day found missing. Only the user knows, and the answer changes what is left.
bool mayBeMissing(MonthInput month, Day day) {
  final check = month.check;
  return check != null &&
      check.day == day &&
      MonthSummary.of(month, today: day).untracked > 0;
}

/// The same for money that came in, and what the check found too much.
bool mayBeExtra(MonthInput month, Day day) {
  final check = month.check;
  return check != null &&
      check.day == day &&
      MonthSummary.of(month, today: day).balanceAdjustment > 0;
}
