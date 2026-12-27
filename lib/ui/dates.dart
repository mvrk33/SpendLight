import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

String monthName(BuildContext context, Period period) {
  final (:year, :month) = period.label;
  return DateFormat.yMMMM(_locale(context)).format(DateTime.utc(year, month));
}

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
