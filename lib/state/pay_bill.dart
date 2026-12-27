import 'package:flutter/widgets.dart';

import '../data/db/app_database.dart';
import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../ui/paid_question.dart';

/// When [item] was paid, in UTC milliseconds, asking only when the answer
/// changes a number. `go` is false when the question was closed.
Future<({bool go, int? paidAt})> whenPaid(
  BuildContext context,
  MonthData data,
  FixedItemRow item,
  Day today,
) async {
  final check = data.check;
  final dueDate = item.dueDate;
  if (check == null ||
      data.summary(today).untracked == 0 ||
      (dueDate != null && dueDate > check.day)) {
    return (go: true, paidAt: null);
  }
  final before = await askPaidBeforeCheck(
    context,
    name: item.name,
    checkDay: check.day,
  );
  return (go: before != null, paidAt: before ?? false ? check.checkedAt : null);
}
