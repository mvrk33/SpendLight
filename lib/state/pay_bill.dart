import 'package:flutter/widgets.dart';

import '../data/db/app_database.dart';
import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../domain/models.dart';
import '../domain/what_it_leaves.dart';
import '../l10n/app_localizations.dart';
import '../ui/dates.dart';
import '../ui/debt_words.dart';
import '../ui/paid_question.dart';

/// `go` is false when a question was closed without an answer. `at` is null
/// when it happened just now.
typedef Moment = ({bool go, int? at});

const Moment _now = (go: true, at: null);
const Moment _closed = (go: false, at: null);

/// The check whose result depends on when something happened. Without missing
/// or extra money there is nothing it could explain.
BalanceCheckRow? _checkThatMatters(
  MonthData data,
  Day today, {
  required bool isIncome,
}) {
  final summary = data.summary(today);
  final gap = isIncome ? summary.balanceAdjustment : summary.untracked;
  return data.nextCheck ?? (gap > 0 ? data.check : null);
}

/// Shortly before a month its first bills are paid, and its salary can come.
const _early = 7;

/// The last check of the month before, when what it found missing or too much
/// can be [amount], which belongs to the month of [data].
BalanceCheckRow? _checkBefore(
  MonthData data,
  Day today, {
  required int amount,
  required bool isIncome,
}) {
  final before = data.monthBefore;
  final check = before?.check;
  if (before == null ||
      check == null ||
      amount <= 0 ||
      today.daysSince(check.day) > _early) {
    return null;
  }
  final summary = before.summary(today);
  // Something that was not logged can hide a part of a salary.
  final isLikely = isIncome
      ? summary.balanceAdjustment * 2 >= amount
      : summary.untracked >= amount;
  return isLikely ? check : null;
}

/// Asks about one check after the other, the older one first. What was before
/// that one was before the other as well.
Future<Moment> _askInOrder(
  List<BalanceCheckRow?> checks,
  Future<Moment> Function(BalanceCheckRow check) ask,
) async {
  for (final check in checks.nonNulls) {
    final when = await ask(check);
    if (!when.go || when.at != null) return when;
  }
  return _now;
}

/// Whether [whenPaid] has to ask.
bool isPaidAsked(MonthData data, FixedItemRow item, Day today) =>
    _checkBefore(data, today, amount: item.planned, isIncome: false) != null ||
    _checkThatMatters(data, today, isIncome: false) != null;

/// When [item] was paid, asking only when the answer changes a number.
Future<Moment> whenPaid(
  BuildContext context,
  MonthData data,
  FixedItemRow item,
  Day today,
) async {
  return _askInOrder(
    [
      _checkBefore(data, today, amount: item.planned, isIncome: false),
      _checkThatMatters(data, today, isIncome: false),
    ],
    (check) async {
      if (!context.mounted) return _closed;
      return _whenPaid(context, item.name, check);
    },
  );
}

/// The same while the month of [data] is checked again. Its last check no longer
/// matters then, but the one of the month before does.
Future<Moment> whenPaidWithCheck(
  BuildContext context,
  MonthData data,
  FixedItemRow item,
  Day today,
) async {
  final check = _checkBefore(
    data,
    today,
    amount: item.planned,
    isIncome: false,
  );
  return check == null ? _now : _whenPaid(context, item.name, check);
}

/// The same for the EMI of a bill that is only being made, which was due on
/// [day].
Future<Moment> whenEmiPaid(
  BuildContext context,
  MonthData data,
  String name,
  Day day,
) async {
  final check = data.check;
  return check == null || !mayBeMissing(data.input(), day)
      ? _now
      : _whenPaid(context, name, check);
}

Future<Moment> _whenPaid(
  BuildContext context,
  String name,
  BalanceCheckRow check,
) async {
  final texts = Texts.of(context);
  final before = await askBeforeCheck(
    context,
    title: texts.paidWhenTitle(name),
    body: texts.paidWhenBody(shortDate(context, check.day)),
    before: texts.paidBefore,
    after: texts.paidAfter,
  );
  return (go: before != null, at: before ?? false ? check.checkedAt : null);
}

