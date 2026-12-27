/// Plain values the money rules work on. All amounts are in minor units.
library;

import 'calendar.dart';

/// Needs or wants. Saving is never a category: it is money set aside for a
/// goal, which keeps it from being counted twice.
enum Bucket { need, want }

enum SalaryState { expected, received, late }

enum FixedStatus { open, paid, skipped }

enum EntryKind { expense, moneyBack, income }

enum GoalMoveKind { setAside, takeOut }

/// One fixed expense in one month.
final class FixedItem {
  const FixedItem({
    required this.id,
    required this.name,
    required this.planned,
    this.actual,
    this.status = FixedStatus.open,
    this.fromGoal = 0,
    this.categoryId,
    this.bucket,
    this.dueDay,
    this.dueDate,
  }) : assert(planned >= 0),
       assert(actual == null || actual >= 0),
       assert(fromGoal >= 0);

  final String id;
  final String name;
  final int planned;

  /// What was really paid. Only counts once [status] is paid.
  final int? actual;
  final FixedStatus status;

  /// The part covered by money already set aside in a goal.
  final int fromGoal;
  final String? categoryId;
  final Bucket? bucket;
  final int? dueDay;
  final Day? dueDate;

  /// The full cost, before any goal money.
  int get cost => switch (status) {
    FixedStatus.open => planned,
    FixedStatus.paid => actual ?? planned,
    FixedStatus.skipped => 0,
  };

  /// What this item takes out of the month. Goal money was already taken out
  /// when it was set aside, so it must not be taken out again.
  int get charge => cost - coveredByGoal;

  int get coveredByGoal => fromGoal < cost ? fromGoal : cost;
}

/// Money that moved outside the fixed expenses.
final class Entry {
  const Entry({
    required this.id,
    required this.kind,
    required this.amount,
    required this.day,
    this.fromGoal = 0,
    this.categoryId,
    this.bucket,
  }) : assert(amount > 0),
       assert(fromGoal >= 0 && fromGoal <= amount),
       assert(kind != EntryKind.income || fromGoal == 0);

  final String id;
  final EntryKind kind;
  final int amount;
  final Day day;

  /// For an expense, the part paid from a goal. For money back, the part that
  /// returns to the goal.
  final int fromGoal;
  final String? categoryId;
  final Bucket? bucket;

  /// Effect on everyday spending: positive for expenses, negative for money
  /// back, zero for income.
  int get spent => switch (kind) {
    EntryKind.expense => amount - fromGoal,
    EntryKind.moneyBack => fromGoal - amount,
    EntryKind.income => 0,
  };
}

/// Money set aside for a goal, or taken back out to spend.
final class GoalMove {
  const GoalMove({required this.kind, required this.amount})
    : assert(amount > 0);

  final GoalMoveKind kind;
  final int amount;

  int get charge => kind == GoalMoveKind.setAside ? amount : -amount;
}
