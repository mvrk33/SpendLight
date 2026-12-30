/// What was added or ticked off on the home screen, and what the small sheet there
/// has to know. That sheet never sees the database, so all of it is plain and small.
library;

import 'calendar.dart';
import 'look.dart';

/// Something that waits in the inbox of the home screen.
sealed class FromHome {
  const FromHome({required this.id, required this.day, required this.at});

  /// Null for anything that is not clear.
  static FromHome? fromJson(Object? json) =>
      QuickEntry.fromJson(json) ??
      SharedReceipt.fromJson(json) ??
      HomeTick.fromJson(json);

  /// Nothing with the same one counts twice.
  final String id;
  final Day day;

  /// When it happened, in UTC milliseconds.
  final int at;
}

/// What can be ticked off on a widget. The names are in the inbox.
enum TickKind { paid, gotBack, paidBack }

/// A bill that was paid, or money between the user and somebody else that came
/// or went back.
final class HomeTick extends FromHome {
  const HomeTick({
    required super.id,
    required this.kind,
    required this.about,
    required this.amount,
    required super.day,
    required super.at,
  });

  static HomeTick? fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'kind': final String kind,
      'about': final String about,
      'amount': final int amount,
      'day': final String day,
      'at': final int at,
    }
        when id.isNotEmpty && about.isNotEmpty && amount > 0 =>
      switch ((TickKind.values.asNameMap()[kind], Day.tryParse(day))) {
        (final kind?, final day?) => HomeTick(
          id: id,
          kind: kind,
          about: about,
          amount: amount,
          day: day,
          at: at,
        ),
        _ => null,
      },
    _ => null,
  };

  final TickKind kind;

  /// The ID of the bill or the person.
  final String about;

  /// What the widget said when it was tapped.
  final int amount;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'about': about,
    'amount': amount,
    'day': '$day',
    'at': at,
  };
}

/// An expense. Its [id] becomes the ID of the expense, so that it can be saved
/// only once.
final class QuickEntry extends FromHome {
  const QuickEntry({
    required super.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    required super.day,
    required super.at,
  });

  /// Null for anything that is not a clear expense.
  static QuickEntry? fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'amount': final int amount,
      'note': final String note,
      'category': final String? categoryId,
      'day': final String day,
      'at': final int at,
    }
        when id.isNotEmpty && amount > 0 =>
      switch (Day.tryParse(day)) {
        final day? => QuickEntry(
          id: id,
          amount: amount,
          note: note,
          categoryId: categoryId,
          day: day,
          at: at,
        ),
        null => null,
      },
    _ => null,
  };

  final int amount;
  final String note;
  final String? categoryId;

  Map<String, Object?> toJson() => {
    'id': id,
    'amount': amount,
    'note': note,
    'category': categoryId,
    'day': '$day',
    'at': at,
  };
}

/// A payment from the receipt of a payment app. Its category is only chosen once
/// the app is open, because what was bought there before is in the database. It is
/// always in rupees.
final class SharedReceipt extends FromHome {
  const SharedReceipt({
    required super.id,
    required this.amount,
    required this.note,
    required this.isCardBill,
    required super.day,
    required super.at,
  });

  static SharedReceipt? fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'receipt': final int amount,
      'note': final String note,
      'cardBill': final bool isCardBill,
      'day': final String day,
      'at': final int at,
    }
        when id.isNotEmpty && amount > 0 =>
      switch (Day.tryParse(day)) {
        final day? => SharedReceipt(
          id: id,
          amount: amount,
          note: note,
          isCardBill: isCardBill,
          day: day,
          at: at,
        ),
        null => null,
      },
    _ => null,
  };

  final int amount;
  final String note;
  final bool isCardBill;

  QuickEntry inCategory(String? categoryId) => QuickEntry(
    id: id,
    amount: amount,
    note: note,
    categoryId: categoryId,
    day: day,
    at: at,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'receipt': amount,
    'note': note,
    'cardBill': isCardBill,
    'day': '$day',
    'at': at,
  };
}

/// What the small sheet needs. Nothing in it says anything about the user's
/// money: it lies outside the encrypted database.
final class QuickSettings {
  const QuickSettings({
    required this.currency,
    required this.region,
    required this.language,
    required this.look,
    required this.builtIns,
    required this.withoutPin,
    this.tiles = const [],
  });

  static QuickSettings? fromJson(Object? json) => switch (json) {
    {
      'currency': final String currency,
      'region': final String region,
      'language': final String language,
      'builtIns': final List<Object?> builtIns,
      'withoutPin': final bool withoutPin,
    } =>
      QuickSettings(
        currency: currency,
        region: region,
        language: language,
        look: Look.fromStored(json['look']),
        builtIns: [...builtIns.whereType<String>()],
        withoutPin: withoutPin,
      ),
    _ => null,
  };

  final String currency;

  /// Such as `en-IN`, for how amounts are written.
  final String region;
  final String language;
  final Look look;

  /// The built-in categories that are still in use under their own names, in
  /// their order. Names that the user gave are not in here.
  final List<String> builtIns;

  /// Whether a lock does not have to be opened first. Android's side decides by
  /// it, and looks up by itself whether there is a lock.
  final bool withoutPin;

  /// What the widget "Quick add" offers. Only Android reads it.
  final List<QuickTile> tiles;

  Map<String, Object?> toJson() => {
    'currency': currency,
    'region': region,
    'language': language,
    'look': look.toStored(),
    'builtIns': builtIns,
    'withoutPin': withoutPin,
    if (tiles.isNotEmpty)
      'tiles': [
        for (final (:key, :label, :icon) in tiles)
          {'key': key, 'label': label, 'icon': icon},
      ],
  };
}

/// A built-in category on the widget "Quick add", with its name in the language
/// of the app and the name of its picture.
typedef QuickTile = ({String key, String label, String icon});

/// How many of them there are.
const quickTiles = 4;

/// What is offered before anything is known about the user.
const firstTiles = ['eatingOut', 'transport', 'shopping', 'health'];

/// The [builtIns] that are used most, in the order they have in the app. [used]
/// has the category of each expense. Of those that are used as often,
/// [firstTiles] come first, and without any they are those.
List<String> usualBuiltIns(
  List<String> builtIns, {
  Iterable<String?> used = const [],
}) {
  final times = <String?, int>{};
  for (final id in used) {
    times[id] = (times[id] ?? 0) + 1;
  }
  int of(String key) => times['builtin-$key'] ?? 0;
  final chosen =
      ([for (final (index, key) in builtIns.indexed) (index: index, key: key)]
            ..sort((a, b) {
              final byUse = of(b.key).compareTo(of(a.key));
              if (byUse != 0) return byUse;
              final isFirst = firstTiles.contains(a.key);
              return isFirst == firstTiles.contains(b.key)
                  ? a.index.compareTo(b.index)
                  : isFirst
                  ? -1
                  : 1;
            }))
          .take(quickTiles)
          .toList()
        ..sort((a, b) => a.index.compareTo(b.index));
  return [for (final one in chosen) one.key];
}
