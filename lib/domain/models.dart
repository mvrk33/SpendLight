/// Plain values the money rules work on. All amounts are in minor units.
library;

import 'calendar.dart';

/// Needs or wants. Saving is never a category: it is money set aside for a
/// goal, which keeps it from being counted twice.
enum Bucket { need, want }

enum SalaryState { expected, received, late }

/// What a bill needs from the user.
enum BillReminder {
  toPay,

  /// The bank or UPI AutoPay takes it. Only the balance has to be there.
  automatic,
  off,
}

/// What a bill is counted in. See `BillRhythm`.
enum BillRepeat { month, week }

enum FixedStatus { open, paid, skipped }

/// What a line in a list of everything that happened is about.
enum LogKind {
  expense,
  moneyBack,
  income,
  bill,
  setAside,
  takeOut,

  // As in [DebtMoveKind].
  lent,
  gotBack,
  borrowed,
  paidBack,
}

enum EntryKind { expense, moneyBack, income }

enum GoalMoveKind { setAside, takeOut }

enum GoalType { need, want, gift, trip, emergency, yearly }

enum GoalState { active, paused, done }

/// [gotBack] is money that was lent, [paidBack] money that was borrowed.
enum DebtMoveKind { lent, gotBack, borrowed, paidBack }

enum OccasionKind { festival, wedding, party, trip, other }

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
    this.paidAt,
    this.seriesId,
    this.memberId,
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

  /// When it was marked as paid, in UTC milliseconds.
  final int? paidAt;

  /// Whom it is for. Null for everyone.
  final String? memberId;

  /// The same for the same bill in every month.
  final String? seriesId;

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
    this.recordedAt = 0,
    this.memberId,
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

  /// When it was first saved, in UTC milliseconds.
  final int recordedAt;

  /// Whom it was for. Null for everyone.
  final String? memberId;

  /// Effect on everyday spending: positive for expenses, negative for money
  /// back, zero for income.
  int get spent => switch (kind) {
    EntryKind.expense => amount - fromGoal,
    EntryKind.moneyBack => fromGoal - amount,
    EntryKind.income => 0,
  };
}

/// What the user really had at one moment, apart from savings.
final class BalanceCheck {
  const BalanceCheck({
    required this.inHand,
    required this.day,
    required this.at,
  });

  final int inHand;
  final Day day;

  /// In UTC milliseconds.
  final int at;
}

/// Money set aside for a goal, or taken back out to spend.
final class GoalMove {
  const GoalMove({
    required this.kind,
    required this.amount,
    this.day,
    this.recordedAt = 0,
  }) : assert(amount > 0);

  final GoalMoveKind kind;
  final int amount;

  /// Null for a move that is only being planned.
  final Day? day;

  /// When it was saved, in UTC milliseconds.
  final int recordedAt;

  int get charge => kind == GoalMoveKind.setAside ? amount : -amount;
}

/// Money lent to someone or borrowed from them, or its return. It is neither
/// spending nor income, because it comes back or has to be given back.
final class DebtMove {
  const DebtMove({
    required this.kind,
    required this.amount,
    required this.day,
    this.recordedAt = 0,
  }) : assert(amount > 0);

  final DebtMoveKind kind;
  final int amount;
  final Day day;

  /// When it was first saved, in UTC milliseconds.
  final int recordedAt;

  /// What it takes out of the month. Below zero when it brings money in.
  int get charge => switch (kind) {
    DebtMoveKind.lent || DebtMoveKind.paidBack => amount,
    DebtMoveKind.gotBack || DebtMoveKind.borrowed => -amount,
  };
}

/// More would be taken out of a goal than is in it.
final class NotEnoughInGoalException implements Exception {
  const NotEnoughInGoalException();
}
