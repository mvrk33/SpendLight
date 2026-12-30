/// What Spendlight and Event Counter, an app for dates of the same maker, tell
/// each other. Event Counter always asks. What it asks for only fills in a form,
/// and it learns only what the user has chosen to share.
library;

import 'calendar.dart';
import 'copy_plan.dart';
import 'models.dart';
import 'reminder_plan.dart';

/// What the user shares with Event Counter. Nothing to begin with.
final class LinkSharing {
  const LinkSharing({this.dates = false, bool amounts = false})
    // Amounts without the dates they belong to make no sense.
    : amounts = dates && amounts;

  /// Reads what [toStored] wrote. Only a clear yes is one.
  factory LinkSharing.fromStored(Object? stored) => stored is Map
      ? LinkSharing(
          dates: stored['dates'] == true,
          amounts: stored['amounts'] == true,
        )
      : const LinkSharing();

  final bool dates;
  final bool amounts;

  Map<String, Object?> toStored() => {'dates': dates, 'amounts': amounts};

  /// Whether the user was asked before, whatever the answer was.
  static bool isAnswer(Object? stored) => stored is Map;

  @override
  bool operator ==(Object other) =>
      other is LinkSharing && other.dates == dates && other.amounts == amounts;

  @override
  int get hashCode => Object.hash(dates, amounts);
}

/// The occasion that was planned for each event, by the ID of the event. What is
/// damaged is left out.
Map<String, String> eventLinksFrom(Object? stored) => {
  if (stored is Map)
    for (final MapEntry(:key, :value) in stored.entries)
      if (key is String && value is String) key: value,
};

// What Event Counter asks for

/// Something to open after the PIN. It comes from another app, so whatever does
/// not fit is left out.
sealed class LinkWish {
  const LinkWish();

  static LinkWish? from(Map<String, String> asked) {
    final name = asked['name'] ?? '';
    final day = Day.tryParse(asked['day'] ?? '');
    final eventId = asked['eventId'] ?? '';
    return switch (asked['what']) {
      'occasion' => OccasionWish(
        name: name,
        day: day,
        kind: OccasionKind.values.asNameMap()[asked['kind']],
        eventId: eventId.isEmpty ? null : eventId,
      ),
      'goal' => GoalWish(
        name: name,
        day: day,
        eventId: eventId.isEmpty ? null : eventId,
      ),
      'expense' => ExpenseWish(name, eventId: eventId.isEmpty ? null : eventId),
      'open' => _toOpen(asked['id'] ?? ''),
      _ => null,
    };
  }

  static LinkWish? _toOpen(String shared) {
    if (shared == 'sharing') return const SharingWish();
    final split = shared.indexOf(':');
    if (split < 0) return null;
    final kind = LinkKind.values.asNameMap()[shared.substring(0, split)];
    return kind == null ? null : OpenWish(kind, shared.substring(split + 1));
  }

  /// Whether a form that is open for this one does for [other] as well.
  bool isSameAs(LinkWish other);
}

final class OccasionWish extends LinkWish {
  const OccasionWish({required this.name, this.day, this.kind, this.eventId});

  final String name;
  final Day? day;
  final OccasionKind? kind;

  /// The event in the other app that the occasion will belong to.
  final String? eventId;

  @override
  bool isSameAs(LinkWish other) =>
      other is OccasionWish && other.eventId == eventId && other.name == name;
}

final class GoalWish extends LinkWish {
  const GoalWish({required this.name, this.day, this.eventId});

  final String name;
  final Day? day;

  /// The event in the other app that the money is for.
  final String? eventId;

  @override
  bool isSameAs(LinkWish other) =>
      other is GoalWish &&
      other.name == name &&
      other.day == day &&
      other.eventId == eventId;
}

final class ExpenseWish extends LinkWish {
  const ExpenseWish(this.name, {this.eventId});

  final String name;

  /// The event it was spent on, whose budget it then counts in.
  final String? eventId;

  @override
  bool isSameAs(LinkWish other) =>
      other is ExpenseWish && other.name == name && other.eventId == eventId;
}

/// The page that says what Event Counter may see.
final class SharingWish extends LinkWish {
  const SharingWish();

  @override
  bool isSameAs(LinkWish other) => other is SharingWish;
}

final class OpenWish extends LinkWish {
  const OpenWish(this.kind, this.id);

  final LinkKind kind;

  /// Of a series for a bill.
  final String id;

