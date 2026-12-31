import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/month/breakdown_sheet.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/money_format.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    // Everything on a page is in sight.
    size: const Size(1080, 4200),
  );

  Future<String> spend(int amount, {String category = 'eatingOut'}) =>
      store.addEntry(
        amount: amount,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-$category',
        note: 'Dinner',
      );

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> openBreakdown(WidgetTester tester) =>
      tapText(tester, 'Left to spend');

  Future<void> closeSheetOnTop(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Close').hitTestable());
    await tester.pumpAndSettle();
  }

  /// In "How this is worked out", and not on the page behind it.
  Finder inSum(String text) => find.descendant(
    of: find.byType(BreakdownSheet),
    matching: find.text(text),
  );

  testWidgets('a friend pays a share back', (tester) async {
    await spend(240000);
    await open(tester);
    expect(findLeft('₹57,600'), findsOneWidget);
    await tapText(tester, 'Dinner');
    await tapText(tester, 'Money back');
    // Everything is suggested, because most refunds are for everything.
    expect(find.text('2,400'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '3000');
    await tapText(tester, 'Save');
    expect(find.textContaining('No more than 2,400'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '1600');
    await tapText(tester, 'Save');
    expect(findLeft('₹59,200'), findsOneWidget);
    expect(find.text('Today, eating out, ₹1,600 came back'), findsOneWidget);
    expect(find.text('+₹1,600'), findsOneWidget);
  });

  testWidgets('deleting an expense takes its money back along', (tester) async {
    final id = await spend(240000);
    await store.saveMoneyBack(
      expenseId: id,
      amount: 160000,
      day: testToday,
      calendar: calendar,
    );
    await open(tester);
    await tapText(tester, 'Today, eating out, ₹1,600 came back');
    await tapText(tester, 'Delete');
    expect(find.text('Expense and its money back deleted'), findsOneWidget);
    expect(findLeft('₹60,000'), findsOneWidget);
    await tapText(tester, 'Undo');
    expect(findLeft('₹59,200'), findsOneWidget);
  });

  Future<void> addAs(WidgetTester tester, String keys, String category) async {
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    for (final key in keys.split('')) {
      await tester.ensureVisible(find.widgetWithText(InkWell, key).last);
      await tester.tap(find.widgetWithText(InkWell, key).last);
      await tester.pump();
    }
    await saveAs(tester, category);
  }

  testWidgets('a card bill adds only what was not logged', (tester) async {
    await open(tester);
    await addAs(tester, '9000', 'Card bill');
    await tester.enterText(find.byType(TextFormField), '7500');
    await tapText(tester, 'Save');
    expect(findLeft('₹58,500'), findsOneWidget);

    await addAs(tester, '9000', 'Card bill');
    await tester.enterText(find.byType(TextFormField), '9000');
    await tapText(tester, 'Save');
    expect(find.textContaining('Nothing to add'), findsOneWidget);
    expect(findLeft('₹58,500'), findsOneWidget);
    expect(await db.select(db.entries).get(), hasLength(1));
  });

  testWidgets('cash warns about logging the same money twice', (tester) async {
    await open(tester);
    await addAs(tester, '2000', 'Cash');
    expect(find.textContaining('Do not log what you buy'), findsOneWidget);
  });

  testWidgets('a balance check in the middle of the month', (tester) async {
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 2000000,
      categoryId: 'builtin-home',
      dueDay: 5,
    );
    await open(tester);
    // Offered because nothing was logged since the month began.
    await tapText(tester, 'Check against what you have');
    await tapText(tester, 'My salary has arrived');
    await tapText(tester, 'Rent');
    await tester.enterText(find.byType(TextFormField), '35000');
    await tester.pumpAndSettle();
    expect(find.textContaining('₹5,000 is missing'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(findLeft('₹35,000'), findsOneWidget);
    expect(find.text('Missed a few entries?'), findsNothing);

    await openBreakdown(tester);
    expect(find.text('Spending you did not log'), findsOneWidget);
    expect(find.text('\u2212₹5,000'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Undo');
    expect(findLeft('₹40,000'), findsOneWidget);
  });

  testWidgets('the sum adds up with money that was lent', (tester) async {
    await db
        .into(db.people)
        .insert(PeopleCompanion.insert(id: 'ravi', name: 'Ravi'));
    await store.ensureMonth(april);
    await db
        .into(db.debtMoves)
        .insert(
          DebtMovesCompanion.insert(
            id: 'a',
            personId: 'ravi',
            monthId: april.id,
            kind: DebtMoveKind.lent,
            amount: 500000,
            day: testToday,
          ),
        );
    await open(tester);
    expect(findLeft('₹55,000'), findsOneWidget);
    expect(find.text('You get back ₹5,000'), findsOneWidget);
    await openBreakdown(tester);
    expect(find.text('Lent and borrowed'), findsWidgets);
    expect(find.text('\u2212₹5,000'), findsOneWidget);
  });

  testWidgets('the offer can be turned down', (tester) async {
    await open(tester);
    expect(find.text('Missed a few entries?'), findsOneWidget);
    await tapText(tester, 'Not now');
    expect(find.text('Missed a few entries?'), findsNothing);
  });

  testWidgets('ticking a bill asks only when it matters', (tester) async {
    await store.setSalaryState(SalaryState.received, period: april);
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 2000000,
      categoryId: 'builtin-home',
      dueDay: 5,
    );
    // The rent was paid, but not ticked before checking.
    await store.checkBalance(period: april, day: testToday, inHand: 4000000);
    await open(tester);
    expect(find.text('₹20,000'), findsWidgets);
    await tapTile(tester, find.bySemanticsLabel('Mark Rent as paid'));
    await tester.pumpAndSettle();
    expect(find.text('When did you pay Rent?'), findsOneWidget);
    await tapText(tester, 'Before the check');
    expect(findLeft('₹40,000'), findsOneWidget);
  });

  testWidgets('no question about bills without a check', (tester) async {
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 2000000,
      categoryId: 'builtin-home',
      dueDay: 5,
    );
    await open(tester);
    await tapTile(tester, find.bySemanticsLabel('Mark Rent as paid'));
    await tester.pumpAndSettle();
    expect(find.textContaining('When did you pay'), findsNothing);
    expect(find.text('Rent: Paid'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('these sheets are accessible at ${scale}x text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await spend(240000);
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Rent',
        planned: 2000000,
        categoryId: 'builtin-home',
        dueDay: 5,
      );
      await open(tester, textScale: scale);
      await openBreakdown(tester);
      await expectAccessible(tester);
      await tapText(tester, 'Check against what you have');
      await expectAccessible(tester);
      // The question, and then the sum below it.
      await closeSheetOnTop(tester);
      await closeSheetOnTop(tester);
      await tapText(tester, 'Dinner');
      await tapText(tester, 'Money back');
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  Future<void> checked(int inHand, {SalaryState? state}) async {
    if (state != null) await store.setSalaryState(state, period: april);
    await store.checkBalance(period: april, day: testToday, inHand: inHand);
  }

  testWidgets('saying again that the salary came changes nothing', (
    tester,
  ) async {
    await checked(5950000, state: SalaryState.received);
    await open(tester);
    expect(findLeft('₹59,500'), findsOneWidget);
    await openBreakdown(tester);
    await tapText(tester, "It's in");
    expect(find.text('Undo'), findsNothing);
    expect(findLeft('₹59,500'), findsOneWidget);

    await tapText(tester, 'Late');
    await closeSheetOnTop(tester);
    await tapText(tester, 'Undo');
    expect(findLeft('₹59,500'), findsOneWidget);
  });

  testWidgets('the sum is there again after adding extra income', (
    tester,
  ) async {
    await open(tester);
    await openBreakdown(tester);
    expect(inSum('Extra income'), findsNothing);
    await tapText(tester, 'Add extra income');
    await tester.enterText(find.byType(AmountField), '5000');
    await tapText(tester, 'Save');
    expect(find.byType(AmountField), findsNothing);
    expect(inSum('How this is worked out'), findsOneWidget);
    expect(inSum('Extra income'), findsOneWidget);
    expect(inSum('₹65,000'), findsOneWidget);
    // One step back leads to the month.
    await closeSheetOnTop(tester);
    expect(find.byType(BreakdownSheet), findsNothing);
    expect(findLeft('₹65,000'), findsOneWidget);
  });

  testWidgets('the salary is answered inside the sum, which follows', (
    tester,
  ) async {
    await spend(100000);
    await open(tester);
    await openBreakdown(tester);
    Future<SalaryState> state() async =>
        (await store.month(april, calendar)).salaryState;
    for (final (answer, kept, total, left) in [
      ('Late', SalaryState.late, 'Over your plan', '₹1,000'),
      ('Not yet', SalaryState.expected, 'Left to spend', '₹59,000'),
      ("It's in", SalaryState.received, 'Left to spend', '₹59,000'),
    ]) {
      await tapText(tester, answer);
      expect(await state(), kept);
      expect(inSum('How this is worked out'), findsOneWidget);
      expect(inSum(total), findsOneWidget, reason: answer);
      expect(inSum(left), findsOneWidget, reason: answer);
    }
    expect(inSum('Salary, not received yet'), findsNothing);
  });

  testWidgets('a salary that was already there is not counted twice', (
    tester,
  ) async {
    // Checked without saying that the salary had come.
    await checked(6000000);
    await open(tester);
    expect(find.text('₹120,000'), findsNothing);
    await tapText(tester, 'Not in yet');
    await tapText(tester, 'Yes, it has arrived');
    expect(find.text('When did your salary arrive?'), findsOneWidget);
    await tapText(tester, 'Before the check');
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('a forgotten purchase from the day of the check', (tester) async {
    await checked(5950000, state: SalaryState.received);
    await open(tester);
    await addAs(tester, '500', 'Groceries');
    expect(find.textContaining('before your balance check?'), findsOneWidget);
    await tapText(tester, 'Yes, before');
    expect(findLeft('₹59,500'), findsOneWidget);
    await addAs(tester, '100', 'Groceries');
    // Nothing is missing any more, so there is nothing to ask.
    expect(findLeft('₹59,400'), findsOneWidget);
  });

  testWidgets('a refund from the day of the check', (tester) async {
    await spend(100000);
    await checked(6000000, state: SalaryState.received);
    await open(tester);
    expect(findLeft('₹60,000'), findsOneWidget);
    await tapText(tester, 'Dinner');
    await tapText(tester, 'Money back');
    await tapText(tester, 'Save');
    expect(
      find.text('Did this money come before your balance check?'),
      findsOneWidget,
    );
    await tapText(tester, 'Yes, before');
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('an overdrawn account can be entered', (tester) async {
    await store.setSalaryState(SalaryState.received, period: april);
    await open(tester);
    await openBreakdown(tester);
    await tapText(tester, 'Check against what you have');
    await tester.enterText(find.byType(TextFormField), '-200');
    await tapText(tester, 'Save');
    // In the sum, which is there again, and on the page behind it.
    expect(inSum('₹200'), findsOneWidget);
    expect(inSum('Over your plan'), findsOneWidget);
    await closeSheetOnTop(tester);
    expect(
      findLeft(MoneyFormat('INR', const Locale('en', 'IN'))(-20000)),
      findsOneWidget,
    );
    expect(find.text('More went out than came in'), findsOneWidget);
  });

  testWidgets('a finished month can only lose its check', (tester) async {
    final march = calendar.before(april);
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: march);
    await store.checkBalance(
      period: march,
      day: Day(2027, 3, 20),
      inHand: 3500000,
    );
    await open(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Left at the end');
    await tester.tap(find.byTooltip('Change: Spending you did not log'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    await tapText(tester, 'Remove the balance check');
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('changing an expense to a card bill asks the question too', (
    tester,
  ) async {
    await spend(900000);
    await open(tester);
    await tapText(tester, 'Dinner');
    await tapFact(tester, 'Category');
    await tapText(tester, 'Card bill');
    await tester.enterText(find.byType(TextFormField), '7500');
    await tapText(tester, 'Save');
    // The page stays for the next change.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(findLeft('₹58,500'), findsOneWidget);
  });

  testWidgets('a correction of an old month reaches this one', (tester) async {
    final march = calendar.before(april);
    final february = calendar.before(march);
    await store.setSalary(6000000, period: february, onlyThisMonth: false);
    final id = await store.addEntry(
      amount: 5000000,
      day: february.start,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    for (final month in [march, april]) {
      final left = (await store.month(
        month,
        calendar,
      )).undecidedCarry(testToday)!;
      await store.decideCarry(month, decidedOn: left, carryIn: left);
    }
    await open(tester);
    expect(find.textContaining('left over'), findsNothing);
    // It was a nought too many.
    await store.updateEntry(
      id,
      amount: 500000,
      day: february.start,
      calendar: calendar,
      categoryId: 'builtin-fun',
      note: '',
    );
    await tester.pumpAndSettle();
    for (final month in ['March', 'April']) {
      await tapText(tester, 'Add to $month');
    }
    expect(find.textContaining('left over'), findsNothing);
    final summary = (await store.month(april, calendar)).summary(testToday);
    expect(summary.left, 17500000);
  });

  group('a salary that grows after a check', () {
    Future<void> grow(WidgetTester tester, String answer) async {
      await store.setSalaryState(SalaryState.received, period: april);
      await store.checkBalance(period: april, day: testToday, inHand: 6000000);
      await open(tester);
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen))).push('/salary'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '80000');
      await tapText(tester, 'Save');
      expect(find.text('When did your salary arrive?'), findsOneWidget);
      await tapText(tester, answer);
    }

    testWidgets('leaves more when it came later', (tester) async {
      await grow(tester, 'After it');
      final data = await store.month(april, calendar);
      final summary = data.summary(testToday);
      expect((summary.left, summary.untracked), (8000000, 0));
      // From now on it is the new one.
      expect(
        (await store.month(calendar.after(april), calendar)).salary,
        8000000,
      );
    });

    testWidgets('leaves the same when it was there already', (tester) async {
      await grow(tester, 'Before the check');
      final summary = (await store.month(april, calendar)).summary(testToday);
      expect(summary.left, 6000000);
      expect((await store.month(april, calendar)).salary, 8000000);
    });
  });

  group('before the first day of its month', () {
    // Months start on the 10th, so the last one ended three days ago.
    final calendar = MonthCalendar(const StartDay(10));
    final now = calendar.containing(testToday);
    final last = calendar.before(now);

    Future<void> checkedLast(int inHand) async {
      await SettingsStore(db).setCalendar(calendar);
      await store.setSalary(6000000, period: last, onlyThisMonth: false);
      await store.setSalaryState(SalaryState.received, period: last);
      await store.addEntry(
        amount: 100000,
        day: last.start,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await store.startMonth(period: now, copy: const []);
      await store.checkBalance(period: last, day: last.lastDay, inHand: inHand);
      final left = (await store.month(last, calendar)).summary(testToday).left;
      await store.decideCarry(now, decidedOn: left, carryIn: left);
    }

    testWidgets('a salary asks about the check of the month before', (
      tester,
    ) async {
      // It was there already, and the check could not know what it was.
      await checkedLast(11900000);
      await open(tester);
      expect(findLeft('₹1,79,000'), findsOneWidget);
      await tapText(tester, 'Not in yet');
      await tapText(tester, 'Yes, it has arrived');
      expect(find.text('When did your salary arrive?'), findsOneWidget);
      await tapText(tester, 'Before the check');
      final before = (await store.month(last, calendar)).summary(testToday);
      expect((before.balanceAdjustment, before.left), (0, 5900000));
      expect(
        (await store.month(now, calendar)).undecidedCarry(testToday),
        5900000,
      );
    });

    testWidgets('a bill asks only when it can be what was missing', (
      tester,
    ) async {
      await checkedLast(4900000);
      for (final (name, amount) in [('Rent', 1000000), ('School', 2000000)]) {
        await store.addFixed(
          period: now,
          calendar: calendar,
          name: name,
          planned: amount,
          categoryId: 'builtin-home',
        );
      }
      await open(tester);
      await tapTile(tester, find.bySemanticsLabel('Mark School as paid'));
      await tester.pumpAndSettle();
      expect(find.textContaining('When did you pay'), findsNothing);
      await tapTile(tester, find.bySemanticsLabel('Mark Rent as paid'));
      await tester.pumpAndSettle();
      expect(find.text('When did you pay Rent?'), findsOneWidget);
      await tapText(tester, 'Before the check');
      final before = (await store.month(last, calendar)).summary(testToday);
      expect((before.untracked, before.left), (0, 5900000));
    });

    testWidgets('a check asks it as well about what is ticked in it', (
      tester,
    ) async {
      await checkedLast(11900000);
      await open(tester);
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen))).push('/balance'),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'My salary has arrived');
      await tester.enterText(find.byType(TextFormField), '119000');
      await tapText(tester, 'Save');
      expect(find.text('When did your salary arrive?'), findsOneWidget);
      await tapText(tester, 'Before the check');
      final before = (await store.month(last, calendar)).summary(testToday);
      expect((before.balanceAdjustment, before.left), (0, 5900000));
      // The leftover is asked about again. Nothing is missing after that.
      await store.decideCarry(now, decidedOn: 5900000, carryIn: 5900000);
      final after = (await store.month(now, calendar)).summary(testToday);
      expect((after.untracked, after.left), (0, 11900000));
    });
  });
}
