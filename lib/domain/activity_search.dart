/// Reads what is typed to find something again. It only says what each word may
/// mean. The records are looked through in the database.
library;

import 'calendar.dart';
import 'spending_history.dart';

/// One word that was typed, with everything it may mean. "2026" is a year and
/// an amount, and "may" is a month and a part of a name.
final class SearchWord {
  const SearchWord({
    required this.text,
    this.categoryIds = const {},
    this.months = const {},
    this.year,
    this.amount,
  });

  final String text;
  final Set<String> categoryIds;

  /// 1 to 12.
  final Set<int> months;
  final int? year;
  final int? amount;

  /// SQLite ignores upper and lower case for A to Z only, so other letters are
  /// tried in each way they are usually written. So are letters with a dot
  /// below, which keyboards store in two ways.
  Set<String> get spellings {
    final small = text.toLowerCase();
    final first = String.fromCharCodes(small.runes.take(1));
    final byLook = <String, String>{};
    for (final spelling in [
      text,
      small,
      first.toUpperCase() + small.substring(first.length),
      text.toUpperCase(),
      _dotsApart(text),
      _dotsJoined(text),
    ]) {
      final look = spelling.replaceAllMapped(
        _capitals,
        (match) => match[0]!.toLowerCase(),
      );
      byLook[look] ??= spelling;
    }
    return {...byLook.values};
  }
}

final class ActivitySearch {
  const ActivitySearch(this.words, {this.over, this.under});

  /// Every one of them has to match, in at least one way.
  final List<SearchWord> words;

  /// Only amounts larger than this.
  final int? over;

  /// Only amounts smaller than this.
  final int? under;

  bool get isEmpty => words.isEmpty && over == null && under == null;

  /// Whether it is about a thing. "The last time" of a month or of an amount
  /// means nothing.
  bool get saysWhat => words.any(
    (word) => word.months.isEmpty && word.year == null && word.amount == null,
  );
}

/// Longer than any note worth searching for. A pasted page must not become
/// thousands of conditions.
const _longest = 200;

final _spaces = RegExp(r'\s+');
final _capitals = RegExp('[A-Z]');
final _joiners = RegExp('[\u200C\u200D]');

/// How amounts are written in India and elsewhere: ₹500, Rs. 500, 500/-, 500 €.
final _currencyMarks = RegExp(
  r'^(?:\p{Sc}|rs\.?|inr)|(?:\p{Sc}|rs\.?|inr|/-)$',
  unicode: true,
  caseSensitive: false,
);
final _year = RegExp(r'^\d{4}$');
final _threeLetters = RegExp(r'^\p{L}{3}(?!\p{M})', unicode: true);

/// Letters of Hindi, Bengali, Punjabi and Odia that are one sign on some
/// keyboards, and a letter with a dot of its own on others.
const _dotted = {
  '\u0958': '\u0915\u093C',
  '\u0959': '\u0916\u093C',
  '\u095A': '\u0917\u093C',
  '\u095B': '\u091C\u093C',
  '\u095C': '\u0921\u093C',
  '\u095D': '\u0922\u093C',
  '\u095E': '\u092B\u093C',
  '\u095F': '\u092F\u093C',
  '\u09DC': '\u09A1\u09BC',
  '\u09DD': '\u09A2\u09BC',
  '\u09DF': '\u09AF\u09BC',
  '\u0A33': '\u0A32\u0A3C',
  '\u0A36': '\u0A38\u0A3C',
  '\u0A59': '\u0A16\u0A3C',
  '\u0A5A': '\u0A17\u0A3C',
  '\u0A5B': '\u0A1C\u0A3C',
  '\u0A5E': '\u0A2B\u0A3C',
  '\u0B5C': '\u0B21\u0B3C',
  '\u0B5D': '\u0B22\u0B3C',
};

String _dotsApart(String text) =>
    text.replaceAllMapped(_joinedDots, (match) => _dotted[match[0]]!);

final _joinedDots = RegExp('[${_dotted.keys.join()}]');

String _dotsJoined(String text) {
  var result = text;
  for (final MapEntry(key: joined, value: apart) in _dotted.entries) {
    result = result.replaceAll(apart, joined);
  }
  return result;
}