/// When the salary arrived, asking only when the answer changes a number.
Future<Moment> whenArrived(
  BuildContext context,
  MonthData data,
  Day today,
) async {
  return _askInOrder(
    [
      _checkBefore(data, today, amount: data.salary ?? 0, isIncome: true),
      _checkThatMatters(data, today, isIncome: true),
    ],
    (check) async {
      if (!context.mounted) return _closed;
      return _whenArrived(context, check);
    },
  );
}

/// Whether a salary that becomes [amount] can be a raise that came after a check,
/// which saw the salary as it was.
bool isRaiseAsked(MonthData data, int amount) {
  final check = data.check;
  final before = data.salary ?? 0;
  return check != null &&
      before > 0 &&
      amount > before &&
      data.salaryState == SalaryState.received &&
      (data.salaryReceivedAt ?? 0) <= check.checkedAt;
}

/// When that part of it came.
Future<Moment> whenRaised(BuildContext context, MonthData data) =>
    _whenArrived(context, data.check!);

/// The same while the month of [data] is checked again.
Future<Moment> whenArrivedWithCheck(
  BuildContext context,
  MonthData data,
  Day today,
) async {
  final check = _checkBefore(
    data,
    today,
    amount: data.salary ?? 0,
    isIncome: true,
  );
  return check == null ? _now : _whenArrived(context, check);
}

Future<Moment> _whenArrived(BuildContext context, BalanceCheckRow check) async {
  final texts = Texts.of(context);
  final before = await askBeforeCheck(
    context,
    title: texts.salaryWhenTitle,
    body: texts.salaryWhenBody(shortDate(context, check.day)),
    before: texts.arrivedBefore,
    after: texts.arrivedAfter,
  );
  return (go: before != null, at: before ?? false ? check.checkedAt : null);
}

/// Whether a purchase from the day of a check was part of what was missing.
Future<Moment> whenSpent(BuildContext context, MonthData data, Day day) =>
    _whenOnThatDay(
      context,
      data,
      isAsked: mayBeMissing(data.input(), day),
      title: Texts.of(context).spentWhenTitle,
      body: Texts.of(context).spentWhenBody,
    );

/// Whether money that came on the day of a check was part of what was too much.
Future<Moment> whenCame(BuildContext context, MonthData data, Day day) =>
    _whenOnThatDay(
      context,
      data,
      isAsked: mayBeExtra(data.input(), day),
      title: Texts.of(context).cameWhenTitle,
      body: Texts.of(context).cameWhenBody,
    );

/// Whether [whenMoved] has to ask.
bool isMoveAsked(MonthData data, Day day, DebtMoveKind kind) => isIncoming(kind)
    ? mayBeExtra(data.input(), day)
    : mayBeMissing(data.input(), day);

/// The same for money between the user and somebody else, which is neither
/// spending nor income.
Future<Moment> whenMoved(
  BuildContext context,
  MonthData data,
  Day day,
  DebtMoveKind kind,
) => isIncoming(kind)
    ? whenCame(context, data, day)
    : _whenOnThatDay(
        context,
        data,
        isAsked: mayBeMissing(data.input(), day),
        title: Texts.of(context).gaveWhenTitle,
        body: Texts.of(context).spentWhenBody,
      );

/// The same for money that goes into a goal or comes out of one. With [carryIn]
/// the leftover of the month before is brought over together with it.
Future<Moment> whenGoalMoved(
  BuildContext context,
  MonthData data,
  Day day,
  GoalMoveKind kind, {
  int? carryIn,
}) {
  final texts = Texts.of(context);
  final month = data.input(carryIn: carryIn);
  final isTaken = kind == GoalMoveKind.takeOut;
  return _whenOnThatDay(
    context,
    data,
    isAsked: isTaken ? mayBeExtra(month, day) : mayBeMissing(month, day),
    title: texts.movedWhenTitle,
    body: isTaken ? texts.cameWhenBody : texts.spentWhenBody,
  );
}

Future<Moment> _whenOnThatDay(
  BuildContext context,
  MonthData data, {
  required bool isAsked,
  required String title,
  required String body,
}) async {
  final check = data.check;
  if (check == null || !isAsked) return _now;
  final texts = Texts.of(context);
  final before = await askBeforeCheck(
    context,
    title: title,
    body: body,
    before: texts.spentBefore,
    after: texts.spentAfter,
  );
  return (go: before != null, at: before ?? false ? check.checkedAt : null);
}
