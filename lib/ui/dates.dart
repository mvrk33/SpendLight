import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';

/// How dates are written follows the region of the phone. The first one of each
/// language, with the day before the month, is for every region that is not here.
/// A new language of the app needs a line here.
const dateRegions = [
  Locale('en', 'IN'),
  Locale('en', 'US'),
  Locale('en', 'CA'),
  Locale('en', 'GB'),
  Locale('en', 'IE'),
  Locale('en', 'ZA'),
  Locale('en', 'SG'),
  Locale('en', 'AU'),
  Locale('en', 'NZ'),
  Locale('hi', 'IN'),
  Locale('mr', 'IN'),
  Locale('bn', 'IN'),
  Locale('ta', 'IN'),
  Locale('te', 'IN'),
  Locale('gu', 'IN'),
  Locale('kn', 'IN'),
  Locale('ml', 'IN'),
  Locale('pa', 'IN'),
];

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

String monthName(BuildContext context, Period period) {
  final (:year, :month) = period.label;
  // One longer month after a start day change carries two names.
  if (period.secondLabel case final second?) {
    return Texts.of(context).twoMonths(
      DateFormat.MMMM(_locale(context)).format(DateTime.utc(year, month)),
      monthOfYear(context, second.year, second.month),
    );
  }
  return monthOfYear(context, year, month);
}

/// For where the whole name leaves no room for the buttons beside it.
String monthNameInShort(BuildContext context, Period period) {
  final (:year, :month) = period.label;
  String name(DateFormat format, int year, int month) =>
      format.format(DateTime.utc(year, month));
  final whole = DateFormat.yMMM(_locale(context));
  if (period.secondLabel case final second?) {
    return Texts.of(context).twoMonths(
      name(DateFormat.MMM(_locale(context)), year, month),
      name(whole, second.year, second.month),
    );
  }
  return name(whole, year, month);
}

/// Without the year, for sentences and buttons.
String shortMonthName(BuildContext context, Period period) =>
    DateFormat.MMMM(_locale(context))
        .format(DateTime.utc(period.label.year, period.label.month));

/// The shortest form, for the foot of a chart.
String tinyMonthName(BuildContext context, Period period) =>
    DateFormat.MMM(_locale(context))
        .format(DateTime.utc(period.label.year, period.label.month));

/// One letter or two, for the foot of a chart with twelve months.
String monthLetter(BuildContext context, int month) =>
    DateFormat('LLLLL', _locale(context)).format(DateTime.utc(2000, month));

String yearName(BuildContext context, int year) =>
    DateFormat.y(_locale(context)).format(DateTime.utc(year));

/// Months of one year in a few words, such as "Jan\u2013Mar, Jun". [months] are
/// in their order.
String monthList(BuildContext context, List<Period> months) {
  final runs = <List<Period>>[];
  for (final month in months) {
    if (runs.isNotEmpty && runs.last.last.end == month.start) {
      runs.last.add(month);
    } else {
      runs.add([month]);
    }
  }
  String name(Period month) => tinyMonthName(context, month);
  return [
    for (final run in runs)
      if (run.length > 2)
        '${name(run.first)}\u2013${name(run.last)}'
      else
        ...run.map(name),
  ].join(', ');
}

String monthOfYear(BuildContext context, int year, int month) =>
    DateFormat.yMMMM(_locale(context)).format(DateTime.utc(year, month));

String shortDate(BuildContext context, Day day) =>
    DateFormat.MMMd(_locale(context)).format(day.toDateTime());

/// With the day of the week, for what may be read on another day than today.
String dateWithWeekday(BuildContext context, Day day) =>
    DateFormat.MMMEd(_locale(context)).format(day.toDateTime());

/// One letter or two, for the foot of a small chart.
String weekdayLetter(BuildContext context, Day day) =>
    DateFormat('ccccc', _locale(context)).format(day.toDateTime());

String weekdayName(BuildContext context, Day day) =>
    DateFormat.E(_locale(context)).format(day.toDateTime());

String fullDate(BuildContext context, Day day) =>
    DateFormat.yMMMd(_locale(context)).format(day.toDateTime());

/// With the weekday and without the year.
String weekdayDate(BuildContext context, Day day) =>
    DateFormat.MMMEd(_locale(context)).format(day.toDateTime());

/// One day with its weekday, or the first and the last of several.
String daysOf(BuildContext context, Day start, Day? end) =>
    end == null || end <= start
    ? weekdayDate(context, start)
    : '${shortDate(context, start)} \u2013 ${shortDate(context, end)}';

String dayName(BuildContext context, Day day, Day today) {
  final texts = Texts.of(context);
  return switch (today.daysSince(day)) {
    0 => texts.today,
    1 => texts.yesterday,
    _ => weekdayDate(context, day),
  };
}

/// The time as the phone shows it, with 12 or 24 hours. It stays on one line.
String timeName(BuildContext context, {required int hour, int minute = 0}) {
  final locale = _locale(context);
  final format = MediaQuery.alwaysUse24HourFormatOf(context)
      ? DateFormat.Hm(locale)
      // Not `jm`: that is 24 hours in the United Kingdom, whatever is chosen.
      : DateFormat('h:mm\u00A0a', locale);
  return format
      .format(DateTime(2000, 1, 1, hour, minute))
      .replaceAll('\u202F', '\u00A0');
}

/// A date with its year and the time, for backups. In fewer words for today and
/// yesterday, where most of them are from.
String momentName(BuildContext context, DateTime moment, Day today) {
  final texts = Texts.of(context);
  final day = Day.of(moment);
  final time = timeName(context, hour: moment.hour, minute: moment.minute);
  return switch (today.daysSince(day)) {
    0 => texts.momentToday(time),
    1 => texts.momentYesterday(time),
    _ => '${fullDate(context, day)}, $time',
  };
}