/// [categories] holds the shown names by ID and [months] the twelve shown
/// names, because both are translated. [over] and [under] are the words for
/// them. [amountOf] reads an amount as people here write it.
/// It is null while amounts are hidden: what is found would give them away.
ActivitySearch parseSearch(
  String text, {
  required Map<String, String> categories,
  required List<String> months,
  required Set<String> over,
  required Set<String> under,
  required int? Function(String text)? amountOf,
}) {
  int? amount(String word) {
    final read = amountOf?.call(word.replaceAll(_currencyMarks, ''));
    return read != null && read > 0 ? read : null;
  }

  final parts = String.fromCharCodes(text.runes.take(_longest))
      // Invisible, and not typed by everybody.
      .replaceAll(_joiners, '')
      .split(_spaces)
      .where((word) => word.isNotEmpty)
      .toList();
  bool isAmount(int index) =>
      index >= 0 && index < parts.length && amount(parts[index]) != null;
  final typed = [
    for (final (index, word) in parts.indexed)
      // The sign in "₹ 500" is not something to look for.
      if (word.replaceAll(_currencyMarks, '').isNotEmpty ||
          !isAmount(index - 1) && !isAmount(index + 1))
        word,
  ];

  final words = <SearchWord>[];
  int? least;
  int? most;
  for (var i = 0; i < typed.length; i++) {
    final word = typed[i];
    final small = _plain(word);
    final limit = i + 1 < typed.length ? amount(typed[i + 1]) : null;
    if (limit != null && over.map(_plain).contains(small)) {
      if (least == null || limit > least) least = limit;
      i++;
      continue;
    }
    if (limit != null && under.map(_plain).contains(small)) {
      if (most == null || limit < most) most = limit;
      i++;
      continue;
    }
    // The same word again asks for nothing more.
    if (words.any((other) => other.text == word)) continue;
    final startsWord = RegExp(
      '(?:^|[^\\p{L}\\p{M}\\p{N}])${RegExp.escape(small)}',
      unicode: true,
    );
    words.add(
      SearchWord(
        text: word,
        categoryIds: {
          for (final MapEntry(:key, :value) in categories.entries)
            if (startsWord.hasMatch(_plain(value))) key,
        },
        months: {
          for (final (index, name) in months.indexed)
            if (_isMonth(small, _plain(name))) index + 1,
        },
        year: _year.hasMatch(word) ? int.parse(word) : null,
        amount: amount(word),
      ),
    );
  }
  return ActivitySearch(words, over: least, under: most);
}

String _plain(String name) =>
    _dotsApart(name.toLowerCase().replaceAll(_joiners, ''));

/// The first three letters are enough where three letters are a short form. In
/// Hindi they would be a part of many words.
bool _isMonth(String word, String name) =>
    word == name || word == _threeLetters.stringMatch(name);

/// Those of [days] that a month or a year may mean. No [months] or no [years]
/// means any.
///
/// "April" is the calendar month and also the budget month with that name: the
/// headings of the list use budget months.
List<Day> daysMeant(
  Iterable<Day> days, {
  Set<int> months = const {},
  Set<int> years = const {},
  required MonthCalendar calendar,
}) {
  bool isMeant(int year, int month) =>
      (months.isEmpty || months.contains(month)) &&
      (years.isEmpty || years.contains(year));

  bool isUnder(Period period) {
    final Period(:label, :secondLabel) = period;
    return isMeant(label.year, label.month) ||
        secondLabel != null && isMeant(secondLabel.year, secondLabel.month);
  }

  return [
    for (final day in days)
      if (isMeant(day.year, day.month) || isUnder(calendar.containing(day)))
        day,
  ];
}

const _oftenDays = 180;
const _oftenTimes = 3;
const _mostOften = 5;

/// The notes used most, to search for with one tap. Searching for the key finds
/// every spelling, and the label is how the user writes it.
List<({String key, String label})> oftenUsedNotes(
  SpendingHistory history, {
  required Day today,
}) {
  final found = <({String key, int count, Day latest})>[];
  for (final key in history.keys) {
    final recent = [
      for (final expense in history.withKey(key))
        if (today.daysSince(expense.day) case >= 0 && < _oftenDays) expense,
    ];
    if (recent.length < _oftenTimes) continue;
    found.add((key: key, count: recent.length, latest: recent.first.day));
  }
  found.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    if (byCount != 0) return byCount;
    final byDay = b.latest.compareTo(a.latest);
    return byDay != 0 ? byDay : a.key.compareTo(b.key);
  });
  return [
    for (final note in found.take(_mostOften))
      (key: note.key, label: history.labelOf(note.key)),
  ];
}
