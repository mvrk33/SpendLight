/// Finds what the user buys again and again.
library;

import 'dart:math';

import 'calendar.dart';
import 'spending_history.dart';

final class UsualExpense {
  const UsualExpense({
    required this.key,
    required this.label,
    required this.categoryId,
    required this.amount,
    required this.days,
  });

  /// Tells it apart, also after a restart.
  final String key;

  /// The note. Empty when it is only known by its category.
  final String label;
  final String? categoryId;

  /// Null when it differs too much to fill in.
  final int? amount;

  /// On how many of the last [lookBack] days it was added.
  final int days;

  static const lookBack = 60;
}

const _most = 4;
const _enoughDays = 4;
const _freshFor = 21;
const _near = 90;

/// The things to offer for [day], the likeliest first. [offered] holds the
/// categories that may be suggested, [minute] is the time of day now, and
/// [isHidden] tells which keys were turned down.
List<UsualExpense> usualExpenses(
  SpendingHistory history, {
  required Day today,
  required Day day,
  required int minute,
  required Set<String> offered,
  bool Function(String key)? isHidden,
}) {
  final groups = <String, List<PastExpense>>{};
  for (final expense in history.newestFirst) {
    final age = today.daysSince(expense.day);
    if (age < 0 || age >= UsualExpense.lookBack) continue;
    // One tap could not split it again.
    if (expense.isSplit) continue;
    if (expense.fromGoal > 0 || expense.hasMoneyBack) continue;
    // Added from here, it would not lower the loan.
    if (expense.isForLoan) continue;
    final key = expense.key.isNotEmpty
        ? 'n:${expense.key}'
        : 'c:${expense.categoryId}:${expense.amount}';
    (groups[key] ??= []).add(expense);
  }

  final found = <({UsualExpense usual, int score, PastExpense latest})>[];
  for (final MapEntry(:key, value: group) in groups.entries) {
    final latest = group.first;
    // The latest one decides, so that one correction counts at once.
    if (!offered.contains(latest.categoryId)) continue;
    if (isHidden?.call(key) ?? false) continue;
    final perDay = <Day, int>{};
    for (final expense in group) {
      perDay[expense.day] = (perDay[expense.day] ?? 0) + 1;
    }
    if (perDay.length < _enoughDays) continue;
    if (today.daysSince(latest.day) > _freshFor) continue;
    // As often as usual already.
    final often = perDay.values.toList()..sort();
    if ((perDay[day] ?? 0) >= often[often.length ~/ 2]) continue;

    var score = 0;
    for (final expense in group) {
      score++;
      if (_isWeekend(expense.day) == _isWeekend(day)) score++;
      final at = expense.minuteOfDay;
      if (at != null && day == today && _minutesApart(at, minute) <= _near) {
        score += 2;
      }
    }
    found.add((
      usual: UsualExpense(
        key: key,
        label: latest.key.isEmpty ? '' : usualSpelling(group),
        categoryId: latest.categoryId,
        amount: _usualAmount(group),
        days: perDay.length,
      ),
      score: score,
      latest: latest,
    ));
  }
  found.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0
        ? byScore
        : history.newestFirst.indexOf(a.latest) -
              history.newestFirst.indexOf(b.latest);
  });
  return [for (final item in found.take(_most)) item.usual];
}

/// The amount most of the latest five had. It has to be one of the latest two
/// as well, or a price that went up would be saved at the old one.
int? _usualAmount(List<PastExpense> newestFirst) {
  final latest = [for (final expense in newestFirst.take(5)) expense.amount];
  for (final amount in latest.take(2)) {
    if (latest.where((a) => a == amount).length >= 3) return amount;
  }
  return null;
}

bool _isWeekend(Day day) => day.weekday >= DateTime.saturday;

int _minutesApart(int a, int b) {
  final apart = (a - b).abs();
  return min(apart, 24 * 60 - apart);
}
