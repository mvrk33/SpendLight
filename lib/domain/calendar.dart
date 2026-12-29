/// Calendar days and budget periods. No clock times and no time zones, so
/// travelling can never move an expense to another day or month.
library;

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// A single calendar day.
final class Day implements Comparable<Day> {
  factory Day(int year, int month, int day) {
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw ArgumentError('Not a calendar day: $year-$month-$day');
    }
    return Day._(date);
  }

  const Day._(this._date);

  /// The calendar day shown on the user's clock at [moment].
  factory Day.of(DateTime moment) => Day(moment.year, moment.month, moment.day);

  /// [day] is reduced to the last day of the month when it is too large.
  factory Day.clamped(int year, int month, int day) {
    final first = DateTime.utc(year, month);
    final last = daysInMonth(first.year, first.month);
    return Day._(
      DateTime.utc(first.year, first.month, day > last ? last : day),
    );
  }

  static Day? tryParse(String text) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (match == null) return null;
    final [year, month, day] = [
      for (var i = 1; i <= 3; i++) int.parse(match.group(i)!),
    ];
    if (month < 1 || month > 12 || day < 1 || day > daysInMonth(year, month)) {
      return null;
    }
    return Day(year, month, day);
  }

  static Day parse(String text) =>
      tryParse(text) ?? (throw FormatException('Not a calendar day', text));

  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;
  int get weekday => _date.weekday;

  Day addDays(int days) =>
      Day._(DateTime.utc(_date.year, _date.month, _date.day + days));

  /// Days from [other] to this day. Positive when this day is later.
  int daysSince(Day other) => _date.difference(other._date).inDays;

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  /// Midnight UTC on this day. Only for formatting.
  DateTime toDateTime() => _date;

  @override
  int compareTo(Day other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is Day && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  /// ISO form, `YYYY-MM-DD`. This is also how days are stored.
  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}

/// The day of the month on which a budget month starts.
final class StartDay {
  const StartDay(this.day) : assert(day >= 1 && day <= 28);
  const StartDay._last() : day = 31;

  /// The last day of each calendar month, whatever its length.
  static const StartDay last = StartDay._last();

  factory StartDay.fromStored(int value) {
    if (value == 31) return last;
    if (value < 1 || value > 28) {
      throw ArgumentError.value(value, 'value', 'must be 1 to 28, or 31');
    }
    return StartDay(value);
  }

  /// 1 to 28, or 31 for the last day of the month.
  final int day;

  bool get isLast => day == 31;

  @override
  bool operator ==(Object other) => other is StartDay && other.day == day;

  @override
  int get hashCode => day.hashCode;
}

/// One budget month: from [start] up to, but not including, [end].
final class Period {
  Period(this.start, this.end)
    : assert(start < end, 'A period must be at least one day long');

  /// The period that starts in the given calendar month.
  factory Period.startingIn(int year, int month, StartDay startDay) => Period(
    Day.clamped(year, month, startDay.day),
    Day.clamped(year, month + 1, startDay.day),
  );

  /// The period that contains [day].
  factory Period.containing(Day day, StartDay startDay) {
    final thisMonth = Day.clamped(day.year, day.month, startDay.day);
    return Period.startingIn(
      day.year,
      day >= thisMonth ? day.month : day.month - 1,
      startDay,
    );
  }

  final Day start;
  final Day end;

  /// Stable identifier, `YYYY-MM` of the start day.
  String get id => start.toString().substring(0, 7);

  int get length => end.daysSince(start);

  Day get lastDay => end.addDays(-1);

  bool contains(Day day) => day >= start && day < end;

  /// Days left including [today], or null when [today] is outside the period.
  int? daysLeft(Day today) => contains(today) ? end.daysSince(today) : null;

  /// The calendar month this period is named after. A period that starts after
  /// the 15th is mostly in the next month, so it takes that name.
  ({int year, int month}) get label => _labelOf(start);

  /// Set for the one longer month after a start day change, when the month
  /// after it would otherwise skip a name. This one then carries both.
  ({int year, int month})? get secondLabel {
    final next = _labelOf(end);
    final gap = (next.year - label.year) * 12 + next.month - label.month;
    if (gap < 2) return null;
    final second = DateTime.utc(label.year, label.month + 1);
    return (year: second.year, month: second.month);
  }

  static ({int year, int month}) _labelOf(Day start) {
    if (start.day <= 15) return (year: start.year, month: start.month);
    final next = DateTime.utc(start.year, start.month + 1);
    return (year: next.year, month: next.month);
  }

  @override
  bool operator ==(Object other) =>
      other is Period && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// Works out every budget month, including across changes of the start day.
///
/// A new start day never rewrites the past. The month in progress runs on until
/// the first new start day after its old end, so it can be longer once.
final class MonthCalendar {
  MonthCalendar._(this._changes);

