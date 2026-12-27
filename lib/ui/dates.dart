import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';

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

String monthOfYear(BuildContext context, int year, int month) =>
    DateFormat.yMMMM(_locale(context)).format(DateTime.utc(year, month));

String shortDate(BuildContext context, Day day) =>
    DateFormat.MMMd(_locale(context)).format(day.toDateTime());

String fullDate(BuildContext context, Day day) =>
    DateFormat.yMMMd(_locale(context)).format(day.toDateTime());

String dayName(BuildContext context, Day day, Day today) {
  final texts = Texts.of(context);
  return switch (today.daysSince(day)) {
    0 => texts.today,
    1 => texts.yesterday,
    _ => DateFormat.MMMEd(_locale(context)).format(day.toDateTime()),
  };
}

/// A date with its year and the time, for backups.
String momentName(BuildContext context, DateTime moment) =>
    DateFormat.yMMMd(_locale(context)).add_jm().format(moment);

/// The same in fewer words for today and yesterday, where most backups are from.
String recentMomentName(BuildContext context, DateTime moment, Day today) {
  final texts = Texts.of(context);
  final time = DateFormat.jm(_locale(context)).format(moment);
  return switch (today.daysSince(Day.of(moment))) {
    0 => texts.momentToday(time),
    1 => texts.momentYesterday(time),
    _ => momentName(context, moment),
  };
}
