/// Money between the user and people they know: who owes whom, and how a bill
/// is shared.
library;

import 'models.dart';

/// What is open with somebody: above zero they owe the user, below zero the
/// user owes them. It counts everything, also what was owed from before.
int balanceOf(Iterable<DebtMove> moves) =>
    moves.fold(0, (sum, move) => sum + move.charge);

/// What is open with everybody. The two are never taken off each other: what one
/// person owes pays nothing back to another.
final class DebtTotals {
  const DebtTotals._({
    required this.toGetBack,
    required this.toPayBack,
    required this.count,
  });

  factory DebtTotals.of(Iterable<int> balances) {
    var toGetBack = 0;
    var toPayBack = 0;
    var count = 0;
    for (final balance in balances) {
      if (balance == 0) continue;
      count++;
      balance > 0 ? toGetBack += balance : toPayBack -= balance;
    }
    return DebtTotals._(
      toGetBack: toGetBack,
      toPayBack: toPayBack,
      count: count,
    );
  }

  final int toGetBack;
  final int toPayBack;

  /// With how many people something is open.
  final int count;

  bool get isOpen => count > 0;
}

/// What closes a [balance] at once. Null when nothing is open.
({DebtMoveKind kind, int amount})? settling(int balance) => switch (balance) {
  0 => null,
  > 0 => (kind: DebtMoveKind.gotBack, amount: balance),
  _ => (kind: DebtMoveKind.paidBack, amount: -balance),
};

/// What the open [balance] is for, in the words of the user. Null unless one
/// single thing explains all of it. [newestFirst] holds what happened, each with
/// its note.
String? reasonFor(
  int balance,
  Iterable<({DebtMove move, String note})> newestFirst,
) {
  final latest = newestFirst.firstOrNull;
  if (latest == null || balance == 0 || latest.move.charge != balance) {
    return null;
  }
  final note = latest.note.trim();
  return note.isEmpty ? null : note;
}

final _spaces = RegExp(r'\s+');

/// How a name is kept.
String tidyName(String name) => name.trim().replaceAll(_spaces, ' ');

/// Names with the same key are the same person: "ravi " is "Ravi".
String nameKey(String name) => tidyName(name).toLowerCase();

/// [amount] in [parts] that differ by one paisa at most and add up to it again.
/// The first ones are the larger ones.
List<int> splitEqually(int amount, int parts) {
  assert(amount >= 0 && parts > 0);
  final each = amount ~/ parts;
  final rest = amount % parts;
  return [for (var i = 0; i < parts; i++) i < rest ? each + 1 : each];
}

/// What one person owes, or is owed, because of a shared bill.
typedef OwedPart = ({String name, DebtMoveKind kind, int amount});

/// A bill as it will be saved.
final class SplitParts {
  const SplitParts({required this.own, required this.owed});

  /// The share of the user. Only this is spending.
  final int own;
  final List<OwedPart> owed;

  /// What the shares of others take out of the month. Below zero when somebody
  /// else paid.
  int get lent => owed.fold(
    0,
    (sum, part) =>
        sum + (part.kind == DebtMoveKind.borrowed ? -part.amount : part.amount),
  );

  /// The amount that was typed: the whole bill, or only the own share when
  /// somebody else paid.
  int get typed => lent > 0 ? own + lent : own;
}

/// How a bill is shared while its amount can still change.
sealed class BillSplit {
  const BillSplit();

  /// Null when [amount] cannot be shared like this.
  SplitParts? of(int amount);

  /// For a draft.
  Map<String, Object?> toJson();

  /// Null for what cannot be read.
  static BillSplit? fromJson(Object? json) => switch (json) {
    {'paidBy': final String name} => SomeonePaid(name),
    {'with': final List<Object?> names, 'amounts': null} => IPaid([
      ...names.whereType<String>(),
    ]),
    {'with': final List<Object?> names, 'amounts': final List<Object?> amounts}
        when names.length == amounts.length &&
            names.every((name) => name is String) &&
            amounts.every((amount) => amount is int) =>
      IPaid(
        [...names.whereType<String>()],
        amounts: [...amounts.whereType<int>()],
      ),
    _ => null,
  };

  /// How a bill was split that is saved like this. Null when it was not.
  static BillSplit? fromSaved(int own, List<OwedPart> owed) {
    if (owed.isEmpty) return null;
    if (owed.first.kind == DebtMoveKind.borrowed) {
      return SomeonePaid(owed.first.name);
    }
    final names = [for (final part in owed) part.name];
    final amounts = [for (final part in owed) part.amount];
    final total = amounts.fold(own, (sum, amount) => sum + amount);
    final equal = splitEqually(total, owed.length + 1);
    // Who had the odd paisa makes no difference.
    final isEqual =
        own == equal.first &&
        ([...amounts]..sort()).reversed.indexed.every(
          (part) => part.$2 == equal[part.$1 + 1],
        );
    return IPaid(names, amounts: isEqual ? null : amounts);
  }
}

/// The user paid all of it, and the others owe their parts. The amount that is
/// typed is the whole bill.
final class IPaid extends BillSplit {
  const IPaid(this.names, {this.amounts});

  final List<String> names;

  /// What each of the others owes, in the order of [names]. The rest is the
  /// share of the user. Null for equal parts.
  final List<int>? amounts;

  @override
  SplitParts? of(int amount) {
    assert(amounts == null || amounts!.length == names.length);
    if (names.isEmpty) return null;
    final [own, ...others] = switch (amounts) {
      null => splitEqually(amount, names.length + 1),
      final amounts => [
        amounts.fold(amount, (rest, part) => rest - part),
        ...amounts,
      ],
    };
    if (own <= 0 || others.any((part) => part <= 0)) return null;
    return SplitParts(
      own: own,
      owed: [
        for (final (index, part) in others.indexed)
          (name: names[index], kind: DebtMoveKind.lent, amount: part),
      ],
    );
  }

  @override
  Map<String, Object?> toJson() => {'with': names, 'amounts': amounts};
}

/// Somebody else paid, and the user owes them the own share. Only that share is
/// typed: what the others owe is no business of this app.
final class SomeonePaid extends BillSplit {
  const SomeonePaid(this.name);

  final String name;

  @override
  SplitParts? of(int amount) => amount <= 0
      ? null
      : SplitParts(
          own: amount,
          owed: [(name: name, kind: DebtMoveKind.borrowed, amount: amount)],
        );

  @override
  Map<String, Object?> toJson() => {'paidBy': name};
}
