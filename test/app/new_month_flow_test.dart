import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) =>
      pumpApp(tester, DatabaseOpened(db, isNew: false), textScale: textScale);

  /// March: pay 60,000, bills 32,000, and [spent] spent.
  Future<void> fillMarch({int spent = 2570000}) async {
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    for (final (name, amount, lastMonth) in [
      ('Rent', 2000000, null),
      ('Electricity', 200000, null),
      ('Car loan', 1000000, '2027-03'),
    ]) {
      final id = await store.addFixed(
        period: march,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: 5,
        lastMonth: lastMonth,
      );
      await store.markPaid(id, actual: name == 'Electricity' ? 230000 : null);
    }
    await store.addEntry(
      amount: spent,
      day: Day(2027, 3, 9),
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
  }

  testWidgets('a new month is set up with the leftover brought in', (
    tester,
  ) async {
    await fillMarch();
    await open(tester);
    // No misleading amount before the bills are known.
    expect(find.text('Left to spend'), findsNothing);

    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    // 60,000 less rent and electricity.
    expect(find.text('₹38,000'), findsOneWidget);
    expect(find.text('March ended with ₹2,000 left'), findsOneWidget);
    expect(find.textContaining('Car loan ended'), findsOneWidget);

    await tester.tap(find.text('Bring it into April'));
    await tester.pumpAndSettle();
    expect(find.text('₹40,000'), findsOneWidget);
    await tester.tap(find.text('Use ₹2,300, what you paid'));
    await tester.pumpAndSettle();
    expect(find.text('₹39,700'), findsOneWidget);

    // Nothing is saved until the button is pressed.
    expect(await db.select(db.budgetMonths).get(), hasLength(1));
    await tester.tap(find.text('Start April'));
    await tester.pumpAndSettle();
    expect(find.text('Left to spend'), findsOneWidget);
    expect(find.text('₹39,700'), findsOneWidget);
    expect(find.text('April is ready with 2 fixed expenses'), findsOneWidget);
    expect(find.text('Decide'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Set up April'), findsOneWidget);
  });

  testWidgets('two quick taps start the month once', (tester) async {
    await fillMarch();
    await open(tester);
    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start April'));
    await tester.tap(find.text('Start April'), warnIfMissed: false);
    await tester.pumpAndSettle();
    final items = await db.select(db.fixedItems).get();
    expect(items.where((i) => i.monthId == april.id), hasLength(2));
  });

  testWidgets('an unticked bill is left out', (tester) async {
    await fillMarch();
    await open(tester);
    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Rent'));
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(find.text('₹58,000'), findsOneWidget);
    await tester.tap(find.text('Start April'));
    await tester.pumpAndSettle();
    expect(find.text('Rent'), findsNothing);
    expect(find.text('Electricity'), findsOneWidget);
  });

  testWidgets('an overspend can be decided later', (tester) async {
    await fillMarch(spent: 3000000);
    await open(tester);
    await tester.tap(find.text('Start empty'));
    await tester.pumpAndSettle();
    expect(find.text('₹60,000'), findsOneWidget);
    expect(find.text('March ended ₹2,300 over'), findsOneWidget);
    await tester.tap(find.text('Decide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start April lower'));
    await tester.pumpAndSettle();
    expect(find.text('₹57,700'), findsOneWidget);
    expect(find.text('Decide'), findsNothing);
  });

  testWidgets('late salary is left out, then counted when it arrives', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.text('Includes salary not received yet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('It is late'));
    await tester.pumpAndSettle();
    expect(find.text('₹0'), findsOneWidget);
    await tester.tap(find.textContaining('Your salary is late'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, it has arrived'));
    await tester.pumpAndSettle();
    expect(find.text('₹60,000'), findsOneWidget);
    expect(find.textContaining('not received'), findsNothing);
  });

  testWidgets('extra income is added and shown as income', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.text('Left to spend'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add extra income'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '5000');
    await tester.enterText(find.byType(TextField).last, 'Bonus');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₹65,000'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);
    expect(find.text('+₹5,000'), findsOneWidget);
  });

  testWidgets('the month can start on payday', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month starts on'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<StartDay>));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Day 25'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Day 25').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 25').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('will run from Apr 1 to May 24'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Apr 1 to May 24'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('May 25 to Jun 24'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('new screens are accessible at ${scale}x text', (tester) async {
      final handle = tester.ensureSemantics();
      await fillMarch();
      await open(tester, textScale: scale);
      await expectAccessible(tester);
      await tester.tap(find.text('Set up April'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      // Let the Undo message go away first.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Decide'));
      await tester.tap(find.text('Decide'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Start fresh'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Includes salary not received yet'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Includes salary not received yet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Includes salary not received yet'));
      await tester.pumpAndSettle();
      expect(find.text('Has your salary arrived?'), findsOneWidget);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
