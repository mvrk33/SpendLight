import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

String monthName(BuildContext context, Period period) {
  final (:year, :month) = period.label;
  if (period.start.day <= 15 && period.end.day > 15) {
    // One longer month after a start day change. The next one takes the name
    // of the month after, so this one carries both.
    return Texts.of(context).twoMonths(
      DateFormat.MMMM(_locale(context)).format(DateTime.utc(year, month)),
      monthOfYear(context, year, month + 1),
    );
  }
  return monthOfYear(context, year, month);
}

/// Without the year, for sentences and buttons.
String shortMonthName(BuildContext context, Period period) =>
    DateFormat.MMMM(_locale(context))
        .format(DateTime.utc(period.label.year, period.label.month));

String monthOfYear(BuildContext context, int year, int month) =>
    DateFormat.yMMMM(_locale(context)).format(DateTime.utc(year, month));

String shortDate(BuildContext context, Day day) =>
    DateFormat.MMMd(_locale(context)).format(day.toDateTime());

String dayName(BuildContext context, Day day, Day today) {
  final texts = Texts.of(context);
  return switch (today.daysSince(day)) {
    0 => texts.today,
    1 => texts.yesterday,
    _ => DateFormat.MMMEd(_locale(context)).format(day.toDateTime()),
  };
}
