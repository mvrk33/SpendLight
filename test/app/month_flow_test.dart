import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/ui/card_stack.dart';
import 'package:spendlight/ui/section_header.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) =>
      pumpApp(tester, DatabaseOpened(db, isNew: false), textScale: textScale);

  /// Pay 60,000, fixed 42,000 and 9,500 spent, in rupees.
  Future<void> fillMonth() async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    for (final (name, amount, day) in [
      ('Rent', 3000000, 5),
      ('Loan', 900000, 10),
      ('Internet', 100000, 15),
      ('Family', 200000, 20),
    ]) {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: day,
      );
    }
    await store.addEntry(
      amount: 950000,
      day: Day(2027, 4, 5),
      calendar: calendar,
      categoryId: 'builtin-groceries',
      note: 'Weekly shop',
    );
  }

  Future<void> tapKeys(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(find.widgetWithText(InkWell, key).last);
      await tester.pump();
    }
  }

  testWidgets('salary first, then the main number', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add salary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '60,000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Left to spend'), findsOneWidget);
    expect(findLeft('₹60,000'), findsOneWidget);
    // 60,000 over the 19 days left.
    expect(find.text('₹3,157 a day for 19 days'), findsOneWidget);
    expect(find.text('Not in yet'), findsOneWidget);
  });

  testWidgets('unclear amounts are refused, not guessed', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add salary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '60.0.0');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter an amount'), findsOneWidget);
    expect(await db.select(db.salaryRates).get(), isEmpty);
  });

  testWidgets('the example in the plan', (tester) async {
    await fillMonth();
    await open(tester);
    expect(findLeft('₹8,500'), findsOneWidget);
    expect(find.text('₹447 a day for 19 days'), findsOneWidget);
    // The next unpaid bills in the order they are due, and what all come to.
    // On the card of the bills, and above the list.
    for (final place in [CardStack, SectionHeader]) {
      expect(
        find.descendant(
          of: find.byType(place),
          matching: find.text('₹42,000 to pay'),
        ),
        findsOneWidget,
      );
    }
    double place(String bill) => tester.getTopLeft(find.text(bill)).dy;
    expect(place('Rent'), lessThan(place('Loan')));
    expect(place('Loan'), lessThan(place('Internet')));
    expect(find.text('Family'), findsNothing);
    expect(find.text('1 more to pay'), findsOneWidget);
  });

  testWidgets('an expense is saved with the digits, a category and Save', (
    tester,
  ) async {
    await fillMonth();
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    Future<int> count() async => (await db.select(db.entries).get()).length;

    // Nothing can be saved without an amount.
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    expect(await count(), 1);

    await tapKeys(tester, '180.5');
    expect(find.text('₹180.5'), findsOneWidget);
    // Two quick taps save once.
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(findLeft('₹8,319.50'), findsOneWidget);
    expect(await count(), 2);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(findLeft('₹8,500'), findsOneWidget);
  });

  testWidgets('without the button, the digits and one tap save', (
    tester,
  ) async {
    await saveWithOneTap(db);
    await fillMonth();
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();

    // Nothing can be saved without an amount.
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);

    await tapKeys(tester, '180.5');
    expect(find.text('₹180.5'), findsOneWidget);
    // Two quick taps save once.
    await tester.tap(find.text('Transport'));
    await tester.tap(find.text('Transport'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(findLeft('₹8,319.50'), findsOneWidget);
    expect(await db.select(db.entries).get(), hasLength(2));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(findLeft('₹8,500'), findsOneWidget);
  });

  testWidgets('paying a bill does not count it twice', (tester) async {
    await fillMonth();
    await open(tester);
    await tapTile(tester, find.bySemanticsLabel('Mark Rent as paid'));
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(findLeft('₹8,500'), findsOneWidget);
    expect(find.text('Rent'), findsNothing);
    expect(find.text('Family'), findsOneWidget);
  });

  testWidgets('a different paid amount changes only the difference', (
    tester,
  ) async {
    await fillMonth();
    await open(tester);
    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Internet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount you paid'),
      '1,200',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Paid, planned ₹1,000'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(findLeft('₹8,300'), findsOneWidget);
  });

  testWidgets('deleting a paid bill asks what to do with the money', (
    tester,
  ) async {
    await fillMonth();
    final rent = await (db.select(
      db.fixedItems,
    )..where((i) => i.name.equals('Rent'))).getSingle();
    await store.markPaid(rent.id);
    await open(tester);
    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete'));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Rent is already paid'), findsOneWidget);
    await tester.tap(find.text('Keep as spending'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(findLeft('₹8,500'), findsOneWidget);
  });

  testWidgets('looking at other months saves nothing', (tester) async {
    await fillMonth();
    await open(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('May'), findsOneWidget);
    expect(find.text('Set up May'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('March'), findsOneWidget);
    expect(await db.select(db.budgetMonths).get(), hasLength(1));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('every screen is accessible at ${scale}x text', (tester) async {
      final handle = tester.ensureSemantics();
      await fillMonth();
      await open(tester, textScale: scale);
      await expectAccessible(tester);

      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Left to spend'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Change: Salary, not received yet'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      // The salary, and then the sum below it.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Close').hitTestable());
        await tester.pumpAndSettle();
      }

      await reachAndTap(tester, find.text('All bills'));
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Rent'));
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
