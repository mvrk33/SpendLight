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
      'goal' => GoalWish(name: name, day: day),
      'expense' => ExpenseWish(name),
      'open' => _toOpen(asked['id'] ?? ''),
      _ => null,
    };
  }

  static LinkWish? _toOpen(String shared) {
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
  const GoalWish({required this.name, this.day});

  final String name;
  final Day? day;

  @override
  bool isSameAs(LinkWish other) =>
      other is GoalWish && other.name == name && other.day == day;
}

final class ExpenseWish extends LinkWish {
  const ExpenseWish(this.name);

  final String name;

  @override
  bool isSameAs(LinkWish other) => other is ExpenseWish && other.name == name;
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

/// The next open payment of each bill, from [today] on.
///
/// [bills] are those that are saved or expected before [end]. Bills that come
/// less often are looked for after that in [sources].
List<LinkDate> nextBills({
  required Iterable<ReminderBill> bills,
  required Iterable<CopySource> sources,
  required Day today,
  required Day end,
}) {
  final next = <String, LinkDate>{};
  void add(String id, String name, Day? due, int planned) {
    if (due == null || due < today) return;
    final now = next[id];
    if (now != null && now.day <= due) return;
    next[id] = (
      kind: LinkKind.bill,
      id: id,
      name: name,
      day: due,
      // Nobody has said yet how much it will be.
      amount: planned == 0 ? null : planned,
    );
  }

  for (final bill in bills) {
    if (bill.isOpen) add(bill.seriesId, bill.name, bill.dueDate, bill.planned);
  }
  for (final source in sources) {
    if (next.containsKey(source.seriesId)) continue;
    add(source.seriesId, source.name, source.nextFrom(end), source.planned);
  }
  return next.values.toList();
}

/// Everything that is kept for Event Counter outside the encrypted data.
///
/// [write] puts an amount into words. Without it there is not a single amount in
/// here, and nothing that one could be worked out from.
Map<String, Object?> linkFile({
  required Iterable<LinkDate> dates,
  required Iterable<LinkBudget> budgets,
  required Day today,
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
};
