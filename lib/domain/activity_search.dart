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
  /// tried in each way they are usually written.
  Set<String> get spellings {
    final small = text.toLowerCase();
    final first = String.fromCharCodes(small.runes.take(1));
    final byLook = <String, String>{};
    for (final spelling in [
      text,
      small,
      first.toUpperCase() + small.substring(first.length),
      text.toUpperCase(),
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
final _currencySigns = RegExp(r'\p{Sc}', unicode: true);
final _year = RegExp(r'^\d{4}$');
final _threeLetters = RegExp(r'^\p{L}{3}(?!\p{M})', unicode: true);

/// [categories] holds the shown names by ID and [months] the twelve shown
/// names, because both are translated. [over] and [under] are the words for
/// them, in small letters. [amountOf] reads an amount as people here write it.
/// It is null while amounts are hidden: what is found would give them away.
ActivitySearch parseSearch(
  String text, {
  required Map<String, String> categories,
  required List<String> months,
  required Set<String> over,
  required Set<String> under,
  required int? Function(String text)? amountOf,
}) {
  final typed = String.fromCharCodes(text.runes.take(_longest))
      // Invisible, and not typed by everybody.
      .replaceAll(_joiners, '')
      .split(_spaces)
      .where((word) => word.isNotEmpty)
      .toList();

  int? amount(String word) {
    final read = amountOf?.call(word.replaceAll(_currencySigns, ''));
    return read != null && read > 0 ? read : null;
  }

  final words = <SearchWord>[];
  int? least;
  int? most;
  for (var i = 0; i < typed.length; i++) {
    final word = typed[i];
    final small = word.toLowerCase();
    final limit = i + 1 < typed.length ? amount(typed[i + 1]) : null;
    if (limit != null && over.contains(small)) {
      if (least == null || limit > least) least = limit;
      i++;
      continue;
    }
    if (limit != null && under.contains(small)) {
      if (most == null || limit < most) most = limit;
      i++;
      continue;
    }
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

String _plain(String name) => name.toLowerCase().replaceAll(_joiners, '');

/// The first three letters are enough where three letters are a short form. In
/// Hindi they would be a part of many words.
bool _isMonth(String word, String name) =>
    word == name || word == _threeLetters.stringMatch(name);

/// Days from [from] up to, but not including, [until].
typedef DayRange = ({Day from, Day until});

/// The days between [oldest] and [newest] that a month or a year may mean, in
/// order and without overlaps. No [months] or no [years] means any.
///
/// "April" is the calendar month and also the budget month with that name: the
/// headings of the list use budget months.
List<DayRange> daysMeant({
  Set<int> months = const {},
  Set<int> years = const {},
  required MonthCalendar calendar,
  required Day oldest,
  required Day newest,
}) {
  bool isMeant(({int year, int month}) name) =>
      (months.isEmpty || months.contains(name.month)) &&
      (years.isEmpty || years.contains(name.year));

  final found = <DayRange>[];
  for (
    var first = Day(oldest.year, oldest.month, 1);
    first <= newest;
    first = Day.clamped(first.year, first.month + 1, 1)
  ) {
    if (isMeant((year: first.year, month: first.month))) {
      found.add((
        from: first,
        until: Day.clamped(first.year, first.month + 1, 1),
      ));
    }
  }
  for (
    var period = calendar.containing(oldest);
    period.start <= newest;
    period = calendar.after(period)
  ) {
    final second = period.secondLabel;
    if (isMeant(period.label) || (second != null && isMeant(second))) {
      found.add((from: period.start, until: period.end));
    }
  }
  found.sort((a, b) => a.from.compareTo(b.from));

  final joined = <DayRange>[];
  for (final range in found) {
    if (joined.isEmpty || range.from > joined.last.until) {
      joined.add(range);
    } else if (range.until > joined.last.until) {
      joined.last = (from: joined.last.from, until: range.until);
    }
  }
  return joined;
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
