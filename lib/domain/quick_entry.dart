/// An expense that was added on the home screen, and what the small sheet there
/// has to know. That sheet never sees the database, so both are plain and small.
library;

import 'calendar.dart';
import 'look.dart';

final class QuickEntry {
  const QuickEntry({
    required this.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    required this.day,
    required this.at,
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

  /// Becomes the ID of the expense, so that it can be saved only once.
  final String id;
  final int amount;
  final String note;
  final String? categoryId;
  final Day day;

  /// When it was added, in UTC milliseconds.
  final int at;

  Map<String, Object?> toJson() => {
    'id': id,
    'amount': amount,
    'note': note,
    'category': categoryId,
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

  Map<String, Object?> toJson() => {
    'currency': currency,
    'region': region,
    'language': language,
    'look': look.toStored(),
    'builtIns': builtIns,
    'withoutPin': withoutPin,
  };
}
