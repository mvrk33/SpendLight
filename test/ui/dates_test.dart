import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';

void main() {
  testWidgets('moments of today and yesterday are named so', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Texts.localizationsDelegates,
        supportedLocales: Texts.supportedLocales,
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    final today = Day(2027, 5, 1);
    String name(DateTime moment) =>
        recentMomentName(context, moment, today).replaceAll('\u202f', ' ');
    expect(name(DateTime(2027, 5, 1, 0, 5)), 'Today, 12:05 AM');
    expect(name(DateTime(2027, 4, 30, 23, 59)), 'Yesterday, 11:59 PM');
    expect(name(DateTime(2027, 4, 29, 21, 41)), 'Apr 29, 2027 9:41 PM');
    // The clock of another phone may be ahead.
    expect(name(DateTime(2027, 5, 2, 8)), 'May 2, 2027 8:00 AM');
  });
}
