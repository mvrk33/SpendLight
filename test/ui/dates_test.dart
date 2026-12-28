import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/languages.dart';

void main() {
  /// A place in an app on a phone of [region].
  Future<BuildContext> open(
    WidgetTester tester,
    Locale region, {
    bool has24Hours = false,
  }) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: Texts.localizationsDelegates,
        locale: region,
        supportedLocales: dateRegions,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(alwaysUse24HourFormat: has24Hours),
          child: child!,
        ),
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return context;
  }

  testWidgets('dates are written the way of the region', (tester) async {
    for (final (region, dates) in [
      (const Locale('en', 'IN'), ['15 Apr', '15 Apr 2027', 'Thu, 15 Apr']),
      // Not a language of the app.
      (const Locale('de', 'DE'), ['15 Apr', '15 Apr 2027', 'Thu, 15 Apr']),
      (const Locale('en'), ['15 Apr', '15 Apr 2027', 'Thu, 15 Apr']),
      (const Locale('en', 'GB'), ['15 Apr', '15 Apr 2027', 'Thu 15 Apr']),
      (const Locale('en', 'US'), ['Apr 15', 'Apr 15, 2027', 'Thu, Apr 15']),
      (const Locale('es', 'US'), ['Apr 15', 'Apr 15, 2027', 'Thu, Apr 15']),
    ]) {
      final context = await open(tester, region);
      final day = Day(2027, 4, 15);
      expect(
        [
          shortDate(context, day),
          fullDate(context, day),
          dayName(context, day, Day(2027, 4, 30)),
        ],
        dates,
        reason: '$region',
      );
      expect(monthOfYear(context, 2027, 4), 'April 2027', reason: '$region');
    }
  });

  testWidgets('dates in Hindi have its words and 0 to 9', (tester) async {
    final context = await open(tester, const Locale('hi', 'IN'));
    final day = Day(2027, 4, 15);
    expect(shortDate(context, day), '15 अप्रैल');
    expect(fullDate(context, day), '15 अप्रैल 2027');
    expect(dayName(context, day, Day(2027, 4, 30)), 'गुरु, 15 अप्रैल');
    expect(dayName(context, day, day), 'आज');
    expect(monthOfYear(context, 2027, 4), 'अप्रैल 2027');
    expect(timeName(context, hour: 18, minute: 5), '6:05\u00A0pm');
  });

  testWidgets('dates in every language have its words and 0 to 9', (
    tester,
  ) async {
    final day = Day(2027, 4, 15);
    writePlainDigits();
    for (final language in languageNames.keys) {
      if (!spokenLanguages.contains(language)) continue;
      final context = await open(tester, Locale(language, 'IN'));
      for (final date in [
        shortDate(context, day),
        fullDate(context, day),
        dayName(context, day, Day(2027, 4, 30)),
        monthOfYear(context, 2027, 4),
        timeName(context, hour: 18, minute: 5),
      ]) {
        expect(
          date,
          isNot(contains(RegExp(r'(?![0-9])\p{Nd}', unicode: true))),
        );
        if (language != 'en') expect(date, isNot(contains('Apr')));
      }
      expect(fullDate(context, day), allOf(contains('15'), contains('2027')));
      expect(shortDate(context, day), contains('15'));
    }
  });

  for (final (is24, time) in [(false, '6:05\u00A0pm'), (true, '18:05')]) {
    testWidgets('a time follows the clock of the phone: $time', (tester) async {
      final context = await open(
        tester,
        const Locale('en', 'IN'),
        has24Hours: is24,
      );
      expect(timeName(context, hour: 18, minute: 5), time);
    });
  }

  testWidgets('12 hours can be chosen where 24 are usual', (tester) async {
    final context = await open(tester, const Locale('en', 'GB'));
    expect(timeName(context, hour: 18, minute: 5), '6:05\u00A0pm');
  });

  testWidgets('moments of today and yesterday are named so', (tester) async {
    final context = await open(tester, const Locale('en', 'IN'));
    final today = Day(2027, 5, 1);
    String name(DateTime moment) =>
        momentName(context, moment, today).replaceAll('\u00A0', ' ');
    expect(name(DateTime(2027, 5, 1, 0, 5)), 'Today, 12:05 am');
    expect(name(DateTime(2027, 4, 30, 23, 59)), 'Yesterday, 11:59 pm');
    expect(name(DateTime(2027, 4, 29, 21, 41)), '29 Apr 2027, 9:41 pm');
    // The clock of another phone may be ahead.
    expect(name(DateTime(2027, 5, 2, 8)), '2 May 2027, 8:00 am');
  });
}
