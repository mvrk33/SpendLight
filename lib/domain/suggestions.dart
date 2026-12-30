/// Which suggestions the user wants, and what they have said No to.
library;

import 'calendar.dart';

/// The names are stored.
enum SuggestionKind {
  /// What is often bought, ready to add with one tap.
  usual,

  /// Notes that complete themselves and remember their category.
  notes,

  /// An expense that is a bill already counted.
  bills,

  /// The same expense twice.
  twice,

  /// What would be left after an expense.
  leaves,

  /// How the month may end.
  range,

  /// Something bought every month that could be a fixed expense.
  monthly,

  /// Bills whose amount has changed.
  amounts,

  /// Costs that come once a year.
  yearly,

  /// What a festival cost the last time, money to keep aside for it, and the day
  /// it is really on.
  festivals,
}

/// The kinds that may ask something on the Month screen, the most important
/// first.
const cardKinds = [
  SuggestionKind.bills,
  SuggestionKind.monthly,
  SuggestionKind.yearly,
];

/// The one question for the Month screen, or null. Each of [offers] looks for
/// something of its kind, and is asked only when its turn comes.
///
/// [hasOtherRow] tells whether the screen already asks for something else, such
/// as a decision about last month's money. [hasAnswered] tells whether one of
/// these questions was answered since the app was last opened. Another one right
/// after it would appear under the thumb.
T? firstSuggestion<T extends Object>(
  Map<SuggestionKind, T? Function()> offers, {
  required SuggestionChoices choices,
  required Day today,
  required bool isCurrentMonth,
  required bool needsSetup,
  required bool hasOtherRow,
  required bool hasAnswered,
}) {
  if (!isCurrentMonth || needsSetup || hasAnswered) return null;
  for (final kind in cardKinds) {
    if (!choices.wants(kind)) continue;
    // A bill that is counted twice makes the main number wrong, so it never
    // waits. It may even be why the month looks overspent.
    if (kind != SuggestionKind.bills &&
        (hasOtherRow || choices.answeredOn == today)) {
      continue;
    }
    if (offers[kind]?.call() case final found?) return found;
  }
  return null;
}

final class SuggestionChoices {
  const SuggestionChoices({
    this.off = const {},
    this.no = const {},
    this.answeredOn,
  });

  /// Never fails: what cannot be read is left out, so everything is on.
  factory SuggestionChoices.fromStored(Object? stored) {
    if (stored is! Map) return const SuggestionChoices();
    final names = SuggestionKind.values.asNameMap();
    final off = stored['off'];
    final no = stored['no'];
    final answered = stored['answered'];
    return SuggestionChoices(
      off: {
        if (off is List)
          for (final name in off) ?names[name],
      },
      no: {
        if (no is Map)
          for (final MapEntry(:key, :value) in no.entries)
            if (key is String && value is String) key: ?Day.tryParse(value),
      },
      answeredOn: answered is String ? Day.tryParse(answered) : null,
    );
  }

  static const _keptFor = 400;
  static const _most = 300;

  final Set<SuggestionKind> off;

  /// Single suggestions that were turned down, by [_hidden] name, and when.
  final Map<String, Day> no;

  /// The day a card on the Month screen was last answered.
  final Day? answeredOn;

  bool wants(SuggestionKind kind) => !off.contains(kind);

  bool saidNo(SuggestionKind kind, String about) =>
      no.containsKey(_hidden(kind, about));

  /// Whether any of [kind] was turned down less than [days] days ago. A clock
  /// that was wrong for a while must not silence it for years.
  bool saidNoLately(SuggestionKind kind, Day today, {required int days}) =>
      no.entries.any(
        (entry) =>
            entry.key.startsWith('${kind.name}:') &&
            today.daysSince(entry.value).abs() < days,
      );

  SuggestionChoices turned(SuggestionKind kind, {required bool on}) =>
      SuggestionChoices(
        off: on ? ({...off}..remove(kind)) : {...off, kind},
        no: no,
        answeredOn: answeredOn,
      );

  SuggestionChoices sayingNo(SuggestionKind kind, String about, Day today) =>
      SuggestionChoices(
        off: off,
        no: {...no, _hidden(kind, about): today},
        answeredOn: answeredOn,
      );

  /// Null takes an answer back.
  SuggestionChoices answered(Day? on) =>
      SuggestionChoices(off: off, no: no, answeredOn: on);

  /// Asks again about everything.
  SuggestionChoices get afresh => SuggestionChoices(off: off);

  Object toStored(Day today) {
    final kept = [
      for (final entry in no.entries)
        if (today.daysSince(entry.value) <= _keptFor) entry,
    ]..sort((a, b) => b.value.compareTo(a.value));
    return {
      'off': [for (final kind in off) kind.name],
      'no': {for (final entry in kept.take(_most)) entry.key: '${entry.value}'},
      if (answeredOn != null) 'answered': '$answeredOn',
    };
  }

  /// Words of a note must not stay behind here after the expense is gone.
  static String _hidden(SuggestionKind kind, String about) {
    var hash = 0xcbf29ce484222325;
    for (final unit in about.codeUnits) {
      hash = (hash ^ unit) * 0x100000001b3;
    }
    return '${kind.name}:${hash.toUnsigned(64).toRadixString(16)}';
  }
}
