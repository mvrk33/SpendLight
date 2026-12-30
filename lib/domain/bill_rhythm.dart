/// On which days a bill comes: every month, every few months, or every few
/// weeks.
library;

import 'calendar.dart';
import 'models.dart';

/// How often a bill comes, counted from the day it is first due.
///
/// Every date is worked out from [firstDue] and never from the date before, so
/// the 31st returns after a short month.
final class BillRhythm {
  const BillRhythm(
    this.repeat,
    this.every,
    this.firstDue, {
    this.dueDay,
    this.isOnce = false,
  }) : assert(every >= 1 && every <= 12),
       assert(dueDay == null || (dueDay >= 1 && dueDay <= 31));

  /// Every month on [dueDay], or without any day.
  const BillRhythm.monthly(this.dueDay)
    : repeat = BillRepeat.month,
      every = 1,
      isOnce = false,
      firstDue = null;

  /// A single payment on [day]. It is stored as a yearly bill whose last day is
  /// its first, so that older versions understand it as well.
  BillRhythm.once(Day day)
    : repeat = BillRepeat.month,
      every = 12,
      isOnce = true,
      firstDue = day,
      dueDay = day.day;

  /// What can be chosen for a bill, the usual one first. Not all of them fit into
  /// a list at once, and more bills come once a year than every few weeks.
  static const choices = [
    (BillRepeat.month, 1),
    (BillRepeat.month, 2),
    (BillRepeat.month, 3),
    (BillRepeat.month, 6),
    (BillRepeat.month, 12),
    (BillRepeat.week, 1),
    (BillRepeat.week, 2),
    (BillRepeat.week, 3),
    (BillRepeat.week, 4),
  ];

  final BillRepeat repeat;

  /// Every so many months or weeks.
  final int every;

  /// Whether it never comes again.
  final bool isOnce;

  /// Null for an ordinary monthly bill, which has always been there. Nothing
  /// else can be counted without a first day.
  final Day? firstDue;

  /// The day of the month as it was chosen. A bill for the 31st that is first
  /// due on 30 June looks like one for the 30th without it.
  final int? dueDay;

  /// Whether it is there every month, and so is copied from the month before.
  /// Any other bill can be missing there without having ended.
  bool get isOrdinary => firstDue == null;

  /// Once a month, whatever day it is counted from.
  bool get isMonthly => repeat == BillRepeat.month && every == 1;

  bool get isYearly => repeat == BillRepeat.month && every == 12 && !isOnce;

  /// About how many days are between two payments.
  int get daysApart => switch (repeat) {
    BillRepeat.week => 7 * every,
    BillRepeat.month => 365 * every ~/ 12,
  };

  /// The day of the month to aim for. [firstDue] decides, unless it is only
  /// earlier because its month is short, or because months start on their last
  /// day, which moves the 30th of April to the 29th.
  int _dueDayFrom(Day first) {
    final chosen = dueDay;
    if (chosen == null || chosen <= first.day) return first.day;
    final last = daysInMonth(first.year, first.month);
    final isMoved = chosen < 31 && chosen >= last && first.day == last - 1;
    return first.day == last || isMoved ? chosen : first.day;
  }

  static int _monthOf(Day day) => day.year * 12 + day.month;

  /// Every date in [period], in order. There can be none, or several.
  ///
  /// A date in months follows [MonthCalendar.dueDatesIn], so it is in the same
  /// month as that of an ordinary bill, and each one is in exactly one period.
  List<Day> datesIn(Period period, MonthCalendar calendar) {
    final first = firstDue;
    if (first == null) {
      return switch (dueDay) {
        final dueDay? => calendar.dueDatesIn(period, dueDay),
        null => const [],
      };
    }
    switch (repeat) {
      case BillRepeat.month:
        return [
          // As it was chosen, also where another month would have it earlier.
          if (period.contains(first)) first,
          for (final date in calendar.dueDatesIn(period, _dueDayFrom(first)))
            if (_monthOf(date) - _monthOf(first) case final months
                when months > 0 && months % every == 0)
              date,
        ];
      case BillRepeat.week:
        final dates = <Day>[];
        for (
          var date = _weekly(first, period.start);
          date < period.end;
          date = date.addDays(7 * every)
        ) {
          dates.add(date);
        }
        return dates;
    }
  }

  /// The first date on [day] or after it. Null when no day was ever chosen.
  ///
  /// This is the plain calendar day. Where months start on their last day,
  /// [datesIn] can have a bill for the 30th one day earlier.
  Day? nextFrom(Day day) {
    final first = firstDue;
    if (first == null) {
      final dueDay = this.dueDay;
      if (dueDay == null) return null;
      final date = Day.clamped(day.year, day.month, dueDay);
      return date >= day ? date : Day.clamped(day.year, day.month + 1, dueDay);
    }
    if (day <= first) return first;
    switch (repeat) {
      case BillRepeat.week:
        return _weekly(first, day);
      case BillRepeat.month:
        final dueDay = _dueDayFrom(first);
        final rounds = (_monthOf(day) - _monthOf(first)) ~/ every;
        Day after(int rounds) =>
            Day.clamped(first.year, first.month + rounds * every, dueDay);
        final date = after(rounds);
        return rounds > 0 && date >= day ? date : after(rounds + 1);
    }
  }

  /// The first date on [day] or after it, in steps of weeks.
  Day _weekly(Day first, Day day) {
    if (day <= first) return first;
    final step = 7 * every;
    return first.addDays((day.daysSince(first) + step - 1) ~/ step * step);
  }

  @override
  bool operator ==(Object other) =>
      other is BillRhythm &&
      other.repeat == repeat &&
      other.every == every &&
      other.firstDue == firstDue &&
      other.isOnce == isOnce &&
      other.dueDay == dueDay;

  @override
  int get hashCode => Object.hash(repeat, every, firstDue, dueDay, isOnce);
}