  factory MonthCalendar(StartDay startDay) =>
      MonthCalendar._([(from: _beginning, startDay: startDay)]);

  /// Reads what [toStored] wrote.
  factory MonthCalendar.fromStored(Object? stored) {
    if (stored is! List || stored.isEmpty) {
      return MonthCalendar(const StartDay(1));
    }
    return MonthCalendar._([
      for (final change in stored.cast<Map<String, Object?>>())
        (
          from: Day.parse(change['from']! as String),
          startDay: StartDay.fromStored(change['day']! as int),
        ),
    ]);
  }

  static final _beginning = Day(1, 1, 1);

  /// Oldest first. The first one covers everything before the second.
  final List<({Day from, StartDay startDay})> _changes;

  List<Map<String, Object?>> toStored() => [
    for (final change in _changes)
      {'from': '${change.from}', 'day': change.startDay.day},
  ];

  /// The start day that applies from now on.
  StartDay get current => _changes.last.startDay;

  int _indexAt(Day day) => _changes.lastIndexWhere((c) => c.from <= day);

  Period containing(Day day) {
    final index = _indexAt(day);
    final change = _changes[index];
    final next = index + 1 < _changes.length ? _changes[index + 1].from : null;
    final regular = Period.containing(day, change.startDay);
    if (next == null) return regular;

    if (regular.end > next) {
      // Cut short by the change, so it belongs to the month before it.
      final before = Period.containing(
        regular.start.addDays(-1),
        change.startDay,
      );
      return Period(before.start, next);
    }
    final following = Period.containing(regular.end, change.startDay);
    return regular.end < next && following.end > next
        ? Period(regular.start, next)
        : regular;
  }

  /// The month with this [Period.id].
  Period withId(String id) {
    final [year, month] = id.split('-').map(int.parse).toList();
    return containing(Day.clamped(year, month, 31));
  }

  Period after(Period period) => containing(period.end);

  Period before(Period period) => containing(period.start.addDays(-1));

  /// The month [offset] months away from [period].
  Period step(Period period, int offset) {
    var result = period;
    for (var i = 0; i < offset.abs(); i++) {
      result = offset > 0 ? after(result) : before(result);
    }
    return result;
  }

  /// How many months [to] comes after [from]. Below zero when it comes before.
  /// Not the difference of their names, because after a change of the start day
  /// one month can be as long as two.
  int stepsBetween(Period from, Period to) {
    var steps = 0;
    for (var month = from; month.start < to.start; steps++) {
      month = after(month);
    }
    for (var month = from; month.start > to.start; steps--) {
      month = before(month);
    }
    return steps;
  }

  /// Every date in [period] on which something due on [dueDay] falls.
  ///
  /// Always worked out from the original due day, never from last month's date,
  /// so the 31st becomes 28 February and returns to 31 March. Every calendar
  /// month gives one date, and each date is in exactly one period. An ordinary
  /// period therefore has one, and a longer one after a change can have two.
  List<Day> dueDatesIn(Period period, int dueDay) {
    if (dueDay < 1 || dueDay > 31) {
      throw ArgumentError.value(dueDay, 'dueDay', 'must be 1 to 31');
    }
    bool startsOnLastDay(Day start) =>
        _changes[_indexAt(start)].startDay.isLast;

    final dates = <Day>[];
    final first = period.start;
    for (var offset = 0; ; offset++) {
      final month = Day.clamped(first.year, first.month + offset, 1);
      if (month > period.end) break;
      var date = Day.clamped(month.year, month.month, dueDay);
      // The 30th of a short month would land on the first day of a month that
      // starts on the last day, and that month has a 30th of its own.
      if (dueDay < 31 &&
          (date == period.start || date == period.end) &&
          startsOnLastDay(date)) {
        date = date.addDays(-1);
      }
      if (period.contains(date)) dates.add(date);
    }
    return dates;
  }

  /// Starts months on [startDay] after the one in progress on [today].
  MonthCalendar changedTo(StartDay startDay, Day today) {
    // A change that has not taken effect yet is replaced, so trying several
    // start days in a row never stretches the month further and further.
    final kept = [
      for (final change in _changes)
        if (change.from <= today) change,
    ];
    final settled = MonthCalendar._(kept);
    if (settled.current == startDay) return settled;

    final end = settled.containing(today).end;
    var from = Day.clamped(end.year, end.month, startDay.day);
    if (from < end) from = Day.clamped(end.year, end.month + 1, startDay.day);
    return MonthCalendar._([...kept, (from: from, startDay: startDay)]);
  }
}
