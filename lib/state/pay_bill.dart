import 'package:flutter/widgets.dart';

import '../data/db/app_database.dart';
import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';
import '../ui/dates.dart';
import '../ui/paid_question.dart';

/// `go` is false when a question was closed without an answer. `at` is null
/// when it happened just now.
typedef Moment = ({bool go, int? at});

const Moment _now = (go: true, at: null);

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

/// When [item] was paid, asking only when the answer changes a number.
Future<Moment> whenPaid(
  BuildContext context,
  MonthData data,
  FixedItemRow item,
  Day today,
) async {
  final check = _checkThatMatters(data, today, isIncome: false);
  if (check == null) return _now;
  final texts = Texts.of(context);
  final before = await askBeforeCheck(
    context,
    title: texts.paidWhenTitle(item.name),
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
  final check = _checkThatMatters(data, today, isIncome: true);
  if (check == null) return _now;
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
Future<Moment> whenSpent(BuildContext context, MonthData data, Day day) async {
  final check = data.check;
  if (check == null ||
      check.day != day ||
      data.summary(check.day).untracked == 0) {
    return _now;
  }
  final texts = Texts.of(context);
  final before = await askBeforeCheck(
    context,
    title: texts.spentWhenTitle,
    body: texts.spentWhenBody,
    before: texts.spentBefore,
    after: texts.spentAfter,
  );
  return (go: before != null, at: before ?? false ? check.checkedAt : null);
}
