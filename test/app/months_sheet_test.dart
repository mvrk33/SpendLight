import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/month/months_sheet.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<String> spend(int amount, Period month) => store.addEntry(
    amount: amount,
    day: month.start.addDays(9),
    calendar: calendar,
    categoryId: 'builtin-fun',
  );

  final sheet = find.byType(MonthsSheet);
  Finder inSheet(Finder what) => find.descendant(of: sheet, matching: what);

  /// What stands on the tile of a month, below its name.
  String? amountOn(WidgetTester tester, String month) {
    final tile = find.ancestor(
      of: inSheet(find.text(month)),
      matching: find.byType(InkWell),
    );
    final words = [
      for (final text in tester.widgetList<RichText>(
        find.descendant(of: tile, matching: find.byType(RichText)),
      ))
        text.text.toPlainText(),
    ];
    return words.length < 2 ? null : words.last;
  }

  testWidgets('says what every past month had left, and stays right', (
    tester,
  ) async {
    final december = calendar.step(april, -4);
    await store.setSalary(5000000, period: december, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: december);
    await spend(1000000, december);
    final old = await spend(2000000, calendar.step(april, -2));
    await spend(700000, april);
    await pumpApp(tester, DatabaseOpened(db, isNew: false));
    await tester.tap(find.text('April').first);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);

    expect(amountOn(tester, 'Jan'), '₹50,000');
    expect(amountOn(tester, 'Feb'), '₹30,000');
    expect(amountOn(tester, 'Mar'), '₹50,000');
    // Not over yet, so there is no amount.
    expect(amountOn(tester, 'Apr'), 'Now');
    expect(amountOn(tester, 'May'), isNull);

    await store.deleteEntry(old);
    await tester.pumpAndSettle();
    expect(amountOn(tester, 'Feb'), '₹50,000');

    await tester.tap(inSheet(find.byTooltip('2026')));
    await tester.pumpAndSettle();
    expect(amountOn(tester, 'Dec'), '₹40,000');
    // Before there was a salary.
    expect(amountOn(tester, 'Nov'), isNull);

    await tester.tap(inSheet(find.byTooltip('2027')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(find.byTooltip('2028')));
    await tester.pumpAndSettle();
    expect(amountOn(tester, 'Jan'), isNull);
    expect(tester.takeException(), isNull);
  });
}