  @override
  bool isSameAs(LinkWish other) =>
      other is OpenWish && other.kind == kind && other.id == id;
}

// What Event Counter may see

/// The names are part of what is shared: "bill:" and the ID of its series.
enum LinkKind { bill, loan, goal, occasion }

/// A day on which something is due, ends or should be ready.
typedef LinkDate = ({
  LinkKind kind,
  String id,
  String name,
  Day day,
  int? amount,
});

/// What was spent on an occasion that belongs to an event.
typedef LinkBudget = ({
  String id,
  String eventId,
  String name,
  int? budget,
  int spent,
});

/// What is saved for an event, such as a gift.
typedef LinkGoal = ({
  String id,
  String eventId,
  String name,
  int target,
  int saved,

  /// What is still to be put aside this month.
  int now,
  bool isDone,
});

/// How far ahead the days of a bill are kept, so that the next one is known also
/// when Spendlight is not opened for a while.
const _daysAhead = 92;

/// A bill that seldom comes has at least this many.
const _leastDays = 2;

/// The next open payments of each bill, from [today] on. Event Counter only ever
/// gets the first that has not passed.
///
/// [bills] are those that are saved or expected before [end]. What comes after
/// that is worked out from [sources]. [settled] holds the days of each bill that
/// were paid or skipped already, which can be a year ahead.
List<LinkDate> nextBills({
  required Iterable<ReminderBill> bills,
  required Iterable<CopySource> sources,
  required Map<String, Set<Day>> settled,
  required Day today,
  required Day end,
}) {
  final next = <String, Map<Day, LinkDate>>{};
  void add(String id, String name, Day due, int planned) =>
      (next[id] ??= {})[due] ??= (
        kind: LinkKind.bill,
        id: id,
        name: name,
        day: due,
        // Nobody has said yet how much it will be.
        amount: planned == 0 ? null : planned,
      );

  for (final bill in bills) {
    final due = bill.dueDate;
    if (!bill.isOpen || due == null || due < today) continue;
    add(bill.seriesId, bill.name, due, bill.planned);
  }
  final seen = <String>{};
  for (final source in sources) {
    if (!seen.add(source.seriesId)) continue;
    var due = source.nextFrom(end);
    while (due != null &&
        (due <= today.addDays(_daysAhead) ||
            (next[source.seriesId]?.length ?? 0) < _leastDays)) {
      if (!(settled[source.seriesId]?.contains(due) ?? false)) {
        add(source.seriesId, source.name, due, source.planned);
      }
      due = source.nextFrom(due.addDays(1));
    }
  }
  return [for (final days in next.values) ...days.values];
}

/// Everything that is kept for Event Counter outside the encrypted data. A bill
/// has a row for each of its next days, the first one first.
///
/// [write] puts an amount into words. Without it there is not a single amount in
/// here, and nothing that one could be worked out from.
Map<String, Object?> linkFile({
  required Iterable<LinkDate> dates,
  required Iterable<LinkBudget> budgets,
  required Day today,
  Iterable<LinkGoal> goals = const [],
  String Function(int amount)? write,
}) => {
  'version': 1,
  'amounts': write != null,
  'dates': [
    for (final date in [...dates]..sort((a, b) => a.day.compareTo(b.day)))
      if (date.day >= today)
        {
          'id': '${date.kind.name}:${date.id}',
          'kind': date.kind.name,
          'name': date.name,
          'day': '${date.day}',
          if (date.amount case final amount? when write != null)
            'amount': write(amount),
        },
  ],
  'budgets': [
    for (final budget in budgets)
      {
        'id': '${LinkKind.occasion.name}:${budget.id}',
        'eventId': budget.eventId,
        'name': budget.name,
        if (write != null) ...{
          if (budget.budget case final planned?) 'planned': write(planned),
          'spent': write(budget.spent),
          // Rounded down, or a budget would look used up before it is.
          if (budget.budget case final planned? when planned > 0)
            'part': budget.spent * 100 ~/ planned / 100,
        },
      },
  ],
  'goals': [
    for (final goal in goals)
      {
        'id': '${LinkKind.goal.name}:${goal.id}',
        'eventId': goal.eventId,
        'name': goal.name,
        if (goal.isDone) 'done': true,
        if (write != null) ...{
          'planned': write(goal.target),
          'saved': write(goal.saved),
          if (goal.now > 0 && !goal.isDone) 'now': write(goal.now),
          if (goal.target > 0) 'part': goal.saved * 100 ~/ goal.target / 100,
        },
      },
  ],
};
