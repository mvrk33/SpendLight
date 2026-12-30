/// Past expenses, arranged so that suggestions can look things up without
/// asking the database on every key.
library;

import 'calendar.dart';
import 'note_key.dart';

final class PastExpense {
  PastExpense({
    required this.id,
    required this.monthId,
    required this.day,
    required this.amount,
    required this.note,
    required this.categoryId,
    this.minuteOfDay,
    this.fromGoal = 0,
    this.hasMoneyBack = false,
    this.isForOccasion = false,
    this.isForLoan = false,
    this.isSplit = false,
    this.memberId,
    String? key,
  }) : key = key ?? noteKey(note);

  final String id;
  final String monthId;
  final Day day;
  final int amount;
  final String note;

  /// See [noteKey].
  final String key;
  final String? categoryId;

  /// When it was entered, if that says something about when it happened.
  final int? minuteOfDay;
  final int fromGoal;
  final bool hasMoneyBack;

  /// Part of a festival, a wedding or the like, so it is no bill.
  final bool isForOccasion;

  /// Paid on top of the EMI of a loan, so it is never the EMI itself.
  final bool isForLoan;

  /// Then [amount] is only the user's own share of a bill, and the shares of
  /// others belong to it.
  final bool isSplit;

  /// Whom it was for. Null for everyone.
  final String? memberId;
}

final class SpendingHistory {
  /// [newestFirst] holds every expense since [coversFrom].
  SpendingHistory(this.newestFirst, {required this.coversFrom}) {
    for (final expense in newestFirst) {
      if (expense.key.isNotEmpty) {
        (_byKey[expense.key] ??= []).add(expense);
      }
      (_byDayAndAmount[(expense.day, expense.amount)] ??= []).add(expense);
    }
  }

  static final empty = SpendingHistory(const [], coversFrom: null);

  final List<PastExpense> newestFirst;

  /// The first day of which nothing is missing. Null when there is nothing.
  /// A rule that needs to look further back says nothing.
  final Day? coversFrom;

  final _byKey = <String, List<PastExpense>>{};
  final _byDayAndAmount = <(Day, int), List<PastExpense>>{};

  Iterable<String> get keys => _byKey.keys;

  /// Newest first.
  List<PastExpense> withKey(String key) => _byKey[key] ?? const [];

  List<PastExpense> on(Day day, int amount) =>
      _byDayAndAmount[(day, amount)] ?? const [];

  /// How the user mostly writes it these days.
  String labelOf(String key) => usualSpelling(withKey(key));
}

/// The spelling used most in the latest five. The latest one settles a draw.
String usualSpelling(List<PastExpense> newestFirst) {
  final counts = <String, int>{};
  for (final expense in newestFirst.take(5)) {
    final note = expense.note.trim();
    counts[note] = (counts[note] ?? 0) + 1;
  }
  var best = '';
  var most = 0;
  // In the order they were first seen, so newest first.
  for (final MapEntry(:key, :value) in counts.entries) {
    if (value > most) (best, most) = (key, value);
  }
  return best;
}
